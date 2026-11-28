#!/bin/bash
# dm1q Evolution X sync script - EvoX 11.x (Android 16, LOS 23.2 base) for Galaxy S23 (dm1q)
# Usage: bash sync.sh [workdir]   (default: $HOME/evox-dm1q)
set -e

WORKDIR="${1:-$HOME/evox-dm1q}"
BRANCH_MANIFEST="https://github.com/Evolution-X/manifest.git"
BRANCH_NAME="bka"           # EvoX 11.x = Android 16 (LOS 23.2 base)
LOCAL_MANIFEST_URL="https://raw.githubusercontent.com/justincnn/dm1q-rom/local-manifest/evox-cnb.xml"

mkdir -p "$WORKDIR" && cd "$WORKDIR"

# deps check
for t in repo git curl python3; do command -v $t >/dev/null || { echo "missing: $t"; exit 1; }; done

git config --global user.name  "${BUILD_USER:-justincnn}"
git config --global user.email "${BUILD_EMAIL:-justincnn@users.noreply.github.com}"

if [ ! -d .repo/manifests ]; then
  repo init -u "$BRANCH_MANIFEST" -b "$BRANCH_NAME" --git-lfs --depth=1
fi

mkdir -p .repo/local_manifests
curl -fsSL "$LOCAL_MANIFEST_URL" -o .repo/local_manifests/dm1q.xml
echo "=== local manifest ==="
cat .repo/local_manifests/dm1q.xml

# sync (partial clone, no tags)
repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags --force-sync

echo "=== sync done: $WORKDIR ==="
ls device/samsung/ vendor/samsung/ kernel/samsung/ 2>/dev/null
