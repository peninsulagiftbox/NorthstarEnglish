#!/bin/sh
# Recompute SHA-256 for every file listed in the bundle manifest.
# Usage: sh verify_evidence_bundle.sh <bundle-dir>
set -eu
dir="${1:-.}"
grep -v '^#' "$dir/qa/phase10d2/evidence/filelist-sha256.txt" | while IFS= read -r line; do
  expected=${line%%  *}
  path=${line#*  }
  actual=$(shasum -a 256 "$dir/$path" | cut -d' ' -f1)
  if [ "$actual" = "$expected" ]; then
    echo "OK  $path"
  else
    echo "FAIL $path (expected $expected, got $actual)"
    exit 1
  fi
done
echo "ALL VERIFIED"
