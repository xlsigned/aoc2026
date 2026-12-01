#!/usr/bin/env perl
use strict;

# Read the (whole number) IDs into a hash: ID => Count(ID)
my %hash;
while (<>) {
	if (/(\d+)/) { $hash{$1}++ }
}

# Sort the pre-sorted (for deterministic output order) IDs by descending Count(ID)
my @sorted = sort { $hash{$b} <=> $hash{$a} } sort keys %hash;

# Multiply the first ($s == 1) and the last ($s == -1) three IDs
foreach my $s (1, -1) {
	my $result = 1;
	for (my $i = 0; $i < 3; $i++) {
		my $id = $sorted[$s*$i - ($s < 0)];
		print $id, ($i < 2) ? ' * ' : ' = ';
		$result *= $id
	}
	print $result, "\n"
}
