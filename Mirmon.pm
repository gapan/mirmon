#! /usr/bin/perl -w

# Copyright (c) 2003-2016 Henk Penning, all rights reserved.
# penning@uu.nl, http://www.staff.science.uu.nl/~penni101/
# Version 1.1 was donated to the Apache Software Foundation 2003 Jan 28.
#
# Copyright (c) 2026 George Vlahavas (version 3.0 and later)
# https://github.com/gapan/mirmon
#
# Permission is hereby granted, free of charge, to any person obtaining a
# copy of this software and associated documentation files (the "Software"),
# to deal in the Software without restriction, including without limitation
# the rights to use, copy, modify, merge, publish, distribute, sublicense,
# and/or sell copies of the Software, and to permit persons to whom the
# Software is furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
# THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
# FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
# DEALINGS IN THE SOFTWARE.
#
# Thanks to Klaus Heinz <heinz@NetBSD.org> for sugestions ao htm_head ;
# Peter Pöml for MirrorBrain support ; Jeremy Olexa, Karl Berry, Roland
# Pelzer for suggestions regarding rsync support.

use strict ;

our $PRG = 'mirmon' ;
our $VER = "3.1" ;

our $DEF_TIMEOUT = 300 ;
our $HIST        = 14 ;
our $TIM_PAT     = '^(\d+)([smhd])$' ;
our %APA_TYPES   = () ; $APA_TYPES { $_ } ++ for qw(backup ftp http rsync) ;
our %GET_OPTS    = () ; $GET_OPTS  { $_ } ++ for qw(all update url) ;
our $HIST_DELTA  = 24 * 60 * 60 ;
our $APRX_DELTA  = 300 ;
our $HOME        = 'https://github.com/gapan/mirmon' ;

package Base ; #####################################################

use base 'Exporter' ;

our ( @ISA, @EXPORT ) ;
BEGIN
  { @ISA = qw(Exporter) ;
    @EXPORT =
      qw(aprx_eq aprx_ge aprx_le aprx_gt aprx_lt
         URL NAM SMA BLD NSS TAB BQ TR TH TD TDr RED GRN H1 H2 H3
         s4tim pr_interval pr_diff
        ) ;
  }

sub Version { "$PRG version $VER" ; }
sub version { "$PRG-$VER" ; }
sub DEF_TIMEOUT { $DEF_TIMEOUT ; }
sub is_get_opt  { my $opt = shift ; exists $GET_OPTS { $opt } ; }

sub getset
  { my $self = shift ;
    my $attr = shift ;
    if ( @_ ) { $self -> { $attr } = shift ; }
    die "no attr '$attr'" unless exists $self -> { $attr } ;
    $self -> { $attr } ;
  }

sub mk_method
  { my $self = shift ;
    my $attr = shift ;
    sprintf 'sub %s { my $self = shift ; $self -> getset ( "%s",  @_ ) ; }'
      , $attr, $attr ;
  }

sub mk_methods
  { my $self = shift ;
    join "\n", map { Base -> mk_method ( $_ ) ; } @_ ;
  }

sub aprx_eq { my ( $t1, $t2 ) = @_ ; abs ( $t1 - $t2 ) < $APRX_DELTA ; }
sub aprx_ge { my ( $t1, $t2 ) = @_ ; $t1 > $t2 or      aprx_eq $t1, $t2 ; }
sub aprx_le { my ( $t1, $t2 ) = @_ ; $t1 < $t2 or      aprx_eq $t1, $t2 ; }
sub aprx_gt { my ( $t1, $t2 ) = @_ ; $t1 > $t2 and not aprx_eq $t1, $t2 ; }
sub aprx_lt { my ( $t1, $t2 ) = @_ ; $t1 < $t2 and not aprx_eq $t1, $t2 ; }

sub URL { sprintf '<A HREF="%s">%s</A>', $_[0], $_[1] ; }
sub NAM { sprintf '<A NAME="%s">%s</A>', $_[0], $_[1] ; }
sub SMA { sprintf "<FONT SIZE=\"-1\">%s</FONT>", $_[0] ; }
sub BLD { sprintf "<B>%s</B>", $_[0] ; }
sub NSS { sprintf SMA('%s&nbsp;site%s'), $_[0], ( $_[0] == 1 ? '' : 's' ) ; }
sub TAB { sprintf "<TABLE BORDER=2 CELLPADDING=3>%s</TABLE>", $_[0] ; }
sub BQ  { sprintf "<BLOCKQUOTE>\n%s\n</BLOCKQUOTE>\n", $_[0] ; }
sub TR  { sprintf "<TR>%s</TR>\n", $_[0] ; }
sub TH  { sprintf "<TH>%s</TH>\n", $_[0] ; }
sub TD  { sprintf "<TD>%s</TD>\n", $_[0] ; }
sub H1  { sprintf "<H1>%s</H1>\n", $_[0] ; }
sub H2  { sprintf "<H2>%s</H2>\n", $_[0] ; }
sub H3  { sprintf "<H3>%s</H3>\n", $_[0] ; }
sub TDr { sprintf "<TD ALIGN=\"RIGHT\">%s</TD>\n", $_[0] ; }
sub RED { sprintf "<FONT COLOR=\"RED\">%s</FONT>", $_[0] ; }
sub GRN { sprintf '<FONT COLOR="GREEN">%s</FONT>', $_[0] ; }

sub s4tim
  { my $tim = shift ;
    my %tab = ( 's' => 1, 'm' => 60, 'h' => 60 * 60, 'd' => 60 * 60 * 24 ) ;
    die "wrong time '$tim'" unless $tim =~ /$TIM_PAT/o ;
    my $m = $1 ; my $u = $2 ;
    return $m * $tab { $u } ;
  }

sub pr_interval
  { my $s = shift ;
    my ( $magn, $unit ) ;
    my $mins  = $s / 60          ; my $m = int ( $mins + 0.5 ) ;
    my $hours = $s / ( 60 * 60 ) ; my $h = int ( $hours + 0.5 ) ;

    if ( $s < 50 )
      { $magn = $s ; $unit = 'second' ; }
    elsif ( $m < 50 )
      { $magn = $m ; $unit = 'minute' ; }
    elsif ( $h < 36 )
      { $magn = $h ; $unit = 'hour' ; }
    else
      { $magn = sprintf "%.1f", $hours / 24 ; $unit = 'day' ; }

    $unit .= 's' unless $magn == 1 ;

    return "$magn $unit" ;
  }

sub pr_diff
  { my $time = shift ;
    my $max  = shift ;
    my $res ;

    if ( $time == $^T )
      { $res = BLD 'renewed' ; }
    else
      { $res = pr_interval $^T - $time ;
        $res = BLD RED $res if aprx_lt $time, $max ;
      }
    return $res ;
  }

sub exp_date
  { my @day = qw(Sun Mon Tue Wed Thu Fri Sat) ;
    my @mon = qw(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec) ;
    my @gmt = gmtime time + 3600 ;
    sprintf "%s, %02d %s %4d %02d:%02d:%02d GMT"
      , $day [ $gmt [ 6 ] ]
      , $gmt [ 3 ]
      , $mon [ $gmt [ 4 ] ]
      , $gmt [ 5 ] + 1900
      , @gmt [ 2, 1, 0 ]
      ;
  }

sub htmlquote
  { my $x = shift ;
    $x =~ s/&/&amp;/g ;
    $x =~ s/</&lt;/g ;
    $x =~ s/>/&gt;/g ;
    return $x ;
  }

package Mirmon ; ###################################################

BEGIN { use base 'Base' ; Base -> import () ; }

use IO::Select ;
use Net::hostent ;

  { my %opt = ( v => 0 , d => 0 , q => 0 ) ;
    sub _opt
      { my ( $key, $val ) = @_ ;
        my $res ;
        unless ( exists $opt { $key } )
          { warn "unknown Mirmon option '$key'\n" ; }
        else
          { $res = $opt { $key } ;
            $opt { $key } = $val if defined $val ;
          }
        $res ;
      }
  }

sub verbose { _opt ( 'v', shift ) ; }
sub quiet   { _opt ( 'q', shift ) ; }
sub debug   { _opt ( 'd', shift ) ; }

eval Base -> mk_methods ( qw(conf state regions) ) ;

sub config_list
  { my $self = shift ;
    my $home = ( getpwuid $< ) [ 7 ] or die "can get homedir '$<' ($!)" ;
    ( 'mirmon.conf', "$home/.mirmon.conf", '/etc/mirmon.conf' ) ;
  }

sub new
  { my $self = shift ;
    my $path = shift ;
    my $res  = bless {}, $self ;
    $res -> get_config ( $path ) ;
    $res -> get_state ;
    $res -> get_regions ;
    $res ;
  }

sub find_config
  { my $self = shift ;
    my $arg = shift ;
    my @LIST = $arg ? ( $arg ) : Mirmon -> config_list ;
    for my $conf ( @LIST ) { return $conf if -r $conf and ! -d $conf ; }
    die sprintf "can't find a config file :\n  %s\n" , join "\n  ", @LIST ;
  }

