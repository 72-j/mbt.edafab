# edafab AGENTS.md

MoonBit 工程：EDA 计划编译器与审计器（plan/audit/netdiff/scaffold 四命令
+ EDAFAB 判词链三门）。参赛：嘉立创EDA AI生态热身赛（工具生态赛道）。
**本文=坑账卷**（怎么不踩，随役回灌）。卷面分工：特性/契约面住
`spec.md`；宪法级定谳住 `const.md`；茗篇方法论住 `.mingspace/`
（本地卷）。动工前三卷先读。

## Tooling

- 最后一步 `moon info && moon fmt`；核 `.mbti` diff 是否本轮接口变更。
  `pkg.generated.mbti` **不入仓**（沿役 1 形，registry 打包面自动带）。
- 双目标：`moon check --no-mbti --target native` + `--target wasm`；
  `supported_targets = "native+wasm"` 双钉在 command 包。
- moonrun 传参：`moonrun <wasm> -- args`，exit 码直通——e2e 对拍成立
  的前提。**wasm 主件路径钉死 `_build/wasm/debug/build/edafab.wasm`**。

## Pitfalls（本仓实证，编译器/门逐处自供）

1. **`pub` struct 字段跨包不可见**——跨包要读字段须 `pub(all)`（役 2
   AuditReport/NetDiff 案）；不改结构就走 pub 方法交数据（pairs 形）。
2. **find 通配咬 test 件=静默假上膛**——e2e 首航
   `find _build/wasm -name "*.wasm" | head -1` 抓到
   `edafab.internal_test.wasm`（空 main，stdout 零字节 exit 0=假绿）。
   标准动作=主件路径钉死+`[ ! -f ]` 显形缺席报错。
3. **moonc 新版 fmt 规范化**——`Int`→`Int32` 类型名自动归一（v1.0.0-rc3
   起，行为零变化）；提交前核 diff 知其来源即可，不必抗拒。
4. **Protel2 块界=唯独占 `( / )` 行**——DESCRIPTION 文本内嵌括号
   （`60dB@(120Hz)` 形）不咬；`( 网名` 同行形也收；成员令牌=成员行首
   空格前令牌，尾随列（器件型号/电气类型）不收。
5. **针位网排针端剥零**——网名 `J2-04` ↔ 网表成员 `J2-4`（裸针号）；
   `header_token` 形（连线役实测）。
6. **单成员网白名单**——WAKEUP/DCDC_LP/VREFL/VREFH/DCDC_GND/DCDC_IN/
   VDD_OTPCAP/VDD_PMCCAP（CSV 单端是设计形，外围件在原理图侧承载）；
   白名单外单成员=audit 红。
7. **Map 迭代序不稳定**——输出序敏感面（REGEN 判词/JSON）用首见序
   数组留列（`uniq_names` 形），不吃 Map 迭代序。
8. **JSON 产物发射**——手拼保守形；错误消息内嵌外来网名走
   `json_escape`（audit_emit 形）；plan 面词表自控故未设刀。
9. **MoonBit 语言面**（本仓首航实录，xiaoge 宪法同款）：`!` 非 `not`；
   `assert` 保留字；`String[i]` 产 UInt16；切片 `str[a:b]` 是
   StringView 须 `.to_owned()`；`try?` 已移除；Map 写 `m[k]=v`；
   `#derive(Debug)` 紧贴 struct；`assert_eq`/`assert_true` 非 Rust 宏形。
10. **async 分发面**——moonrun 宿主 async 栈与 native 同 API
    （moonbitlang/async import 保留在 moon.mod）；文件读走
    `moonbitlang/x/fs` 同步 `read_file_to_string`（全链去 async 是役 1
    resolve 定案，勿回改）。
11. **commit 家法**——【范围】行+判词行锚；commit≠push（R-1：本仓
    push 由参赛令激活，脱敏律=PAT 只进进程变量、输出全 sed 红action、
    .git/config 无残留）。
12. **测试形**——wbtest 白盒同包可见私件（auditlib 罐全白盒形）；
    `assert_eq` 数组形可用（Array Eq/Show 内建）；罐不跨包共享 helper，
    本地重定义（has_sub/has_prefix 形）。

## 会话纪律

- **在途件不代改**：git status 未跟踪 / mtime 落会话窗口内 / 内容半截
  ——不代改不格式化不提交，只报告现象指认坐标。
- `fab.bak` = 用户演进参考件（参赛两赛道方向清单），`*.bak` 已
  gitignore，本地卷不入仓。
- push 后报告三验：token 不出现在任何输出、.git/config 无残留、
  远端 ref 与本地一致。
