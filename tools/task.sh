#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
suite=${OSS_CAD_ROOT:-"$HOME/tools/oss-cad-suite"}
if [ ! -r "$suite/environment" ]; then echo "Set OSS_CAD_ROOT to the extracted Linux suite" >&2; exit 2; fi
source "$suite/environment"
exec python3 lab.py "$@"
