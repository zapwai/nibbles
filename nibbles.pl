# David Ferrone, Dec 26, 2026
## Use wasd or arrow keys to move
use v5.38;
use Term::ANSIColor;
use Term::ReadKey;
ReadMode('cbreak');
END { ReadMode('restore'); }
use Time::HiRes qw( time );
my $MOVES = 8;			# movements per second
my $interval = 1 / $MOVES;

my $WIDTH = 80;
my $HEIGHT = 20;

sub draw($headx, $heady, $b, $a) {
    my @body = @$b;
    my @apple = @$a;
    # Clear screen and position top left
    print "\033[2J\033[H";
    for my $j (0 .. $HEIGHT) {
	for my $i (0 .. $WIDTH) {
	    if ($j == 0 || $j == $HEIGHT || $i == 0 || $i == $WIDTH) {
		print "#";
	    } elsif ($headx == $i && $heady == $j) {
		print colored("+", "red");
	    } else {
		my $pt = "$i $j";
		if (grep {$pt eq $_} @body) {
		    print colored("+", "bright_red");
		} elsif (grep {$pt eq $_} @apple) {
		    print colored("*", "green");
		} else {
		    print " ";
		}
	    }
	}
	print "\n";
    }
}

sub input($c, $dx, $dy) {
    my ($two, $three) = ('0', '0');
    if (defined $c) {
	if ($c eq "\e") {
	    $two = ReadKey(0);
	    $three = ReadKey(0);
	}
	if ($c eq 'w' || $three eq 'A') {
	    unless ($dy == 1) { # prevent moving left to right or up to down
		$dy = -1;
		$dx = 0;
	    }
	} elsif ($c eq 's' || $three eq 'B') {
	    unless ($dy == -1) {
		$dy = 1;
		$dx = 0;
	    }
	} elsif ($c eq 'a' || $three eq 'D') {
	    unless ($dx == 1) {
		$dx = -1;
		$dy = 0;
	    }
	} elsif ($c eq 'd' || $three eq 'C') {
	    unless ($dx == -1) {
		$dx = 1;
		$dy = 0;
	    }
	}
    }
    return ($dx, $dy);
}

sub update($dx, $dy, $headx, $heady, $length, $body, $apple) {
    my $pt = "$$headx $$heady";
    push @$body, $pt;
    
    $$headx += $dx;
    $$heady += $dy;

    my $new_pt = "$$headx $$heady";
    for my $i (0 .. $#$apple) {
	if ($new_pt eq $$apple[$i]) {
	    $$length++;
	    splice @$apple, $i, 1;
	    last;
	}
    }
    shift @$body if (scalar @$body > $$length);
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
    my ($headx, $heady) = ($WIDTH/2, $HEIGHT/2);
    my @body = ();
    my $length = 1;
    my $N = 3 + int 10*rand;
    my @apple = map {generate_apple()} (1 .. $N);
    my $last_move = time();
    my ($dx, $dy) = (1, 0);
    my ($next_dx, $next_dy) = ($dx, $dy);
    my $turn_pending = 0;
    while (1) {
	my $now = time();
	my $c = ReadKey(-1);
	if (defined $c && !$turn_pending) {
	    ($next_dx, $next_dy) = input($c, $dx, $dy);
	    $turn_pending = 1 if ($next_dx != $dx || $next_dy != $dy);
	}
	if ($now - $last_move >= $interval) {
	    ($dx, $dy) = ($next_dx, $next_dy);
	    $turn_pending = 0;
	    update($dx, $dy, \$headx, \$heady, \$length, \@body, \@apple);
	    draw($headx, $heady, \@body, \@apple);
	    last if (collision($headx, $heady, \@body));
	    if (0 == @apple) {
		$N = 3 + int 10*rand;
		@apple = map {generate_apple()} (1 .. $N);
	    }
	    $last_move = $now;
	}
    }
    say "Your length was $length!";
    my $ans = 1;
    my $flag = 0;
    while ($ans > 0) {
	unless ($flag) {
	    say "Play again? (y/n) ";
	    $flag = 1;
	}
	my $c = ReadKey(0);
	$ans = -1 if ($c eq 'n' || $c eq 'N');
	$ans = 0 if ($c eq 'y' || $c eq 'Y');
    }
    last if ($ans == -1);
}

