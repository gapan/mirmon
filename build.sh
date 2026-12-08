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

set -eu
cd "$(dirname "$0")"

build () {
  sed '$ { /^1 ;$/d }' Mirmon.pm
  echo 'package main ; #####################################################'
  sed '1,/^use Mirmon ;$/d' mirmon.pl
}

if [ "${1:-}" = --check ]; then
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
