# About

Mirmon helps administrators in keeping an eye on the mirror sites. In a
concise graphic format, mirmon shows each site's status history of the
last two weeks. It is easy to spot stale or dead mirrors.

## Authors and versions

Mirmon was originally written by Henk Penning. His homepage at
http://www.staff.science.uu.nl/~penni101/ is no longer reachable, and he
hasn't released a new version since 2.11 in 2016. Every one of his
releases from 1.38 to 2.11 is kept in this repository, tagged with its
version number and dated from his RELEASE-NOTES.

Version 3.0 and later are maintained by George Vlahavas (gapan), here on
GitHub. They are an independent continuation of mirmon and are not
affiliated with or endorsed by Henk Penning. Bug reports and pull
requests are welcome at https://github.com/gapan/mirmon/issues.

## What's new in 3.1

Version 3.1 adds colour themes for the report page. Set `theme` to
`default`, `classic`, `warm` or `contrast` in the config file, and
`color_scheme` to `light` or `dark` to turn off the automatic dark
mode. See [INSTALL.md](INSTALL.md) and the mirmon(1) man page.

## What's new in 3.0

Version 3.0 replaces the HTML 4 report page and its GIF images with a
self-contained HTML5 page that works on phones and supports dark mode.
Everything else is as before: the config file, the state file, the
probe mechanism and the command line are unchanged, so 3.0 is a drop-in
replacement for 2.11. The `icons` config entry is no longer needed but
is still accepted.

## Mirmon in the wild

Mirmon is used by a lot of open source projects and Linux and BSD
distributions.  Here is a list of places that I know that mirmon is used
at:

* [Apache](https://www.apache.org): https://www.apache.org/mirrors/
* [CRAN](https://cran.r-project.org): https://cran.r-project.org/mirmon_report.html
* [CTAN](https://www.ctan.org): https://www.ctan.org/mirrors/mirmon
* [CentOS](https://www.centos.org): https://mirror-status.centos.org/
* [Exim](https://www.exim.org): https://www.exim.org/mirmon/ftp_mirrors.html
* [GRML](https://grml.org): http://mirror.grml.org/
* [Gentoo](https://www.gentoo.org): https://mirrorstats.gentoo.org/distfiles/
* [Jenkins](https://www.jenkins.io): http://mirrors.jenkins.io/status.html
* [MX Linux](https://mxlinux.org): http://rsync-mxlinux.org/mirmon/packages.html
* [MariaDB](https://mariadb.org): https://mirmon.mariadb.org/
* [MidnightBSD](https://www.midnightbsd.org): https://midnightbsd.org/mirmon/
* [OpenVZ](https://openvz.org): https://mirrors.openvz.org/
* [Salix](https://salixos.org): https://www.salixos.org/mirmon.html
* [TeX Live](https://tug.org/texlive): https://www.tug.org/texlive/mirmon/
* [Trisquel](https://trisquel.info): https://trisquel.info/mirmon/index.html
* [antiX](https://antixlinux.com): https://antixlinux.com/mirmon/antix-mirror-status.html

and probably at hundreds more places I'm not aware of...

~gapan
