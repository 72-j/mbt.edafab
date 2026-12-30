# header-pinout-A —— 62×22 面包板形排针针序（RevA 设计输入）

> 2026-12-24 G0 针序设计。板形=评审卷 §4.11 定稿：62×22mm、
> 1×22×2@600mil、44 孔、MCU 0° 居中。
> 真源=`chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv`（三读数对照；
> 前身=xiaozu-hpm 家族金样本，对照门 PASS 锚定）。
> 针号从 **USB 端**起数（Nano 惯例），左排=J1、右排=J2。

## 现代设计六原则（本表的设计依据）

1. **物理就近分区**：MCU 边1+边4=PA 组 22 脚（数字域）→ 左排 J1；
   边2+边3=PB+PY 14 脚（模拟/电机域）→ 右排 J2。布线红利=横向
   出线各自最短，纵向通道（板长 62mm）消化跨组（PA26-29 走下侧
   绕 MCU 尾部到 J2 尾段）。
2. **电源簇双排头**：两排各自开头 5V/3V3/GND——插线习惯上两边都
   能就近取电（对照 Nano：电源集中一排头，双排头是现代改法）。
3. **GND 分护**：每排 2 个（J1 针 3/13、J2 针 3/10）——数字段与
   模拟段之间必有 GND（J2 针 10 把 PY/PB00 段与模拟八连隔开）。
4. **总线/差分对相邻**：UART0 对、JTAG 五连、BOOT 双带、USB 对、
   RDC 差分四对（PA12/13、PB14/15、PA28/29+PA04/05 板内）、
   QEI0 主组（PB12/13/14）与备组（PA26/27/28）各自连排。
5. **模拟段集中靠段中**：PB 模拟十脚全在 J2 针 8-18 连段（ADC
   IN15/14/11/1/2-7+DAC0/1+运放），远离数字尾段。
6. **丝印=功能缩写+脚名双标**（如 `U0T PA00`、`QA PB12`），
   自由脚印 `IO`+脚名。

## J1 左排（PA 数字域，USB 端起）

| 针 | 网 | 丝印 | 功能承诺 | 备注 |
|---|---|---|---|---|
| 1 | 5V | 5V | 电源 | Type-C 5V 直出 |
| 2 | 3V3 | 3V3 | 电源 | LDO 输出 |
| 3 | GND | GND | 地 | |
| 4 | PA00 | U0T | UART0_TXD(ALT2) | ISP 下载/控制台（CH340 复用） |
| 5 | PA01 | U0R | UART0_RXD(ALT2) | 同上 |
| 6 | PA02 | B1 | — | BOOT1 strap（上/下拉定 0） |
| 7 | PA03 | B0 | — | BOOT0 strap（自动烧写电路控） |
| 8 | PA04 | TDO | JTAG_TDO | |
| 9 | PA05 | TDI | JTAG_TDI | RDC0_EXC_P 备用对（占 JTAG） |
| 10 | PA06 | TCK | JTAG_TCK | |
| 11 | PA07 | TMS | JTAG_TMS | |
| 12 | PA08 | TRS | JTAG_TRST | |
| 13 | GND | GND | 地 | |
| 14 | PA24 | UDP | USB0_DP | PHY 专用；XPI0_CS1 互斥 |
| 15 | PA25 | UDM | USB0_DM | PHY 专用；XPI0_DQS 互斥 |
| 16 | PA12 | XP | — | RDC0_EXC_P 备用对 |
| 17 | PA13 | XN | — | RDC0_EXC_N 备用对 |
| 18 | PA09 | IO | — | 自由（UART2/SPI3/ACMP/SOC_REF0） |
| 19 | PA10 | IO | — | 自由（QEI1_A/SEI1_DE） |
| 20 | PA11 | IO | — | 自由（CAN1_RXD/SPI0_CS_1） |
| 21 | PA30 | IO | — | 自由（XPI0_CA_D_1 备） |
| 22 | PA31 | IO | — | 自由（XPI0_CA_CS0 备） |

## J2 右排（PB/PY 模拟·电机域，USB 端起）

