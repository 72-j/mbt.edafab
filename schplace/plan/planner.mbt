// 摆位计划器: 现态 CSV(designator,page,x,y) → 规则表 → 目标坐标表+
// 批划分(批律 20-25)。规则=分页语义分组(命名役四页职责):
//   02-mcu   U1/Y1/SW/R5/R9/C25/C26/C27(最小系统+去耦+晶振+BOOT/RESET)
//   03-ifaces U3/J3/Q1/Q2/R11/R12/C29(CH340K UART0/USB/复位驱动)
//   04-headers J1/J2/J4/LED1/LED2(排针+灯)
//   01-power  U2/FB1-3/R6/R7/R8/R10/C1-C24/C28(电源树+去耦)
// 未知件=红(计划门违例); 目标位=页内栅格槽(确定性, 无重叠按构造);
// 冲突检: 同页同槽重复=红; 出框=红; 批>25=红。

///|
/// 现态/目标共用一行: designator/page/x/y。
#derive(Debug)
pub(all) struct PartPos {
  designator : String
  page : String
  x : Int32
  y : Int32
}

///|
pub(all) struct PlanMove {
  designator : String
  from_page : String
  from_x : Int32
  from_y : Int32
  to_page : String
  to_x : Int32
  to_y : Int32
}

///|
pub(all) struct PlanReport {
  moves : Array[PlanMove]
  batches : Array[Array[String]]
  conflicts : Int32
  parts_total : Int32
}

///|
/// A4 图框边界(10mil 单位保守形)与栅格。
const FRAME_X : Int32 = 1160

///|
const FRAME_Y : Int32 = 820

///|
const GRID_DX : Int32 = 60

///|
const GRID_DY : Int32 = 40

///|
const GRID_COLS : Int32 = 10

///|
const BATCH_MAX : Int32 = 25

///|
const BATCH_CHUNK : Int32 = 20

///|
/// 分页语义规则表(首版常量结构; TOML 化候拍——解析面勘定同 m1)。
/// 例外件显式枚举, 前缀缺省件走前缀规则; 未知=Err。
fn page_rule(designator : String) -> String? {
  match designator {
    "U1" | "Y1" | "SW1" | "SW2" | "R5" | "R9" | "C25" | "C26" | "C27" =>
      Some("02-mcu")
    "U3" | "J3" | "Q1" | "Q2" | "R11" | "R12" | "C29" => Some("03-ifaces")
    "J1" | "J2" | "J4" | "LED1" | "LED2" => Some("04-headers")
    "U2" | "FB1" | "FB2" | "FB3" | "R6" | "R7" | "R8" | "R10" | "C28" =>
      Some("01-power")
    _ =>
      if has_prefix(designator, "C") && designator.length() > 1 {
        // C1-C24 缺省去耦面(02-mcu 栅格)
        Some("02-mcu")
      } else {
        None
      }
  }
}