sub get_config
  { my $self = shift ;
    my $path = shift ;
    my $file = $self -> find_config ( $path ) ; # or die
    $self -> conf ( Mirmon::Conf -> new ( $file ) ) ;
  }

sub get_state
  { my $self = shift ;
    my $conf = $self -> conf ;
    my $name = $conf -> project_name ;
    my $state = $conf -> state ;
    my $res = {} ;
    open STATE, $state or die "can't open $state ($!)" ;
    for my $line ( <STATE> )
      { chop $line ;
        my $mirror = Mirmon::Mirror -> new ( $self, $line ) ;
        $res -> { $mirror -> url } = $mirror ;
      }
    close STATE ;

    my $mlist = $conf -> mirror_list ;
    my $style = $conf -> list_style ;
    my %in_list = () ;
    my $changes = '' ;
    open MLIST, $mlist or die "can't open $mlist ($!)" ;
    for my $line ( <MLIST> )
      { chop $line ;
        next if $line =~ /^#/ ;
        next if $line =~ /^\s*$/ ;
        my ( $reg, $url, $mail ) ;
        if ( $style eq 'plain' )
          { ( $reg, $url, $mail ) = split ' ', $line ; }
        elsif ( $style eq 'apache' )
          { my $apache_type ;
            ( $apache_type, $reg, $url, $mail ) = split ' ', $line ;
            unless (  defined $APA_TYPES { $apache_type } )
              { print "*** strange type in $url ($apache_type)\n"
                  unless Mirmon::quiet ;
                next ;
              }
          }

        if ( $conf -> add_slash and $url !~ m!/$! )
          { print "*** appended '/' to $url\n" unless Mirmon::quiet ;
            $url .= '/' ;
          }

        $in_list { $url } ++ ;

        unless ( exists $res -> { $url } )
          { $changes .= sprintf "added %s\n", $url unless Mirmon::quiet ;
            $res -> { $url } = Mirmon::Mirror -> init ( $self, $url ) ;
          }
        my $mirror = $res -> { $url } ;
        $mirror -> region ( $reg ) ;
        $mirror -> mail ( $mail || '' ) ;
      }
    close MLIST ;

    for my $url ( sort keys %$res )
      { # printf "%s\n", $res -> { $url } -> state ;
        unless ( exists $in_list { $url } )
          { $changes .= sprintf "removed %s\n", $url unless Mirmon::quiet ;
            delete $res -> { $url } ;
          }
      }
    printf "changes in mirror-list for '%s':\n%s", $name, $changes
      if $changes ;
    $self -> state ( $res ) ;
  }

sub put_state
  { my $self  = shift ;
    my $state = $self -> state ;
    my $file  = $self -> conf -> state ;
    my $TMP = "$file.tmp" ;
    open TMP, ">$TMP" or die "can't write '$TMP' ($!)" ;
    for my $url ( sort keys %$state )
      { printf TMP "%s\n", $state -> { $url } -> state
          or die "can't print $url to $TMP ($!)" ;
      }
    close TMP ;

    if ( -z $TMP )
      { warn "wrote empty state file; keeping previous version" ; }
    else
      { rename $TMP, $file or die "can't rename '$TMP', '$file' ($!)" ; }
  }

sub get_regions
  { my $self = shift ;
    my $file =  $self -> conf -> countries ;
    open REGS, $file or die "can't open countries '$file' ($!)" ;
    while ( <REGS> )
      { chop ;
        next if /^#/ ;
        my ( $code, $dash, $reg ) = split ' ', $_, 3 ;
        $self -> { regions } { lc $code } = $reg ;
      }
    close REGS ;
  }

sub _cmp_ccs
  { my $ccs = shift ;
    my $x  = shift ;
    my $y  = shift ;
    my $xx = $ccs -> { $x } ;
    my $yy = $ccs -> { $y } ;
    if ( ! defined $xx and ! defined $yy )
      { $x cmp $y ; }
    elsif ( ! defined $xx )
      { -1 ; }
    elsif ( ! defined $yy )
      { +1 ; }
    else
      { $xx cmp $yy ; }
  }

sub _pr_round
  { my $x = shift ;
    my $i = int $x ;
    my $f = $x - $i ;
    $i + ( rand 1 < $f ? 1 : 0 ) ;
  }

sub _diag_qs
  { my $qs = shift ;
    join ', ', map { sprintf "%s %s" , $_, scalar @{ $qs -> { $_ } } ; }
      sort keys %$qs ;
  }

