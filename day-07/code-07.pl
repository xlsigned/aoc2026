#!/usr/bin/env perl
use v5.36;
use constant THE_ANSWER => 42;

my %nodes = ();
my %equations = ();

# ---- main -----

while (<>) {
	chomp;
	if (m/([A-Z]+)\s+is\s+at\s+([+-]?\d+),\s*([+-]?\d+)/) { # A is at 10606,13707
		my ($v, $i, $j) = ($1, 0 + $2, 0 + $3);
		new_equation({ $v => 1 }, [$i, $j], $&);
	} elsif (m/([A-Z]+)\s+is\s([+-]?\d+),\s*([+-]?\d+)\s+from\s+([A-Z]+)/) { # B is +17,-161 from A
		my ($v, $x, $i, $j) = ($1, $4, 0 + $2, 0 + $3);
		die "invalid input: $&" if ($v eq $x);
		new_equation({ $v => 1, $x => -1 }, [$i, $j], $&);
	} elsif (m/([A-Z]+)\s+is\s+between\s+([A-Z]+)\s+and\s+([A-Z]+)/) { # D is between E and B
		my ($v, $x, $y) = ($1, $2, $3);
		die "invalid input: $&" if $v eq $x || $v eq $y || $x eq $y;
		new_equation({ $v => 2, $x => -1, $y => -1 }, [0, 0], $&)
	}
}

my ($loop, $solved) = (0, 0);
while (1) {
	#print_stats();
	$solved += ripple(++$loop); # solve equations of degree 1
	last if exists $nodes{X} and defined($nodes{X}->{pos});
	#print_stats();
	my $single = dribble($loop); # produce equations of degree 1 from equations of degree > 1
	last if !$single;
}

print_stats();

exit 0;

# -------- subs: new_equation --------

sub new_equation($weights, $const, $src) {
	die 'new_equation: weights not defined' if !(ref($weights) eq 'HASH');
	die 'new_equation: const not defined' if !(ref($const) eq 'ARRAY');
	die 'new_equation: src not defined' if !defined($src);
	my $degree= scalar(keys %{$weights});
	my ($i, $j) = @{$const};
	die "new_equation: conflict: $src" if $degree == 0 && (!is_zero($i) || !is_zero($j));
	my $tag = _eqn_to_string($weights, $i, $j);
	return undef if exists $equations{$tag};
	#printf "new_equation: %-50s # %s\n", $tag, $src;
	my $eqn = {
		src     => $src,     # original input
		tag     => $tag,     # equation ID (hash key)
		degree  => $degree,  # number of nodes involved
		weights => $weights, # node weights
		assumed => {},       # assumed nodes trace
		const   => $const    # constant point [$i, $j]
	};
	$equations{$tag} = $eqn;
	for my $v (keys %{$weights}) {
		if (!exists $nodes{$v}) {
			$nodes{$v} = {
				pos => undef, # assigned node position
				dep => {}     # assumed nodes trace
			}
		}
	}
	return $eqn;
}

sub _eqn_to_string($weights,$i, $j) {
	my $s = '';
	foreach my $v (sort keys %{$weights}) {
		my $a = $weights->{$v};
		next if ($a == 0);
		$s .= '+ ' if $s;
		$s .= sprintf '%s*(%g) ', $v, $a;
	}
	$s .= sprintf '= [%g,%g]', $i, $j;
	return $s;
}

sub eqn_to_string($eqn) {
	my ($i, $j) = @{$eqn->{const}};
	return sprintf '_ZERO_ = [%g,%g]', $i, $j if ($eqn->{degree} == 0);
	return _eqn_to_string($eqn->{weights}, $i, $j)
}

 # Adjusting is_zero() is most likely not needed, because we only ever have
 # fractions with powers of 2 in the denominator (D is between E and B).
 # --> best case scenario for floating point arithmetic
sub is_zero($x) { return (abs($x) == 0) ? 1 : 0; }

# -------- subs: ripple --------

