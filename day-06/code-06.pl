#!/usr/bin/env perl
use strict;
use warnings;
use v5.36;

my %nodes = ();
while (<>) {
	chomp;
	if (m/(\d+)-([\d,]+)/) {
		my $v = $1;
		foreach my $w (split /,/, $2) {
			$nodes{$v}->{adj}->{$w} = 1;
			$nodes{$w}->{adj}->{$v} = 1
		}
	}
}

my $zero = undef;
foreach my $v (sort { $a <=> $b } keys %nodes) { # Calculate degrees and pick corner $zero
	my $degree = scalar keys %{$nodes{$v}->{adj}};
	$nodes{$v}->{deg} = $degree;
	$zero = $v if (!defined($zero) && $degree < 3);
}

my $v = $zero;
my ($i, $j) = (0, 0);
my ($di, $dj) = (0, 1);
my @outer = ();
while ($v) { # Walk @outer border starting from $zero
	#printf "%d at [%2d,%2d] -> [%2d,%2d]\n", $v, $i, $j, $di, $dj;
	$nodes{$v}->{pos} = [$i, $j];
	$nodes{$v}->{dir} = [$di, $dj];
	push @outer, $v;
	my @adj_on_border = grep { $nodes{$_}->{deg} < 4 } keys %{$nodes{$v}->{adj}};
	$v = undef;
	for my $w (sort {$a <=> $b} @adj_on_border) {
		if (!defined($nodes{$w}->{pos})) {
			$i += $di; $j += $dj;
			($di, $dj) = ($dj, -$di) if ($nodes{$w}->{deg} < 3);
			$v = $w;
			last;
		}
	}
}

my $center = $zero;
while (@outer) { # Converge on center ...
	my @inner = ();
	foreach my $v (@outer) {
		my ($i, $j) = @{$nodes{$v}->{pos}};
		my ($di, $dj) = @{$nodes{$v}->{dir}};
		$center = $v;
		#printf "%d at [%2d,%2d] -> [%2d,%2d]\n", $v, $i, $j, $di, $dj;
		for my $w (keys %{$nodes{$v}->{adj}}) {
			if (!defined($nodes{$w}->{pos})) {
				$nodes{$w}->{pos} = [$i + $dj , $j - $di];
				$nodes{$w}->{dir} = [$di, $dj];
				push @inner, $w;
			}
		}
	}
	@outer = @inner;
}
printf "Center: %d at [%2d,%2d] on source grid\n", $center, @{$nodes{$center}->{pos}};

my $P1 = scalar(%nodes) > 9 ? [47,30] : [11,20];
my $P2 = scalar(%nodes) > 9 ? [29,59] : [10,22];
my $P3 = scalar(%nodes) > 9 ? [56,35] : [12,20];
my $vq = scalar(%nodes) > 9 ? 2026 : 7;

sub generate_transform($mode) {
	my $sign = $mode eq 'flipped' ? -1 : 1;
	my ($i1, $j1) = @{$nodes{1}->{pos}};
	my ($i2, $j2) = @{$nodes{2}->{pos}};
	my ($di, $dj) = ($i2 - $i1, $j2 - $j1);
	my ($I1, $J1) = @{$P1};
	my ($I2, $J2) = @{$P2};
	my ($DI, $DJ) = ($I2 - $I1, $J2 - $J1);
	my $den = $di*$di + $dj*$dj;
	die "Positions of node 1 and node 2 must differ on source grid!\n" if $den == 0;
	my $p = ($di*$DI + $dj*$DJ*$sign) / $den;
	my $q = ($di*$DJ - $dj*$DI*$sign) / $den;
	return {
		a => $p, b => -$q*$sign, c => $I1 - ($p*$i1 - $q*$j1*$sign),
		d => $q, e =>  $p*$sign, f => $J1 - ($q*$i1 + $p*$j1*$sign)
	}
}

sub map_position($t, $pos) {
	my ($i, $j) = @{$pos};
	my $I = $t->{a}*$i + $t->{b}*$j + $t->{c};
	my $J = $t->{d}*$i + $t->{e}*$j + $t->{f};
	return ($I, $J);
}

foreach my $mode ('direct', 'flipped') {
	my $transform = generate_transform($mode);
	my ($I3, $J3) = @{$P3};
	my ($t_i3, $t_j3) = map_position($transform, $nodes{3}->{pos});
	if (abs($t_i3 - $I3) + abs($t_j3 - $J3) < 0.1) { # close enough
		my ($I, $J) = map_position($transform, $nodes{$vq}->{pos});
		printf "Position(%s): %d at [%.1f, %.1f] on destination grid\n", $mode, $vq, $I, $J;
		last
	} elsif ($mode eq 'flipped') {
		die "Failed to find a transform to match all 3 nodes!\n";
	}
}
