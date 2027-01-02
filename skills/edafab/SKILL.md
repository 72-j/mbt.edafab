---
name: edafab
description: >-
  edafab 判词链工作流技能：板级硬件设计的许愿账本转写与规则门。
  把用户的口语缘起转写为六列 EDA 术语愿望表（AI 草案→逐行人拍板→
  落卷），驱动 edafab CLI（moonx thy1016/edafab 或仓内 moon run）跑
  plan/audit/netdiff/scaffold 四命令的确定性判词门，解读 EDAFAB-*
  判词锚与 ERR 清单并提案修复。
  Trigger on: "edafab", "许愿", "wish", "pinplan", "网表审查",
  "板级设计规则", "EDA 规则门", "嘉立创EDA AI 生态".
---

# edafab — 板级设计判词链技能

## 定位（先读）

- **edafab=门（verifier）**：纯确定性判词链，零 AI 零循环——AI（你）
  永远是**提案者**，门永远是**复核者**（const §3 缝位律）。
- **判词走 stderr**（`EDAFAB-*: PASS/FAIL` 单行锚+`EDAFAB-*-ERR` 逐行
  清单），**产物走 stdout**（JSON，重定向即 REGEN 件）——两账不混。
- 分发面：`moonx thy1016/edafab -- <命令>`（wasm 拉取即跑）或仓内
  `moon run . -- <命令>`（源码构建）。

## 真源链地图

```
数据手册 PDF → pinout CSV（chips/，机器抽取双读数对照）
  → pinplan CSV（boards/<板键>/，人编真源）
  → workflow/（REGEN 产物，勿手编）
```

- 芯片事实=chips/（机器只读，**手改=破门**）；板决策=boards/<板键>/
  （人过门改）；文件按主语归位。
- 金样本=boards/A/（hpm5361-core RevA：wish-A.md/pinplan.csv/
  netlist.protel2/board.toml/header-pinout.md）。

## 核心工作流（RLCR：生→长→化→收→藏）

1. **缘起@0 采集**：向用户要一句话原话（如「想做 HPM 电机驱动板」），
   **照录不加工**——这是用户的口语层。
2. **生@1 转写草案**：按六列 schema（id|类目|属性|值|形|出处）起草。
   接地源四件：①缘起原话 ②chips/ pinout CSV（机器事实）③金样本
   wish-A.md（范本）④DS 章节（出处候选）。
3. **逐行人拍板**：草案逐行过目，用户拍板才写盘；**缺域问回来**
   （「这板子要不要 CAN？」是拍板不是推导），不代答。
4. **落卷**：boards/<板键>/wish-A.md——追加勿改史（功能追加=新增
   「长@N」节，W-xx 全局只增不复用）。
5. **过门**：
   `plan boards/<板键>/pinplan.csv --pinout chips/<件>/pinout-*.csv`
   （完备+语义三查+逐脚对账）；
   `audit boards/<板键>/netlist.protel2 --pinplan …`（意图×事实四查）。
6. **ERR 反馈循环**：读 EDAFAB-*-ERR 逐行 → **提案修复（改真源件，
   禁手编产物）** → 重过门——直到 PASS。

## AI 草案三律

1. **逐行人拍板才落卷**——你永远产草案节/草案行，写盘动作是用户拍
   的（机器不代拍设计面）。
2. **出处列只提案候选**——不可证者标「AI 提案待证」且形=口头，
   不伪造溯源。
3. **值列不碰脚号**——脚号/坐标=pinplan 的事（勿编码决策）。

## 行协议（许愿页 who-writes-what）

| 行首 | 作者 | 身份 |
|---|---|---|
| `: ` | **用户亲笔** | 口语层（追加要求/评审意见）——意图流，不进三门不进 TOML |
| `:: ` | **agents（你）** | 代采/代笔行——转录原话/转写注/应答 |
| `\| ` | agents/高级用户 | 结构化表行（三门+TOML 对账面） |
| `<!--` / `## ` | 机器/共用 | 参考注释块/相节头 |

- 你**只许写 `::`，禁写 `:`**——冒充用户亲笔=代拍。
- 转写闭环：`:` 口语行 → 你转写（接地源四件+三律）→ TOML 有据行 →
  回灌表行，出处回链口语行；悬空口语锚=红。
- 未转写口语行在化@N 显形计数——意图流不许静默积压。

## 硬纪律清单

