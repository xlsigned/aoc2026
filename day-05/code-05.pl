#!/usr/bin/env perl
use strict;
use warnings;
use integer; # use integer arithmetoc
use v5.36; # use subroutine signatures (named arguments)

my @input = split /\s+/, (<> =~ s/\R\z//r);
my @buttons = ();
foreach my $label (@input) {
	if ($label =~ m/\[(\d+)\]/) { # [A]
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v ? $v . $i : $i }]
	} elsif ($label =~ m/\[\*(\d+)\]/) { # [*A]
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v * $i }]
	} elsif ($label =~ m/\[\/(\d+)\]/) { # [/A]
		my $i = $1;
		push @buttons, [$&, sub ($v) { $v / $i }]
	} elsif ($label =~ m/\[(\d+)->(\d+)\]/) { # [A->B]
		my ($i, $j) = ($1, $2);
		push @buttons, [$&, sub ($v) { $v =~ s/$i/$j/gr }]
	} elsif ($label =~ m/\[oct\]/) { # [oct]
		push @buttons, [$&, sub ($v) { sprintf "%o", 0 + $v }]
	} elsif ($label =~ m/\[bksp\]/) { # [bksp]
		push @buttons, [$&, sub ($v) { $v =~ s/\d$//; $v ? $v : 0 }]
	}
}

my %numbers = ('0' => '');
my $total = 0;
my $loop = 0;
while (1) {
	my $found_new = 0;
	foreach my $old (keys %numbers) {
		foreach my $aref (@buttons) {
			my ($label, $sub) = @$aref;
			my $new = $sub->($old);
			next if length($new) > 4;
			if (!defined($numbers{$new})) {
				$found_new = 1;
				$numbers{$new} = $numbers{$old}.$label;
				$total += $new
			}
		}
	}
	$loop++;
	printf "%d after %d loops\n", $total, $loop if $loop == 3;
	last if !$found_new;
}
printf "%d after %d loops\n", $total, $loop;
