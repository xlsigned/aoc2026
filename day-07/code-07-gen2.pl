#!/usr/bin/env perl
use v5.36;

my %nodes = ();
my %equations = ();

# ---- main -----

while (<>) {
	chomp;
	if (m/([A-Z]+)\s+is\s+at\s+([+-]?\d+),\s*([+-]?\d+)/) { # A is at 10606,13707
		my ($v, $i, $j) = ($1, 0 + $2, 0 + $3);
		add_equation({ $v => 1 }, [$i, $j], $&);
	} elsif (m/([A-Z]+)\s+is\s([+-]?\d+),\s*([+-]?\d+)\s+from\s+([A-Z]+)/) { # B is +17,-161 from A
		my ($v, $x, $i, $j) = ($1, $4, 0 + $2, 0 + $3);
		die "invalid input: $&" if ($v eq $x);
		add_equation({ $v => 1, $x => -1 }, [$i, $j], $&);
	} elsif (m/([A-Z]+)\s+is\s+between\s+([A-Z]+)\s+and\s+([A-Z]+)/) { # D is between E and B
		my ($v, $x, $y) = ($1, $2, $3);
		die "invalid input: $&" if $v eq $x || $v eq $y || $x eq $y;
		add_equation({ $v => 2, $x => -1, $y => -1 }, [0, 0], $&)
	}
}

print_stats();

my $loop = 0;
while (1) {
	$loop++;
	my ($solved, $reduced) = ripple($loop); # process equations with degree == 1
	#last if exists $nodes{X} and defined($nodes{X}->{pos});
	$reduced += isolate($loop) if !($solved || $reduced); # process equations with degree > 1
	last if !($solved || $reduced);
}

print_stats();

exit 0;

# ---- subs ----

sub ripple($loop) { # solve equations of degree 1 and eliminate
	my @singles = grep { $equations{$_}->{degree} == 1 } keys %equations;
	printf "---- ripple: loop = %d ---- singles = %d -----------------------\n", $loop, scalar(@singles);
	my ($solved, $reduced) = (0, 0);
	foreach my $tag (@singles) {
		my $eqn = $equations{$tag};
		my ($v, $weight) = %{$eqn->{weights}};
		my ($i, $j) = @{$eqn->{const}};
		my $src = $eqn->{src};
		($i, $j) = ($i/$weight, $j/$weight); # weight can't be 0
		$nodes{$v}->{pos} = [$i, $j];
		printf "%-6s --> [%5g,%5g] # %s\n", $v, $i, $j, eqn_to_string($eqn);
		$eqn->{const} = [0, 0];
		$eqn->{weights} = {};
		$eqn->{degree} = 0; # mark as deleted instead of actually deleting it
		$solved++; # we now know that $v --> [$i,$j]
		$reduced += substitute($v, $i, $j); # return number of equations reduced in degree
	}
	return ($solved, $reduced)
}

sub substitute($v,$iv,$jv) {
	my $reduced = 0;
	foreach my $tag (grep { $equations{$_}->{degree} > 0 } keys %equations) {
		my $eqn = $equations{$tag};
		if (exists $eqn->{weights}->{$v}) {
			my $weight = $eqn->{weights}->{$v};
			my ($i, $j) = @{$eqn->{const}};
			($i, $j) = ($i - $weight*$iv, $j - $weight*$jv);
			delete $eqn->{weights}->{$v};
			if (--$eqn->{degree} == 0) {
				die "eliminate: contradiction" if $i != 0 || $j != 0;
			}
			$eqn->{const} = [$i, $j];
			$reduced++;
		}
	}
	return $reduced;
}

sub isolate($loop) {
	my @remaining = grep { $equations{$_}->{degree} > 1 } keys %equations;
	@remaining = sort { $equations{$a}->{degree} <=> $equations{$b}->{degree}} @remaining;
	printf "---- isolate %d (%d) ---------------------------------------\n", $loop, scalar(@remaining);
	my %isolated = ();
	my $singled = 0;
	while (@remaining) {
		my $tag = shift @remaining;
		my $eqn = $equations{$tag};
		next if $eqn->{degree} == 0;
		my ($v,$weight) = %{$eqn->{weights}};
		$isolated{$v} = 1;
		#printf "Isolating(%3d) %s  -- %s\n", scalar(keys %isolated), eqn_to_string($eqn), $v;
		foreach my $tag2 (@remaining) {
			my $eqn2 = $equations{$tag2};
        	next unless exists $eqn2->{weights}->{$v};
			my $weight2 = $eqn2->{weights}->{$v};
			add_eqn_with_weight($eqn2, $eqn, -$weight2/$weight, $v);
			$eqn2->{degree} = scalar(keys %{$eqn2->{weights}});
			foreach my $x (keys %{$eqn2->{weights}}) {
				if (exists $isolated{$x}) {
					die "isolate: $x must be removed: " . eqn_to_string($eqn2)
				}
			}
			if ($eqn2->{degree} == 0) {
				my ($i, $j) = @{$eqn2->{const}};
				die "isolate: contradiction: " . eqn_to_string($eqn2) if  $i != 0 || $j != 0
			}
			if ($eqn2->{degree} == 1) {
				$singled++;
				printf "--> %s\n",eqn_to_string($eqn2)
			}
		}
	}
	return $singled;
}