- **生成物勿手编**（REGEN≡DISK）：workflow/ 与盘面漂移=门红；要改
  行为改真源再过门。
- **在途件不代改**：git status 未跟踪/mtime 新鲜/半截内容=只报告
  不代写。
- **add 前对账**：git add 前先 diff，用户在途笔单独点名，禁整件
  顺手卷入。
- **单实例律**：EDA 会话/长任务不并行抢。
- exit 码语义：判词红=1（数据红脸），用法违章=2。
- **agents 只许写 `::`，禁写 `:`**——冒充用户亲笔=代拍。

## 判词锚解读（ERR→你的动作）

| 锚 | 含义 | 动作 |
|---|---|---|
| `EDAFAB-PLAN: PASS/FAIL … errors=N` | pinplan 完备+语义三查+pinout 逐脚对账 | FAIL→读 ERR 行→提案改 pinplan（真源） |
| `EDAFAB-PLAN-ERR: <行>` | 逐行分歧（名面漂移/封装面外/语义违章） | 按行定位，对照 chips/ pinout 核实后提案 |
| `EDAFAB-AUDIT: PASS/FAIL nets=…` | 网表四查（意图×事实） | FAIL=改版或漂移，配 netdiff 定位 |
| `EDAFAB-NETDIFF: … added/removed/changed` | 两版网表对拍 | 差异即供词（改版审计面），零差异=PASS |
| `EDAFAB-SCAFFOLD: PASS pages=4` | 四页命名形骨架计划 | 新板起点 |
| `A-GATE: PASS wasm罐=N/N native罐=N/N` | adapter/easyeda 双目标罐门（门面 adapter/easyeda/driver/gate.sh） | FAIL→读罐计数行→复跑 `adapter/easyeda/driver/gate.sh` 分步显形 |
| `EDAFAB-BOM: PASS bom=N` | BOM 派生件 CSV（devices.toml bom=yes 过滤+∈{yes,no} 门锁） | FAIL→读违章件号行→devices.toml 手改=破门面，走 devices 命令重发射 |
| `EDAFAB-WISH-STATUS: PASS 节=N 愿=N 当前=生@N 口语=U/A` | wish --status 生命卷状态图（人读派生视图 stdout） | 面板只读轮询用；三门面走 `wish <md>` 不带 --status |
| `T-GATE: PASS 罐=N/N 快照烟测=Browse 全链+composer+立卷`（状态区含收@N 判词读数：受理 N/不收 N——w5 verdict 面） | | tui 实时共编辑终端门（门面 tui/driver/gate.sh, native-only） | FAIL→读罐计数/烟测行→复跑 `tui/driver/gate.sh` 分步显形；用户操作键位=e 向导/q 退/Tab 切视图/Enter 提交 composer |
| `edafab-tui: 立卷讫 boards/<slug>/wish-A.md` | 立卷发射器（缘起@0 照录+五相骨架+机器注——零 AI 确定性模板） | 径已在=换 --slug；立卷后 TUI 直进，composer 敲 `长@1 内容` 续 |
| `EDAFAB-DEVICES: PASS devices=N placement=N pages=N` | devices.toml 元器件真源 v1（头节记录+placement 联接守恒门） | FAIL→读 EDAFAB-DEVICES-ERR 行→查 netlist 头节/live CSV 位号集 |

## wish 卷形制速查

- 相集：**缘起@0**（口语原话，无 schema 不进三门）→ **生@1**（六列
  表，创立后不可改）→ **长@N**（功能追加）→ **化@N**（评审，记审
  对象）→ **收@N 受理/不收**（判词词入标题=人唯笔·二值机器不猜；交付收割全住址记账）→ **藏@N**（方法论沉淀）。
- 类目词表：Board Outline/Header/Power Tree/Net Rule/Pin Assignment/
  Crystal/Sheet Plan/Placement Exception/Region/Reference。
- 普通用户最低门槛入口=生/长/化 节内 `: ` 口语行直写；你转写→
  TOML→回灌表行（出处回链口语行）。
- 三门（覆盖/冲突/追溯，锚 EDAFAB-WISH）**候落码**——眼下卷面=登记
  账，plan/audit 门已可用。

## 参考（仓内）

const.md（判词链宪法/缝位律/真源链）· spec.md（命令面契约）·
README.md（快速开始）· boards/A/（金样本全家）· ming_xuyuan §六/§七
（本地卷，生命周期与增强面全案）。
