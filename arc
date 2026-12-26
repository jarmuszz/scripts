#!/usr/bin/env raku

constant ARC_STAT_FILE = "/proc/spl/kstat/zfs/arcstats";

grammar Arc {
  token TOP { <name> \s+ \d+ \s+ <data> }
  token name { \w+ }
  token data { \d+ }
}

my %stats;
for ARC_STAT_FILE.IO.lines.skip(2) -> $line {
  my $parsed = Arc.parse: $line;
  %stats.push: $parsed<name> => $parsed<data>;
}

multi MAIN(
  Bool :a($all) = False #= Display all properties
) {
  if $all {
    for %stats.kv -> $k, $v {
      say $k ~ ":\t " ~ $v;
    }
  } else {
    my $hits = %stats<hits>;
    say sprintf("Hit Rate: %.2f%%", ($hits / ($hits + %stats<misses>)) * 100);
    say sprintf("Size: %.2fGiB", %stats<size> / (1024 * 1024 * 1024));
  }
}

multi MAIN(
  Str $name where { %stats{$name}:exists } #= Valid ARC property name
) {
  say $name ~ ": " ~ %stats{$name};
}

