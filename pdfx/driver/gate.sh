#!/bin/sh
# PDFX-GATE(m6, 门分家——根 gate.sh 快门不动): 双目标 check+罐+
# fixture REGEN 三件差分(words.json/ds.md/pinout.csv)+红脸(坏 PDF/
# 截断流)+e2e 双运行时(native vs moonrun wasm 同字节)。
# 真册(5361.pdf)不入仓——真册对勘=本地命令(m2 --ref 勘定仪)。
set -e
cd "$(dirname "$0")/../.."
moon check --no-mbti --target native pdfx
moon check --no-mbti --target wasm pdfx
moon test pdfx
# fixture REGEN 三件差分(REGEN≡DISK)
F=pdfx/workflow/fixture.pdf
moon run pdfx -- "$F" > /tmp/pdfx-regen-words.json 2>/dev/null
cmp -s /tmp/pdfx-regen-words.json pdfx/workflow/golden-fixture-words.json
moon run pdfx -- "$F" --md > /tmp/pdfx-regen.md 2>/dev/null
cmp -s /tmp/pdfx-regen.md pdfx/workflow/golden-fixture.md
moon run pdfx -- "$F" --pinout > /tmp/pdfx-regen.csv 2>/dev/null
cmp -s /tmp/pdfx-regen.csv pdfx/workflow/golden-fixture-pinout.csv
# 红脸 1: 坏 PDF 必咬(读红=1)
printf 'not a pdf at all just garbage' > /tmp/pdfx-bad.pdf
if moon run pdfx -- /tmp/pdfx-bad.pdf > /dev/null 2>/dev/null; then
  echo "PDFX-GATE: FAIL (坏 PDF 红脸未红)"; exit 1
fi
# 红脸 2: 截断流必咬
head -c 500 "$F" > /tmp/pdfx-trunc.pdf
if moon run pdfx -- /tmp/pdfx-trunc.pdf > /dev/null 2>/dev/null; then
  echo "PDFX-GATE: FAIL (截断流红脸未红)"; exit 1
fi
# e2e: native vs moonrun wasm 双运行时同字节(md 面)
moon build --target wasm pdfx >/dev/null 2>&1
W=_build/wasm/debug/build/pdfx/pdfx.wasm
if [ ! -f "$W" ]; then
  echo "PDFX-GATE: FAIL (wasm 主件缺席: $W)"; exit 1
fi
moon run pdfx -- "$F" --md > /tmp/pdfx-e2e-native.md 2>/dev/null
moonrun "$W" -- "$F" --md > /tmp/pdfx-e2e-wasm.md 2>/dev/null
if ! cmp -s /tmp/pdfx-e2e-native.md /tmp/pdfx-e2e-wasm.md; then
  echo "PDFX-GATE: FAIL (e2e 双运行时产物漂移)"; exit 1
fi
echo "PDFX-GATE: PASS"
