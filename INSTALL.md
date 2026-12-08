# Installing mirmon

Mirmon is a single Perl script, so there is nothing to compile. You put
it somewhere, write a config file, and run it from cron.

## Requirements

* Perl 5. Mirmon uses only core modules (`IO::Pipe`, `IO::Select`,
  `Net::hostent`, `Getopt::Long`).
* A probe program that can fetch a URL and print what it gets. `wget`
  is enough for http and ftp mirrors. For rsync mirrors, use the bundled
  `probe` script, which needs `wget` and `rsync`.
* A web server to serve the generated status page. The page is one
  self-contained HTML file with no images or external assets.

## 1. Publish a timestamp on the master site

Mirmon works out how fresh a mirror is by fetching a file that holds a
Unix timestamp. The master site has to update that file regularly, for
example every hour from cron:

```
42 * * * * perl -e 'print time, "\n"' > /path/to/archive/TIME.txt
```

The mirrors copy `TIME.txt` along with the rest of the archive. The
mirmon probe reads only the first word of the file's first line, so
`1043625600 Mon Jan 27 00:00:00 2003` works too.

## 2. Get mirmon

Clone the repository:

```sh
cd /usr/local/src
git clone https://github.com/gapan/mirmon.git
cd mirmon
```

Or download a release tarball from
https://github.com/gapan/mirmon/releases and unpack it.

You need these files from it:

| File             | What it is                                          |
|------------------|-----------------------------------------------------|
| `mirmon`         | the program                                         |
| `probe`          | a probe for http, ftp and rsync URLs (optional)     |
| `countries.list` | country codes and names, used to group the mirrors  |

You can run `mirmon` from the source directory, or copy it to a
directory such as `/usr/local/bin`.

## 3. Write the mirror list

Each line holds a country code, the mirror's base URL and, optionally,
a contact email address:

```
nl http://archive.example.nl/your-project/ contact@example.nl
uk http://mirrors.example.org.uk/your-project/ mirrors@example.org.uk
us rsync://mirror.example.com/your-project/
```

The country code must appear in `countries.list`. You can also use
made-up regions such as `Master` or `Backup`, which are listed before
the countries on the page. To list them after the countries instead,
start them with a lowercase letter (`backup`).

The mirror list can also be in the Apache `mirrors.list` format, or be
produced by a program. See `list_style` and `mirror_list` in the
mirmon(1) man page.

## 4. Create the state file

Mirmon stores the probe results in a state file. The file must exist
before the first run, but it can be empty:

```sh
touch /var/lib/mirmon/state.txt
```

The user that runs mirmon must be able to write to it and to its
directory, because mirmon replaces the file through a temporary
`state.txt.tmp`.

## 5. Write the config file

Mirmon looks for its config in `./mirmon.conf`, `~/.mirmon.conf` and
`/etc/mirmon.conf`, in that order, or in the file you give with `-c`.
A minimal config:

```
project_name Your Project
project_url  https://www.example.org/
mirror_list  /etc/mirmon/mirror_list
state        /var/lib/mirmon/state.txt
countries    /usr/local/src/mirmon/countries.list
web_page     /var/www/html/mirmon/index.html
probe        /usr/bin/wget -q -O - -T %TIMEOUT% -t 1 %URL%TIME.txt
```

Each key must start in the first column. Mirmon replaces `%TIMEOUT%`
and `%URL%` before it runs the probe, so the probe above fetches
`TIME.txt` from each mirror's base URL.

If any of your mirrors use rsync, use the bundled probe instead:

```
probe perl /usr/local/src/mirmon/probe -t %TIMEOUT% %URL%TIME.txt
```

Optional settings include `max_probes` (how many probes run in
parallel), `min_poll` and `max_poll` (how often mirrors are probed),
`min_sync` and `max_sync` (how often mirrors are expected to update),
`timeout` and `project_logo`. The mirmon(1) man page describes all of
them.

The page has four colour themes: `default`, `classic`, `warm` and
`contrast`. Each has a light and a dark version. By default the page
follows the visitor's browser setting. To always use one version, set
`color_scheme` to `light` or `dark`:

```
theme        classic
color_scheme light
```

## 6. Run it

Probe every mirror once and write the page:

```sh
perl mirmon -c /etc/mirmon/mirmon.conf -v -get all
```

The status page is now at the `web_page` path. Check it in a browser.

## 7. Run it from cron

Run mirmon every hour with `-get update`. It probes mirrors that are
new, failing, or have not been probed for `max_poll` (4 hours by
default), and then regenerates the page:

```
42 * * * * perl /usr/local/src/mirmon/mirmon -c /etc/mirmon/mirmon.conf -get update
```

Mirmon prints only errors and changes to the mirror list, so cron mails
you only when something needs attention. Add `-q` to silence it.

## Upgrading

Pull the new version, or unpack a new tarball, and keep using your
existing config, mirror list and state file:

```sh
cd /usr/local/src/mirmon
git pull
```

The config and state file formats are the same in every version, so no
conversion is needed. Version 3.0 no longer uses the `icons` setting,
but it still accepts it, so a 2.x config works unchanged.

## Packaging

Mirmon is packaged by several distributions. Questions and suggestions
about packaging are welcome at https://github.com/gapan/mirmon/issues.
