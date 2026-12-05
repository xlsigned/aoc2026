#!/usr/bin/env perl
use strict;

my @symbols = split //, 'roygbv';
my @input = ();
while (<>) {
	chomp;
	push @input, $_;
}

sub find_matching_code_of_len {
	my ($pattern, $len) = @_;
	my $plen = length($pattern);
	my $code = '';
	for (my $i = 0; $i < $len; $i++) {
		my $found = 0;
		foreach my $sym (@symbols) {
			my $matching = 1;
			for (my $j = $i; $matching && ($j < $plen); $j += $len) {
				my $psym = substr($pattern,$j,1);
				if (($psym ne '?') && ($psym ne $sym)) {
					$matching = 0;
				}
			}
			if ($matching) {
				$code .= $sym;
				$found = 1;
				last
			}
		}
		return undef unless $found
	}
	return $code
}

sub find_matching_code {
	my ($pattern) = @_;
	for (my $len = length($pattern) > 0 ? 1 : 0;  $len <= length($pattern); $len++) {
		my $code = find_matching_code_of_len($pattern,$len);
		return $code if defined $code;
	}
	return undef;
}

my $total = 0;
foreach my $pattern (@input) {
	my $code = find_matching_code($pattern);
	next unless defined $code;
	$total += length($code);
}
print $total, "\n";

my $code = find_matching_code(join '', @input);
print length($code), "\n" if defined $code;
