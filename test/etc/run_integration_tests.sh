#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

cleanup() {
  "${SCRIPT_DIR}/openldap.sh" stop || true
}
trap cleanup EXIT

"${SCRIPT_DIR}/openldap.sh" start

cd "$REPO_ROOT"
dart test -t integration --run-skipped -j 1 "$@"
