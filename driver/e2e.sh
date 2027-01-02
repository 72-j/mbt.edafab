#!/bin/sh
# EDAFAB e2e 台: native 件 + moonrun wasm 双运行时对拍——八命令
# 产物(stdout)逐字节相等, 判词行绿面四连。
# 工具缺席显形律: moonrun/wasm 产物缺席必须显形报错, 不得静默跳。
set -e
cd "$(dirname "$0")/.."

run_native() {
  moon run . -- "$@" > "/tmp/edafab-e2e-native-$1.json" 2>/dev/null
}

run_wasm() {
  moonrun "$EDAFAB_WASM" -- "$@" > "/tmp/edafab-e2e-wasm-$1.json" 2>/dev/null
}

run_native plan boards/A/pinplan.csv --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv
run_native audit boards/A/netlist.protel2 --pinplan boards/A/pinplan.csv
run_native netdiff boards/A/netlist.protel2 boards/A/netlist.protel2
run_native scaffold hpm5361-core
run_native wish boards/A/wish-A.md --pinplan boards/A/pinplan.csv --board boards/A/board.toml
run_native wish-draft --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv --netlist boards/A/netlist.protel2
run_native wish-fill --board boards/A/board.toml --wish boards/A/wish-A.md
run_native devices boards/A/netlist.protel2 --placement boards/A/live/placement_state-live.csv
run_native bom workflow/examples.devices.toml

moon build --target wasm >/dev/null 2>&1
# 主件路径钉死(moon 产物形: build/<模块名>.wasm)——find 通配会咬中
# test 件(edafab.internal_test.wasm, 空 main=静默假上膛, 首航实证)
EDAFAB_WASM="_build/wasm/debug/build/edafab.wasm"
if [ ! -f "$EDAFAB_WASM" ]; then
  echo "EDAFAB-E2E: FAIL (wasm 主件缺席: $EDAFAB_WASM)"; exit 1
fi

run_wasm plan boards/A/pinplan.csv --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv
run_wasm audit boards/A/netlist.protel2 --pinplan boards/A/pinplan.csv
run_wasm netdiff boards/A/netlist.protel2 boards/A/netlist.protel2
run_wasm scaffold hpm5361-core
run_wasm wish boards/A/wish-A.md --pinplan boards/A/pinplan.csv --board boards/A/board.toml
run_wasm wish-draft --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv --netlist boards/A/netlist.protel2
run_wasm wish-fill --board boards/A/board.toml --wish boards/A/wish-A.md
run_wasm devices boards/A/netlist.protel2 --placement boards/A/live/placement_state-live.csv
run_wasm bom workflow/examples.devices.toml

for c in plan audit netdiff scaffold wish wish-draft wish-fill devices bom; do
  if ! cmp -s "/tmp/edafab-e2e-native-$c.json" "/tmp/edafab-e2e-wasm-$c.json"; then
    echo "EDAFAB-E2E: FAIL ($c 双运行时产物漂移)"; exit 1
  fi
done
echo "EDAFAB-E2E: PASS plan+audit+netdiff+scaffold+wish+wish-draft+wish-fill+devices+bom 双运行时同字节"
