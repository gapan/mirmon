#!/bin/sh
# Build the single-file program 'mirmon' from Mirmon.pm and mirmon.pl.
#
#   mirmon = Mirmon.pm without its final '1 ;'
#          + a 'package main' line
#          + mirmon.pl without its header (shebang .. 'use Mirmon ;')
#
# Edit Mirmon.pm and mirmon.pl, never mirmon itself.
# usage: ./build.sh          (rebuild mirmon)
#        ./build.sh --check  (exit 1 if mirmon is out of date)
#        ./build.sh --docs   (regenerate the man, text and html docs
#                             from the POD in mirmon.pl and Mirmon.pm)

set -eu
cd "$(dirname "$0")"

build () {
  sed '$ { /^1 ;$/d }' Mirmon.pm
  echo 'package main ; #####################################################'
  sed '1,/^use Mirmon ;$/d' mirmon.pl
}

# $1 = pod source, $2 = output basename, $3 = man page name, $4 = section
docs () {
  ver=$(sed 's/^mirmon-//' VERSION)
  tmp=$(mktemp -d)
  pod2man --name="$3" --section="$4" --release="mirmon-$ver" \
    --date="$(date -u +%Y-%m-%d)" "$1" "$2.$4"
  LC_ALL=C.UTF-8 GROFF_NO_SGR=1 nroff -man -Tutf8 "$2.$4" 2>/dev/null | col -bx > "$2.txt"
  pod2html --infile="$1" --outfile="$2.html" --index --cachedir="$tmp" --quiet
  rm -rf "$tmp"
  echo "wrote $2.$4 $2.txt $2.html"
}

if [ "${1:-}" = --docs ]; then
  docs mirmon.pl mirmon MIRMON 1
  docs Mirmon.pm mirmon.pm Mirmon 3
  # the man page of Mirmon.pm has always been called mirmon.pm.1
  mv mirmon.pm.3 mirmon.pm.1
elif [ "${1:-}" = --check ]; then
  if build | cmp -s - mirmon; then
    echo "mirmon is up to date"
  else
    echo "mirmon is out of date: run ./build.sh" >&2
    exit 1
  fi
else
  build > mirmon.tmp
  mv mirmon.tmp mirmon
  perl -c mirmon
fi
