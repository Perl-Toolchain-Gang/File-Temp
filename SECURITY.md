# Security Policy

## Reporting a Vulnerability

File::Temp is a dual-life module that ships both as a CPAN distribution and as
part of the Perl core.

**Please do not report security vulnerabilities through public GitHub issues.**

### Option 1: GitHub Private Vulnerability Reporting (preferred)

You can report security vulnerabilities privately via GitHub:

https://github.com/Perl-Toolchain-Gang/File-Temp/security/advisories/new

This allows maintainers to work on a fix before public disclosure.

### Option 2: Perl Security Team

Because File::Temp is a dual-life core module, security issues may also affect
the Perl interpreter itself. You can report to the Perl security team at:

  perlsec@perl.org (PGP key available at https://www.perl.org/news/2022/01/perl-security-contact.html)

See also: https://perldoc.perl.org/perlsec

## Supported Versions

We aim to fix security issues in the latest CPAN release. Fixes for older
versions are made on a best-effort basis. The Perl core maintainers handle
security issues for versions bundled with older Perl releases.

## Disclosure Policy

We follow coordinated disclosure. Once a fix is available and released, the
vulnerability will be publicly disclosed via a GitHub Security Advisory.
