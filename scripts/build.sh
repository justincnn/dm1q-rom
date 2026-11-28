#!/bin/bash
# dm1q Evolution X build script - EvoX 11.x (A16)
# Usage: bash build.sh [workdir]   (default: $HOME/evox-dm1q)
# Env options:
#   WITH_GMS=true|false     (default true - EvoX ships GApps; false = vanilla)
#   BUILD_TYPE=userdebug    (default; user for release-like, eng for testing)
set -e

WORKDIR="${1:-$HOME/evox-dm1q}"
cd "$WORKDIR"
source build/envsetup.sh

export WITH_GMS="${WITH_GMS:-true}"
BUILD_TYPE="${BUILD_TYPE:-userdebug}"

# ccache (optional but recommended)
export USE_CCACHE=1
export CCACHE_DIR="${CCACHE_DIR:-$WORKDIR/.ccache}"
ccache -M 50G 2>/dev/null || true

lunch "lineage_dm1q-$BUILD_TYPE"
m evolution

OUT=out/target/product/dm1q
echo "=== build done ==="
ls -la $OUT/EvolutionX-*.zip 2>/dev/null || ls -la $OUT/*.zip
sha256sum $OUT/EvolutionX-*.zip 2>/dev/null || true
