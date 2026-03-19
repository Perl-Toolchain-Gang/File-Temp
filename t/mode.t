#!/usr/local/bin/perl -w
# Test for File::Temp - MODE option for controlling file open mode

use strict;
use Test::More tests => 8;
use Fcntl qw/ O_RDWR O_WRONLY /;

use File::Temp qw/ tempfile /;

# Default mode is O_RDWR - should be readable and writable
{
    my ($fh, $filename) = tempfile( UNLINK => 1 );
    ok( -f $filename, "tempfile with default mode created" );

    ok( print($fh "hello"), "write to default (O_RDWR) tempfile" );

    seek($fh, 0, 0);
    my $line = <$fh>;
    is( $line, "hello", "read back from default (O_RDWR) tempfile" );
}

# O_RDWR mode explicitly - same behaviour as default
{
    my ($fh, $filename) = tempfile( UNLINK => 1, MODE => O_RDWR );
    ok( -f $filename, "tempfile with explicit O_RDWR mode created" );
    ok( print($fh "world"), "write to explicit O_RDWR tempfile" );
}

# O_WRONLY mode - file should be opened write-only
{
    my ($fh, $filename) = tempfile( UNLINK => 1, MODE => O_WRONLY );
    ok( -f $filename, "tempfile with O_WRONLY mode created" );

    ok( print($fh "write-only"), "write to O_WRONLY tempfile" );

  SKIP: {
      skip "sysread on O_WRONLY not reliably testable on $^O", 1
          if $^O eq 'MSWin32' or $^O eq 'VMS';

      my $buf;
      my $ret = sysread($fh, $buf, 10);
      ok( !defined($ret), "sysread on O_WRONLY filehandle fails as expected" );
    }
}
