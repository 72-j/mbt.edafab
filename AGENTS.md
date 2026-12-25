# edafab AGENTS.md

MoonBit 工程：EDA 计划编译器与审计器（plan/audit/netdiff/scaffold 四命令
+ EDAFAB 判词链三门）。参赛：嘉立创EDA AI生态热身赛（工具生态赛道）。
**本文=语义语法坑账专卷**——专落 MoonBit 语言/编译器/域解析语义面
的坑账，随役回灌。卷面分工：**纪律面住 `const.md`**（工具/测试/
工作流/发版）；特性/契约面住 `spec.md`；茗篇方法论住 `.mingspace/`
（本地卷）。动工前三卷先读。

## Pitfalls（语义语法面，编译器逐处自供）

1. **`pub` struct 字段跨包不可见**——跨包要读字段须 `pub(all)`（役 2
   AuditReport/NetDiff 案）；不改结构就走 pub 方法交数据（pairs 形）。
2. **moonc 新版 fmt 规范化**——`Int`→`Int32` 类型名自动归一（v1.0.0-rc3
   起，行为零变化）；提交前核 diff 知其来源即可，不必抗拒。
3. **Protel2 块界=唯独占 `( / )` 行**——DESCRIPTION 文本内嵌括号
   （`60dB@(120Hz)` 形）不咬；`( 网名` 同行形也收；成员令牌=成员行首
   空格前令牌，尾随列（器件型号/电气类型）不收。
4. **针位网排针端剥零**——网名 `J2-04` ↔ 网表成员 `J2-4`（裸针号）；
   `header_token` 形（连线役实测）。
5. **单成员网白名单**——WAKEUP/DCDC_LP/VREFL/VREFH/DCDC_GND/DCDC_IN/
   VDD_OTPCAP/VDD_PMCCAP（CSV 单端是设计形，外围件在原理图侧承载）；
   白名单外单成员=audit 红。
6. **Map 迭代序不稳定**——输出序敏感面（REGEN 判词/JSON）用首见序
   数组留列（`uniq_names` 形），不吃 Map 迭代序。
7. **JSON 产物发射**——手拼保守形；错误消息内嵌外来网名走
   `json_escape`（audit_emit 形）；plan 面词表自控故未设刀。
8. **MoonBit 语言面**（本仓首航实录，xiaoge 宪法同款）：`!` 非 `not`；
   `assert` 保留字；`String[i]` 产 UInt16；切片 `str[a:b]` 是
   StringView 须 `.to_owned()`；`try?` 已移除；Map 写 `m[k]=v`；
   `#derive(Debug)` 紧贴 struct；`assert_eq`/`assert_true` 非 Rust 宏形。