sub _rpick
  { my $row = shift ;
    die "_rpick : row empty" unless @$row ;
    my $idx = int rand @$row ;
    my $res = $row -> [ $idx ] ;
    $row -> [ $idx ] = $row -> [ $#{$row} ] ;
    pop @$row ;
    $res ;
  }

sub _buck_split
  { my $que = shift ;
    my $tmp = [] ;
    for my $mirr ( @$que )
      { my $lp = $mirr -> last_probe ;
        my $hr = int ( ( $^T - $lp ) / 60 / 60 + 0.5 ) ;
        push @{ $tmp -> [ $hr ] }, $mirr ;
      }
    [ grep defined $_, @$tmp ] ;
  }

sub _buck_join
  { my $bucks = shift ;
    my $res = [] ;
    push @$res, @$_ for @$bucks ;
    $res ;
  }

sub _buck_pick
  { my $bucks = shift ;
    die "buck_pick : bucks empty" unless @$bucks ;
    my $buck = ( sort { @$b <=> @$a } @$bucks ) [ 0 ] ;
    _rpick $buck ;
  }

sub _randomize
  { my $ques = shift ;
    my $poll = shift ;
    my $hrs  = int ( $poll / 60 / 60 + 0.5 ) ;

    my $diag1 = _diag_qs $ques ;

    my $todos = $ques -> { todo } ;
    my $dones = $ques -> { done } ;
    my $cnt   = @$todos + @$dones ;
    my $avg   = $hrs ? $cnt / $hrs : 0 ;
    my $iavg  = _pr_round $avg ;
    my $pick  = 0 ;
    my $bucks = _buck_split $dones ;

    while ( @$todos < $iavg and $pick < @$dones )
      { push @$todos, _buck_pick $bucks ;
        $pick ++ ;
      }

    $ques -> { done } = _buck_join $bucks ;

    sprintf ''
      . "  hrs %s, %s\n"
      . "  avg %.2f -> %d , picked %d ; queued %s\n"
      . "  hrs %s, %s\n"
      , $hrs, $diag1
      , $avg, $iavg, $pick, scalar @$todos
      , $hrs, _diag_qs ( $ques )
      ;
  }

sub get_dates
  { my $self  = shift ;
    my $get   = shift ;
    my $URL   = shift ;
    my $state = $self -> state ;
    my $conf  = $self -> conf ;
    my $CMD   = $conf -> probe ;
    my $PAR   = $conf -> max_probes ;
    my %m4h   = () ;
    my @QUE   = () ;
    my $GET   = IO::Select -> new () ;
    my $ques  = {} ;
    for my $col ( qw(new red grn xtr) )
      { $ques -> { $col } { $_ } = [] for qw(done todo) ; }
    my $max_poll = s4tim $conf -> max_poll ;
    my $min_poll = s4tim $conf -> min_poll ;

    if ( Mirmon::verbose ) { printf "mirrors %d\n", scalar keys %$state ; }

    if ( $get eq 'all' )
      { @QUE = sort { $a -> url cmp $b -> url } values %$state ; }
    elsif ( $get eq 'url' )
      { @QUE = ( $state -> { $URL } ) ; }
    elsif ( $get eq 'update' )
      { my $maxp = $^T - $max_poll ;
        my $minp = $^T - $min_poll ;

if ( Mirmon::verbose )
  { printf "max_poll %s\n", scalar localtime $maxp ;
    printf "min_poll %s\n", scalar localtime $minp ;
  }
        for my $url ( sort keys %$state )
          { my $mirror = $state -> { $url } ;
            my $stat = $mirror -> last_status ;
            my $vrfy = $mirror -> last_ok_probe ;
            my $lprb = $mirror -> last_probe ;
            my $col ;
            my $que ;
            if ( $stat eq 'undef' ) # never probed ; new mirror ; todo
              { $col = 'new' ; $que = 'todo' ; }
            elsif ( $conf -> get_xtr ( $mirror -> region ) )
              { $col = 'xtr' ; $que = 'todo' ; }
            else
              { my $poll = $stat eq 'ok' ? $maxp : $minp ;
                $col     = $stat eq 'ok' ? 'grn' : 'red' ;
                $que     = ( aprx_le $lprb, $poll ) ? 'todo' : 'done' ;
              }
            push @{ $ques -> { $col } { $que } }, $mirror ;
          }

        if ( $conf -> randomize )
          { my $msg = "randomize green\n" ;
            $msg .= _randomize $ques -> { grn }, $max_poll ;
            $msg .= "randomize red\n" ;
            $msg .= _randomize $ques -> { red }, $min_poll ;
            print $msg if Mirmon::verbose ;
          }
        @QUE =
          ( @{ $ques -> { new } { todo } }
          , @{ $ques -> { red } { todo } }
          , @{ $ques -> { grn } { todo } }
          , @{ $ques -> { xtr } { todo } }
          ) ;
      }
    else
      { die "unknown opt_get '$get'" ; }

    if ( Mirmon::verbose ) { printf "queued %d\n\n", scalar @QUE ; }

    while ( @QUE )
      { my $started = 0 ;
        while ( $GET -> count () < $PAR and @QUE )
          { my $mirror = shift @QUE ;
            if ( gethost $mirror -> site )
              { my $handle = $mirror -> start_probe ;
                $m4h { $handle } = $mirror ;
                $GET -> add ( $handle ) ;
                $started ++ ;
              }
            else
              { $mirror -> update ( 0, 'site_not_found', undef ) ; }
          }

        my @can_read = $GET -> can_read ( 0 ) ;

        printf "queue %d, started %d, probes %d, can_read %d\n",
          scalar @QUE, $started, $GET -> count (), scalar @can_read
            if Mirmon::verbose ;

        for my $handle ( @can_read )
          { # order is important ; wget's hang if/when actions are reversed
            $GET -> remove ( $handle ) ;
            $m4h { $handle } -> finish_probe ( $handle ) ;
          }

        sleep 1 ;
      }

    my $stop = time + $conf -> timeout + 10 ;

    while ( $GET -> count () and time < $stop )
      { my @can_read = $GET -> can_read ( 0 ) ;

        printf "wait %2d, probes %d, can_read %d\n",
          $stop - scalar time, $GET -> count (), scalar @can_read
            if Mirmon::verbose ;

        for my $handle ( @can_read )
          { $GET -> remove ( $handle ) ;
            $m4h { $handle } -> finish_probe ( $handle ) ;
          }

        sleep 10 ;
      }

    for my $handle ( $GET -> handles () )
      { $m4h { $handle } -> update ( 0, 'hangs', undef ) ; }
  }

sub age_avg
  { my $self = shift ;
    my $state = $self -> state ;
    my @tab = () ;
    for my $url ( keys %$state )
      { my $time = $state -> { $url } -> age ;
        push @tab, $^T - $time if $time =~ /^\d+$/ ;
      }
    my $cnt = @tab ;

    return undef if $cnt == 0 ;

    @tab = sort { $a <=> $b } @tab ;

    my $tot = 0 ;
    for my $age ( @tab ) { $tot += $age ; }
    my $mean = $tot / $cnt ;

# @tab   0  1  2  3  4  5  6  7
# $#tab -1  0  1  2  3  4  5  6
# mid    U  0  0  1  1  2  2  3
# res    U  0 0+1 1 1+2 2 2+3 3

    my $median ;
    if ( $cnt == 1 )
      { $median = $tab [ 0 ] ; }
    elsif ( $cnt % 2 ) # cnt is odd ; $#tab is even
      { my $mid = int ( $#tab / 2 + 0.5 ) ;
        $median = $tab [ $mid ] ;
      }
    else # cnt is even ; $#tab is odd
      { my $mid = int ( $#tab / 2 ) ;
        $median = ( $tab [ $mid ] + $tab [ $mid + 1 ] ) / 2 ;
      }

    if ( @tab < 2 )
      { return $mean, $median, undef ; }

    my $sum = 0 ;
    for my $age ( @tab )
      { $sum += ( $age - $mean ) ** 2 ; }
    my $stddev = sqrt ( $sum / ( $cnt - 1 ) ) ;

    return $mean, $median, $stddev ;
  }

################################################################ html page

our %AGE_NAME   = ( s => 'fresh', b => 'oldish', f => 'old', z => 'bad'
                  , x => 'not checked' ) ;
our %PROBE_NAME = ( s => 'success', f => 'failure' ) ;

sub _esc
  { my $x = shift ;
    $x = '' unless defined $x ;
    $x =~ s/&/&amp;/g ;
    $x =~ s/</&lt;/g ;
    $x =~ s/>/&gt;/g ;
    $x =~ s/"/&quot;/g ;
    $x ;
  }

# timestamp -> ( machine readable, human readable )
sub _utc
  { my $t = shift ;
    my @g = gmtime $t ;
    my $ymd = sprintf '%04d-%02d-%02d', $g [ 5 ] + 1900, $g [ 4 ] + 1, $g [ 3 ] ;
    my $hms = sprintf '%02d:%02d:%02d', @g [ 2, 1, 0 ] ;
    ( "${ymd}T${hms}Z", "$ymd $hms UTC" ) ;
  }

sub _time_tag
  { my ( $iso, $txt ) = _utc shift ;
    qq(<time datetime="$iso">$txt</time>) ;
  }

# like pr_diff : the age of $time, marked 'late' when older than $limit
sub _ago
  { my $time  = shift ;
    my $limit = shift ;
    return '<span class="never">never</span>' unless $time =~ /^\d+$/ ;
    my ( $iso, $txt ) = _utc $time ;
    my $late = aprx_lt ( $time, $limit ) ? ' late' : '' ;
    my $val  = $time == $^T ? 'renewed' : pr_interval ( $^T - $time ) ;
    qq(<time class="ago$late" datetime="$iso" title="$txt">$val</time>) ;
  }

sub _plural { my ( $n, $w ) = @_ ; sprintf '%d %s%s', $n, $w, $n == 1 ? '' : 's' ; }

# a history string ('sssbf' or 'time-sssbf') as a strip of 14 cells,
# padded on the left so that 'today' is always the last cell
sub _strip
  { my $hist  = shift ;
    my $names = shift ;
    my $what  = shift ;
    $hist =~ s/^\d+-// ;
    return '' unless $hist =~ /^[sbfzx]+$/ ;
    $hist = substr $hist, - $HIST if length $hist > $HIST ;
    my %cnt ; $cnt { $_ } ++ for split //, $hist ;
    my $label = sprintf '%s, oldest first: %s'
      , _plural ( length $hist, "last $what" )
      , join ', ', map { "$cnt{$_} $names->{$_}" } grep $cnt { $_ }, qw(s b f z x)
      ;
    my $cells = '<i></i>' x ( $HIST - length $hist ) ;
    $cells .= join '', map { qq(<i class="$_"></i>) } split //, $hist ;
    qq(<span class="strip" role="img" aria-label="$label" title="$label">$cells</span>) ;
  }

sub _status
  { my $stat = shift ;
    return '<span class="st ok">ok</span>' if $stat eq 'ok' ;
    ( my $txt = $stat ) =~ s/_/ /g ; # already html-quoted by finish_probe
    qq(<span class="st err">$txt</span>) ;
  }

sub gen_histogram_probes
  { my $self  = shift ;
    my $state = $self -> state ;
    my ( %ok, %bad, $s_cnt, $f_cnt, $hr_min, $hr_max ) ;
    $s_cnt = $f_cnt = 0 ;
    for my $mirror ( values %$state )
      { my $lprb = $mirror -> last_probe ;
        next if $lprb eq 'undef' ;
        my $hr = int ( ( $^T - $lprb ) / 3600 + 0.5 ) ;
        $hr_min = $hr if ! defined $hr_min or $hr < $hr_min ;
        $hr_max = $hr if ! defined $hr_max or $hr > $hr_max ;
        if ( $mirror -> last_status eq 'ok' )
          { $ok { $hr } ++ ; $s_cnt ++ ; }
        else
          { $bad { $hr } ++ ; $f_cnt ++ ; }
      }
    return '<p class="muted">nothing yet</p>' unless defined $hr_min ;

    my $max = 0 ;
    for my $hr ( $hr_min .. $hr_max )
      { my $tot = ( $ok { $hr } || 0 ) + ( $bad { $hr } || 0 ) ;
        $max = $tot if $tot > $max ;
      }

    my $res = sprintf
      qq(<p class="muted">%d successful, %d failed, by hours since the probe</p>\n)
      , $s_cnt, $f_cnt ;
    $res .= qq(<div class="probes">\n) ;
    for my $hr ( $hr_min .. $hr_max )
      { my $x = $ok  { $hr } || 0 ;
        my $y = $bad { $hr } || 0 ;
        # like the old page : up to $HIST boxes for the busiest hour
        my $n = int ( $x / $max * $HIST + 0.5 ) ; $n = 1 if $x and ! $n ;
        my $b = int ( $y / $max * $HIST + 0.5 ) ; $b = 1 if $y and ! $b ;
        $res .= sprintf
          qq(<span class="hr">%dh</span>)
        . qq(<span class="pbar">%s%s</span>)
        . qq(<span class="num">%s</span>\n)
          , $hr, '<i class="s"></i>' x $n, '<i class="f"></i>' x $b
          , join ' · '
              , ( $x ? "$x ok" : () ), ( $y ? qq(<b>$y failed</b>) : () )
          ;
      }
    $res . "</div>\n" ;
  }

sub legend
  { my $self = shift ;
    my $conf = $self -> conf ;
    my $min_sync = $conf -> min_sync ;
    my $max_sync = $conf -> max_sync ;
    my $min_poll = $conf -> min_poll ;
    my $max_poll = $conf -> max_poll ;
    my $age1 = pr_interval $conf -> max_age1 ;
    my $age2 = pr_interval $conf -> max_age2 ;
    my $vrfy = pr_interval $conf -> max_vrfy ;

    return <<LEGEND ;
<details class="card legend">
<summary>How to read this page</summary>
<dl>
<dt>Mirror</dt>
<dd>Links to the mirrored tree, as given in the mirror list.
<em>home</em> links to the root of the site, which helps when a mirror
has moved its archive. rsync mirrors are shown as <code>host::module</code>.</dd>
<dt>Age</dt>
<dd>How old the mirror's content was at its last successful probe.
Once a day the mirror's status is added to the strip below it;
the newest day is on the right.
<table>
<thead><tr><th>status</th><th>age</th><th>here</th></tr></thead>
<tbody>
<tr><td><i class="key s"></i> fresh</td><td>up to min_sync + max_poll</td>
  <td>up to $min_sync + $max_poll ($age1)</td></tr>
<tr><td><i class="key b"></i> oldish</td><td>up to max_sync + max_poll</td>
  <td>up to $max_sync + $max_poll ($age2)</td></tr>
<tr><td><i class="key f"></i> old</td><td>more than max_sync + max_poll</td>
  <td>more than $age2</td></tr>
<tr><td><i class="key z"></i> bad</td><td colspan="2">the site or mirror tree was never found</td></tr>
<tr><td><i class="key x"></i> not checked</td><td colspan="2">mirmon didn't run that day</td></tr>
</tbody>
</table></dd>
<dt>Last good probe</dt>
<dd>Time since the last successful probe, highlighted when it is more than
min_poll + max_poll ($vrfy) ago. The strip shows the last probes:
<i class="key s"></i> success, <i class="key f"></i> failure.</dd>
<dt>Last probe</dt>
<dd>The result of the most recent probe.</dd>
</dl>
</details>
LEGEND
  }

sub gen_histogram
  { my $self  = shift ;
    my $where = shift ;
    my $conf  = $self -> conf ;
    my $state = $self -> state ;

    return '' if $where ne $conf -> put_histo ;

    my $MAX_H = $conf -> max_age1 ;
    my $MAX_h = 1 +
      ( ( 20 * 3600 <= $MAX_H and $MAX_H <= 36 * 3600 )
      ? int ( $MAX_H / 3600 )
      : 25
      ) ;
    my $MAX_O = $conf -> max_age2 ;
    my @hr = ( 0 ) x $MAX_h ;
    my %n  = ( s => 0, b => 0, f => 0, z => 0 ) ;
    for my $mirror ( values %$state )
      { my $time = $mirror -> age ;
        if ( $time =~ /^\d+$/ )
          { my $s = $^T - $time ;
            $s = 0 if $s < 0 ;
            if    ( $s <= $MAX_H )
              { $hr [ int ( $s / $MAX_H * ( $MAX_h - 1 ) + 0.5 ) ] ++ ;
                $n { s } ++ ;
              }
            elsif ( $s <= $MAX_O ) { $n { b } ++ ; }
            else                   { $n { f } ++ ; }
          }
        else
          { $n { z } ++ ; }
      }
    my $max = 0 ;
    for ( @hr, @n { qw(b f z) } ) { $max = $_ if $_ > $max ; }
    return '' unless $max ;

    # like the old page : the tallest bar is $H boxes high,
    # one box per site if that fits, else each box stands for $max / $H sites
    my $H = $max <= 26 ? $max : 18 ;
    my $bar = sub
      { my ( $cls, $v, $title ) = @_ ;
        my $boxes = int ( $H * $v / $max + 0.5 ) ;
        $boxes = 1 if $v and ! $boxes ;
        return qq(<span class="bar zero" title="$title"></span>) unless $boxes ;
        sprintf qq(<span class="bar %s" title="%s">%s</span>)
          , $cls, $title, '<i></i>' x $boxes ;
      } ;

    my $fresh = '' ;
    for my $i ( 0 .. $MAX_h - 1 )
      { $fresh .= $bar -> ( 's', $hr [ $i ], sprintf '%s, age about %s'
          , _plural ( $hr [ $i ], 'site' )
          , pr_interval ( $i * $MAX_H / ( $MAX_h - 1 ) ) ) ;
      }
    my $o_lo = int ( $MAX_H / 3600 ) ;
    my $o_hi = int ( $MAX_O / 3600 + 0.5 ) ;
    my @grp =
      ( [ 's', $fresh, "0 – $o_lo hours", $n { s } ]
      , [ 'b', $bar -> ( 'b', $n { b }, _plural ( $n { b }, 'site' ) )
        , "$o_lo – $o_hi hours", $n { b } ]
      , [ 'f', $bar -> ( 'f', $n { f }, _plural ( $n { f }, 'site' ) )
        , "old", $n { f } ]
      , [ 'z', $bar -> ( 'z', $n { z }, _plural ( $n { z }, 'site' ) )
        , "never reached", $n { z } ]
      ) ;

    my $res = sprintf qq(<div class="histo" style="--rows:%d;grid-template-columns:%dfr 3fr 3fr 3fr">\n)
      , $H, $MAX_h ;
    $res .= qq(<div class="g g$_->[0]">$_->[1]</div>\n) for @grp ;
    $res .= sprintf qq(<div class="l">%s<b>%s</b></div>\n), $_->[2], _plural ( $_->[3], 'site' )
      for @grp ;
    $res .= "</div>\n" ;
    $res .= sprintf qq(<p class="muted">%s Fresh mirrors are grouped by age in hours.</p>\n)
      , $max == $H
        ? 'Each box is one site.'
        : sprintf 'Each box represents %.1f sites.', $max / $H ;
    qq(<section class="card" id="age-histogram">\n<h2>Mirror age</h2>\n$res</section>\n) ;
  }

# Colour themes for the report page, picked with the 'theme' config
# entry. Each has a light and a dark palette ; 'color_scheme' picks
# one of them, or lets the browser choose. --r is the corner radius
# of the cards and --font the page font.
our %THEMES =
  ( default =>
    { light => '--bg: #f5f6f8; --card: #fff; --text: #1d2330; --muted: #667085;
  --line: #e2e5ea; --accent: #2457d6; --head: #f0f2f5;
  --s: #2f9e5b; --b: #e3a008; --f: #d64545; --z: #4b5160; --x: #c9ced6;'
    , dark  => '--bg: #0f1217; --card: #171b22; --text: #e6e9ef; --muted: #98a2b3;
  --line: #2a303a; --accent: #7aa7ff; --head: #1d222b;
  --s: #3fb96f; --b: #f0b429; --f: #f06262; --z: #8a909c; --x: #3a404b;'
    }
  , classic =>
    { light => '--bg: #fff; --card: #fff; --text: #000; --muted: #555;
  --line: #c8c8c8; --accent: #0645ad; --head: #e8e8e8;
  --s: #1a9e1a; --b: #e0b000; --f: #e02020; --z: #555; --x: #ccc;
  --r: 0; --font: Verdana, Arial, Helvetica, sans-serif;'
    , dark  => '--bg: #111; --card: #1a1a1a; --text: #eee; --muted: #aaa;
  --line: #444; --accent: #8ab4f8; --head: #262626;
  --s: #3cc13c; --b: #f2c200; --f: #ff5050; --z: #999; --x: #444;
  --r: 0; --font: Verdana, Arial, Helvetica, sans-serif;'
    }
  , warm =>
    { light => '--bg: #f4efe6; --card: #fffaf2; --text: #3b2f24; --muted: #7a6a58;
  --line: #e3d8c6; --accent: #a0522d; --head: #efe6d8;
  --s: #5b8c3a; --b: #d09020; --f: #c0392b; --z: #6b5d50; --x: #d8ccb8;'
    , dark  => '--bg: #1c1814; --card: #25201a; --text: #eadfce; --muted: #a89880;
  --line: #3a3229; --accent: #e0a070; --head: #2d2720;
  --s: #7fb356; --b: #e6a93a; --f: #e06a5a; --z: #9a8c7c; --x: #4a4035;'
    }
  , contrast =>   # high contrast ; Okabe-Ito colours, safe for colour blindness
    { light => '--bg: #fff; --card: #fff; --text: #000; --muted: #333;
  --line: #767676; --accent: #0000c0; --head: #eee;
  --s: #0072b2; --b: #e69f00; --f: #d55e00; --z: #000; --x: #999;'
    , dark  => '--bg: #000; --card: #000; --text: #fff; --muted: #ddd;
  --line: #888; --accent: #9cc8ff; --head: #1a1a1a;
  --s: #56b4e9; --b: #f0e442; --f: #ff7a3d; --z: #bbb; --x: #666;'
    }
  ) ;
our @COLOR_SCHEMES = qw(auto light dark) ;

# the :root rules for the configured theme and colour scheme
sub theme_css
  { my $self = shift ;
    my $conf = $self -> conf ;
    my $T = $THEMES { $conf -> theme } ;
    my $S = $conf -> color_scheme ;
    my $root = ":root {\n  --r: 10px;\n  --font: system-ui, -apple-system, \"Segoe UI\", Roboto, sans-serif;\n" ;
    return "$root  $T->{dark}\n  color-scheme: dark;\n}\n"  if $S eq 'dark' ;
    return "$root  $T->{light}\n  color-scheme: light;\n}\n" if $S eq 'light' ;
    "$root  $T->{light}\n  color-scheme: light dark;\n}\n"
      . "\@media (prefers-color-scheme: dark) {\n  :root {\n  $T->{dark}\n  }\n}\n" ;
  }

our $CSS = <<'CSS' ;
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--text);
  font: 15px/1.45 var(--font); }
a { color: var(--accent); text-decoration: none; }
a:hover { text-decoration: underline; }
.wrap { max-width: 1180px; margin: 0 auto; padding: 24px 20px 40px; }
header.top { display: flex; gap: 16px; align-items: center; margin-bottom: 20px; }
header.top h1 { margin: 0; font-size: 1.7em; font-weight: 650; }
header.top .meta { color: var(--muted); font-size: .9em; margin-top: 2px; }
header.top .logo { margin-left: auto; flex-shrink: 0; }
header.top .logo img { display: block; max-height: 64px; max-width: 35vw; }
.card { background: var(--card); border: 1px solid var(--line); border-radius: var(--r);
  padding: 16px 20px; margin: 0 0 18px; }
.card h2 { margin: 0 0 12px; font-size: 1.1em; }
.muted { color: var(--muted); font-size: .88em; margin: 8px 0 0; }
.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 12px; margin-bottom: 12px; }
.stat { background: var(--card); border: 1px solid var(--line); border-radius: var(--r);
  padding: 12px 16px; border-top: 4px solid var(--line); }
