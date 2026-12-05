#!/usr/bin/env perl
use strict;
use integer;
use v5.36;

my @input = split /\s+/, (<> =~ s/\R\z//r);
my @buttons = ();
foreach my $s (@input) {
	if ($s =~ m/\[(\d+)\]/) {
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v ? $v . $i : $i }]
	} elsif ($s =~ m/\[\*(\d+)\]/) {
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v * $i }]
	} elsif ($s =~ m/\[\/(\d+)\]/) {
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v / $i }]
	} elsif ($s =~ m/\[(\d+)->(\d+)\]/) {
		my ($i, $j) = ($1, $2);
		push @buttons, [$&, sub ($v) { $v =~ s/$i/$j/gr }]
	} elsif ($s =~ m/\[oct\]/) {
		push @buttons, [$&, sub ($v) { sprintf "%o", 0 + $v }]
	} elsif ($s =~ m/\[bksp\]/) {
		push @buttons, [$&, sub ($v) { $v =~ s/\d$//; $v ? $v : 0 }]
	}
}

my %numbers = ('0' => '');
my $total = 0;
my $loop = 0;
while (1) {
	my $found_new = 0;
	foreach my $old (keys %numbers) {
		foreach my $b (@buttons) {
			my ($s, $op) = @$b;
			my $new = $op->($old);
			next if length($new) > 4;
			if (!defined($numbers{$new})) {
				$found_new = 1;
				$numbers{$new} = $numbers{$old}.$s;
				$total += $new
			}
		}
	}
	$loop++;
	printf "%d after %d loops\n", $total, $loop if $loop == 3;
	last if !$found_new;
}
printf "%d after %d loops\n", $total, $loop;
