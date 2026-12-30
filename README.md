# edafab

#嘉立创EDA AI生态热身赛——MoonBit 写的 EDA 计划编译器与审计器，纯计算判词链，不依赖编辑器进程。

- **plan**：引脚规划表（pinplan CSV）→ 语义三查 → 期望网络表 + JSON 计划产物
- **audit**：Protel2 网表四查（期望网对表 / 针位网合并 / 自动散网残留 / 单成员网白名单）
- **netdiff**：两版网表对拍，连通性差异逐网逐成员出账
- **scaffold**：.eprj3 工程骨架计划（四页语义命名 + 标题栏锚 + 版本尾三承载）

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

# 5. 愿望账本三门（登记/冲突/追溯+覆盖查——wish 生命卷形制见 boards/A/wish-A.md）
moon run . -- wish boards/A/wish-A.md --pinplan boards/A/pinplan.csv --board boards/A/board.toml

# 6. 愿望回灌（TOML [wish] 真源→MD 生@N delta 节；REGEN 门=批次重放≡TOML）
moon run . -- wish-fill --board boards/A/board.toml --wish boards/A/wish-A.md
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
# EDAFAB-GATE: PASS（双目标 check + 27 罐 + REGEN≡DISK + 红脸五连 + 双运行时 e2e）
```

## 架构

```
main(薄启动器) → command(四命令分派)
                  ├─ planlib   计划编译器纯件: CSV 解析/脚型表/语义三查/期望推导/scaffold
                  └─ auditlib  审计纯件: Protel2 解析/四查/netdiff/JSON 发射
```

两库叶子零外部依赖（测试主战场）；判词链三门：`EDAFAB-PLAN` / `EDAFAB-AUDIT` / `EDAFAB-NETDIFF`。wasm 与 native 双目标，产物字节恒等（`driver/e2e.sh` 对拍）。

## 参赛

本项目参加 **嘉立创 AI 硬件工具生态热身赛**（工具生态赛道）。真源工程：HPM5361 核心板（hpm5361-core RevA，64 脚全表 + 连线终账网表金样本）。

话题：**#嘉立创EDA AI生态热身赛**

## 许可证

Apache-2.0
