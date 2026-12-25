// 回放砧台: 脚本驱动泵→轨迹→JSON 产物(REGEN 件); 差分=同脚本两跑
// 逐字节等(确定性三柱直证)。回放输入全量落盘律=藏精面。

///|
/// 轨迹 JSON 发射(lines 全 ASCII——designator/批号/判词域)。
pub fn emit_trace_json(lines : Array[String]) -> String {
  let buf : Array[String] = []
  buf.push("{\"rev\":\"A\",\"trace\":[")
  let strs : Array[String] = []
  for l in lines {
    strs.push("\"\{l}\"")
  }
  buf.push(strs.join(","))
  buf.push("]}")
  buf.join("")
}

///|
/// 轨迹对拍: 两跑逐字节等=PASS(差分砧台判词面)。
pub fn replay_identical(a : Array[String], b : Array[String]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  let mut i = 0
  while i < a.length() {
    if a[i] != b[i] {
      return false
    }
    i = i + 1
  }
  true
}
