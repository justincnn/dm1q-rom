#!/bin/bash
# dm1q EvoX release helper - verify + rename + sha256 the build output
# Usage: bash release.sh [workdir]
set -e
WORKDIR="${1:-$HOME/evox-dm1q}"
OUT="$WORKDIR/out/target/product/dm1q"

cd "$OUT"
ZIP=$(ls -t EvolutionX-*.zip 2>/dev/null | head -1)
[ -z "$ZIP" ] && { echo "no EvolutionX zip found in $OUT"; exit 1; }

echo "=== artifact ==="
ls -la "$ZIP"
sha256sum "$ZIP" | tee "$ZIP.sha256"

# sanity: size should be ~2GB for a full build
SZ=$(stat -c%s "$ZIP")
[ "$SZ" -lt 1000000000 ] && echo "WARNING: zip smaller than 1GB - build may be incomplete"

echo "=== flash notes (国行 S9110) ==="
echo "1. Odin 回最后一个 One UI 8.5 国行固件 (S9110ZCS8FZJ1)"
echo "2.刷 EvoX recovery -> Format Data -> adb sideload $ZIP"
echo "3. VoLTE 验证: *#*#4636#*#* -> IMS 注册状态; 4G能打/5G只能上网 = IMS未注册"
