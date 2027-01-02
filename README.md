# edafab

#嘉立创EDA AI生态热身赛——MoonBit 写的 EDA 计划编译器与审计器，纯计算判词链，不依赖编辑器进程。

- **plan**：引脚规划表（pinplan CSV）→ 语义三查 → 期望网络表 + JSON 计划产物
- **audit**：Protel2 网表四查（期望网对表 / 针位网合并 / 自动散网残留 / 单成员网白名单）
- **netdiff**：两版网表对拍，连通性差异逐网逐成员出账
- **scaffold**：.eprj3 工程骨架计划（四页语义命名 + 标题栏锚 + 版本尾三承载）
- **wish**：愿望账本三门（登记=唯一 id+相号连续 / 冲突=同键异值 / 追溯=悬空锚）+ 覆盖查（属性→值对账板规）
- **wish-draft**：愿望草案器（建议器：chips/ 事实件→规则行+证据坐标；草案三律=禁随机/种子/双跑 2/2；gpio 不抽）
- **wish-fill**：愿望回灌（TOML `[wish]` 真源→MD 生@N delta 节；REGEN 门=批次重放≡TOML）

每条命令判词走 stderr（`EDAFAB-*: PASS/FAIL …` 单行锚，CI 可 grep），产物走 stdout（重定向即 REGEN 件）。

## 安装

```sh
# moonx 在线拉取运行（wasm 预编译，免装工具链）
moonx thy1016/edafab -- audit netlist.protel2 --pinplan pinplan.csv

# 或源码构建
git clone https://github.com/72-j/mbt.edafab && cd mbt.edafab
moon build && moon run . -- plan boards/A/pinplan.csv
```

## 快速开始

```sh
# 1. 计划编译：64 行引脚规划 → 完备查/语义三查/期望网络推导
#    （--pinout 加第四查：逐脚对拍 chips/ 芯片事实件，total=pinout 行数）
moon run . -- plan boards/A/pinplan.csv --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv

# 2. 网表四查：连线役终账网表对拍规划真源
moon run . -- audit boards/A/netlist.protel2 --pinplan boards/A/pinplan.csv

# 3. 改版对拍
moon run . -- netdiff old.protel2 new.protel2

# 4. 新工程骨架（01-power/02-mcu/03-ifaces/04-headers 四页形）
moon run . -- scaffold hpm5361-core

# 5. 愿望草案器（chips/ 事实件→规则行+证据坐标；拍板入库才成愿望）
moon run . -- wish-draft --pinout chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv

# 6. 愿望账本三门（登记/冲突/追溯+覆盖查——wish 生命卷形制见 boards/A/wish-A.md）
moon run . -- wish boards/A/wish-A.md --pinplan boards/A/pinplan.csv --board boards/A/board.toml

# 7. 愿望回灌（TOML [wish] 真源→MD 生@N delta 节；REGEN 门=批次重放≡TOML）
moon run . -- wish-fill --board boards/A/board.toml --wish boards/A/wish-A.md
moon run . -- wish boards/A/wish-A.md --status
```

## CLI API 调用

判词链宪法：判词走 stderr（`EDAFAB-*: PASS/FAIL` 单行锚，CI 可 grep；错误清单 `EDAFAB-*-ERR` 逐行），产物走 stdout（重定向即 REGEN 件）；exit 码=判词红 1／用法违章 2。

分发面（两形产物同字节，`driver/e2e.sh` 对拍）：

```sh
moonx thy1016/edafab -- <命令> [args]   # wasm 拉取即跑（免装工具链）
moon run . -- <命令> [args]             # 仓内源码跑
```

