// bom_emit: BOM 派生件门锁(d3)——d1 §四裁定: 真源立后 BOM=派生件
// 非独立手编面。bom∈{yes,no} 校验(违章=Err 带件号显形——手改=破门
// 面数据红脸); bom=yes 过滤→BomRow(designator/value/footprint/
// quantity=1 恒 v1, 多件位号候 v2); CSV 发射(csv_escape 引号垫背)。

///|
/// BOM 行(派生件——quantity=1 恒 v1)。
#derive(Debug)
pub struct BomRow {
  value : String
  footprint : String
  quantity : Int32
  designators : Array[String]
}

///|
/// BOM 门: bom 值校验(∈{yes,no})+yes 过滤——违章=Err 带件号。
pub fn bom_gate(records : Array[DeviceRecord]) -> Result[Array[BomRow], String] {
  let rows : Array[BomRow] = []
  for r in records {
    if r.bom == "yes" {
      let mut found = false
      for i in 0..<rows.length() {
        if rows[i].value == r.value && rows[i].footprint == r.footprint {
          rows[i].designators.push(r.designator)
          rows[i] = { ..rows[i], quantity: rows[i].quantity + 1 }
          found = true
          break
        }
      }
      if !found {
        rows.push({
          value: r.value,
          footprint: r.footprint,
          quantity: 1,
          designators: [r.designator],
        })
      }
    } else if r.bom != "no" {
      return Err("BOM 值违章: \{r.designator} bom=\"\{r.bom}\"(∈{yes,no})")
    }
  }
  Ok(rows)
}

///|
/// CSV 字段转义: 含逗号/引号的值引号包+内部引号翻倍(保守形)。
fn csv_field(s : String) -> String {
  let need = s.contains(",") || s.contains("\"")
  if !need {
    return s
  }
  let buf : Array[String] = ["\""]
  let n = s.length()
  for i in 0..<n {
    let c = s[i].to_int()
    if c == 34 {
      buf.push("\"\"")
    } else {
      buf.push(s[i:i + 1].to_owned())
    }
  }
  buf.push("\"")
  buf.join("")
}

///|
/// BOM CSV 发射: 表头 value,footprint,quantity,designators+行
/// (designators=位号逗号拼——引号包)。
pub fn emit_bom_csv(rows : Array[BomRow]) -> String {
  let buf : Array[String] = ["value,footprint,quantity,designators"]
  for r in rows {
    let ds = r.designators.join(",")
    buf.push(
      "\{csv_field(r.value)},\{csv_field(r.footprint)},\{r.quantity},\{csv_field(ds)}",
    )
  }
  buf.join("\n") + "\n"
}
