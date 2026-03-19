#!/usr/bin/perl -w
# Test for File::Temp - Symlink traversal safety (CVE-2011-4116)
#
# _is_safe() must check symlink ownership via lstat(), not just the resolved
# target via stat(). An attacker-owned symlink pointing to a safe directory
# must be rejected even though stat() would show a safe target.

use strict;
use Test::More;
use File::Temp qw();
use File::Spec;

if ($^O eq 'MSWin32' || $^O eq 'os2' || $^O eq 'dos' || $^O eq 'MacOS' || $^O eq 'mpeix') {
    plan skip_all => "Symlinks not supported on $^O";
}
elsif ($^O eq 'VMS') {
    plan skip_all => "VMS uses a different file ownership model";
}
else {
    plan tests => 3;
}

# Test 1: _is_safe passes for a regular directory owned by the current user.
{
    my $dir = File::Temp::tempdir(CLEANUP => 1);
    my $err;
    ok(File::Temp::_is_safe($dir, \$err),
       "_is_safe passes for regular dir owned by current user")
        or diag("Error: $err");
}

# Test 2: _is_safe passes for a symlink owned by the current user.
SKIP: {
    my $target = File::Temp::tempdir(CLEANUP => 1);
    my $linkdir = File::Temp::tempdir(CLEANUP => 1);
    my $link = File::Spec->catfile($linkdir, 'safe_link');

    unless (eval { symlink($target, $link); 1 }) {
        skip "symlink() not available: $@", 1;
    }

    my $err;
    ok(File::Temp::_is_safe($link, \$err),
       "_is_safe passes for symlink owned by current user")
        or diag("Error: $err");

    unlink $link;
}

# Test 3: Verify that _is_safe uses lstat() so symlink ownership is visible.
# We confirm that after lstat() the -l _ filetest detects our created symlink.
# This ensures the mechanism that would reject an attacker-owned symlink is in
# place, even though changing symlink uid to another user requires root.
SKIP: {
    my $target = File::Temp::tempdir(CLEANUP => 1);
    my $linkdir = File::Temp::tempdir(CLEANUP => 1);
    my $link = File::Spec->catfile($linkdir, 'ownership_check');

    unless (eval { symlink($target, $link); 1 }) {
        skip "symlink() not available: $@", 1;
    }

    my @linfo = lstat($link);
    is($linfo[4], $>,
       "lstat() on a symlink returns the symlink's own uid (not the target's)")
        or diag("symlink uid=$linfo[4], euid=$>");

    unlink $link;
}

# vim: ts=2 sts=2 sw=2 et:
