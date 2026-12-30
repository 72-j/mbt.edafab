# wish-A —— hpm5361-core 生命卷（一板一真源文档；追加式，勿改史）

> 2026-12-30 立卷（用户令「立卷 wish-A.md」；架构拍板=ming_xuyuan §六
> 生命周期章：五相@N 轮账，每相从 1 起）。
> **状态：生@1**（追登记 RevA 立项愿望；后续相=候事件不预立，见相账）。
> 门：`moon run edafab -- wish boards/A/wish-A.md`（三门=覆盖/冲突/
> 追溯，锚 EDAFAB-WISH——**候落码**，眼下卷面=登记账，门绿面候阶 2
> 主刀）。
> 纪律：生@1 创立后不可改；功能追加=长@N（新增节，勿改史）；评审=
> 化@N；收割=收@N；沉淀=藏@N。W-xx 全局追加不复用；轮内愿望表同
> 五列 schema；落点由门反推勿手填；本卷=意图面登记，勿编码决策
> （脚号/坐标=pinplan/pagespec 的事）。
> 追登记注：RevA 决策先行（2026-12-24 连线役/2026-12-25 拍①），本卷
> 生@1=补账——愿望逐行转写自现行拍板件（board.toml/header-pinout.md/
> pinplan.csv），出处见各件注记；追溯门对存量板=info 级（ming_xuyuan
> §四兼容演化）。

## 生@1 —— 创立许愿（2026-12-30，拍板 1 轮，追登记）

| id | 域 | 愿望（一句话） | 形 | 键值（可门面） |
|---|---|---|---|---|
| W-01 | 板形 | 62×22mm 面包板形，MCU 0° 居中 | 结构化 | size_mm=62x22 |
| W-02 | 板形 | 双排针 44 孔（1×22×2@600mil），针号从 USB 端起 | 结构化 | header_pins=44 |
| W-03 | 板形 | 电源簇双排头（两排开头 5V/3V3/GND） | 口头 | — |
| W-04 | 电源 | 单电源 3V3 入，DCDC 出 VDD_SOC（非 5V 直供） | 结构化 | dcdc_input=3V3 |
| W-05 | 电源 | 五网必须存在 | 结构化 | required_nets=GND,3V3,5V,DCDC_IN,DCDC_GND |
| W-06 | 电源 | 单成员网白名单八件 | 结构化 | single_member_allow=WAKEUP,DCDC_LP,VREFL,VREFH,DCDC_GND,DCDC_IN,VDD_OTPCAP,VDD_PMCCAP |
| W-07 | 接口 | UART0=控制台+ROM ISP 下载 | 结构化 | uart0=console+isp |
| W-08 | 调试 | JTAG 五连专用组 | 结构化 | jtag_group=5 |
| W-09 | USB | USB0 差分专用脚 | 结构化 | usb0=dedicated |
| W-10 | 启动 | BOOT0/BOOT1 双带 strap 上电采样 | 结构化 | boot_strap=2 |
| W-11 | 时钟 | 24MHz 晶振 | 结构化 | xtal_mhz=24 |
| W-12 | 分页 | 四页命名形 | 结构化 | pages=01-power,02-mcu,03-ifaces,04-headers |
| W-13 | 摆位 | 例外表五件 | 结构化 | exceptions=LED1:02-mcu,LED2:02-mcu,R9:02-mcu,SW2:02-mcu,J4:04-headers |
| W-14 | 模拟 | 模拟段集中 J2 段中，数字段间 GND 分护 | 口头 | — |
| W-15 | 模拟 | VREFH 板内自 3V3A，R8 DNP 留 AZ432 精密基准径 | 口头 | — |

## 相账（候事件，不预立）

- **长@N**：候用户追加功能（新增节，W-16 起续）。
- **化@N**：候三门落码+评审轮（审对象=生@1+当轮全部长）。
- **收@1**：候登记——RevA 交付物在案（netlist.protel2 仓内金样本/
  header-pinout.md/BOM 候拍门锁），**住址候用户供**（云工程路径/
  工程件 md5=用户侧信息，机器不代采）。
- **藏@1**：候沉淀——本卷架构与生命周期拍板已藏 ming_xuyuan §六
  （首笔沉淀=本卷立卷役账）。
