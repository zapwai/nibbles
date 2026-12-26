use v5.38;
use Term::ReadKey;
ReadMode('cbreak');

my $WIDTH = 80;
my $HEIGHT = 20;

sub draw($headx, $heady, $b, $a) {
    my @body = @$b;
    my @apple = @$a;
    say "" x ($HEIGHT + 5);
    for my $j (0 .. $HEIGHT) {
	for my $i (0 .. $WIDTH) {
	    if ($j == 0 || $j == $HEIGHT || $i == 0 || $i == $WIDTH) {
		print "#";
	    } elsif ($headx == $i && $heady == $j) {
		print "+";
	    } else {
		my $pt = "$i $j";
		if (grep {$pt eq $_} @body) {
		    print "+";
		} elsif (grep {$pt eq $_} @apple) {
		    print "*";
		} else {
		    print " ";
		}
	    }
	}
	print "\n";
    }
}

sub input() {
    # chomp (my $line = <STDIN>);
    # my $c = substr $line, 0, 1;
    my $c = ReadKey(0);
    my ($dx, $dy) = (0, 0);
    if ($c eq 'w') {
	$dy = -1;
    } elsif ($c eq 's') {
	$dy = 1;
    } elsif ($c eq 'a') {
	$dx = -1;
    } elsif ($c eq 'd') {
	$dx = 1;
    }
    return ($dx, $dy);
}

sub update($dx, $dy, $headx, $heady, $length, $body, $apple) {
    return 0 if ($dx == $dy);
    my $pt = "$$headx $$heady";
    $$headx += $dx;
    $$heady += $dy;
    my $prev_pt = $$body[$#$body];
    #return 0 if ("$$headx $$heady" eq $prev_pt);
    # should prevent user from moving backwards
    if (collision($$headx, $$heady, $body)) {
	say "\t\tACK! GAME OVER\n";
	return 1;
    }
    push @$body, $pt;
    
    for my $i (0 .. $#$apple) {
	if ($pt eq $$apple[$i]) {
	    $$length++;
	    splice @$apple, $i, 1;
	    last;
	}
    }
    shift @$body if (scalar @$body > $$length);
    return 0;
}

sub collision($i, $j, $b) {
    my @body = @$b;
    return 1 if ($j == 0 || $j == $HEIGHT || $i == 0 || $i == $WIDTH);
    my $pt = "$i $j";
    if (grep {$pt eq $_} @body) {
	return 1;
    }
    return 0;
}

sub generate_apple() {
    my $x = 1 + int(($WIDTH - 1)*rand);
    my $y = 1 + int(($HEIGHT - 1)*rand);
    return "$x $y";
}


while (1) {
    say "Use wasd to move";
    my ($headx, $heady) = ($WIDTH/2, $HEIGHT/2);
    my @body = ();
    my $length = 1;
    my $N = 3 + int 10*rand;
    my @apple = map {generate_apple()} (1 .. $N);
    while (1) {
	last if (update(input(), \$headx, \$heady, \$length, \@body, \@apple));
	draw($headx, $heady, \@body, \@apple);
    }
    say "Play again? (y/n) ";
    my $c = ReadKey(0);
    last unless ($c eq 'y' || $c eq 'Y');
}
ReadMode('restore');