sub add_eqn_with_weight($eqn2, $eqn, $weight, $v) {
	printf "add %s\n", eqn_to_string($eqn2);
	printf "  + %s * %g\n", eqn_to_string($eqn), $weight;
	my ($i, $j) = @{$eqn->{const}};
	my ($i2, $j2) = @{$eqn2->{const}};
	$eqn2->{const} = [$i2+$i*$weight, $j2+$j*$weight];
	my %union = (%{$eqn2->{weights}}, %{$eqn->{weights}});
	foreach my $x (keys %union) {
		if (exists $eqn->{weights}->{$x}) {
			if (exists $eqn2->{weights}->{$x}) {
				$eqn2->{weights}->{$x} += $eqn->{weights}->{$x} * $weight
			} else {
				$eqn2->{weights}->{$x} = $eqn->{weights}->{$x} * $weight
			}
		}
		if (exists $eqn2->{weights}->{$x}) {
			if (($eqn2->{weights}->{$x} == 0) || ($x eq $v)) {
				if ($x eq $v) {
				} else {
				}
				delete $eqn2->{weights}->{$x};
			}
		}
	}
	printf "  = %s (%s removed)\n", eqn_to_string($eqn2), $v;
}

sub _eqn_to_string($weights,$i, $j) {
	my $s = '';
	foreach my $v (sort keys %{$weights}) {
		my $a = $weights->{$v};
		next if ($a == 0);
		$s .= '+' if ($a > 0);
		$s .= sprintf "%g*%s ", $a, $v;
	}
	$s .= sprintf "= [%g,%g]", $i, $j;
	return $s;
}

sub eqn_to_string($eqn) {
	my ($i, $j) = @{$eqn->{const}};
	return sprintf "[%g,%g] = [0,0]", $i, $j if (!$eqn->{degree});
	return _eqn_to_string($eqn->{weights}, $i, $j)
}

sub add_equation($weights, $const, $src) {
	die "add_equation: weights not defined" if !(ref($weights) eq 'HASH');
	die "add_equation: const not defined" if !(ref($const) eq 'ARRAY');
	die "add_equation: src not defined" if !defined($src);
	my $degree= scalar(keys %{$weights});
	my ($i,$j) = @{$const};
	die "add_equation: contradiction: $src" if $degree == 0 && ($i != 0 || $j != 0);
	my $tag = _eqn_to_string($weights, $i, $j);
	return undef if exists $equations{$tag};
	#printf "add_equation: %-30s # %s\n", $tag, $src;
	my $eqn = {
		src     => $src,     # original input
		tag     => $tag,     # equation ID (hash key)
		degree  => $degree,  # number of nodes involved
		weights => $weights, # node weights
		const   => $const    # constant point [$i, $j]
	};
	$equations{$tag} = $eqn;
	for my $v (keys %{$weights}) {
		if (!exists $nodes{$v}) {
			$nodes{$v}->{pos} = undef;
		}
		$nodes{$v}->{eqns}->{$tag} = $eqn;
	}
	return $eqn;
}

sub print_stats() {
	my %stats = (
		n_total => 0, n_bound => 0, n_free => 0,
		e_total => 0, e_degree => {}
	);
	foreach my $v (keys %nodes) {
		$stats{n_total}++;
		if (defined($nodes{$v}->{pos})) {
			$stats{n_bound}++
		} else {
			$stats{n_free}++
		}
	}
	foreach my $tag (keys %equations) {
		my $degree = $equations{$tag}->{degree};
		$stats{e_total}++;
		$stats{e_degree}{$degree}++;
	}
	print "------------------------------------------------------------------\n";
	printf "Nodes: total=%d -- bound=%d -- free=%d\n",
		$stats{n_total}, $stats{n_bound}, $stats{n_free};
	print "------------------------------------------------------------------\n";
	printf "Equations: total=%d\n", $stats{e_total};
	foreach my $degree (sort { $a <=> $b } keys %{$stats{e_degree}}) {
		printf "  degree %2d: %4d\n", $degree, $stats{e_degree}{$degree}
	}
	print "------------------------------------------------------------------\n";
	for my $v ('SHOVEL','X') {
		if (exists $nodes{$v}) {
			if (defined(my $pos = $nodes{$v}->{pos})) {
				my ($i, $j) = @{$nodes{$v}->{pos}};
				printf "%-6s --> [%g,%g]\n", $v, $i, $j;
			} else {
				printf "%-6s --> [?,?]\n", $v;
			}
		}
	}
	print "------------------------------------------------------------------\n";
}
