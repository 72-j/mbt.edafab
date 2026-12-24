///|
/// JSON 产物发射(stdout 重定向即产物=REGEN 形): {rev, source,
/// rows, expect-nets}。手拼保守形(字段全 ASCII 键, note 中文原样
/// UTF-8 内联, 本 profile 词表无引号/反斜杠字符)。
pub fn emit_plan_json(rows : Array[PinRow], nets : ExpectNets) -> String {
  let buf : Array[String] = []
  buf.push("{\"rev\":\"A\",\"source\":\"pinplan\",\"rows\":[")
  let row_strs : Array[String] = []
  for r in rows {
    row_strs.push(
      "{\"pin\":\{r.pin},\"name\":\"\{r.name}\",\"net\":\"\{r.net}\",\"note\":\"\{r.note}\"}",
    )
  }
  buf.push(row_strs.join(","))
  buf.push("],\"expect-nets\":{")
  let net_strs : Array[String] = []
  for name in nets.names {
    let members = nets.members.get(name)
    let pins_str = match members {
      Some(arr) => {
        let xs : Array[String] = []
        for p in arr {
          xs.push("\{p}")
        }
        xs.join(",")
      }
      None => ""
    }
    net_strs.push("\"\{name}\":[\{pins_str}]")
  }
  buf.push(net_strs.join(","))
  buf.push("}}")
  buf.join("")
}
