#!/usr/bin/env perl
use strict;

my @grid = ();
while (<>) {
	chomp;
	push @grid, [split //, $_];
}
my $size = scalar(@grid);

sub tree {
	my ($i,$j) = @_;
	return 0 if ($i < 0) || ($i >= $size);
	return 0 if ($j < 0) || ($j >= $size);
	return ($grid[$i][$j] eq '#')
}

foreach my $rotate (0, 1) {
	my $squares = 0;
	for (my $i = 0; $i < $size; $i++) {
		for (my $j = 0; $j < $size; $j++) {
			next if !tree($i,$j); # top-left (stays fixed)
			# Check for squares to the right and down with trees $s steps apart
			for (my $s = 1; ($i + $s < $size) || ($j + $s < $size); $s++) {
				for (my $a = 0; $a < ($rotate ? $s : 1); $a++) {
					# Part 1: $s == $a + $b with $a == 0 and $b == $s (angle == 0)
					# Part 2: $s == $a + $b with $a >= 0 and $b > 0   (0 <= angle < 90)
					my $b = $s - $a;
					next if !tree($i+$a,    $j+$b   ); # top-right    (rotated)
					next if !tree($i+$b,    $j-$a   ); # bottom-left  (rotated)
					next if !tree($i+$a+$b, $j-$a+$b); # bottom-right (rotated)
					$squares++
				}
			}
		}
	}
	print $squares, "\n";
}
