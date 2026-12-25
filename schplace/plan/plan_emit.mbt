// 计划产物发射(stdout 重定向即产物=REGEN 形): {rev,parts,batches,
// moves}。手拼保守形(designator/page 词表 ASCII 安全)。

///|
pub fn emit_plan_json(report : PlanReport) -> String {
  let buf : Array[String] = []
  buf.push(
    "{\"rev\":\"A\",\"parts\":\{report.parts_total},\"batches\":\{report.batches.length()},\"conflicts\":\{report.conflicts},\"moves\":[",
  )
  let mv_strs : Array[String] = []
  for m in report.moves {
    mv_strs.push(
      "{\"d\":\"\{m.designator}\",\"from\":\"\{m.from_page},\{m.from_x},\{m.from_y}\",\"to\":\"\{m.to_page},\{m.to_x},\{m.to_y}\"}",
    )
  }
  buf.push(mv_strs.join(","))
  buf.push("],\"batches\":[")
  let b_strs : Array[String] = []
  for b in report.batches {
    let ds : Array[String] = []
    for d in b {
      ds.push("\"\{d}\"")
    }
    b_strs.push("[\{ds.join(",")}]")
  }
  buf.push(b_strs.join(","))
  buf.push("]}")
  buf.join("")
}
