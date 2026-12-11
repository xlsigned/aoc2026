#!/usr/bin/env perl
use v5.36;

my %nodes = ();

# ---- main ----

while (<>) {
	chomp;
	if (m/([A-Z]+)\s+is\s+at\s+([+-]?\d+),\s*([+-]?\d+)/) { # A is at 10606,13707
		my ($v, $ic, $jc) = ($1, 0+($2), 0+($3));
		add_rule($v, 'op0c', [], [$ic,$jc], $&)
	} elsif (m/([A-Z]+)\s+is\s([+-]?\d+),\s*([+-]?\d+)\s+from\s+([A-Z]+)/) { # B is +17,-161 from A
		my ($v, $ic, $jc, $w) = ($1, 0+($2), 0+($3), $4);
		add_rule($v, 'op1c', [$w], [ $ic, $jc], $&);
		add_rule($w, 'op1c', [$v], [-$ic,-$jc], $&);
	} elsif (m/([A-Z]+)\s+is\s+between\s+([A-Z]+)\s+and\s+([A-Z]+)/) { # D is between E and B
		my ($v, $x, $y, ) = ($1, $2, $3);
		add_rule($v, 'op2m', [$x,$y], undef, $&);
		add_rule($x, 'op2r', [$v,$y], undef, $&);
		add_rule($y, 'op2r', [$v,$x], undef, $&);
	}
}

while (1) { # until X is bound or no rules could be fired
	my $fired = 0;
	foreach my $v (sort keys %nodes) {
		if (!defined($nodes{$v}->{pos})) {
			foreach my $rule (@{$nodes{$v}->{rules}}) {
				$fired += apply_rule($rule);
			}
		}
	}
	last if exists $nodes{X} and defined($nodes{X}->{pos});
	last if !$fired;
}

print_stats();

# ---- subs ----

sub op0c($c) { # tag: "$v = [$ic,$jc]" -- src: A is at 10606,13707
	my ($ic, $jc) = @{$c};
	return [$ic,$jc]
}
sub op1c($p, $c) { # tag: "$v = $x + [$ic,$jc]" -- src: B is +17,-161 from A
	my ($i, $j) = @{$p}; my ($ic, $jc) = @{$c};
	return [$i + $ic, $j + $jc]
}
sub op2m($px, $py) { # tag: "$v = ($x + $y)/2" -- src: D is between E and B
	my ($ix, $jx) = @{$px}; my ($iy, $jy) = @{$py};
	return [($ix + $iy)/2, ($jx + $jy)/2]
}
sub op2r($px, $py) { # tag: "$v = 2*$x - y$"" -- src: D is between E and B
	my ($ix , $jx) = @{$px}; my ($iy, $jy) = @{$py};
	return [2*$ix - $iy, 2*$jx - $jy]
}

sub make_rule($v, $op, $aref, $cref, $src) { # $aref may be [] but not undef, $cref may be undef
	my $tag = undef;
	my @args = ($op eq 'op2m') ? sort @${aref} : @{$aref};
	if ($op eq 'op0c') {
		die "make_rule($v,$op): cref not defined" if !defined($cref);
		my ($ic, $jc) = @{$cref};
		$tag = "$v = [$ic,$jc]"
	} elsif ($op eq 'op1c') {
		die "make_rule($v,$op): cref not defined" if !defined($cref);
		my ($ic, $jc) = @{$cref};
		my ($x) = @args;
		die "make_rule($v,$op): x not defined" if !defined($x);
		$tag = "$v = $x + [$ic,$jc]"
	} elsif ($op eq 'op2m' or $op eq 'op2r') {
		my ($x,$y) = @args;
		die "make_rule($v,$op): x not defined" if !defined($x);
		die "make_rule($v,$op): y not defined" if !defined($y);
		$tag = "$v = ($x + $y)/2" if $op eq 'op2m';
		$tag = "$v = 2*$x - $y"   if $op eq 'op2r';
	}
	die "make_rule($v,$op): tag not defined" if !defined($tag);
	return {
		target => $v,      # target node
		op     => $op,     # applied operation
		src    => $src,    # original input or '_derived_'
		tag    => $tag,    # our representation
		aref   => [@args], # required (bound) arguments
		cref   => $cref ? [@{$cref}] : undef # an optional constant
	}
}

