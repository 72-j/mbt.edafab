#!/bin/sh
# T-GATE(t 系门——门分家形④: A-GATE 住 adapter/easyeda/driver/ 同形;
# 根 driver/gate.sh 快门不动)。判据三面: native check + native 罐计数
# 判读 + 红脸罐自带(冲突红脸=precheck 三门红/写盘对账读回等)。
# tui 包 native-only(moonx wasm 分发零撕裂——root moon test 静默 skip
# 的特性此处=期望行为, 本门=显形跑正是存在理由)。
set -e
# PWD 物理化再 cd——sh 经 ".." 出来的逻辑 PWD 咬 moon 包过滤参数
# canonicalize(A-GATE 首航实证, 坑账 27②); 两层 ".."=driver→tui→
# 仓根(首航四层多算咬——pwd -P 忠实回显假根 /home/thy, 坑账 27③
# 镜像: A-GATE 少一层/T-GATE 多一层——cd 逐层数不照抄邻行)。
ROOT=$(cd "$(dirname "$0")/../.." && pwd -P)
cd "$ROOT"

moon check --no-mbti --target native tui > /dev/null 2>&1
moon test --target native tui > /tmp/tgate-test.txt 2>&1

TT=$(grep -oE "Total tests: [0-9]+" /tmp/tgate-test.txt | tail -1 | grep -oE "[0-9]+")
TP=$(grep -oE "passed: [0-9]+" /tmp/tgate-test.txt | tail -1 | grep -oE "[0-9]+")
if [ -z "$TT" ] || [ "$TP" != "$TT" ]; then
  echo "T-GATE: FAIL (罐=$TP/$TT)"
  exit 1
fi

# 真机快照烟测(NotATty 降级臂——Browse 渲染全链手验面)
moon build --target native tui > /dev/null 2>&1
EXE=_build/native/debug/build/tui/tui.exe
if [ ! -f "$EXE" ]; then
  echo "T-GATE: FAIL (exe 缺席: $EXE)"
  exit 1
fi
"$EXE" < /dev/null > /tmp/tgate-snap.txt 2>&1
grep -q "\[PASS\] 三门 PASS 愿=15" /tmp/tgate-snap.txt || {
  echo "T-GATE: FAIL (快照烟测判词行未中)"
  exit 1
}
grep -q "> " /tmp/tgate-snap.txt || {
  echo "T-GATE: FAIL (composer 输入行未显形)"
  exit 1
}
grep -q "e 追加 长@N" /tmp/tgate-snap.txt || {
  echo "T-GATE: FAIL (composer 提示行锚未中)"
  exit 1
}
grep -q "W-01" /tmp/tgate-snap.txt || {
  echo "T-GATE: FAIL (快照烟测愿望表起点未中)"
  exit 1
}

# 立卷烟测段(-- wish --slug——argv 链+发射器+加载全链)
moon run --target native tui -- wish "烟测缘起一句话" --slug tgate-smoke > /tmp/tgate-scaffold.txt 2>&1
grep -q "立卷讫 boards/tgate-smoke/wish-A.md" /tmp/tgate-scaffold.txt || {
  echo "T-GATE: FAIL (立卷烟测未中)"
  exit 1
}
grep -q "烟测缘起一句话" boards/tgate-smoke/wish-A.md || {
  echo "T-GATE: FAIL (立卷缘起照录未中)"
  exit 1
}
rm -rf boards/tgate-smoke

echo "T-GATE: PASS 罐=$TP/$TT 快照烟测=Browse 全链+composer+立卷"
