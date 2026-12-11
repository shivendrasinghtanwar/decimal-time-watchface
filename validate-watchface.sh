#!/usr/bin/env bash
# Runs Google's official Watch Face Format (WFF) schema validator
# against this project's watchface.xml.
#
# The jar comes from https://github.com/google/watchface releases
# ("release" tag): wff-validator.jar. It's checked into tools/ here
# rather than fetched on every run, since it's a small, versioned
# release asset, not something this project builds.
set -euo pipefail
cd "$(dirname "$0")"
java -jar tools/wff-validator.jar 4 watchface/src/main/res/raw/watchface.xml
