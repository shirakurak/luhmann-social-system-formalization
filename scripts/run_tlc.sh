#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

cd "$ROOT/specs"

java -XX:+UseParallelGC -cp "$ROOT/tools/tla2tools.jar" tlc2.TLC \
  -workers auto \
  -config luhmann_core.cfg \
  luhmann_core
