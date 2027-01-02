// devices_parse: netlist 头节方括号器件记录解析(d2 devices-ingest
// v1)——现役 parse_protel2 对 '[' 记录整段跳过(audit 面不消费),
// 本件=同方言族新面: '[' 开块→键/值行交替制→']' 收块。字段面=
// 现勘白捡富面(d1 缺口①半清): FOOTPRINT/PARTTYPE(=value) 双列
// netlist 头节早已捕获。未知键忽略(TOML 演进纪律: 旧件恒可读);
// 块界免疫刀同 parse_protel2: 只认独占 '[' / ']' 单字符行, 记录
// 内嵌 '[' 文本不咬。交替制: 空行在值位=空值(Channel ID/Group ID
// 空值形), 在键位=方言分隔噪声(金样本 79 行实证: PROTEL 记录尾
// 空气行+'*' 块尾标记——容差跳); DESIGNATOR 缺席/重复=Err(门红脸
// 面)。

///|
/// 器件记录(头节一方括号块; v1 七字段——designator 必, 余缺席=空
/// 串如实显形, 发射面空值键缺省)。
#derive(Debug)
pub(all) struct DeviceRecord {
  designator : String
  value : String // PARTTYPE
  footprint : String // FOOTPRINT
  description : String // DESCRIPTION
  symbol : String // Symbol
  kind : String // Component Kind
  bom : String // Add into BOM
}

///|
/// 空记录(记录起点复位用)。
fn empty_record() -> DeviceRecord {
  {
    designator: "",
    value: "",
    footprint: "",
    description: "",
    symbol: "",
    kind: "",
    bom: "",
  }
}

///|
/// 字段分派(白捡七键; 未知键落空=忽略, 恒可读)。
fn assign_field(key : String, val : String, cur : DeviceRecord) -> DeviceRecord {
  if key == "DESIGNATOR" {
    return { ..cur, designator: val, }
  }
  if key == "PARTTYPE" {
    return { ..cur, value: val, }
  }
  if key == "FOOTPRINT" {
    return { ..cur, footprint: val, }
  }
  if key == "DESCRIPTION" {
    return { ..cur, description: val, }
  }
  if key == "Symbol" {
    return { ..cur, symbol: val, }
  }
  if key == "Component Kind" {
    return { ..cur, kind: val, }
  }
  if key == "Add into BOM" {
    return { ..cur, bom: val, }
  }
  cur
}

///|
/// 头节方括号记录解析(交替制; 网块 '(' 区与头部杂行静默跳——本件
/// 只吃独占 '[' / ']' 行)。
pub fn parse_devices_records(
  text : String,
) -> Result[Array[DeviceRecord], String] {
  let records : Array[DeviceRecord] = []
  let seen : Map[String, Bool] = Map([])
  let mut in_rec = false
  let mut want_key = false
  let mut cur_key = ""
  let mut cur : DeviceRecord = empty_record()
  let mut lineno = 0
  for line0 in split_lines(text) {
    lineno = lineno + 1
    let line = trim_cr(line0)
    let t = trim_both(line)
    if t.length() == 1 && t[0].to_int() == 91 {
      // 独占 '[' 开记录
      if in_rec {
        return Err(
          "行 \{lineno}: 记录嵌套(上一记录 DESIGNATOR=\{cur.designator} 未闭合)",
        )
      }
      in_rec = true
      want_key = true
      cur_key = ""
      cur = empty_record()
      continue
    }
    if t.length() == 1 && t[0].to_int() == 93 {
      // 独占 ']' 收记录
      if in_rec {
        if cur.designator.length() == 0 {
          return Err("行 \{lineno}: 记录缺 DESIGNATOR(门红脸面)")
        }
        match seen.get(cur.designator) {
          Some(_) =>
            return Err("行 \{lineno}: DESIGNATOR 重复: \{cur.designator}")
          None => seen[cur.designator] = true
        }
        records.push(cur)
        in_rec = false
      }
      continue
    }
    if !in_rec {
      continue
    }
    // 记录内键/值交替制
    if want_key {
      if t.length() == 0 {
        // 方言容差: 键位空气行=记录分隔噪声(金样本 79 行实证——
        // PROTEL 记录尾空气行; 值位空行才是空值面), 跳过保持键位
        continue
      }
      if t == "*" {
        // PROTEL 块尾标记行(键位噪声, 金样本实证), 跳
        continue
      }
      cur_key = t
      want_key = false
    } else {
      // 值行: 空行=空值(Channel ID/Group ID 空值形)
      cur = assign_field(cur_key, t, cur)
      want_key = true
    }
  }
  if in_rec {
    return Err("记录未闭合(DESIGNATOR=\{cur.designator})")
  }
  Ok(records)
}
