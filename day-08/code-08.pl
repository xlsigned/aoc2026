#!/usr/bin/env perl
use v5.36;
use constant OFFSET => 100000000000000;

my ($seed, $pw_start, $pw_length) = ('', 0, 0);

while (<>) {
	chomp;
	if (m/Seed:\s+([a-z]+)/) {
		$seed = $1
	} elsif (m/Password start:\s+(\d+)/) {
		$pw_start = $1
	} elsif (m/Password length:\s+(\d+)/) {
		$pw_length = $1
	}
}
die "Invalid input" if length($seed) < 2;

foreach my $offset (0, OFFSET) {
	$pw_start += $offset;
	my @src = split //, $seed;
	my @dst = ();
	my $i = 0;
	my $target_len = $pw_start + $pw_length - 1;
	my $virtual_len = scalar(@src);
	while (1) {
		$i++;
		$virtual_len += $i;
		if ($virtual_len < 4*sqrt($target_len)) { # seeding ...
			my @chunk = @src[$i-1 .. 2*$i-2];
			push @src, reverse @chunk;
		}
		if ($virtual_len >= $target_len) { # harvesting ...
			# The password might run runs acrross the last two chunks
			push @dst, reverse @src[$i-2 .. 2*$i-4];
			push @dst, reverse @src[$i-1 .. 2*$i-2];
			last;
		}
	}
	my $start = $pw_start + scalar(@dst) - $virtual_len - 1;
	printf "password(%s,%d,%d): %s\n", $seed, $pw_start, $pw_length, join ('', @dst[$start .. $start+$pw_length-1]);
}
