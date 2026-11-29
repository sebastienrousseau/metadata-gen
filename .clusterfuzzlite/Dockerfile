# SPDX-FileCopyrightText: 2024 - 2026 metadata-gen contributors
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# ClusterFuzzLite build image (#52). The build context is the
# repository root; build.sh builds every cargo-fuzz target.
FROM gcr.io/oss-fuzz-base/base-builder-rust:v1@sha256:b151284342b98f862087b1194de5d2cd9971cb2885d3cec8e58d8e1c51d5c29f
COPY . $SRC/metadata-gen
WORKDIR $SRC/metadata-gen
COPY .clusterfuzzlite/build.sh $SRC/
