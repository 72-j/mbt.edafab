#!/bin/sh
# EDAFAB 一令门(bitbang3 家法形): 双目标 check+test+REGEN+红脸+e2e。
set -e
cd "$(dirname "$0")/.."
moon check --no-mbti --target native
moon check --no-mbti --target wasm
moon test
# plan: 金样本绿+逐脚对账(--pinout)+REGEN≡DISK+红脸两例
moon run . -- plan boards/A/pinplan.csv --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv 2>/tmp/edafab-stderr.txt > /tmp/edafab-plan.json
grep -q "^EDAFAB-PLAN: PASS" /tmp/edafab-stderr.txt
cmp -s /tmp/edafab-plan.json workflow/examples.plan.json
printf "pin,name,function,net,note\n1,PA08,,J1-12,\n2,PA09,,PA09,\n44,VANA,,,\n" > /tmp/edafab-bad.csv
if moon run . -- plan /tmp/edafab-bad.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (plan 红脸未红)"; exit 1
fi
# plan 红脸 2: pinout 名面漂移(VSS→VSSX)——逐脚对账必咬
sed 's/,VSS,ground/,VSSX,ground/' chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv > /tmp/edafab-drift-pinout.csv
if moon run . -- plan boards/A/pinplan.csv --pinout /tmp/edafab-drift-pinout.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (plan pinout 红脸未红)"; exit 1
fi
# wish: 金样本三门绿+覆盖查(--board)+REGEN≡DISK+红脸(重复 id)
moon run . -- wish boards/A/wish-A.md --pinplan boards/A/pinplan.csv --board boards/A/board.toml 2>/tmp/edafab-wish-stderr.txt > /tmp/edafab-wish.json
grep -q "^EDAFAB-WISH: PASS" /tmp/edafab-wish-stderr.txt
cmp -s /tmp/edafab-wish.json workflow/examples.wish.json
sed '0,/| W-06 |/s//| W-05 |/' boards/A/wish-A.md > /tmp/edafab-wish-dup.md
if moon run . -- wish /tmp/edafab-wish-dup.md 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (wish 红脸未红)"; exit 1
fi
# wish --status: 状态图 REGEN≡DISK+解析红脸(坏形行——status 面复用解析 Err 面)
moon run . -- wish boards/A/wish-A.md --status 2>/tmp/edafab-ws-stderr.txt > /tmp/edafab-wish-status.txt
grep -q "^EDAFAB-WISH-STATUS: PASS 节=2 愿=15 当前=生@1 口语=0/0" /tmp/edafab-ws-stderr.txt
cmp -s /tmp/edafab-wish-status.txt workflow/examples.wish-status.txt
printf '## 生@1 —— 坏形

