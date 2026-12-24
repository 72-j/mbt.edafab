// audit_emit: 审计面 JSON 产物发射(stdout 重定向即产物=REGEN 形)。
// 手拼保守形(同 plan_emit); 错误消息可能内嵌外来网名——走
// json_escape 兜引号/反斜杠(plan 面词表自控故未设此刀)。

///|
/// JSON 字符串转义: 反斜杠与引号垫背(控制字符域外——网名/错误词面)。
fn json_escape(s : String) -> String {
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
/// audit 产物: {"rev":"A","nets":N,"exp":N,"extra":N,"single":N,
/// "errors":[...]}。
pub fn emit_audit_json(report : AuditReport) -> String {
  let buf : Array[String] = []
  buf.push(
    "{\"rev\":\"A\",\"nets\":\{report.nets_total},\"exp\":\{report.exp_total},\"extra\":\{report.extra},\"single\":\{report.singles},\"errors\":[",
  )
  let err_strs : Array[String] = []
  for e in report.errors {
    err_strs.push("\"\{json_escape(e)}\"")
  }
  buf.push(err_strs.join(","))
  buf.push("]}")
  buf.join("")
}

///|
/// netdiff 产物: {"added":[..],"removed":[..],"changed":[{"net":..,
/// "added":[..],"removed":[..]}]}。
pub fn emit_netdiff_json(diff : NetDiff) -> String {
  let buf : Array[String] = []
  buf.push("{\"added\":[")
  buf.push(diff.added.map(fn(n) { "\"\{json_escape(n)}\"" }).join(","))
  buf.push("],\"removed\":[")
  buf.push(diff.removed.map(fn(n) { "\"\{json_escape(n)}\"" }).join(","))
  buf.push("],\"changed\":[")
  let ch_strs : Array[String] = []
  for c in diff.changed {
    let add_strs : Array[String] = []
    for x in c.added {
      add_strs.push("\"\{json_escape(x)}\"")
    }
    let rem_strs : Array[String] = []
    for x in c.removed {
      rem_strs.push("\"\{json_escape(x)}\"")
    }
    ch_strs.push(
      "{\"net\":\"\{json_escape(c.net)}\",\"added\":[\{add_strs.join(",")}],\"removed\":[\{rem_strs.join(",")}]}",
    )
  }
  buf.push(ch_strs.join(","))
  buf.push("]}")
  buf.join("")
}
