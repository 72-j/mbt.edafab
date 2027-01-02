// devices_emit: devices.toml 发射(d2)——手拼保守形(audit_emit 同款);
// TOML basic string 转义=引号/反斜杠垫背(器件描述面; 控制字符域外)。
// 空值键不发射(值空=键缺席——消费面缺省, TOML 演进纪律: 新键起步
// 可选); page 联接腿=--placement 真实现态映射, 缺项=该件 page 键
// 缺省(守恒门在 command 层咬)。

///|
/// TOML 字符串转义: 反斜杠与引号垫背(audit_emit json_escape 同款形)。
fn toml_escape(s : String) -> String {
  let buf : Array[String] = []
  let n = s.length()
  for i in 0..<n {
    let c = s[i].to_int()
    if c == 34 {
      buf.push("\\\"")
    } else if c == 92 {
      buf.push("\\\\")
    } else {
      buf.push(s[i:i + 1].to_owned())
    }
  }
  buf.join("")
}

///|
/// devices.toml 发射: [[device]] 块×N——机器事实面(手改=破门);
/// REGEN 源=netlist 头节方括号记录+placement 联接。
pub fn emit_devices_toml(
  records : Array[DeviceRecord],
  page_map : Map[String, String],
) -> String {
  let buf : Array[String] = []
  buf.push(
    "# devices.toml —— 元器件真源 v1(d2 devices-ingest 机器发射)",
  )
  buf.push(
    "# 手改=破门; REGEN 源=netlist 头节方括号记录+placement 联接腿",
  )
  for r in records {
    buf.push("")
    buf.push("[[device]]")
    buf.push("designator = \"\{toml_escape(r.designator)}\"")
    if r.value.length() > 0 {
      buf.push("value = \"\{toml_escape(r.value)}\"")
    }
    if r.footprint.length() > 0 {
      buf.push("footprint = \"\{toml_escape(r.footprint)}\"")
    }
    if r.description.length() > 0 {
      buf.push("description = \"\{toml_escape(r.description)}\"")
    }
    if r.symbol.length() > 0 {
      buf.push("symbol = \"\{toml_escape(r.symbol)}\"")
    }
    if r.kind.length() > 0 {
      buf.push("kind = \"\{toml_escape(r.kind)}\"")
    }
    if r.bom.length() > 0 {
      buf.push("bom = \"\{toml_escape(r.bom)}\"")
    }
    match page_map.get(r.designator) {
      Some(p) => buf.push("page = \"\{toml_escape(p)}\"")
      None => ()
    }
  }
  buf.join("\n") + "\n"
}
