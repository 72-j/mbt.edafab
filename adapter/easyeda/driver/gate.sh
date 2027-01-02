#!/bin/sh
# A-GATE(a 系门——门分家形④: PDFX-GATE 住 pdfx/driver/, SEAM-GATE
# 住 seamgate/driver/ 同形; 根 driver/gate.sh 快门不动)。
# 判据三面: 双目标 check + 双目标罐计数判读(wasm/native 各一面;
# 红脸罐自带——a5 假信封回放 exit 非 0/非信封两红读数 + a6 假 CLI
# 守门/版本闸闭环) + a1~a4 纯面罐。判词锚 A-GATE: PASS。
# 罐面零真客户端(单实例律: 真会话候借, 机器不代开)。
set -e
# PWD 物理化再 cd——sh 经 ".." 出来的逻辑 PWD 咬 moon 包过滤参数
# canonicalize("Failed to canonicalize input filter directory",
# 2027-01-02 A-GATE 首航实证); 根门无 filter 参数故免咬。
# 三层 ".."=driver→easyeda→adapter→仓根(首航两层级少一层咬,
# pwd -P 忠实回显假根 /adapter——cd 逐层数, 不照抄邻行)。
ROOT=$(cd "$(dirname "$0")/../../.." && pwd -P)
cd "$ROOT"

# 双目标 check(deny-warn 面: --no-mbti 只跳接口刷新, 警告照红)
moon check --no-mbti --target native adapter/easyeda > /dev/null 2>&1
moon check --no-mbti --target wasm adapter/easyeda > /dev/null 2>&1

# 双目标罐(默认 target=wasm=preferred 面; native 面独立跑)
moon test adapter/easyeda > /tmp/agate-wasm.txt 2>&1
moon test --target native adapter/easyeda > /tmp/agate-native.txt 2>&1

WT=$(grep -oE "Total tests: [0-9]+" /tmp/agate-wasm.txt | tail -1 | grep -oE "[0-9]+")
WP=$(grep -oE "passed: [0-9]+" /tmp/agate-wasm.txt | tail -1 | grep -oE "[0-9]+")
NT=$(grep -oE "Total tests: [0-9]+" /tmp/agate-native.txt | tail -1 | grep -oE "[0-9]+")
NP=$(grep -oE "passed: [0-9]+" /tmp/agate-native.txt | tail -1 | grep -oE "[0-9]+")

# 计数判读: 两面各 Total=passed 且非空(空读数=判读面失真即红——
# 工具缺席显形律: 罐计数行缺席不得折算成绿)
if [ -z "$WT" ] || [ "$WP" != "$WT" ] || [ -z "$NT" ] || [ "$NP" != "$NT" ]; then
  echo "A-GATE: FAIL (wasm罐=$WP/$WT native罐=$NP/$NT)"
  exit 1
fi

echo "A-GATE: PASS wasm罐=$WP/$WT native罐=$NP/$NT"