.stat b { display: block; font-size: 1.8em; font-weight: 650; line-height: 1.1; }
.stat span { color: var(--muted); font-size: .85em; }
.stat.s { border-top-color: var(--s); } .stat.b { border-top-color: var(--b); }
.stat.f { border-top-color: var(--f); } .stat.z { border-top-color: var(--z); }
.summary { display: flex; flex-wrap: wrap; gap: 6px 24px; font-size: .9em; }
.summary .st { margin-left: 4px; }
.histo { --hh: 150px; display: grid; grid-template-rows: var(--hh) auto; column-gap: 14px; }
.g { display: flex; align-items: flex-end; justify-content: center; gap: 2px;
  border-bottom: 1px solid var(--line); }
.bar { flex: 1; display: flex; flex-direction: column-reverse; gap: 2px; }
.g:not(.gs) .bar { flex: 0 1 60%; }
.bar i { flex: 0 0 calc((var(--hh) - (var(--rows) - 1) * 2px) / var(--rows)); border-radius: 1px; }
.bar.zero { align-self: flex-end; height: 2px; background: var(--line); }
.bar.s i { background: var(--s); } .bar.b i { background: var(--b); }
.bar.f i { background: var(--f); } .bar.z i { background: var(--z); }
.l { text-align: center; font-size: .85em; color: var(--muted); padding-top: 6px; }
.l b { display: block; color: var(--text); font-weight: 600; }
nav.regions { display: flex; flex-wrap: wrap; gap: 6px; }
nav.regions a { border: 1px solid var(--line); border-radius: 999px; padding: 3px 10px;
  font-size: .88em; color: var(--text); background: var(--card); }