| W-01 | 只有两列 |
' > /tmp/edafab-wish-bad.md
if moon run . -- wish /tmp/edafab-wish-bad.md --status 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (wish --status 解析红脸未红)"; exit 1
fi
# wish-draft: DS 腿草案 REGEN≡DISK(建议器: 红脸=read 面, 语义红脸候 --ai 让位留痕)
moon run . -- wish-draft --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv --netlist boards/A/netlist.protel2 2>/tmp/edafab-wd-stderr.txt > /tmp/edafab-wish-draft.md
grep -q "^EDAFAB-WISH-DRAFT: rows=" /tmp/edafab-wd-stderr.txt
cmp -s /tmp/edafab-wish-draft.md workflow/examples.wish-draft.md
if moon run . -- wish-draft --pinout /tmp/edafab-absent-xyz.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (wish-draft read 红脸未红)"; exit 1
fi
# wish-fill: 回灌面 REGEN≡DISK(金样本 no-op)+红脸(MD 手编行=漂移 FAIL)+delta 面(TOML 新行→生@N 节)
moon run . -- wish-fill --board boards/A/board.toml --wish boards/A/wish-A.md 2>/tmp/edafab-wf-stderr.txt > /tmp/edafab-wish-fill.md
grep -q "^EDAFAB-WISH-FILL: PASS 模式=no-op" /tmp/edafab-wf-stderr.txt
cmp -s /tmp/edafab-wish-fill.md workflow/examples.wish-fill.md
cp boards/A/wish-A.md /tmp/edafab-wish-drift.md
sed -i '/^| W-15 |/a\ | W-99 | X | Y | z | 结构化 | 手编红脸 |' /tmp/edafab-wish-drift.md
if moon run . -- wish-fill --board boards/A/board.toml --wish /tmp/edafab-wish-drift.md 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (wish-fill 漂移红脸未红)"; exit 1
fi
cp boards/A/board.toml /tmp/edafab-board-delta.toml
printf '\n[[wish.rows]]\nid = "W-99"\ncategory = "Pin Assignment"\nattr = "CAN"\nvalue = "CAN 收发候拍"\nkind = "口头"\nsource = "wish-fill delta 演练"\n' >> /tmp/edafab-board-delta.toml
moon run . -- wish-fill --board /tmp/edafab-board-delta.toml --wish boards/A/wish-A.md 2>/tmp/edafab-wf2-stderr.txt > /tmp/edafab-wf2.md
grep -q "^EDAFAB-WISH-FILL: PASS 模式=delta" /tmp/edafab-wf2-stderr.txt
grep -q "## 生@2" /tmp/edafab-wf2.md
grep -q "W-99" /tmp/edafab-wf2.md
# audit: 金样本四查绿+REGEN≡DISK
moon run . -- audit boards/A/netlist.protel2 --pinplan boards/A/pinplan.csv 2>/tmp/edafab-audit-stderr.txt > /tmp/edafab-audit.json
grep -q "^EDAFAB-AUDIT: PASS" /tmp/edafab-audit-stderr.txt
cmp -s /tmp/edafab-audit.json workflow/examples.audit.json
# audit 红脸 1: U1-28 删行(针位断线)——四查须咬
sed '/^U1-28 /d' boards/A/netlist.protel2 > /tmp/edafab-drift-u1.protel2
if moon run . -- audit /tmp/edafab-drift-u1.protel2 --pinplan boards/A/pinplan.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (audit 断线红脸未红)"; exit 1
fi
# audit 红脸 2: $3N 自动散网残留——③查须咬
{ printf '(\n$3N99\nU1-6 HPM5361ICF1_C49451870-VSS Passive \nU1-13 HPM5361ICF1_C49451870-VSS Passive \n)\n'; cat boards/A/netlist.protel2; } > /tmp/edafab-drift-3n.protel2
if moon run . -- audit /tmp/edafab-drift-3n.protel2 --pinplan boards/A/pinplan.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (audit \$3N 红脸未红)"; exit 1
fi
# netdiff: 自拍零差异绿+REGEN≡DISK; 对漂移件红脸
moon run . -- netdiff boards/A/netlist.protel2 boards/A/netlist.protel2 2>/tmp/edafab-diff-stderr.txt > /tmp/edafab-diff.json
grep -q "^EDAFAB-NETDIFF: PASS" /tmp/edafab-diff-stderr.txt
cmp -s /tmp/edafab-diff.json workflow/examples.netdiff.json
if moon run . -- netdiff boards/A/netlist.protel2 /tmp/edafab-drift-u1.protel2 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (netdiff 红脸未红)"; exit 1
fi
# scaffold: 金工程绿+REGEN≡DISK; 空名红脸
moon run . -- scaffold hpm5361-core 2>/tmp/edafab-scaf-stderr.txt > /tmp/edafab-scaf.json
grep -q "^EDAFAB-SCAFFOLD: PASS" /tmp/edafab-scaf-stderr.txt
cmp -s /tmp/edafab-scaf.json workflow/examples.scaffold.json
if moon run . -- scaffold "" 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (scaffold 红脸未红)"; exit 1
fi
# bom: devices→BOM 派生件 CSV REGEN≡DISK+红脸(bom 值违章)
moon run . -- bom workflow/examples.devices.toml 2>/tmp/edafab-bom-stderr.txt > /tmp/edafab-bom.csv
grep -q "^EDAFAB-BOM: PASS bom=54" /tmp/edafab-bom-stderr.txt
cmp -s /tmp/edafab-bom.csv workflow/examples.bom.csv
sed 's/bom = "yes"/bom = "y"/' workflow/examples.devices.toml > /tmp/edafab-dev-bad.toml
if moon run . -- bom /tmp/edafab-dev-bad.toml 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (bom 违章红脸未红)"; exit 1
fi
# devices: 金样本头节记录→devices.toml REGEN≡DISK+红脸(placement 缺件)
moon run . -- devices boards/A/netlist.protel2 --placement boards/A/live/placement_state-live.csv 2>/tmp/edafab-dv-stderr.txt > /tmp/edafab-devices.toml
grep -q "^EDAFAB-DEVICES: PASS devices=54 placement=54 pages=4" /tmp/edafab-dv-stderr.txt
cmp -s /tmp/edafab-devices.toml workflow/examples.devices.toml
head -10 boards/A/live/placement_state-live.csv > /tmp/edafab-live-short.csv
if moon run . -- devices boards/A/netlist.protel2 --placement /tmp/edafab-live-short.csv 2>/dev/null >/dev/null; then
  echo "EDAFAB-GATE: FAIL (devices placement 缺件红脸未红)"; exit 1
fi
# e2e: native 件+moonrun wasm 双运行时产物字节对拍
driver/e2e.sh
echo "EDAFAB-GATE: PASS"
