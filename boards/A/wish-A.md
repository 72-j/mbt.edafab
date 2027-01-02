# wish-A —— hpm5361-core 生命卷

一板一真源文档：许愿账本。追加勿改史——追加功能就新增「长@N」一节，愿望行 W-xx 只增不改。

<!--
  机器读参考（人读到此为止）
  门：moon run edafab -- wish boards/A/wish-A.md —— 三门=覆盖/冲突/追溯，锚 EDAFAB-WISH（候落码）
  形制：缘起@0+五相@N 轮账（每相从 1 起，缘起=相 0 口语层）——缘起@0 原话照录无 schema 不进三门/生@1 创立后不可改/长@N 功能追加/化@N 评审（记审对象）/收@N 受理/不收（判词词入标题=人唯笔·二值机器不猜；收割全住址记账）/藏@N 方法论沉淀；拍板=ming_xuyuan §六（2026-12-30，缘起@0 二拍同日）
  行协议：`: `=用户口语行（意图流，不进三门/TOML）· `:: `=agent 代采/代笔行 · `| `=结构化表行 · agents 禁写单冒号行；未转写口语行在化@N 显形计数
  解析：节切=前缀咬（has_prefix("## 缘起@")/"## 生@" 同族，正则 ^## (缘起|生|长|化|收|藏)@(\d+)）；轮内愿望表六列 schema（id|类目|属性|值|形|出处——EDA 设计术语：类目=对象类[Board Outline/Header/Power Tree/Net Rule/Pin Assignment/Crystal/Sheet Plan/Placement Exception/Region/Reference]，属性=约束项，值=约束值；覆盖查=属性→值对账落点实值）；W-xx 全局追加不复用；落点由门反推勿手填；本卷=意图面登记，勿编码决策（脚号/坐标=pinplan/pagespec 的事）
  追登记：RevA 决策先行（2026-12-24 连线役/2026-12-25 拍①），生@1=补账，逐行转写自 board.toml/header-pinout.md/pinplan.csv（出处见各件注记）；追溯门对存量板=info 级
  状态回显：当前相=末节相 → 生@1
-->

## 缘起@0 —— 口语许愿（创立前原话，追登记 2026-12-30）

想要做一个 HPM 的电机驱动板。
<!--
缘起=愿望的口语层——原话照录，无 schema 不进三门；生@1 起为结构化细节转写。
-->
## 生@1 —— 创立许愿（2026-12-30，拍板 1 轮，追登记）

| id | 类目（EDA 术语） | 属性 | 值 | 形 | 出处 |
|---|---|---|---|---|---|
| W-01 | Board Outline（板框） | Size | 62×22 mm | 结构化 | 评审卷 §4.11 板形定稿 |
| W-02 | Header（排针 J1/J2） | Count | 1×22×2@600mil，44 孔，针号 USB 端起 | 结构化 | 评审卷 §4.11 |
| W-03 | Header | Power Cluster | 双排头各起 5V/3V3/GND | 口头 | header-pinout 六原则②（Nano 对照） |
| W-04 | Power Tree（电源树） | Source | 3V3→DCDC→VDD_SOC（非 5V 直供） | 结构化 | pinplan:21 注（DS p40；power-tree §二轨4） |
| W-05 | Net Rule（网络规则） | Required Nets | GND,3V3,5V,DCDC_IN,DCDC_GND | 结构化 | board.toml [rule.required_nets] |
| W-06 | Net Rule | Single-node Allowlist | WAKEUP,DCDC_LP,VREFL,VREFH,DCDC_GND,DCDC_IN,VDD_OTPCAP,VDD_PMCCAP | 结构化 | board.toml [rule.single_member]（audit 白名单同源） |
| W-07 | Pin Assignment（引脚分配） | UART0 | console+ROM ISP（ALT2 复用） | 结构化 | pinplan:15-16 注（EVK p7 官方探针落点） |
| W-08 | Pin Assignment | JTAG | 五连专用调试组 | 结构化 | pinplan 头注（DS 2.6 专用 JTAG 组） |
| W-09 | Pin Assignment | USB0 | 差分专用脚（PHY 白名单） | 结构化 | pinplan:56-57（DS 2.5） |
| W-10 | Pin Assignment | BOOT Strap | BOOT0/BOOT1 双带上电采样 | 结构化 | pinplan:10-11 |
| W-11 | Crystal（晶振） | Frequency | 24 MHz | 结构化 | pinplan:48-49 |
| W-12 | Sheet Plan（分页） | Page Set | 01-power/02-mcu/03-ifaces/04-headers | 结构化 | scaffold 四页命名形（board.toml [anchor] 同源） |
| W-13 | Placement Exception（摆位例外） | Assign | LED1,LED2,R9,SW2→02-mcu；J4→04-headers | 结构化 | board.toml [exception]（2026-12-25 拍①） |
| W-14 | Region（分区） | Analog Zone | 模拟段集中 J2 段中；段间 GND 分护 | 口头 | header-pinout 六原则③⑤ |
| W-15 | Reference（基准源） | VREF Source | VREFH 自 3V3A（0Ω 直连，DNP 留精密基准径） | 口头 | pinplan:43 注（power-tree §二轨5） |

## 相账（候事件，不预立）

- **长@N**：候用户追加功能（新增节，W-16 起续）。
- **化@N**：候三门落码+评审轮（审对象=生@1+当轮全部长）。
- **收@1**：候登记——RevA 交付物在案（netlist.protel2 仓内金样本/
  header-pinout.md/BOM 候拍门锁），**住址候用户供**（云工程路径/
  工程件 md5=用户侧信息，机器不代采）；落地日标题形=收@1 受理/不收
  —— …（裁定七拍：判词词人唯笔）。
- **藏@1**：候沉淀——本卷架构与生命周期拍板已藏 ming_xuyuan §六
  （首笔沉淀=本卷立卷役账）。