nav.regions a:hover { border-color: var(--accent); text-decoration: none; }
nav.regions a span { color: var(--muted); margin-left: 4px; }
.table-wrap { overflow-x: auto; padding: 0; }
table.mirrors { width: 100%; border-collapse: collapse; font-size: .92em; }
table.mirrors th, table.mirrors td { padding: 8px 12px; text-align: left; vertical-align: top; }
table.mirrors thead th { background: var(--head); font-weight: 600; border-bottom: 1px solid var(--line);
  white-space: nowrap; }
table.mirrors thead small { display: block; font-weight: 400; color: var(--muted); }
table.mirrors tbody tr + tr td { border-top: 1px solid var(--line); }
table.mirrors tr.region th { background: var(--head); border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line); font-size: 1em; padding: 7px 12px; }
table.mirrors tr.region th span { color: var(--muted); font-weight: 400; margin-left: 8px; font-size: .9em; }
table.mirrors tbody { scroll-margin-top: 12px; }
td.site { border-left: 4px solid transparent; }
tr.age-b td.site { border-left-color: var(--b); }
tr.age-f td.site { border-left-color: var(--f); }
tr.age-z td.site { border-left-color: var(--z); }
td.site .home { font-size: .8em; margin-left: 6px; color: var(--muted); }
.type { font: .78em ui-monospace, SFMono-Regular, Menlo, monospace; padding: 1px 6px;
  border: 1px solid var(--line); border-radius: 4px; color: var(--muted); }
td.h { white-space: nowrap; }
.ago, .never { display: block; }
.ago.late, .never { color: var(--f); font-weight: 600; }
.strip { display: inline-flex; gap: 2px; margin-top: 4px; }
.strip i, i.key { display: inline-block; width: 9px; height: 12px; border-radius: 2px;
  background: transparent; }
.strip i { box-shadow: inset 0 0 0 1px var(--line); }
.strip i[class], i.key { box-shadow: none; }
.strip i.s, i.key.s { background: var(--s); } .strip i.b, i.key.b { background: var(--b); }
.strip i.f, i.key.f { background: var(--f); } .strip i.z, i.key.z { background: var(--z); }
.strip i.x, i.key.x { background: repeating-linear-gradient(45deg, var(--x) 0 2px, transparent 2px 4px);
  box-shadow: inset 0 0 0 1px var(--x); }
i.key { vertical-align: -1px; }
.st { display: inline-block; padding: 1px 8px; border-radius: 999px; font-size: .85em; font-weight: 600; }
.st.ok { color: var(--s); background: color-mix(in srgb, var(--s) 14%, transparent); }
.st.err { color: var(--f); background: color-mix(in srgb, var(--f) 14%, transparent); }
.probes { display: grid; grid-template-columns: 3.5em max-content 1fr; gap: 4px 10px;
  align-items: center; font-size: .88em; margin-top: 10px; }
.probes .hr { text-align: right; color: var(--muted); }
.pbar { display: flex; gap: 2px; }
.pbar i { width: 12px; height: 12px; border-radius: 2px; }
.pbar i.s { background: var(--s); } .pbar i.f { background: var(--f); }
.probes .num b { color: var(--f); font-weight: 600; }
.legend summary { cursor: pointer; font-weight: 600; }
.legend dl { margin: 12px 0 0; }
.legend dt { font-weight: 600; margin-top: 10px; }
.legend dd { margin: 2px 0 0; color: var(--muted); }
.legend table { border-collapse: collapse; margin: 8px 0; color: var(--text); font-size: .92em; }
.legend th, .legend td { border: 1px solid var(--line); padding: 4px 10px; text-align: left; }
footer { color: var(--muted); font-size: .85em; margin-top: 24px; }
@media (max-width: 640px) {
  .wrap { padding: 16px 10px 30px; }
  header.top h1 { font-size: 1.35em; }
  .histo { --hh: 110px; column-gap: 6px; }
  .pbar i { width: 8px; }
  .l { font-size: .72em; }
}
CSS

