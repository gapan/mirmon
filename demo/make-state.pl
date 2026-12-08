#! /usr/bin/perl -w

# Generate a mirror list and a matching mirmon state file from
# demo/mirrors.txt, with every timestamp relative to the current time.
#
# usage: perl make-state.pl mirrors.txt mirror-list state

use strict ;

my ( $SRC, $LIST, $STATE ) = @ARGV ;
die "usage: $0 mirrors.txt mirror-list state\n" unless defined $STATE ;

my $now = time ;
my $M = 60 ; my $H = 60 * $M ; my $D = 24 * $H ;

srand 42 ; # same jitter on every run
sub jit { my ( $lo, $hi ) = @_ ; $lo + int rand ( $hi - $lo ) ; }

# Each profile returns the 6 state fields after the url :
# age last_status last_ok_probe probe_history state_history last_probe
# (see "STATE FILE FORMAT" in mirmon.pl ; 14 = days of history)
my %PROFILE =
  ( fresh => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - jit ( 2 * $H, 18 * $H ), 'ok', $probe,
          's' x 14, 's' x 14, $probe ) ;
      }
  , lagging => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - 36 * $H, 'ok', $probe,
          's' x 14, 's' x 13 . 'b', $probe ) ;
      }
  , stale => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - 5 * $D, 'ok', $probe,
          's' x 14, 's' x 9 . 'bffff', $probe ) ;
      }
  , failing => sub
      { ( $now - 3 * $D - 6 * $H, 'no_time', $now - 3 * $D,
          's' x 6 . 'f' x 8, 's' x 10 . 'bfff', $now - 35 * $M ) ;
      }
  , hangs => sub
      { ( $now - 20 * $H, 'hangs', $now - 5 * $H,
          's' x 12 . 'ff', 's' x 14, $now - 40 * $M ) ;
      }
  , garbage => sub
      { ( $now - 2 * $D - 3 * $H, "'&lt;!DOCTYPE_html..'", $now - 2 * $D,
          's' x 9 . 'f' x 5, 's' x 12 . 'bf', $now - 20 * $M ) ;
      }
  , empty => sub
      { ( $now - 16 * $H, 'empty', $now - 6 * $H,
          's' x 13 . 'f', 's' x 14, $now - 15 * $M ) ;
      }
  , never => sub
      { ( 'undef', 'site_not_found', 'undef',
          'fff', 'zzz', $now - 25 * $M ) ;
      }
  , flaky => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - 10 * $H, 'ok', $probe,
          'sfsfssfsffsfss', 's' x 14, $probe ) ;
      }
  , recovered => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - 4 * $H, 'ok', $probe,
          'f' x 6 . 's' x 8, 'sb' . 'f' x 7 . 's' x 5, $probe ) ;
      }
  , gap => sub
      { my $probe = $now - jit ( 5 * $M, 55 * $M ) ;
        ( $now - 7 * $H, 'ok', $probe,
          's' x 14, 's' x 5 . 'xxx' . 's' x 6, $probe ) ;
      }
  ) ;

open SRC, $SRC or die "can't open $SRC ($!)" ;
open LIST, ">$LIST" or die "can't write $LIST ($!)" ;
my %state ;
while ( my $line = <SRC> )
  { next if $line =~ /^\s*(#|$)/ ;
    my ( $prof, $reg, $url, $mail ) = split ' ', $line ;
    my $gen = $PROFILE { $prof } or die "unknown profile '$prof' in $SRC\n" ;
    my @f = $gen -> () ;
    $f[4] = sprintf "%d-%s", $now - jit ( 1 * $H, 20 * $H ), $f[4] ;
    $state { $url } = join ' ', $url, @f ;
    print LIST join ( ' ', $reg, $url, ( $mail ? $mail : () ) ), "\n" ;
  }
close LIST ;
close SRC ;

open STATE, ">$STATE" or die "can't write $STATE ($!)" ;
print STATE "$state{$_}\n" for sort keys %state ;
close STATE ;