| 命令 | 调用形 | 产物(stdout) | 判词锚(stderr) |
|---|---|---|---|
| plan | `plan <pinplan.csv> [--pinout <chips-csv>]` | 计划 JSON | `EDAFAB-PLAN` |
| audit | `audit <netlist.protel2> --pinplan <csv>` | 四查报告 JSON | `EDAFAB-AUDIT` |
| netdiff | `netdiff <old.protel2> <new.protel2>` | 差异 JSON | `EDAFAB-NETDIFF` |
| scaffold | `scaffold <工程名>` | 骨架 JSON | `EDAFAB-SCAFFOLD` |
| wish | `wish <wish.md> [--pinplan <csv>] [--board <toml>]` | 账本 JSON | `EDAFAB-WISH` |
| wish-draft | `wish-draft --pinout <chips-csv>` | 草案 markdown | `EDAFAB-WISH-DRAFT` |
| wish-fill | `wish-fill --board <toml> --wish <md>` | 生@N delta 节 markdown | `EDAFAB-WISH-FILL` |
| devices | `devices <netlist> [--placement <live.csv>]` | devices.toml 元器件真源 v1 | `EDAFAB-DEVICES` |
| bom | `bom <devices.toml>` | BOM 派生件 CSV（bom∈{yes,no} 门锁） | `EDAFAB-BOM` |

输入件真源链（文件按主语归位）：

```
数据手册 PDF --pdfx--> chips/<芯片>-<封装>/pinout-*.csv   （芯片事实，机器只读）
boards/<板键>/board.toml                                  （板规则 + [wish] 愿望现值真源）
boards/<板键>/pinplan.csv                                 （引脚规划，人编真源）
boards/<板键>/netlist.protel2                             （EDA 网表导出，电气事实）
boards/<板键>/wish-A.md                                   （wish 生命卷账本，追加勿改史）
```

## 测试案例（金样本 + 漂移红脸）

| # | 案例 | 输入 | 预期 |
|---|------|------|------|
| 1 | 金样本全绿 | `boards/A/pinplan.csv` + `boards/A/netlist.protel2` | plan/audit/netdiff(自拍)/scaffold 四判词 PASS |
| 2 | 断线漂移 | 金样本网表删除 `U1-28` 成员行 | audit FAIL：U1 脚缺席 + 白名单外单成员，exit 1 |
| 3 | 散网残留 | 金样本网表注入 `$3N99` 块 | audit FAIL：自动散网残留 + U1 脚重连，exit 1 |

一令门复现全部案例：

```sh
driver/gate.sh
# EDAFAB-GATE: PASS（双目标 check + 126 罐 + REGEN≡DISK + 红脸族 + 双运行时 e2e 八命令）
```

## 架构

```
main(薄启动器) → command(八命令分派)
tui(实时共编辑终端, native——composer 输入行[长@N 内容 /: 内容 w5 文法前缀咬]+md 源文面板[Tab 切]+mtime tick 轮询 agents 共编辑+写前乐观锁+实时三门+w5 封卷门)
  - 立卷: moon run --target native tui -- wish "esp的电子手表" --slug espw
    (缘起@0 照录→boards/espw/wish-A.md 空卷——composer 敲 长@1 内容 续)
  - 默认加载: moon run --target native tui (boards/*/wish-A.md 字母序首)
                  ├─ planlib   计划编译器纯件: CSV 解析/脚型表/语义三查/期望推导/scaffold
                  ├─ auditlib  审计纯件: Protel2 解析/四查/netdiff/JSON 发射
                  └─ wishlib   愿望账本纯件: 五前缀行协议解析/三门/覆盖查/草案器/回灌
```

三库叶子零外部依赖（测试主战场）；判词链七锚：`EDAFAB-PLAN` / `EDAFAB-AUDIT` / `EDAFAB-NETDIFF` / `EDAFAB-SCAFFOLD` / `EDAFAB-WISH` / `EDAFAB-WISH-DRAFT` / `EDAFAB-WISH-FILL`。wasm 与 native 双目标，产物字节恒等（`driver/e2e.sh` 对拍）。

## 参赛

本项目参加 **嘉立创 AI 硬件工具生态热身赛**（工具生态赛道）。真源工程：HPM5361 核心板（hpm5361-core RevA，64 脚全表 + 连线终账网表金样本）。

话题：**#嘉立创EDA AI生态热身赛**

## 许可证

Apache-2.0
