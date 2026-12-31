#!/usr/bin/perl
# GH#56: a scalar tempfile(UNLINK => 1) released its name as soon as it was
# made, but left the name registered for removal at exit, so the exit handler
# unlinked whatever file was at that name by then.
#
# The issue's reproducer is the shape of this: one process makes a scalar
# tempfile and never learns its name, another makes a file at that name, and
# the first process's exit is what used to remove the second's.  Both seed
# their randomness the same way, so that the second process lands on the
# name the first released.
#
# This needs two processes, so it forks, as t/fork.t does.  Note that fork
# loses the test count, so as there does, the plan is printed by hand.

use strict;
use warnings;

BEGIN {
  require Config;
  my $can_fork = $Config::Config{d_fork}
    || (($^O eq 'MSWin32' || $^O eq 'NetWare')
        and $Config::Config{useithreads}
        and $Config::Config{ccflags} =~ /-DPERL_IMPLICIT_SYS/);
  if ($can_fork && !(($^O eq 'MSWin32') && $Devel::Cover::VERSION)) {
    print "1..5\n";
  }
  else {
    if (($^O eq 'MSWin32') && $Devel::Cover::VERSION) {
      print "1..0 # Skip Devel::Cover coverage testing is incompatible with fork under 'MSWin32'\n";
    }
    else {
      print "1..0 # Skip No fork available\n";
    }
    exit;
  }
}

use File::Temp qw(tempdir tempfile);
use IO::Handle;

# Local ok, as t/fork.t's, because fork loses the count.
my $count = 0;
sub myok {
  my ($test, $message) = @_;
  ++$count;
  print $test ? "ok $count - $message\n" : "not ok $count - $message\n";
  return $test;
}

# A private directory, so that a file made here is one of ours to look for.
my $directory = tempdir(CLEANUP => 1);

pipe(my $ready_reader, my $ready_writer) or die "pipe: $!";
pipe(my $release_reader, my $release_writer) or die "pipe: $!";

my $pid = fork;
die "fork: $!" unless defined $pid;

if (!$pid) {
  # The process that holds a tempfile and never learns its name, and then
  # exits with the handlers that remove what it registered.
  close $ready_reader;
  close $release_writer;
  $ready_writer->autoflush(1);

  srand(123);
  my $held = tempfile(UNLINK => 1, DIR => $directory);

  print {$ready_writer} "ready\n";
  my $released = <$release_reader>;
  close $release_writer;

  close $held;
  CORE::exit(0);
}

close $ready_writer;
close $release_reader;
my $ready = <$ready_reader>;
$ready = '' unless defined $ready;
chomp $ready;
myok( $ready eq 'ready', "the process holding a tempfile has made one" );

# And the one that takes the name that was released.
srand(123);
my ($taken_fh, $taken) = tempfile(UNLINK => 1, DIR => $directory);
print {$taken_fh} "data from the second process\n";
$taken_fh->flush;

myok( -e $taken, "the name taken is there before the other exits" );

print {$release_writer} "exit\n";
close $release_writer;

waitpid($pid, 0) == $pid or BAIL_OUT("waitpid: $!");
myok( $? == 0, "the other process exited successfully" );

# The name is still the second process's, and reads what was written to it.
myok( -e $taken, "the name survives the other process's exit" );

if (open my $reread, '<', $taken) {
  my $line = <$reread>;
  $line = '' unless defined $line;
  chomp $line;
  myok( $line eq 'data from the second process',
        "and it reads the file written to it" );
  close $reread;
}
else {
  ++$count;
  print "not ok $count - the name could not be reopened: $!\n";
}
