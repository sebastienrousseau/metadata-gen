#!/bin/bash -eu
# SPDX-FileCopyrightText: 2024 - 2026 metadata-gen contributors
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# ClusterFuzzLite build: every cargo-fuzz target, with a seed corpus
# zipped beside it as <target>_seed_corpus.zip. The seeds are the
# target's committed corpus, its fixed-bug reproducers, and the
# regression and escape fixtures the test suite replays.
cd "$SRC/metadata-gen"
cargo fuzz build -O
release="fuzz/target/x86_64-unknown-linux-gnu/release"
for target in $(cargo fuzz list); do
  cp "$release/$target" "$OUT/"
  seeds=("fuzz/corpus/$target" tests/regression_corpus tests/escape_corpus)
  [ -d "fuzz/regressions/$target" ] && seeds+=("fuzz/regressions/$target")
  find "${seeds[@]}" -type f -exec zip -q -j "$OUT/${target}_seed_corpus.zip" {} +
done
