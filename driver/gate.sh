#!/bin/sh
# EDAFAB 一令门(bitbang3 家法形): 双目标 check+test+REGEN+红脸+e2e。
set -e
cd "$(dirname "$0")/.."
moon check --no-mbti --target native
moon check --no-mbti --target wasm
moon test
# plan: 金样本绿+REGEN≡DISK+红脸
moon run . -- plan examples/pinplan-A.csv 2>/tmp/edafab-stderr.txt > /tmp/edafab-plan.json
grep -q "^EDAFAB-PLAN: PASS" /tmp/edafab-stderr.txt
cmp -s /tmp/edafab-plan.json workflow/examples.plan.json
printf "pin,name,function,net,note\n1,PA08,,J1-12,\n2,PA09,,PA09,\n44,VANA,,,\n" > /tmp/edafab-bad.csv
if moon run . -- plan /tmp/edafab-bad.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (plan 红脸未红)"; exit 1
fi
# audit: 金样本四查绿+REGEN≡DISK
moon run . -- audit examples/netlist-A.protel2 --pinplan examples/pinplan-A.csv 2>/tmp/edafab-audit-stderr.txt > /tmp/edafab-audit.json
grep -q "^EDAFAB-AUDIT: PASS" /tmp/edafab-audit-stderr.txt
cmp -s /tmp/edafab-audit.json workflow/examples.audit.json
# audit 红脸 1: U1-28 删行(针位断线)——四查须咬
sed '/^U1-28 /d' examples/netlist-A.protel2 > /tmp/edafab-drift-u1.protel2
if moon run . -- audit /tmp/edafab-drift-u1.protel2 --pinplan examples/pinplan-A.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (audit 断线红脸未红)"; exit 1
fi
# audit 红脸 2: $3N 自动散网残留——③查须咬
{ printf '(\n$3N99\nU1-6 HPM5361ICF1_C49451870-VSS Passive \nU1-13 HPM5361ICF1_C49451870-VSS Passive \n)\n'; cat examples/netlist-A.protel2; } > /tmp/edafab-drift-3n.protel2
if moon run . -- audit /tmp/edafab-drift-3n.protel2 --pinplan examples/pinplan-A.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (audit \$3N 红脸未红)"; exit 1
fi
# netdiff: 自拍零差异绿+REGEN≡DISK; 对漂移件红脸
moon run . -- netdiff examples/netlist-A.protel2 examples/netlist-A.protel2 2>/tmp/edafab-diff-stderr.txt > /tmp/edafab-diff.json
grep -q "^EDAFAB-NETDIFF: PASS" /tmp/edafab-diff-stderr.txt
cmp -s /tmp/edafab-diff.json workflow/examples.netdiff.json
if moon run . -- netdiff examples/netlist-A.protel2 /tmp/edafab-drift-u1.protel2 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (netdiff 红脸未红)"; exit 1
fi
# scaffold: 金工程绿+REGEN≡DISK; 空名红脸
moon run . -- scaffold hpm5361-core 2>/tmp/edafab-scaf-stderr.txt > /tmp/edafab-scaf.json
grep -q "^EDAFAB-SCAFFOLD: PASS" /tmp/edafab-scaf-stderr.txt
cmp -s /tmp/edafab-scaf.json workflow/examples.scaffold.json
if moon run . -- scaffold "" 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (scaffold 红脸未红)"; exit 1
fi
# e2e: native 件+moonrun wasm 双运行时产物字节对拍
driver/e2e.sh
echo "EDAFAB-GATE: PASS"