sub gen_page
  { my $self    = shift ;
    my $get     = shift ;
    my $VERSION = shift ;
    my $conf  = $self -> conf ;
    my $PPP   = $conf -> web_page ;
    my $state = $self -> state ;
    my $CCS   = $self -> regions ;
    my $TMP = "$PPP.tmp" ;
    my %tab ;

    for my $mirror ( values %$state )
      { push @{ $tab { $mirror -> region } }, $mirror ; }

    my %age_cnt = ( s => 0, b => 0, f => 0, z => 0 ) ;
    my %stats ;
    my $ok  = 0 ;
    my $unr = 0 ;
    for my $mirror ( values %$state )
      { my $stat = $mirror -> last_status ;
        my $vrfy = $mirror -> last_ok_probe ;
        $age_cnt { $conf -> age_code ( $mirror -> age ) } ++ ;
        if ( $stat eq 'ok' ) { $ok ++ ; } else { $stats { $stat } ++ ; }
        $unr ++ if $vrfy eq 'undef' or aprx_lt $vrfy, $^T - $conf -> max_vrfy ;
      }

    my $num_mirrors = scalar keys %$state ;
    my @regs = sort { _cmp_ccs $CCS, $a, $b } keys %tab ;
    my $num_regions = scalar @regs ;
    my $age2 = pr_interval $conf -> max_age2 ;
    my $vrfy = pr_interval $conf -> max_vrfy ;

    my $stat_card = sub
      { my ( $cls, $n, $txt ) = @_ ;
        qq(<div class="stat $cls"><b>$n</b><span>$txt</span></div>\n) ;
      } ;
    my $STATS = qq(<div class="stats">\n)
      . $stat_card -> ( '', $num_mirrors, 'mirrors in ' . _plural ( $num_regions, 'region' ) )
      . $stat_card -> ( 's', $age_cnt { s }, 'fresh' )
      . $stat_card -> ( 'b', $age_cnt { b }, 'oldish' )
      . $stat_card -> ( 'f', $age_cnt { f }, "old: more than $age2" )
      . $stat_card -> ( 'z', $age_cnt { z }, 'bad: never reached' )
      . $stat_card -> ( '', $unr, "no good probe for more than $vrfy" )
      . "</div>\n" ;

    my @PROB = ( "$ok ok" ) ;
    for my $stat ( sort keys %stats )
      { push @PROB, sprintf '%d %s', $stats { $stat }, _status $stat ; }

    my ( $mean, $median, $stddev ) = $self -> age_avg ;
    my $AVGS = 'undefined' ;
    if ( defined $mean )
      { $AVGS = 'mean ' . pr_interval ( $mean ) ;
        $AVGS .= ', median ' . pr_interval ( $median ) ;
        $AVGS .= ', std dev ' . pr_interval ( $stddev ) if defined $stddev ;
      }
    $STATS .= sprintf
      qq(<div class="card summary"><span><b>Last probes:</b> %s</span>)
    . qq(<span><b>Mirror age:</b> %s</span></div>\n)
      , join ( ', ', @PROB ), $AVGS ;

    my $region_name = sub
      { my $reg = shift ;
        exists $CCS -> { $reg } ? $CCS -> { $reg } : $reg ;
      } ;

    my $NAV = qq(<nav class="regions card" aria-label="regions">\n) ;
    for my $reg ( @regs )
      { $NAV .= sprintf qq(<a href="#%s" title="%s">%s<span>%d</span></a>\n)
          , _esc ( $reg ), _esc ( $reg ), _esc ( $region_name -> ( $reg ) )
          , scalar @{ $tab { $reg } } ;
      }
    $NAV .= "</nav>\n" ;

    my $ROWS = '' ;
    for my $reg ( @regs )
      { my $mirrors = $tab { $reg } ;
        $ROWS .= sprintf
          qq(<tbody id="%s">\n<tr class="region"><th colspan="5">%s<span>%s</span></th></tr>\n)
          , _esc ( $reg ), _esc ( $region_name -> ( $reg ) )
          , _plural ( scalar @$mirrors, 'site' ) ;
        for my $mirror ( sort { $a -> cmp ( $b ) } @$mirrors )
          { my ( $url, $time, $stat, $vrfy, $hstp, $hsts ) = $mirror -> as_list ;
            my $type = $mirror -> type ;
            my $site ;
            if ( $type eq 'rsync' )
              { ( my $path = $mirror -> path ) =~ s!/$!! ;
                $site = _esc ( sprintf '%s::%s', $mirror -> site, $path ) ;
              }
            else
              { $site = sprintf qq(<a href="%s" title="%s">%s</a>)
                  . qq(<a class="home" href="%s" title="root of the site">home</a>)
                  , _esc ( $url ), _esc ( $url ), _esc ( $mirror -> site )
                  , _esc ( $mirror -> home ) ;
              }
            $ROWS .= sprintf
              qq(<tr class="age-%s">\n)
            . qq(  <td class="site">%s</td>\n)
            . qq(  <td><span class="type">%s</span></td>\n)
            . qq(  <td class="h">%s%s</td>\n)
            . qq(  <td class="h">%s%s</td>\n)
            . qq(  <td>%s</td>\n</tr>\n)
              , $conf -> age_code ( $time )
              , $site
              , _esc ( $type )
              , _ago ( $time, $^T - $conf -> max_age2 )
              , _strip ( $hsts, \%AGE_NAME, 'day' )
              , _ago ( $vrfy, $^T - $conf -> max_vrfy )
              , _strip ( $hstp, \%PROBE_NAME, 'probe' )
              , _status ( $stat )
              ;
          }
        $ROWS .= "</tbody>\n" ;
      }

    my $NAME = _esc ( $conf -> project_name ) ;
    my $PURL = _esc ( $conf -> project_url ) ;
    my $LOGO = $conf -> project_logo
      ? sprintf qq(<a class="logo" href="%s"><img src="%s" alt="%s"></a>)
          , $PURL, _esc ( $conf -> project_logo ), $NAME
      : '' ;
    my $HEAD = $conf -> htm_head ;
    my $THEME = $self -> theme_css ;
    my $HTOP = $conf -> htm_top ;
    my $FOOT = $conf -> htm_foot ;
    my $EXPD = Base::exp_date ;
    my $DATE = _time_tag $^T ;
    my $LAST = _time_tag ( $get ? $^T : ( stat $conf -> state ) [ 9 ] ) ;
    my $VERS = _esc ( $VERSION ) ;

    my $histo_top = $self -> gen_histogram ( 'top' ) ;
    my $histo_bot = $self -> gen_histogram ( 'bottom' ) ;
    my $legend    = $self -> legend ;
    my $probes    = $self -> gen_histogram_probes ;

    open PPP, ">$TMP" or die "can't write $TMP ($!)" ;

    print PPP <<PAGE ;
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="3600">
<meta http-equiv="expires" content="$EXPD">
<title>$NAME mirror status</title>
<style>
$THEME$CSS</style>
$HEAD
</head>
<body>
<div class="wrap">
<header class="top">
  <div>
    <h1><a href="$PURL">$NAME</a> mirror status</h1>
    <div class="meta">generated $DATE · last check $LAST</div>
  </div>
  $LOGO
</header>
$HTOP
$STATS
$histo_top
$NAV
<div class="card table-wrap">
<table class="mirrors">
<thead><tr>
  <th>$NAME mirror</th>
  <th>type</th>
  <th>age<small>daily status</small></th>
  <th>last good probe<small>probe history</small></th>
  <th>last probe</th>
</tr></thead>
$ROWS</table>
</div>
$histo_bot
<section class="card">
<h2>Probe results</h2>
$probes</section>
$legend
$FOOT
<footer>generated by <a href="$HOME">$VERS</a></footer>
</div>
</body>
</html>
PAGE

    if ( close PPP )
      { if ( -z $TMP )
          { warn "wrote empty html file; keeping previous version" ; }
        else
          { rename $TMP, $PPP or die "can't rename $TMP, $PPP ($!)" ; }
      }
    else
      { die "can't write $TMP ($!)" ; }
  }

package Mirmon::Conf ; #############################################

BEGIN { use base 'Base' ; Base -> import () ; }

our %CNF_defaults =
  ( project_logo => ''
  , timeout      => $DEF_TIMEOUT
  , max_probes   => 25
  , min_poll     => '1h'
  , max_poll     => '4h'
  , min_sync     => '1d'
  , max_sync     => '2d'
  , list_style   => 'plain'
  , put_histo    => 'top'
  , randomize    => 1
  , add_slash    => 1
  , htm_top      => ''
  , htm_foot     => ''
  , htm_head     => ''
  , always_get   => ''
  , icons        => ''
  , theme        => 'default'
  , color_scheme => 'auto'
  ) ;

our @REQ_KEYS =
  qw( web_page state countries mirror_list probe
      project_name project_url
    ) ;
our %CNF_KEYS ;
for ( @REQ_KEYS, keys %CNF_defaults ) { $CNF_KEYS { $_ } ++ ; }

my @LIST_STYLE = qw(plain apache) ;
my @PUT_HGRAM  = qw(top bottom nowhere) ;

eval Base -> mk_methods ( keys %CNF_KEYS, qw(root site_url) ) ;

sub get_xtr
  { my $self = shift ;
    my $reg  = shift ;
    scalar grep { $_ eq $reg } split ' ', $self -> always_get ;
  }

sub new
  { my $self = shift ;
    my $FILE = shift ;
    my $res = bless { %CNF_defaults }, $self ;
    $res -> root ( $FILE ) ;
    $res -> site_url ( {} ) ;
    $res -> get_conf () ;
  }

