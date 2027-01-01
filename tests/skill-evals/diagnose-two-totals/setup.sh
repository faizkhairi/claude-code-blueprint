#!/bin/bash
# Copies the sample project into the empty workspace of each run.
set -eu
cp -R "$(cd "$(dirname "$0")" && pwd)/project" .
