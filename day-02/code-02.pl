#!/usr/bin/env perl
use strict;

my @cycle = split //, 'roygbv';
my @program = split //, (<> =~ s/[^roygbv]//gr); # force valid input

foreach my $optimize (0, 1) {
	if ($optimize) {
		# r,o,y,g,b,v => 6,1,2,3,4,5
		my %value = map { $cycle[$_ % @cycle] => $_ } (1 .. @cycle);
		@program = sort { $value{$b} <=> $value{$a} } @program;
	}
	my $distance = 0;
	foreach my $next (@program) {
		do {
			#print $cycle[$distance % @cycle]
		} while ($next ne $cycle[++$distance % @cycle]);
		#print '>' . (!@program ? "$next --> " : '')
	}
	print $distance, "\n";
}
