// scaffold: .eprj3 骨架计划发射(纯计算, 零 API 依赖)——命名役
// 方法内建: 四页语义分页(NN-功能 小写连字符形)+标题栏锚+版本尾
// -A 三承载(文件名/Version/时间戳分账)。

///|
/// 一页骨架: 页文件名(NN-功能.esch2)+标题栏页职责(英文短语)。
#derive(Debug)
pub(all) struct ScaffoldPage {
  file : String
  title : String
}

///|
/// 工程骨架计划: 工程名+版本+四页+原理图目录/PCB/拼板命名形。
pub(all) struct ScaffoldPlan {
  project : String
  rev : String
  schematic_dir : String
  pages : Array[ScaffoldPage]
  pcb : String
  panel : String
}

///|
/// 骨架生成(命名役议定四页形; 版本尾 -A):
///   01-power  电源树 / 02-mcu  最小系统 /
///   03-ifaces 接口    / 04-headers 排针。
/// 工程名守形: 非空+无空白(EDA 文件名域)。
pub fn make_scaffold(project : String) -> Result[ScaffoldPlan, String] {
  if project.length() == 0 {
    return Err("工程名空")
  }
  let n = project.length()
  for i in 0..<n {
    let c = project[i].to_int()
    if c == 32 || c == 9 {
      return Err("工程名含空白: \{project}")
    }
  }
  let base = "\{project}-A"
  let pages : Array[ScaffoldPage] = [
    { file: "01-power.esch2", title: "Power tree: 5V 3V3 3V3A rails", },
    { file: "02-mcu.esch2", title: "HPM5361ICF1 minimum system", },
    { file: "03-ifaces.esch2", title: "CH340K UART0 JTAG USB0", },
    { file: "04-headers.esch2", title: "J1 J2 2x22 headers LEDs", },
  ]
  Ok({
    project,
    rev: "A",
    schematic_dir: "sch/\{base}",
    pages,
    pcb: "pcb/\{base}.epcb2",
    panel: "panel/\{base}.epan2",
  })
}

///|
/// 骨架产物发射: {project,rev,schematic-dir,pages:[{file,title}..],
/// pcb,panel}。title 走 json_escape(本形词表无引号, 刀在 auditlib
/// 同族自持——planlib 叶子纪律)。
fn json_escape_s(s : String) -> String {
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
pub fn emit_scaffold_json(plan : ScaffoldPlan) -> String {
  let buf : Array[String] = []
  buf.push(
    "{\"project\":\"\{json_escape_s(plan.project)}\",\"rev\":\"\{plan.rev}\",\"schematic-dir\":\"\{plan.schematic_dir}\",\"pages\":[",
  )
  let page_strs : Array[String] = []
  for p in plan.pages {
    page_strs.push(
      "{\"file\":\"\{p.file}\",\"title\":\"\{json_escape_s(p.title)}\"}",
    )
  }
  buf.push(page_strs.join(","))
  buf.push("],\"pcb\":\"\{plan.pcb}\",\"panel\":\"\{plan.panel}\"}")
  buf.join("")
}
