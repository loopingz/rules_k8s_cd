#!/usr/bin/env bash
# Checks that a pinned vuln_test script disables DB updates and imports the pinned Grype archive.
set -u
script="$1"
rc=0
for want in "--skip-db-update" "--skip-java-db-update" "--offline-scan" "trivy-cache/db" "trivy-cache/java-db" \
  "GRYPE_DB_AUTO_UPDATE=false" "GRYPE_DB_VALIDATE_AGE=false" "db import" "fake.tar.zst"; do
  grep -qF -- "$want" "$script" || { echo "missing '$want' in $script" >&2; rc=1; }
done
[ "$rc" -eq 0 ] || cat "$script"
exit "$rc"