sub ripple($loop) { # solve equations of degree 1
	my $solved = 0;
	my @singles = grep { $equations{$_}->{degree} == 1 } sort keys %equations;
	my $single = scalar(@singles);
	printf "\n---- ripple ----- loop = %d -----<<<<<----- single = %03d ------------\n", $loop, $single;
	while (@singles) {
		my $reduced = 0;
		foreach my $tag (@singles) {
			my $eqn = $equations{$tag};
			next if $eqn->{degree} == 0; # might have been "deleted" through substitution
			my ($v, $weight) = %{$eqn->{weights}};
			my ($i, $j) = @{$eqn->{const}};
			($i, $j) = ($i/$weight, $j/$weight); # weights are never 0
			$nodes{$v}->{pos} = [$i, $j];
			my $dep = $nodes{$v}->{dep};
			foreach my $x (keys %{$eqn->{assumed}}) { # propagate "influence" from equation to node
				my $factor = $eqn->{assumed}->{$x} / $weight;
				$dep->{$x} = $factor if !is_zero($factor);
			}
			$eqn->{const} = [0, 0];
			$eqn->{weights} = {}; $eqn->{assumed} = {};
			$eqn->{degree} = 0; # mark as deleted instead of actually deleting it
			$solved++; # we now know that $v --> [$i,$j]; continue the "ripple" ...
			$reduced += substitute($v, $i, $j); # return number of equations reduced to degree 1
			print_node($v, sprintf 'solve %03d/%03d | singl+ %03d', $solved, $single, $reduced)
 		}
		last if !$reduced;
		@singles = grep { $equations{$_}->{degree} == 1 } sort keys %equations;
		$single += scalar(@singles); # scalar(@singles) == $reduced
		printf "---- ripple++ ------------------+++++----- single = %03d ------------\n", $single;
	}
	printf "---- ripple ----- loop = %d ----->>>>>----- solved = %03d ------------\n", $loop, $solved;
	return $solved
}

sub substitute($v, $iv, $jv) {
	my $reduced = 0;
	foreach my $tag (grep { $equations{$_}->{degree} > 0 } sort keys %equations) {
		my $eqn = $equations{$tag};
		if (exists $eqn->{weights}->{$v}) {
			my $weight = $eqn->{weights}->{$v};
			my ($i, $j) = @{$eqn->{const}};
			($i, $j) = ($i - $weight*$iv, $j - $weight*$jv);
			$eqn->{const} = [$i, $j];
			my $dep = $nodes{$v}->{dep};
			foreach my $x (keys %{$dep}) { # propagate "influence" from node to equation
				my $factor = -$weight * $dep->{$x};
				$factor += $eqn->{assumed}->{$x} if exists $eqn->{assumed}->{$x};
				if (is_zero($factor)) {
					delete $eqn->{assumed}->{$x};
				} else {
					$eqn->{assumed}->{$x} = $factor;
				}
			}
			delete $eqn->{weights}->{$v}; $eqn->{degree}--;
			if ($eqn->{degree} == 0 && (!is_zero($i) || !is_zero($j) )) {
				die 'substitute: conflict: ' . eqn_to_string($eqn)
			}
			$reduced++ if $eqn->{degree} == 1
		}
	}
	return $reduced;
}

# -------- subs: dribble --------

