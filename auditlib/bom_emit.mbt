// bom_emit: BOM 派生件门锁(d3)——d1 §四裁定: 真源立后 BOM=派生件
// 非独立手编面。bom∈{yes,no} 校验(违章=Err 带件号显形——手改=破门
// 面数据红脸); bom=yes 过滤→BomRow(designator/value/footprint/
// quantity=1 恒 v1, 多件位号候 v2); CSV 发射(csv_escape 引号垫背)。

///|
/// BOM 行(派生件——quantity=1 恒 v1)。
#derive(Debug)
pub struct BomRow {
  designator : String
  value : String
  footprint : String
  quantity : Int32
}

///|
/// BOM 门: bom 值校验(∈{yes,no})+yes 过滤——违章=Err 带件号。
pub fn bom_gate(records : Array[DeviceRecord]) -> Result[Array[BomRow], String] {
  let rows : Array[BomRow] = []
  for r in records {
    if r.bom == "yes" {
      rows.push({
        designator: r.designator,
        value: r.value,
        footprint: r.footprint,
        quantity: 1,
      })
    } else if r.bom != "no" {
      return Err(
        "BOM 值违章: \{r.designator} bom=\"\{r.bom}\"(∈{yes,no})",
      )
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
/// BOM CSV 发射: 表头 designator,value,footprint,quantity+行。
pub fn emit_bom_csv(rows : Array[BomRow]) -> String {
  let buf : Array[String] = ["designator,value,footprint,quantity"]
  for r in rows {
    buf.push(
      "\{csv_field(r.designator)},\{csv_field(r.value)},\{csv_field(r.footprint)},\{r.quantity}",
    )
  }
  buf.join("\n") + "\n"
}
