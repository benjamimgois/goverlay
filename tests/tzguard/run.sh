#!/bin/sh
# Regression test for the bgmod pre-initialization timezone guard.
#
# The Free Pascal runtime parses the system timezone file from the Unix unit's
# initialization section. A file it cannot parse faults the process before the
# program's begin block. The guard unit must run first and replace TZ with a
# safe file. This script proves both halves: with the guard the probe starts,
# without it the same bad TZ aborts the process.
set -eu

root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

bad="$root/tests/logic/fixtures/tz/bad_magic.txt"
if [ ! -f "$bad" ]; then
  echo "tzguard regression: missing fixture $bad" >&2
  exit 1
fi

cat > "$tmp/guarded.pas" <<'EOF'
program guarded;
{$mode objfpc}{$H+}
uses tzguard, SysUtils;
begin
  WriteLn('guarded-start');
end.
EOF

cat > "$tmp/unguarded.pas" <<'EOF'
program unguarded;
{$mode objfpc}{$H+}
uses SysUtils;
begin
  WriteLn('unguarded-start');
end.
EOF

fpc -O2 -Fu"$root" -FU"$tmp" -o"$tmp/guarded" "$tmp/guarded.pas" >/dev/null
fpc -O2 -FU"$tmp" -o"$tmp/unguarded" "$tmp/unguarded.pas" >/dev/null

if ! out="$(TZ=":$bad" "$tmp/guarded" 2>&1)"; then
  echo "tzguard regression: guarded probe failed:" >&2
  echo "$out" >&2
  exit 1
fi
case "$out" in
  *guarded-start*) ;;
  *)
    echo "tzguard regression: guarded probe produced no startup line: $out" >&2
    exit 1
    ;;
esac

rc=0
out="$(TZ=":$bad" "$tmp/unguarded" 2>&1)" || rc=$?
if [ "$rc" -eq 0 ]; then
  echo "tzguard regression: unguarded probe unexpectedly succeeded" >&2
  exit 1
fi

echo "tzguard regression: guarded ok (exit 0), unguarded aborted (exit $rc)"