sub dribble($loop) { # produce equations of degree 1 from equations of degree > 1
	my @queue = grep { $equations{$_}->{degree} > 1 } sort keys %equations;
	my $queued = scalar(@queue);
	printf "\n---- dribble ---- loop = %d -----<<<<<----- remain = %03d ------------\n", $loop, $queued;
	my %pivot = ();
	my $single = 0;
	while (@queue) {
		my $tag = shift @queue;
		my $eqn = $equations{$tag};
		next if $eqn->{degree} == 0;
		my ($v) = sort keys %{$eqn->{weights}}; # pick pivot node $v
		my $weight = $eqn->{weights}->{$v};
		$pivot{$v} = 1;
		$single++ if $eqn->{degree} == 1;
		print_node($v, sprintf 'pivot %03d/%03d | singl+ %03d', scalar(keys %pivot), $queued, $single);
		foreach my $tag2 (@queue) { # eliminate $v from all equations "below" ("dribble")
			my $eqn2 = $equations{$tag2};
			next unless exists $eqn2->{weights}->{$v};
			my $weight2 = $eqn2->{weights}->{$v};
			add_eqn_with_weight($eqn2, $eqn, -$weight2/$weight, $v);
			$eqn2->{degree} = scalar(keys %{$eqn2->{weights}});
			if ($eqn2->{degree} == 0) {
				my ($i, $j) = @{$eqn2->{const}};
				die 'dribble: conflict: ' . eqn_to_string($eqn2) if !is_zero($i) || !is_zero($j)
			}
		}
	}
	my $assumed = 0;
	my @free = grep { !defined($nodes{$_}->{pos}) && !exists $pivot{$_} } sort keys %nodes;
	printf "---- dribble++ -----------------+++++----- assume = %03d ------------\n", scalar(@free) if scalar(@free);
	foreach my $v (@free) {
		$assumed++;
		$nodes{$v}->{pos} = [THE_ANSWER, THE_ANSWER];
		$nodes{$v}->{dep} = { $v => 1 };
		$single += substitute($v, THE_ANSWER, THE_ANSWER);
		print_node($v, sprintf 'subst %03d/%03d | singl+ %03d', $assumed, scalar(@free), $single);
	}
	  printf "---- dribble ---- loop = %d ----->>>>>----- single = %03d ------------\n", $loop, $single;
	return $single;
}

sub add_eqn_with_weight($eqn2, $eqn, $weight, $v) { # $eqn2 += $eqn*$weight (eliminates $v from $eqn2)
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
			if (is_zero($eqn2->{weights}->{$x}) || ($x eq $v)) {
				delete $eqn2->{weights}->{$x};
			}
		}
	}
}

# -------- subs: print_stats --------

sub _node_state($v) {
	my $coords = sprintf '[%8s,%8s]', '?????', '?????';
	my $state = 'unknown';
	if (exists $nodes{$v}) {
		if (defined($nodes{$v}->{pos})) {
			my ($i, $j) = @{$nodes{$v}->{pos}};
			$coords = sprintf '[%8g,%8g]', $i, $j;
			$state = scalar(keys %{$nodes{$v}->{dep}}) ? 'assumed' : 'bound';
			foreach my $x (keys %{$nodes{$v}->{dep}}) {
				$state = 'assumed+' if $x ne $v
			}
		} else {
			$state = 'free'
		}
	}
	return ($state, $coords);
}

sub print_node($v, $comment) {
	my ($state, $coords) = _node_state($v);
	printf "%-6s --> %-19s %-8s # %s\n", $v, $coords, $state, $comment
}

sub print_stats() {
	my %stats = (
		nodes     => { 'total' => 0, 'state'  => { 'free' => 0 } },
		equations => { 'total' => 0, 'degree' => { 0 => 0, 1 => 0, 2 => 0, 3 => 0 } }
	);
	foreach my $v (keys %nodes) {
		my ($state) = _node_state($v);
		$stats{nodes}->{total}++;
		$stats{nodes}->{state}->{$state}++;
	}
	foreach my $tag (keys %equations) {
		my $degree = $equations{$tag}->{degree};
		$stats{equations}->{total}++;
		$stats{equations}->{degree}->{$degree}++;
	}
	print "\n---- stats ---------------------------------------------------------\n";
	printf "Nodes: %-8s = %3d\n", 'total', $stats{nodes}->{total};
	foreach my $state (sort keys %{$stats{nodes}->{state}}) {
		printf "   --> %-8s = %3d\n", $state, $stats{nodes}->{state}->{$state}
	}
	print "--------------------------------------------------------------------\n";
	printf "Equations: total = %3d\n", $stats{equations}->{total};
	foreach my $degree (sort { $a <=> $b } keys %{$stats{equations}->{degree}}) {
		printf "    --> degree %d = %3d\n", $degree, $stats{equations}->{degree}->{$degree}
	}
	print "--------------------------------------------------------------------\n";
	foreach my $v ('SHOVEL','X') { print_node($v,'Day 07 - Lava Flows') }
	print "--------------------------------------------------------------------\n";
}