sub get_conf
  { my $self = shift ;
    my $FILE = ( @_ ? shift : $self -> root ) ;

    if ( grep $_ eq $FILE,  @{ $self -> {_include} } )
      { die "already included : '$FILE'" ; }
    else
      { push @{ $self -> {_include} }, $FILE ; }

    open FILE, $FILE or die "can't open '$FILE' ($!)" ;
    my $CONF = join "\n", grep /./, <FILE> ;
    close FILE ;

    $CONF =~ s/\t/ /g ;           # replace tabs
    $CONF =~ s/^[+ ]+// ;         # delete leading space, plus
    $CONF =~ s/\n\n\s+/ /g ;      # glue continuation lines
    $CONF =~ s/\n\n\+\s+//g ;     # glue concatenation lines
    $CONF =~ s/\n\n\./\n/g ;      # glue concatenation lines

    chop $CONF ;
    print "--$CONF--\n" if Mirmon::debug ;
    for ( grep ! /^#/, split /\n\n/, $CONF )
      { my ($key,$val) = split ' ', $_, 2 ;
        $val = '' unless defined $val ;
        print "conf '$FILE' : key '$key', val '$val'\n" if Mirmon::debug ;
        if ( exists $CNF_KEYS { $key } )
          { $self -> $key ( $val ) ; }
        elsif ( $key eq 'site_url' )
          { my ( $site, $url ) = split ' ' , $val ;
            $url .= '/' if $self -> add_slash and $url !~ m!/$! ;
            $self -> site_url -> { $site } = $url ;
#           printf "config : for site '%s' use instead\n   '%s'\n",
#             $site, $url if Mirmon::verbose ;
          }
        elsif ( $key eq 'no_add_slash' )
          { $self -> add_slash ( 0 ) ; }
        elsif ( $key eq 'no_randomize' )
          { $self -> randomize ( 0 ) ; }
        elsif ( $key eq 'show' )
          { $self -> show_conf if Mirmon::verbose ; }
        elsif ( $key eq 'exit' )
          { die 'exit per config directive' ; }
        elsif ( $key eq 'include' )
          { $self -> get_conf ( $val ) ; }
        elsif ( $key eq 'env' )
          { my ( $x, $y ) = split ' ' , $val ;
            $ENV { $x } = $y ;
            printf "config : setenv '%s'\n   '%s'\n", $x, $y
              if Mirmon::verbose ;
          }
        else
          { $self -> show_conf ;
            die "unknown keyword '$key' (value '$val')\n" ;
          }
      }
    my $err = $self -> check ;
    die $err if $err ;
    $self ;
  }

sub check
  { my $self = shift ;
    my $err = '' ;
    for my $key ( @REQ_KEYS )
      { unless ( exists $self -> { $key } )
          { $err .= "error: missing config for '$key'\n" ; }
      }
    for my $key ( qw(min_poll max_poll max_sync min_sync) )
      { my $max = $self -> $key ;
        unless ( $max =~ /$TIM_PAT/o )
          { $err .= "error: bad timespec for $key ($max)\n" ; }
      }
    unless ( grep $self -> { list_style } eq $_, @LIST_STYLE )
      { $err .= sprintf "error: unknown 'list_style' '%s'\n",
          $self -> list_style ;
      }
    unless ( exists $Mirmon::THEMES { $self -> theme } )
      { $err .= sprintf "error: unknown 'theme' '%s' ; use one of %s\n",
          $self -> theme, join ', ', sort keys %Mirmon::THEMES ;
      }
    unless ( grep $self -> color_scheme eq $_, @Mirmon::COLOR_SCHEMES )
      { $err .= sprintf "error: unknown 'color_scheme' '%s' ; use one of %s\n",
          $self -> color_scheme, join ', ', @Mirmon::COLOR_SCHEMES ;
      }
    unless ( grep $self -> put_histo eq $_, @PUT_HGRAM )
      { $err .= sprintf "%s : error: unknown 'put_histo' '%s'\n",
          $self -> put_histo ;
      }
    $err ;
  }

sub show_conf
  { my $self = shift ;
    print "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv\n" ;
    for my $key ( sort keys %$self )
      { next if $key =~ m/^_/ ;
        my $val = $self -> { $key } ;
        print "show_conf : $key = '$val'\n" ;
      }
    for my $key ( sort keys %{ $self -> site_url } )
      { printf "show_conf : for site '%s' use instead\n   '%s'\n"
          , $key, $self -> site_url -> { $key } if Mirmon::verbose ;
      }
    printf "show_conf : included '%s'\n"
      , join "', '", @{ $self -> {_include} } ;
    print "^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n" ;
  }

sub max_age1
  { my $self = shift ;
    ( s4tim $self -> min_sync ) + ( s4tim $self -> max_poll ) ;
  }

sub max_age2
  { my $self = shift ;
    ( s4tim $self -> max_sync ) + ( s4tim $self -> max_poll ) ;
  }

sub max_vrfy
  { my $self = shift ;
    ( s4tim $self -> min_poll ) + ( s4tim $self -> max_poll ) ;
  }

sub age_code
  { my $self = shift ;
    my $time = shift ;
    return 'z' unless $time =~ /^\d+$/ ;
    return
      ( ( aprx_ge ( $time, $^T - $self -> max_age1 ) )
      ? 's'
      : ( aprx_ge ( $time, $^T - $self -> max_age2 ) ? 'b' : 'f' )
      ) ;
  }

package Mirmon::Mirror ; ###########################################

BEGIN { use base 'Base' ; Base -> import () ; }

use IO::Pipe ;

my @FIELDS =
  qw(url age last_status last_ok_probe probe_history state_history last_probe) ;

eval Base -> mk_methods ( @FIELDS, qw(mirmon region mail) ) ;

sub state_history_time
  { my $self = shift ;
    my $res = ( split /-/, $self -> state_history ) [ 0 ] ;
    $res ;
  }

sub state_history_hist
  { my $self = shift ;
    my $res = ( split /-/, $self -> state_history ) [ 1 ] ;
    $res ;
  }

sub _parse
  { my $self = shift ;
    my $url  = $self -> url ;
    my ( $type, $site, $home, $path ) ;
    if ( $url =~ m!^(ftp|https?|rsync)://([^/:]+)(:\d+)?/! )
      { $type = $1 ; $site = $2 ; $home = $& ; $path = $' ; }
    else
      { warn "can't parse url ($url)" ; }
    return $type, $site, $home, $path ;
  }

sub type { my $self = shift ; ( $self -> _parse ) [ 0 ] ; }
sub site { my $self = shift ; ( $self -> _parse ) [ 1 ] ; }
sub home { my $self = shift ; ( $self -> _parse ) [ 2 ] ; }
sub path { my $self = shift ; ( $self -> _parse ) [ 3 ] ; }

sub age_in_days
  { my $self = shift ;
    my $res = 'undef' ;
    my $age = $self -> age ;
    if ( $age eq 'undef' )
      { $res = length $self -> state_history_hist
          if $self -> last_probe ne 'undef' ;
      }
    else
      { $res = ( $^T - $age ) / 24 / 60 / 60 ; }
    $res ;
  }

sub init
  { my $self   = shift ;
    my $mirmon = shift ;
    my $url    = shift ;
    my $res = bless { mirmon => $mirmon }, $self ;
    @{ $res } { @FIELDS } = ( 'undef' ) x scalar @FIELDS ;
    $res -> url ( $url ) ;
    $res -> probe_history ( '' ) ;
    $res -> state_history ( "$^T-z" ) ;
    $res -> mail ( '' ) ;
    $res ;
  }

sub new
  { my $self   = shift ;
    my $mirmon = shift ;
    my $line   = shift ;
    my $res = bless { mirmon => $mirmon }, $self ;
    @{ $res } { @FIELDS } = split ' ', $line ;
    $res -> mail ( '' ) ;
    $res ;
  }

sub update
  { my $self = shift ;
    my $succ = shift ;
    my $stat = shift ;
    my $time = shift ;
    my $probe_hist = $self -> probe_history ;
    if ( $succ )
      { $self -> age ( $time ) ;
        $self -> last_ok_probe ( $^T ) ;
        $probe_hist .= 's' ;
      }
    else
      { $probe_hist .= 'f' ;
        $time = $self -> age ;
      }

    my $h = $self -> state_history_hist ;
    my $t = $self -> state_history_time ;

    if ( aprx_ge ( $^T - $t, $HIST_DELTA ) )
      { my $n = int ( ( $^T - $t ) / $HIST_DELTA ) ;
        $h .= 'x' x ( $n - 1 ) ;
        $t = ( $n == 1 ? $t + $HIST_DELTA : $^T ) ;
      }
    else
      { chop $h ; }
    $h .= $self -> mirmon -> conf -> age_code ( $time ) ;
    $h = substr $h, - $HIST ;
    $h =~ s/^x+// ;

    $self -> last_status ( $stat ) ;
    $self -> probe_history ( substr $probe_hist, - $HIST ) ;
    $self -> last_probe ( $^T ) ;
    $self -> state_history ( "$t-$h" ) ;
  }

sub as_list { my $self = shift ; @{ $self } { @FIELDS } ; }
sub state { my $self = shift ; join ' ', $self -> as_list ; }

sub start_probe
  { my $self = shift ;
    my $conf = $self -> mirmon -> conf ;
    my $probe = $conf -> probe ;
    my $timeout = $conf -> timeout ;
    $probe =~ s/%TIMEOUT%/$timeout/g ;
    my $url = $self -> url ;
    my $new = $conf -> site_url -> { $self -> site } ;
    if ( defined $new )
      { printf "*** site_url : site %s\n  -> url %s\n"
          , $self -> site, $new if Mirmon::verbose ;
        $url = $new ;
      }
    $probe =~ s/%URL%/$url/g ;
    my $pipe = new IO::Pipe ;
    my $handle = $pipe -> reader ( split ' ', $probe ) ;
    if ( $handle )
      { $pipe -> blocking ( 0 ) ; }
    else
      { die "start_probe : no pipe for $url" ; }
    printf "start %s\n", $url if Mirmon::verbose ;
    printf "  %s\n", $probe if Mirmon::debug ;
    $handle ;
  }

sub finish_probe
  { my $self   = shift ;
    my $handle = shift ;
    my $res ;
    my $succ = 0 ;
    my $stat ;
    my $time ;

    $handle -> blocking ( 1 ) ;
    if ( $handle -> eof () )
      { printf "finish eof %s\n", $self -> url if Mirmon::verbose ; }
    else
      { $res = $handle -> getline () ; }
    $handle -> flush ;
    $handle -> close ;

    unless ( defined $res )
      { $stat = 'no_time' ; }
    elsif ( $res =~ /^\s*$/ )
      { $stat = 'empty' ; }
    else
      { $res = ( split ' ', $res ) [ 0 ] ;

        if ( $res !~ /^\d+$/ )
          { $res =~ s/ /_/g ;
            $res = Base::htmlquote $res ;
            $res = substr ( $res, 0, 15 ) . '..' if length $res > 15 ;
            $stat = "'$res'" ;
          }
        else
          { $succ = 1 ; $stat = 'ok' ; $time = $res ; }
      }

    printf "finish %s\n  succ(%s) stat(%s) time(%s)\n"
      , $self -> url
      , $succ
      , $stat
      , ( defined $time ? $time : 'undef' )
        if Mirmon::verbose ;

    $self -> update ( $succ, $stat, $time ) ;
  }

sub revdom { my $dom = shift ; join '.', reverse split /\./, $dom ; }

sub cmp
  { my $a = shift ;
    my $b = shift ;
    ( revdom $a -> site ) cmp ( revdom $b -> site )
    or
    ( $a -> type cmp $b -> type )
    ;
  }

sub _url
  { my $hrf = shift ;
    my $txt = shift ;
    $hrf =~ /^rsync/ ? $txt : URL $hrf, $txt ;
  }

sub url_site
  { my $self = shift ;
    my $type = $self -> type ;
    if ( $type eq 'rsync' )
      { my $path = $self -> path ;
        chop $path if $path =~ m!/$! ;
        sprintf '%s::%s', $self -> site , $path ;
      }
    else
      { URL $self -> url , $self -> site ; }
  }

sub url_home
  { my $self = shift ;
    my $type = $self -> type ;
    if ( $type eq 'rsync' )
      { '@' ; }
    else
      { URL $self -> home, '@' ; }
  }

=pod

=head1 NAME

Mirmon - OO interface for mirmon objects

=head1 SYNOPSIS

  use Mirmon ;

  $m = Mirmon -> new ( [ $path-to-config ] )

  $conf  = $m -> conf  ; # a Mirmon::Conf object
  $state = $m -> state ; # the mirmon state

  for my $url ( keys %$state )
    { $mirror = $state -> { $url } ; # a Mirmon::Mirror object
      $mail = $mirror -> mail ;      # contact address
      $mirror -> age ( time ) ;      # set mirror age
    }

Many class and object methods can be used to get or set attributes :

  $object -> attribute           # get an atttibute
  $object -> attribute ( $attr ) # set an atttibute

=head1 Mirmon class methods

=over 4

=item B<new ( [$path] )>

Create a Mirmon object from a config file found in $path,
or (by default) in the default list of possible config files.
Related objects (config, state) are created and initialised.

=item verbosity

Mirmon always reports errors. Normally it only reports
changes (inserts/deletes) found in the mirror_list ;
in I<quiet> mode, it doesn't. In I<verbose> mode, it
reports progress: the startup and finishing of probes.

  Mirmon::verbose ( [ $bool ] ) # get/set verbose
  Mirmon::quiet   ( [ $bool ] ) # get/set quiet
  Mirmon::debug   ( [ $bool ] ) # get/set debug

=back

=head1 Mirmon object methods

=over 4

=item B<conf>

Returns Mirmon's Mirmon::Conf object.

=item B<state>

Returns a hashref C<< { url => mirror, ... } >>,
where I<url> is as specified in the mirror list
and I<mirror> is a Mirmon::Mirror object.

=item B<regions>

Returns a hashref C<< { country_code =E<gt> country_name, ... } >>.

=item B<config_list>

Returns the list of default locations for config files.

=item B<get_dates ( $get [, $URL] )>

Probes all mirrors if $get is C<all> ; or a subset if $get is C<update> ;
or only I<$URL> if $get is C<url>.

=back

=head1 Mirmon::Conf object methods

A Mirmon::Conf object represents a mirmon conguration.
It is normaly created by Mirmon::new().
A specified (or default) config file is read and interpreted.

=over 4

=item attribute methods

For every config file entry, there is an attribute method :
B<web_page>, B<state>, B<countries>, B<mirror_list>, B<probe>,
B<project_name>, B<project_url>, B<icons>, B<project_logo>,
B<timeout>, B<max_probes>, B<min_poll>, B<max_poll>, B<min_sync>,
B<max_sync>, B<list_style>, B<put_histo>, B<randomize>, B<add_slash>.

=item B<root>

Returns the file name of (the root of) the configuration file(s).

=item B<site_url>

Returns a hashref C<< { site => url, ... } >>,
as specified in the mirmon config file.

=back

=head1 Mirmon::Mirror object methods

A Mirmon::Mirror object represents the last known state of a mirror.
It is normaly created by Mirmon::new() from the state file,
as specified in the mirmon config file.
Mirmon::Mirror objects can be used to probe mirrors.

=head2 attribute methods

=over 4

=item B<url>

The url as given in the mirror list.

=item B<age>

The mirror's timestamp found by the last successful probe,
or 'undef' if no probe was ever successful.

=item B<last_status>

The status of the last probe, or 'undef' if the mirror was never probed.

=item B<last_ok_probe>

The timestamp of the last successful probe or 'undef'
if the mirror was never successfully probed.

=item B<probe_history>

The probe history is a list of 's' (for success) and 'f' (for failure)
characters indicating the result of the probe. New results are appended
whenever the mirror is probed.

=item B<state_history>

The state history consists of a timestamp, a '-' char, and a list of
chars indicating a past status: 's' (fresh), 'b' (oldish), 'f' (old),
'z' (bad) or 'x' (skip).
The timestamp indicates when the state history was last updated.
The current status of the mirror is determined by the mirror's age and
a few configuration parameters (min_sync, max_sync, max_poll).
The state history is updated when the mirror is probed.
If the last update of the history was less than 24 hours ago,
the last status is replaced by the current status.
If the last update of the history was more than 24 hours ago,
the current status is appended to the history.
One or more 'skip's are inserted, if the timestamp is two or more days old
(when mirmon hasn't run for more than two days).

=item B<last_probe>

The timestamp of the last probe, or 'undef' if the mirror was never probed.

=back

=head2 object methods

=over 4

=item B<mirmon>

Returns the parent Mirmon object.

=item B<state_history_time>

Returns the I<time> part of the state_history attribute.

=item B<state_history_hist>

Returns the I<history> part of the state_history attribute.

=item B<type>, B<site>, B<home>

For an url like I<ftp://www.some.org/path/to/home>,
the B<type> is I<ftp>,
the B<site> is I<www.some.org>,
and B<home> is I<ftp://www.some.org/>.

=item B<age_in_days>

Returns the mirror's age (in fractional days), based on the mirror's
timestamp as found by the last successful probe ; or based on the
length of the state history if no probe was ever successful.
Returns 'undef' if the mirror was never probed.

=item B<mail>

Returns the mirror's contact address as specified in the mirror list.

=item B<region>

Returns the mirror's country code as specified in the mirror list.

=item B<start_probe>

Start a probe for the mirror in non-blocking mode ;
returns the associated (IO::Handle) file handle.
The caller must maintain an association between
the handles and the mirror objects.

=item B<finish_probe ( $handle )>

Sets the (IO::Handle) B<$handle> to blocking IO ;
reads a result from the handle,
and updates the state of the mirror.

=back

=head1 SEE ALSO

mirmon(1)

=head1 AUTHOR

=begin man

  (c) 2003-2016 Henk P. Penning
  Faculty of Science, Utrecht University
  (original author, up to 2.11)

  (c) 2026 George Vlahavas (version 3.0 and later)
  https://github.com/gapan/mirmon

=end man

=begin text

  (c) 2003-2016 Henk P. Penning
  Faculty of Science, Utrecht University
  (original author, up to 2.11)

  (c) 2026 George Vlahavas (version 3.0 and later)
  https://github.com/gapan/mirmon

=end text

=cut

1 ;
