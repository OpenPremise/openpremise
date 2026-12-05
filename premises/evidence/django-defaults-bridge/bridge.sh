#!/bin/sh
# The bridge print: for each release in WANT.txt (version, wheel url, wheel sha256, sdist url,
# sdist sha256, from the public registry), fetch both archives, check each against its published sha256, and print the
# sha256 of django/conf/global_settings.py and django/conf/__init__.py as each stands in the wheel and in the source
# archive, EQUAL or DIFFER. Shell tools only (curl, shasum, unzip -p, tar -xO); nothing of either archive is run.
# Each archive is removed after its read.
set -eu
: > BRIDGE-PRINT.txt
echo "release file wheel_sha256 sdist_sha256 equal | wheel_archive_sha256 sdist_archive_sha256" >> BRIDGE-PRINT.txt
mkdir -p arch
while read v wurl wsum surl ssum; do
  wf=arch/$(basename "$wurl"); sf=arch/$(basename "$surl")
  curl -s -m 180 -o "$wf" "$wurl"; curl -s -m 180 -o "$sf" "$surl"
  [ "$(shasum -a 256 "$wf" | cut -d' ' -f1)" = "$wsum" ] || echo "WHEEL-SUM-MISMATCH $v" >> BRIDGE-PRINT.txt
  [ "$(shasum -a 256 "$sf" | cut -d' ' -f1)" = "$ssum" ] || echo "SDIST-SUM-MISMATCH $v" >> BRIDGE-PRINT.txt
  for f in django/conf/global_settings.py django/conf/__init__.py; do
    a=$(unzip -p "$wf" "$f" | shasum -a 256 | cut -d' ' -f1)
    sp=$(tar -tzf "$sf" | grep -E "^[^/]+/$f\$" | head -1)
    b=$(tar -xOzf "$sf" "$sp" | shasum -a 256 | cut -d' ' -f1)
    e=$([ "$a" = "$b" ] && echo EQUAL || echo DIFFER)
    echo "$v $f $a $b $e | $wsum $ssum" >> BRIDGE-PRINT.txt
  done
  rm -f "$wf" "$sf"
done < WANT.txt
