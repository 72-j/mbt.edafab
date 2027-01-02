// edafab —— 把引脚规划真源编译成可打样的嘉立创EDA 工程。
// moonx 命令面(air 形): preferred_target=wasm, moonx 只跑注册表
// 预编译 wasm(moonrun 宿主, async 栈与 native 同一 API)。
// GitHub: https://github.com/72-j/mbt.edafab ; registry 发布名
// thy1016/edafab(发版日启用)。
// 参赛: 嘉立创EDA AI生态热身赛(工具生态赛道)——设计评审链见
// xiaozu-hpm/.mingspace/ming_edacli.md(八幕)。
name = "thy1016/edafab"

version = "0.0.1"

readme = "README.md"

repository = "https://github.com/72-j/mbt.edafab"

license = "Apache-2.0"

keywords = [ "command-line", "moonx", "wasm", "eda", "jlceda" ]

description = "edafab —— 把引脚规划真源编译成可打样的嘉立创EDA 工程: plan/scaffold/audit 三命令 + EDAFAB 判词链三门"

preferred_target = "wasm"

import {
  "moonbitlang/async@0.22.7",
  "moonbitlang/x@0.5.6",
  "moonbit-community/toml@0.5.0",
  "thy1016/moonttl@0.5.0",
  "thy1016/moonowl-core@0.0.8",
  "thy1016/moonowl-shacl@0.0.2",
  "thy1016/moonrdfs@0.0.5",
  "thy1016/sparql@0.1.3",
  "bobzhang/mbtpdf@0.2.0",
  "moonbit-community/NyaCSV@0.3.4",
  "moonbit-community/rabbita_tui@0.1.4",
  "thy1016/wuxing@0.0.1",
}
