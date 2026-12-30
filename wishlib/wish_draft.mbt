///|
/// wish-draft 草案器(DS 腿 v1: 吃 chips/ pinout CSV 事实件)——确定性
/// 规则机(建议器, 非愿望生成器)。草案器三律: 禁随机/种子=输入指纹进
/// 判词/双跑自证 deterministic=2/2(命令面执行)。类目映射规则表 v1
/// (数据非代码候拍): gpio/ground 不抽——自由脚的功能=用户的愿望,
/// 机器不代许; 脚号不入值列(勿编码决策——出处列带 pin 坐标溯源);
/// 草案行不是愿望——未拍板不进 TOML 真源不回灌。

///|
pub(all) struct DraftRow {
  category : String
  attr : String
  value : String
  kind : String
  source : String
}

///|
/// 全数字串(脚号列判别)。
fn w_all_digits(s : String) -> Bool {
  let n = s.length()
  if n == 0 {
    return false
  }
  for i in 0..<n {
    let c = s[i].to_int()
    if c < 48 || c > 57 {
      return false
    }
  }
  true
}

///|
/// CSV 逗号切列(逐格 trim; 保守面: 值列含逗号的手册面不喂本器)。
fn w_csv_cells(line : String) -> Array[String] {
  let out : Array[String] = []
  for seg in line.split(",").collect() {
    out.push(w_trim(seg.to_owned()))
  }
  out
}

///|
/// pinout CSV 保守行扫描(拷贝律: planlib parse_pinout 同款自持, 此处
/// 另收 type 列)→ (pin, name, type) 首见序数组。
fn w_pinout_rows(text : String) -> Array[(String, String, String)] {
  let out : Array[(String, String, String)] = []
  for line0 in w_split_lines(text) {
    let line = w_trim_cr(line0)
    if line.length() == 0 || line.has_prefix("#") {
      continue
    }
    let cells = w_csv_cells(line)
    if cells.length() < 3 {
      continue
    }
    if !w_all_digits(cells[0]) {
      continue
    }
    out.push((cells[0], cells[1], cells[2]))
  }
  out
}

///|
/// 类目映射规则表 v1——返回规则桶号: 0=rails 1=io 2=xtal 3=usb
/// 4=usb_vbus 5=reset 6=wakeup 7=vref; -1=不抽(gpio/ground)。
fn w_type_rule(t : String) -> Int32 {
  if t == "xtal" {
    return 2
  }
  if t == "usb" {
    return 3
  }
  if t == "usb_vbus" {
    return 4
  }
  if t == "reset_n" {
    return 5
  }
  if t == "wakeup" {
    return 6
  }
  if t == "vref_p" || t == "vref_n" {
    return 7
  }
  if t == "io_power" {
    return 1
  }
  if t == "power" ||
    t == "dcdc" ||
    t == "pmc_power" ||
    t == "analog_power" ||
    t == "cap" ||
    t == "vpll" {
    return 0
  }
  -1
}

///|
/// 串数组连接。
fn w_join(a : Array[String], sep : String) -> String {
  let mut r = ""
  for i in 0..<a.length() {
    if i > 0 {
      r = r + sep
    }
    r = r + a[i]
  }
  r
}

///|
/// DS 腿草案: pinout 事实→类目映射聚合(首见序, Map 律=数组留列)。
/// Rails/IO Domains/Crystal 值=轨名脚名清单(口头——清单非约束);
/// Pin Assignment 专用脚行=结构化候选(事实支撑); Reference=口头。
pub fn draft_from_pinout(text : String) -> Array[DraftRow] {
  let rows = w_pinout_rows(text)
  let names : Array[Array[String]] = []
  let pins : Array[Array[String]] = []
  for _k in 0..<8 {
    names.push([])
    pins.push([])
  }
  for r in rows {
    let rule = w_type_rule(r.2)
    if rule < 0 {
      continue
    }
    let nm = names[rule]
    if !nm.contains(r.1) {
      nm.push(r.1)
    }
    let pn = pins[rule]
    if !pn.contains(r.0) {
      pn.push(r.0)
    }
  }
  let out : Array[DraftRow] = []
  if names[0].length() > 0 {
    out.push({
      category: "Power Tree",
      attr: "Rails",
      value: w_join(names[0], ","),
      kind: "口头",
      source: "规则提取: pinout pin=\{w_join(pins[0], ",")} power 系",
    })
  }
  if names[1].length() > 0 {
    out.push({
      category: "Power Tree",
      attr: "IO Domains",
      value: w_join(names[1], ","),
      kind: "口头",
      source: "规则提取: pinout pin=\{w_join(pins[1], ",")} io_power",
    })
  }
  if names[2].length() > 0 {
    out.push({
      category: "Crystal",
      attr: "Osc Pins",
      value: w_join(names[2], ","),
      kind: "口头",
      source: "规则提取: pinout pin=\{w_join(pins[2], ",")} xtal",
    })
  }
  if names[3].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "USB0",
      value: "差分专用（PHY 白名单）",
      kind: "结构化",
      source: "规则提取: pinout pin=\{w_join(pins[3], ",")} usb",
    })
  }
  if names[4].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "USB VBUS",
      value: "VBUS 专用",
      kind: "结构化",
      source: "规则提取: pinout pin=\{w_join(pins[4], ",")} usb_vbus",
    })
  }
  if names[5].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "RESET",
      value: "复位专用",
      kind: "结构化",
      source: "规则提取: pinout pin=\{w_join(pins[5], ",")} reset_n",
    })
  }
  if names[6].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "WAKEUP",
      value: "唤醒专用",
      kind: "结构化",
      source: "规则提取: pinout pin=\{w_join(pins[6], ",")} wakeup",
    })
  }
  if names[7].length() > 0 {
    out.push({
      category: "Reference",
      attr: "VREF Source",
      value: "基准对在位（板内源候拍）",
      kind: "口头",
      source: "规则提取: pinout pin=\{w_join(pins[7], ",")} vref 系",
    })
  }
  out
}

