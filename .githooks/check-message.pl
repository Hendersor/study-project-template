#!/usr/bin/env perl
# Checks commit messages and PR text.
# Usage: check-message.pl [--conventional] [--strip-comments] file...
#   --conventional    the first non-empty line must follow Conventional Commits
#   --strip-comments  ignore lines starting with # (git commit message comments)
use strict;
use warnings;

binmode STDERR, ':encoding(UTF-8)';

my $conventional   = 0;
my $strip_comments = 0;
my @files;

for my $arg (@ARGV) {
    if    ($arg eq '--conventional')   { $conventional = 1 }
    elsif ($arg eq '--strip-comments') { $strip_comments = 1 }
    else                               { push @files, $arg }
}

my $errors = 0;

for my $file (@files) {
    open my $fh, '<:encoding(UTF-8)', $file or die "Cannot open $file: $!\n";
    my @lines = <$fh>;
    close $fh;

    @lines = grep { !/^#/ } @lines if $strip_comments;
    my $text = join '', @lines;

    (my $without_filenames = $text) =~ s/CLAUDE\.md//gi;

    if ($text =~ /[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}\x{2B00}-\x{2BFF}\x{FE0F}]/) {
        print STDERR "Rejected: emojis are not allowed.\n";
        $errors++;
    }

    if ($without_filenames =~ /co-authored-by|\bclaude\b|anthropic/i) {
        print STDERR "Rejected: no Co-Authored-By trailers and no mentions of Claude or Anthropic.\n";
        $errors++;
    }

    if ($conventional) {
        my ($subject) = grep { /\S/ } @lines;
        $subject = '' unless defined $subject;
        chomp $subject;
        unless ($subject =~ /^Merge /
            || $subject =~ /^(feat|fix|test|refactor|style|docs|chore|ci|build|perf|revert)(\([\w.\-]+\))?!?: \S/) {
            print STDERR "Rejected: \"$subject\" does not follow Conventional Commits (type: description).\n";
            $errors++;
        }
    }
}

exit($errors ? 1 : 0);