sub add_rule($v, $op, $aref, $cref, $src) { # $args may be [] but not undef, $cref may be undef
	die "add_rule: v not defined" if !defined($v);
	die "add_rule: op not defined" if !defined($op);
	die "add_rule: aref not defined" if !(ref($aref) eq 'ARRAY');
	die "add_rule: src not defined" if !defined($src);
	my $rule = make_rule($v, $op, $aref, $cref, $src); # dies on fail
	if (!exists $nodes{$v}) {
		$nodes{$v}->{pos} = undef;
		$nodes{$v}->{rules} = [$rule];
		$nodes{$v}->{tags}->{$rule->{tag}} = $rule->{op};
		return $rule
	} else {
		if (!defined($nodes{$v}->{pos})) { # don't add (more) rules to bound nodes
			if (!defined($nodes{$v}->{tags}->{$rule->{tag}})) {
				$nodes{$v}->{tags}->{$rule->{tag}} = $rule->{op};
				push @{$nodes{$v}->{rules}}, $rule;
				return $rule
			}
		}
	}
	return undef # no rule was added (we skip unneeded/duplicate rules)
}

sub get_positions($aref) { # returns undef, if not all args are bound
	die "get_postions: aref not defined" if !(ref($aref) eq 'ARRAY');
	my @positions = ();
	foreach my $x (@{$aref}) {
		if (defined(my $pos = $nodes{$x}->{pos})) {
			push @positions, $pos;
		} else {
			return undef
		}
	}
	return [@positions]
}

sub apply_rule($rule) { # 1 on success (produced NEW binding), 0 otherwise
	my $v = $rule->{target};
	return 0 if defined($nodes{$v}->{pos});       # $v is already bound
	my $positions = get_positions($rule->{aref}); # all args are bound to positions?
	return 0 if !defined($positions);             # rule can be fired
	my $op = $rule->{op};
	my $tag = $rule->{tag};
	my $cref = $rule->{cref};
	my $src = $rule->{src};
	my $pos = undef;
	if ($op eq 'op0c') {
		die "fire_rule($v,$op): cref not defined" if !defined($cref);
		$pos = op0c($cref);
	} elsif ($op eq 'op1c') {
		die "fire_rule($v,$op): cref not defined" if !defined($cref);
		my ($p) = @{$positions};
		die "fire_rule($v,$op): p not defined" if !defined($p);
		$pos = op1c($p,$cref);
	} elsif ($op eq 'op2m' or $op eq 'op2r') {
		my ($px, $py) = @{$positions};
		die "fire_rule($v,$op): px not defined" if !defined($px);
		die "fire_rule($v,$op): py not defined" if !defined($px);
		$pos = op2m($px,$py) if ($op eq 'op2m');
		$pos = op2r($px,$py) if ($op eq 'op2r');
	}
	die "fire_rule($v,$op): pos not defined" if !defined($pos);
	my ($i, $j) = @{$pos};
	printf "%-6s --> [%5d,%5d] =%4s= %-30s # %s\n", $v, $i, $j, $op, $tag, $src;
	$nodes{$v}->{pos} = $pos;
	return 1;
}

sub print_stats() {
	my %stats;
	foreach my $v (keys %nodes) {
		$stats{n_total}++;
		if (defined($nodes{$v}->{pos})) {
			$stats{n_bound}++
		} else {
			$stats{n_free}++
		}
		foreach my $rule (@{$nodes{$v}->{rules}}) {
			my $op = $rule->{op};
			$stats{r_total}++;
			$stats{$op}++;
		}
	}
	print "------------------------------------------------------------------\n";
	printf "Nodes: total=%d -- bound=%d -- free=%d",
		$stats{n_total}, $stats{n_bound}, $stats{n_free};
	print "\n------------------------------------------------------------------\n";
	printf "Rules: total=%d", $stats{r_total};
	foreach my $key (sort grep {m/^op/} keys %stats) {
		printf " -- %s=%d", $key, $stats{$key}
	}
	print "\n------------------------------------------------------------------\n";
	for my $v ('SHOVEL','X') {
		if (exists $nodes{$v}) {
			if (defined(my $pos = $nodes{$v}->{pos})) {
				my ($i, $j) = @{$nodes{$v}->{pos}};
				printf "%-6s --> [%d,%d]\n", $v, $i, $j;
			} else {
				printf "%-6s --> [?????,?????]\n", $v;
			}
		}
	}
	print "------------------------------------------------------------------\n";
}
