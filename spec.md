# edafab spec —— 结构事实与契约

版本:v0.2(2026-12-25 立卷;特性自 AGENTS.md 抽离,用户令)
分工:**本卷=特性/契约面(现在是什么)**;const.md=宪法级定谳(为什么
这么定,带日期血统);AGENTS.md=坑账卷(怎么不踩,随役回灌)。

---

## 一、范围

### 做

- **四命令+判词链三门**:plan(计划编译:完备查/语义三查/期望网络
  推导)/audit(网表四查:期望网对表+U1 脚重连/针位网合并/$3N 残留/
  单成员白名单)/netdiff(两版网表对拍)/scaffold(四页命名形骨架)。
- **seam 面**(seamgate/,仓内家):AI 辅助解析缝协议+RLCR 方言机
  (rtgen 消费方)+stub 砧台——默认关,增强开。
- **规则政策面**(rules/,r4/r5/r6):suggest CLI(moon run rules)——packs TTL
  装载(SHACL 验证)+板级 TOML 直算+rules_report 合规报告+放置建议
  (r5:锚网分簇+值信号解歧+例外表,二义红待拍板面)+SPARQL 证据面
  (r6:引擎四查询,三引擎对账)+板级 shapes(--shapes);建议与
  执行分账(advisory,零门语义)。
- **wasm 分发面**:moonx 拉取即跑(native 派发缝另走)。

### 暂不做(结构性禁入)

- 判词链内 AI/循环(§四 纯度契约);
- 内置 LLM SDK/联网面(默认 build 零依赖);
- 编辑器/嘉立创EDA 进程依赖(纯计算判词链,Source API 面归 invoke
  侧工具带,不入本仓);
- 嵌套 moon.mod(根构建静默跳过);edafab 主树 import seamgate。

## 二、命令面契约

