#!/usr/bin/env perl
use strict;
use v5.36;
no warnings 'recursion';

my @symbols = split //, 'roygbv';
my @input = ();
while (<>) {
	chomp;
	push @input, $_;
}

sub is_match($pattern, $code) {
	my $clen = length($code);
	if (!$clen) { return 0 }
	for (my $i = 0; $i < length($pattern); $i++) {
		my $psym = substr($pattern,$i,1);
		next if ($psym eq '?');
		next if ($psym eq substr($code,$i % $clen,1));
		return 0
	}
	return 1
}

sub find_code_of_desired_length($pattern,$code,$dlen) {
	my $clen = length($code);
	if ($clen == $dlen) {
		if (is_match($pattern,$code)) { # paranoia
			return $code;
		}
		return undef
	}
	foreach my $csym (@symbols) {
		my $worth_trying = 1;
		for (my $i = $clen; $i < length($pattern); $i += $dlen) {
			my $psym = substr($pattern,$i,1);
			if (($psym ne '?') && ($psym ne $csym)) {
				$worth_trying = 0;
				last;
			}
		}
		if ($worth_trying) {
			if (my $result = find_code_of_desired_length($pattern,$code.$csym,$dlen)) {
				return $result;
			};
		}
	}
	return undef;
}

my $total = 0;
foreach my $pattern (@input) {
	for (my $dlen = 0; $dlen <= length($pattern); $dlen++) {
		if (my $result = find_code_of_desired_length($pattern,'',$dlen)) {
			$total += length($result);
			last
		}
	}
}
print $total, "\n";

my $combined = join('',@input);
for (my $dlen = 0; $dlen <= length($combined); $dlen++) {
	if (my $result = find_code_of_desired_length($combined,'',$dlen)) {
		print length($result), "\n";
		last
	}
}
