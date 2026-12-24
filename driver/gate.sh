#!/bin/sh
# EDAFAB 一令门(bitbang3 家法形): 双目标 check+test+REGEN+红脸。
set -e
cd "$(dirname "$0")/.."
moon check --no-mbti --target native
moon check --no-mbti --target wasm
moon test
moon run . -- plan examples/pinplan-A.csv 2>/tmp/edafab-stderr.txt > /tmp/edafab-plan.json
grep -q "^EDAFAB-PLAN: PASS" /tmp/edafab-stderr.txt
cmp -s /tmp/edafab-plan.json workflow/examples.plan.json
printf "pin,name,function,net,note\n1,PA08,,J1-12,\n2,PA09,,PA09,\n44,VANA,,,\n" > /tmp/edafab-bad.csv
if moon run . -- plan /tmp/edafab-bad.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (红脸未红)"; exit 1
fi
echo "EDAFAB-GATE: PASS"