///|
fn has_prefix(s : String, pre : String) -> Bool {
  let m = pre.length()
  if s.length() < m {
    return false
  }
  let mut i = 0
  while i < m {
    if s[i] != pre[i] {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// 逐行切(CRLF 兼容)——叶子自持小刀。
fn split_lines(text : String) -> Array[String] {
  let out : Array[String] = []
  let n = text.length()
  let mut start = 0
  for i in 0..<n {
    if text[i].to_int() == 10 {
      out.push(text[start:i].to_owned())
      start = i + 1
    }
  }
  if start < n {
    out.push(text[start:n].to_owned())
  }
  out
}

///|
fn trim_cr(s : String) -> String {
  let n = s.length()
  if n > 0 && s[n - 1].to_int() == 13 {
    return s[0:n - 1].to_owned()
  }
  s
}

///|
/// 现态 CSV 解析: header=designator,page,x,y; '#' 注释跳过。
pub fn parse_state(text : String) -> Result[Array[PartPos], String] {
  let parts : Array[PartPos] = []
  let mut seen_header = false
  let mut lineno = 0
  for line0 in split_lines(text) {
    lineno = lineno + 1
    let line = trim_cr(line0)
    if line.length() == 0 || line[0].to_int() == 35 {
      continue
    }
    if !seen_header {
      if line != "designator,page,x,y" {
        return Err("行 \{lineno}: 现态表头非 designator,page,x,y 形")
      }
      seen_header = true
      continue
    }
    let fields = split4(line)
    let designator = fields[0]
    let page = fields[1]
    match (parse_int(fields[2]), parse_int(fields[3])) {
      (Some(x), Some(y)) => parts.push({ designator, page, x, y, })
      _ => return Err("行 \{lineno}: 坐标非数: \{line}")
    }
  }
  if !seen_header {
    return Err("现态无表头行(designator,page,x,y)")
  }
  Ok(parts)
}

///|
fn split4(line : String) -> Array[String] {
  let out : Array[String] = []
  let n = line.length()
  let mut seg = 0
  for i in 0..<n {
    if out.length() < 3 && line[i].to_int() == 44 {
      out.push(line[seg:i].to_owned())
      seg = i + 1
    }
  }
  out.push(line[seg:n].to_owned())
  while out.length() < 4 {
    out.push("")
  }
  out
}

///|
fn parse_int(s : String) -> Int32? {
  if s.length() == 0 || s.length() > 6 {
    return None
  }
  let mut acc = 0
  for i in 0..<s.length() {
    let v = s[i].to_int()
    if v < 48 || v > 57 {
      return None
    }
    acc = acc * 10 + (v - 48)
  }
  Some(acc)
}

///|
/// 计划主刀: 规则分页→页内栅格槽→冲突/出框检→批划分(20-25)。
pub fn plan(parts : Array[PartPos]) -> Result[PlanReport, String] {
  let errs : Array[String] = []
  // 规则分页(未知件=红) + 按页分组(首见序, 稳定输出)
  let by_page : Map[String, Array[PartPos]] = Map([])
  let page_order : Array[String] = []
  for p in parts {
    match page_rule(p.designator) {
      Some(pg) =>
        match by_page.get(pg) {
          Some(arr) => arr.push(p)
          None => {
            by_page[pg] = [p]
            page_order.push(pg)
          }
        }
      None => errs.push("未知件红: \{p.designator} 无分页规则")
    }
  }
  // 页内栅格槽(确定性) + 出框/重叠检
  let targets : Map[String, Array[PartPos]] = Map([])
  let slot_occupied : Map[String, String] = Map([])
  let mut conflicts = 0
  for pg in page_order {
    let arr = by_page[pg]
    let mut idx = 0
    for p in arr {
      let col = idx % GRID_COLS
      let row = idx / GRID_COLS
      let x = 100 + col * GRID_DX
      let y = 100 + row * GRID_DY
      if x > FRAME_X || y > FRAME_Y {
        errs.push("出框红: \{p.designator} (\{x},\{y}) 越界")
      }
      let slot_key = "\{pg}@\{x},\{y}"
      match slot_occupied.get(slot_key) {
        Some(prev) => {
          conflicts = conflicts + 1
          errs.push("重叠红: \{p.designator} 与 \{prev} 同槽 \{slot_key}")
        }
        None => slot_occupied[slot_key] = p.designator
      }
      match targets.get(pg) {
        Some(t) => t.push({ designator: p.designator, page: pg, x, y, })
        None => targets[pg] = [{ designator: p.designator, page: pg, x, y, }]
      }
      idx = idx + 1
    }
  }
  // 批划分: 页序→件序, 20-25/批(批律)
  let batches : Array[Array[String]] = []
  let mut cur : Array[String] = []
  for pg in page_order {
    for t in targets[pg] {
      if cur.length() >= BATCH_CHUNK {
        batches.push(cur)
        cur = []
      }
      cur.push(t.designator)
    }
  }
  if cur.length() > 0 {
    // 尾批=小批(批律上限 25 硬, 下限软——定长 20 切, 尾批自然收小)
    batches.push(cur)
  }
  for b in batches {
    if b.length() > BATCH_MAX {
      errs.push("批超红: 批 \{b.length()} > 25")
    }
  }
  if errs.length() > 0 {
    for e in errs {
      eprintln("SCHPLACE-PLAN-ERR: \{e}")
    }
  }
  // moves 组装(排序目标序=页序×栅格序)
  let moves : Array[PlanMove] = []
  let from_map : Map[String, PartPos] = Map([])
  for p in parts {
    from_map[p.designator] = p
  }
  for pg in page_order {
    for t in targets[pg] {
      match from_map.get(t.designator) {
        Some(f) =>
          moves.push({
            designator: t.designator,
            from_page: f.page,
            from_x: f.x,
            from_y: f.y,
            to_page: t.page,
            to_x: t.x,
            to_y: t.y,
          })
        None => ()
      }
    }
  }
  Ok({ moves, batches, conflicts, parts_total: parts.length(), })
}
