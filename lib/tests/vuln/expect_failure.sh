#!/usr/bin/env bash
# Runs a command and succeeds only if it exits with status 1 (policy violations).
set -u
out="$("$@" 2>&1)"
rc=$?
printf '%s\n' "$out"
[ "$rc" -eq 1 ] || { echo "expected exit status 1, got $rc" >&2; exit 1; }