///|
/// 草案六列 markdown(id 列占位 ——— 拍板入库日定 W-N)。
pub fn emit_draft_markdown(rows : Array[DraftRow]) -> String {
  let mut r = "# wish-draft 草案（建议器产出，未拍板不入库；行 id 拍板日定 W-N）\n\n"
  r = r + "| id | 类目 | 属性 | 值 | 形 | 出处 |\n"
  r = r + "|---|---|---|---|---|---|\n"
  for row in rows {
    r = r +
      "| — | \{row.category} | \{row.attr} | \{row.value} | \{row.kind} | \{row.source} |\n"
  }
  r
}

///|
/// 输入指纹(djb2; 指纹非安全面——跨后端环绕差异如实, 只入 stderr 锚)。
pub fn draft_seed(text : String) -> String {
  let mut h = 5381
  for i in 0..<text.length() {
    h = h * 33 + text[i].to_int()
  }
  "\{h}"
}

///|
/// netlist 腿: protel2 网名保守扫描——"(" 开块, 次行=网名, ")" 收块;
/// $ 自动网跳过; 器件记录节([...] 键值对)天然不咬(只认独行 "(")。
/// 首见序去重。
fn w_netlist_nets(text : String) -> Array[String] {
  let nets : Array[String] = []
  let mut in_net = false
  let mut expect_name = false
  for line0 in w_split_lines(text) {
    let t = w_trim(w_trim_cr(line0))
    if !in_net {
      if t == "(" {
        in_net = true
        expect_name = true
      }
      continue
    }
    if t == ")" {
      in_net = false
      continue
    }
    if expect_name {
      if t != "" && !t.has_prefix("$") && !nets.contains(t) {
        nets.push(t)
      }
      expect_name = false
    }
  }
  nets
}

///|
/// 网名模式规则表 v1(数据非代码候拍)——先专后宽: 2=xtal 3=usb
/// 5=reset 6=wakeup 0=power(电源词表前缀+伏值全名); -1=不抽。
/// VREF 归 power 桶(Required Nets)不双列(单桶分配, 首匹配优先)。
fn w_net_pattern_rule(name : String) -> Int32 {
  if name.contains("XTAL") {
    return 2
  }
  if name.contains("USB") {
    return 3
  }
  if name.has_prefix("RESET") {
    return 5
  }
  if name.has_prefix("WAKEUP") {
    return 6
  }
  let power_prefixes = [
    "GND", "VSS", "VDD", "VCC", "DCDC", "GNDA", "VANA", "VPMC", "VPLL", "VREF",
  ]
  for p in power_prefixes {
    if name.has_prefix(p) {
      return 0
    }
  }
  let volts = ["3V3", "5V", "12V", "1V8", "2V8", "1V1"]
  for v in volts {
    if name == v || name.has_prefix(v) {
      return 0
    }
  }
  -1
}

///|
/// netlist 腿草案: 网名模式→类目聚合(首见序)。Required Nets=结构化
/// 候选(电源网名清单); USB 行=口头(网表分不出专用/复用——语义面缺,
/// 如实降级); RESET/WAKEUP=结构化候选; Crystal=口头。gpio 形网名
/// (J1-NN/PAxx)天然不中模式=不抽。
pub fn draft_from_netlist(text : String) -> Array[DraftRow] {
  let nets = w_netlist_nets(text)
  let names : Array[Array[String]] = []
  let pats : Array[Array[String]] = []
  for _k in 0..<8 {
    names.push([])
    pats.push([])
  }
  for nm in nets {
    let rule = w_net_pattern_rule(nm)
    if rule < 0 {
      continue
    }
    let b = names[rule]
    if !b.contains(nm) {
      b.push(nm)
    }
  }
  let out : Array[DraftRow] = []
  if names[0].length() > 0 {
    out.push({
      category: "Net Rule",
      attr: "Required Nets",
      value: w_join(names[0], ","),
      kind: "结构化",
      source: "规则提取: netlist 网名电源词表(\{names[0].length()} 网)",
    })
  }
  if names[2].length() > 0 {
    out.push({
      category: "Crystal",
      attr: "Osc Pins",
      value: w_join(names[2], ","),
      kind: "口头",
      source: "规则提取: netlist 网名 XTAL",
    })
  }
  if names[3].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "USB0",
      value: "USB 网在位（专用/复用候拍）",
      kind: "口头",
      source: "规则提取: netlist 网名 USB(\{names[3].length()} 网)",
    })
  }
  if names[5].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "RESET",
      value: "复位网在位",
      kind: "结构化",
      source: "规则提取: netlist 网名 RESET",
    })
  }
  if names[6].length() > 0 {
    out.push({
      category: "Pin Assignment",
      attr: "WAKEUP",
      value: "唤醒网在位",
      kind: "结构化",
      source: "规则提取: netlist 网名 WAKEUP",
    })
  }
  out
}