| 命令 | 形 | 判词锚(stdout=产物/stderr=判词) |
|---|---|---|
| `edafab plan <pinplan.csv> [--pinout <csv>]` | 完备查+脚型语义三查+期望网络推导[+逐脚对账 chips 事实件: total=pinout 行数] | `EDAFAB-PLAN: PASS rev=A rows=64 nets=51 pinout=64/64 sem=64/64 errors=0` |
| `edafab audit <netlist> --pinplan <csv>` | 网表四查(金样本 nets=60 exp=51 extra=9 single=2) | `EDAFAB-AUDIT: PASS nets=… exp=… extra=… single=… errors=0` |
| `edafab netdiff <old> <new>` | 网名集差+成员集差(序不敏感) | `EDAFAB-NETDIFF: PASS old=… new=… added=0 removed=0 changed=0` |
| `edafab scaffold <工程名>` | 四页命名形(01-power/02-mcu/03-ifaces/04-headers)+版本尾 -A | `EDAFAB-SCAFFOLD: PASS project=… rev=A pages=4` |
| `edafab wish <wish.md> [--pinplan] [--board]` | 愿望账本三门(登记=唯一 id+相号连续/冲突=同键异值/追溯=悬空锚)+覆盖查(属性→值对账板规) | `EDAFAB-WISH: PASS 相=2 愿=15 待转写=0 errors=0` |
| `edafab wish-draft --pinout <csv> [--netlist <protel2>]` | 草案器建议器(DS 腿=pinout type 词表→类目映射聚合; netlist 腿=网名模式表[电源词表/XTAL/RESET/WAKEUP/USB]聚合, $ 自动网跳过; 出处=证据坐标; 草案三律=禁随机/种子/双跑 2/2; gpio 不抽) | `EDAFAB-WISH-DRAFT: rows=11 待拍=11 seed=… deterministic=2/2` |
| `edafab wish <wish.md> --status` | 状态图面(同命令分面): WishDoc+原 text → 人读状态图(stdout)——缘起@0 原话抽取+逐节相账[节内愿望行数=解析层同判据重扫]+当前相=末节相+口语行计数; 零三门(status=生命卷状态面, 三门=登记面职责分立); 纯派生视图丢失可重生 | `EDAFAB-WISH-STATUS: PASS 节=2 愿=15 当前=生@1 口语=0/0` |
| `edafab wish-fill --board <toml> --wish <md>` | 回灌面(裁定四拍): TOML [wish] 真源 vs MD 批次重放对账(REGEN 门=重放≡TOML), delta 节生成(新行+同 id 留痕修正) | `EDAFAB-WISH-FILL: PASS 模式=no-op 真源=15 新=0 修正=0 漂移=0` |
| `edafab bom <devices.toml>` | BOM 派生件门锁(d3): bom∈{yes,no} 校验(违章=FAIL 带件号)+bom=yes 过滤→BomRow[designator/value/footprint/quantity=1 恒 v1]+CSV 发射(csv_escape 引号垫背)——真源立后 BOM=派生件非独立手编面(d1 §四物化) | `EDAFAB-BOM: PASS bom=54` |
| `edafab devices <netlist.protel2> [--placement <live.csv>]` | devices-ingest(d 系 d2): netlist 头节方括号记录→devices.toml 元器件真源 v1(白捡富面=FOOTPRINT/PARTTYPE 双列; 未知键忽略恒可读); --placement 联接腿=designator,page 双列(live 真实现态, 四列行 x,y 不吞)+位号集守恒门(缺件/重复位号=红脸); 空值键缺省; 空气行/*行=方言容差跳(金样本 79 行实证) | `EDAFAB-DEVICES: PASS devices=54 placement=54 pages=4` |
| `seam run/trace/audit`(候码) | 协议装载/stub 回放/轨迹审计 | `SEAM-PROTOCOL/SEAM-RUN/SEAM-TRACE: …` |

- **exit 码**:判词红=1(数据红脸);用法违章=2(缺参/未知命令)。
- **红脸律**:每命令至少一红(人为漂移件);红脸未红=门 FAIL。
  现行五连:plan 词表错/audit 断线删行/audit $3N 注入/netdiff 漂移/
  scaffold 空名。

## 三、判词链规范

- **判词走 stderr**(EDAFAB-*: PASS/FAIL 单行锚,grep 形;错误清单
  EDAFAB-*-ERR 逐行),**产物走 stdout**(重定向即 REGEN 件)——两账
  不混。
- **REGEN≡DISK**:workflow/*.json(plan/audit/netdiff/scaffold 五件)
  门内逐字节 cmp,漂移即红;生成物勿手编。
- **版本钉罐**:EDAFAB_VERSION(planlib/version.mbt)与 moon.mod
  version 同笔升。
- **一令门**:`driver/gate.sh`=双目标 check+test(27 罐)+REGEN 五件
  +红脸五连+e2e(native+moonrun wasm 产物字节恒等);seam 门分家
  住 seamgate/driver/(候码)。

## 四、纯度契约(AI 缝三条)

1. **缝位律**:缝在门外(候选生成段),判词链内零 AI;AI 只做提案者,
   门永远是复核者——候选过同一套不变量,判词锚一字不改。
2. **默认零依赖律**:默认 build 零 LLM SDK 零联网;增强面另立判词
   锚,产物带 provenance——隐性 AI=违章。
3. **协议缝律**:edafab 不内置 AI,只定义缝协议(adapter=cmd://外部
   命令/MCP 端点;stdin 原文+候选→stdout 候选 JSON);外发确认律=
   真身 adapter 配置即数据出机闸,默认关兼做此闸。

## 五、seamgate 架构契约

- **仓内家**(独立仓案作废);四护栏:①零 import 边(主树
  main/command/planlib/auditlib ↔ seamgate 双向都零;seam 消费门只
  走子进程+判词行锚)②无嵌套 moon.mod ③moonx 面不变(moonx 跑主件;
  seam 入口=moon run seamgate)④门分家(根 gate.sh 快门不动)。
- **RLCR 方言六态**:propose→gate→review→human→accept/abandon;
  链序=提案→门(免费先筛)→独立审查→人类终审;机器永不自批
  (approve 只能人侧回注);结算槽在方言表侧(rtgen 纪律)。
- **回放输入全量落盘律**:AI 原文回话/审查文本/注入时间戳全进
  Trace;特化族先行(数据-only 方言消费者实锤前不解释族)。

## 六、包结构与依赖面

```
main(薄启动器) → command(八命令分派, supported_targets="native+wasm")
tui(实时共编辑终端, native-only 独立包——argv 决策[-- wish "一句话" [--slug s]=立卷 scaffold_wish 确定性模板/无参=boards/* 目录扫]——composer[w5 块文法前缀咬]+tick 轮询+写前乐观锁——读零 I/O 写独占[发射器+对账+读回三半], T-GATE 住 tui/driver/)
                  ├─→ planlib(纯件: CSV 解析/脚型表/语义三查/期望推导/scaffold)
                  └─→ auditlib(纯件: Protel2 解析/四查/netdiff/JSON 发射)
sem/(语义数据面, r3): auditlib 网块→RDF 三元组→moonrdfs MemoryDataset
                      +BGP 帮手五件+Turtle 发射刀; 上游钉 moonrdfs@
                      0.0.5+moonttl@0.5.0(罐面)+auditlib(const §5 叶例外)
rules/(规则政策面, r4/r5/r6): suggest CLI(moon run rules)——packs TTL 装载
                      (SHACL 验证)+板级 TOML 直算+rules_report 合规
                      报告+放置建议(r5 值信号+锚网分簇)+SPARQL 证据
                      面(r6 引擎四查询)+板级 shapes(--shapes); 上游钉
                      moonowl-shacl/moonowl-core/moonttl 主面/toml/
                      sparql(const §5); 建议与执行分账
seamgate/(仓内家, 候码): protocol/runner/gate/adapters/replay/cmd
                          runner 唯一机制上游=thy1016/rtgen(黄金不 fork)
```

- **叶子纪律**:planlib/auditlib 零外部 import;sem/ 叶例外见
  const §5;跨包交数据走 pub 方法面(ExpectNets::pairs 形)。
- **字段可见性**:跨包读字段须 `pub(all)`,不改结构走 pub 方法。
- **Map 迭代序不稳定**:输出序敏感面用首见序数组留列(uniq_names 形)。
- **JSON 发射**:手拼保守形;错误消息内嵌外来网名走 json_escape。

## 七、真源链(单向)

```
数据手册 PDF → pinout CSV(机器抽取,双读数对照,住 chips/)
  → pinplan CSV(人编真源,住 boards/<板键>/)
  → workflow/(REGEN 产物,勿手编)
```

(2026-12-30 位次修正:板族收敛后真源即板族件——「boards/A 板族拷贝
只读」一步随收敛退役;examples/ 发行拷贝步=空盘死链摘除,候拍可复立。)

金样本三件:pinplan.csv/header-pinout.md/netlist.protel2
(连线役终账,audit/netdiff 案例面)。改版流向=改真源→过门→
gate 全绿→commit。

## 八、分发面

- 双目标:native(moon run/子进程派发缝)+wasm(moonrun/moonx);
  双目标产物字节恒等=e2e 判据;wasm 主件路径钉死
  `_build/wasm/debug/build/edafab.wasm`(find 通配咬 test 件=假上膛,
  const.md §5b 工具纪律)。
- moonx 发版候令孵化(moon publish --dry-run 需 registry 登录;
  package --list 预检过 36 件干净+repository 字段)。