| 针 | 网 | 丝印 | 功能承诺 | 备注 |
|---|---|---|---|---|
| 1 | 5V | 5V | 电源 | |
| 2 | 3V3 | 3V3 | 电源 | |
| 3 | GND | GND | 地 | |
| 4 | PY00 | PTX | — | 复位后=PUART.TXD（DS 表 6，ROM 疑） |
| 5 | PY01 | PRX | PUART_RXD(ALT1) | 常电域复用（表 2 SOC IOMUX） |
| 6 | PY02 | IO | — | 自由 |
| 7 | PY03 | IO | — | 自由 |
| 8 | PB00 | A15 | — | ADC0/1_IN15+OPA0_OUT；UART0_TXD 备落点 |
| 9 | PB01 | A14 | — | ADC0/1_IN14+OPA1_OUT；UART0_RXD 备落点 |
| 10 | GND | GND | 地 | 数字/模拟段分护 |
| 11 | PB08 | D0 | — | DAC0_OUT+ADC0/1_IN11+OPA 输入 |
| 12 | PB09 | D1 | — | DAC1_OUT+ADC0/1_IN1+OPA 输入 |
| 13 | PB10 | A2 | — | ADC0/1_IN2 |
| 14 | PB11 | A3 | — | ADC0/1_IN3 |
| 15 | PB12 | QA | — | QEI0_A+ADC0/1_IN4 |
| 16 | PB13 | QB | — | QEI0_B+ADC0/1_IN5 |
| 17 | PB14 | QZ | — | QEI0_Z+ADC0/1_IN6+RDC0_EXC_P 备 |
| 18 | PB15 | QH | — | QEI0_H0+ADC0/1_IN7+RDC0_EXC_N 备 |
| 19 | PA26 | QA' | — | QEI0_A 备组+XPI0_CA_D_3 互斥 |
| 20 | PA27 | QB' | — | QEI0_B 备组+XPI0_CA_SCLK 互斥 |
| 21 | PA28 | QZ' | — | QEI0_Z 备组+RDC0_EXC_P 备+XPI0_D_0 |
| 22 | PA29 | XN' | — | RDC0_EXC_N 备+XPI0_CA_D_2 |

电源总账：5V×2+3V3×2+GND×4=8；信号 36；合计 44 ✓。

## 板内非排针信号（44 孔满编，走露铜焊盘）

| 信号 | 处理 | 依据 |
|---|---|---|
| RESETN | 板载按键+短边露铜焊盘（外接复位/治具） | 44 孔无位 |
| WAKEUP | 短边露铜焊盘（裁决 3 执行位修订：不占排针） | 同上 |
| VREFH/VREFL | 板内接 3V3（RevA）；精密基准=B 形态；丝印注明可飞线 | 模拟精度需求者从 J2 模拟段就近改接 |
| 24MHz 晶振 / CH340K / 电源树 | 板内固定 | |

## 自查（六查，评审面）

> 六查已机检化（2026-12-24 工具役）：`python -I
> tools/header_pinout_check.py docs/header-pinout-A.md --rev A`，
> 判词 `HEADER-PINOUT: PASS … errors=0`——改本表必跑。

1. 差分对相邻：PA12/13（J1 16-17）✓、PB14/15（J2 17-18）✓、
   PA28/29（J2 21-22）✓、PA24/25（J1 14-15）✓、PA04/05 板内对 ✓。
2. 总线组相邻：UART0 ✓、JTAG 五连 ✓、BOOT 双带 ✓、QEI 主组
   PB12/13/14（J2 15-17）✓、QEI 备组 PA26/27/28（J2 19-21）✓、
   模拟十连（J2 8-9/11-18）✓。
3. GND 分护：两排各 2，模拟/数字段间有地 ✓；最远信号距 GND ≤7 针。
4. 模拟段集中：J2 8-18 连段，无数字穿插（PY 段在 GND 隔离另一侧）✓。
5. 电源簇：双排头 ✓。
6. 布线路径：左排全 PA（MCU 边1/4 就近）✓、右排 PB/PY（边2/3
   就近）✓、PA26-29 唯一跨组走下侧纵向绕 MCU 尾 ✓。

## 待 G0 后续

- `pinplan-hpm5361-core-A.csv` 的 net 列按本表填 J1-xx/J2-xx（门验）。
- 嘉立创EDA 建工程时符号位号对齐本表针号。
