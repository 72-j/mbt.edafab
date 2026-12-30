# wish-draft 草案（建议器产出，未拍板不入库；行 id 拍板日定 W-N）

| id | 类目 | 属性 | 值 | 形 | 出处 |
|---|---|---|---|---|---|
| — | Power Tree | Rails | VDD_SOC,VDD_OTPCAP,DCDC_GND,DCDC_LP,DCDC_IN,VPMC,VDD_PMCCAP,VANA | 口头 | 规则提取: pinout pin=5,12,14,19,20,21,22,24,39,44,45,58 power 系 |
| — | Power Tree | IO Domains | VIO_B00,VIO_B01 | 口头 | 规则提取: pinout pin=7,37,47,60 io_power |
| — | Crystal | Osc Pins | XTALI,XTALO | 口头 | 规则提取: pinout pin=48,49 xtal |
| — | Pin Assignment | RESET | 复位专用 | 结构化 | 规则提取: pinout pin=17 reset_n |
| — | Pin Assignment | WAKEUP | 唤醒专用 | 结构化 | 规则提取: pinout pin=18 wakeup |
| — | Reference | VREF Source | 基准对在位（板内源候拍） | 口头 | 规则提取: pinout pin=42,43 vref 系 |

