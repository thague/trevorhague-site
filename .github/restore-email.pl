#!/usr/bin/perl
# The network in front of the source scrambles every email address on a page it hands out and leaves a link to
# a decoder file of its own, which this site does not have. This puts the plain addresses back.
# Usage: perl .github/restore-email.pl page.html   (rewrites the file in place)
use strict;
use warnings;

sub plain {
    my @b = map { hex } $_[0] =~ /../g;
    my $key = shift @b;
    my $s = join '', map { chr($_ ^ $key) } @b;
    $s =~ s/&/&amp;/g; $s =~ s/"/&quot;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g;
    return $s;
}

my $file = shift or die "Which file?\n";
open my $in, '<:raw', $file or die "Cannot read the page.\n";
local $/; my $html = <$in>; close $in;

$html =~ s{href="/cdn-cgi/l/email-protection#([0-9a-f]+)"}{'href="mailto:' . plain($1) . '"'}ge;
$html =~ s{<(span|a)\b[^>]*data-cfemail="([0-9a-f]+)"[^>]*>.*?</\1>}{plain($2)}ges;
$html =~ s{<script[^>]*email-decode\.min\.js[^>]*>\s*</script>}{}g;

open my $out, '>:raw', $file or die "Cannot write the page.\n";
print $out $html; close $out;
