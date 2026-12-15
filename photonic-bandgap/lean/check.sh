#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

# The cache is optional. See README.md for the first-time setup.
lake build
lake env lean -DwarningAsError=true Audit.lean
