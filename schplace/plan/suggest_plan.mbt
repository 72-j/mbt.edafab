// suggest_plan: planner v2 接布点面(拍板 2026-12-25 用户令: 拍①例外
// 落笔+v2 布点重排)。布点真源=rules suggest 报告(文件拷贝律——
// rules 产物 JSON 喂入, 零 import 边, pdfx 先例)。链: parse_suggest
// (保守行扫描——placement 每件一行形, 无 JSON 依赖)→plan_with_suggest
// (页=布点; 批=页组[拍板④], 页内超 20 切——批律 25 硬; 栅格槽机器
// 同 v1)。v1 plan() 保留(--suggest 缺席 fallback)。

///|
/// 布点建议行(rules report placement[] 单件)。
pub(all) struct SuggestPlace {
  designator : String
  page : String
  basis : String
  resolved : Bool
  // 件网成员表(2026-12-25 p-v3: rules JSON 可选键, 旧报告缺键=空表
  // ——契约兼容演化, zone 投票真源)
  nets : Array[String]
  // 脚级网表(2026-12-26 v3.1: 脚号→网名, rules JSON 可选键; 旗点/
  // 引线计划真源——拍甲幻网事故反面: 执行面不再自拼脚网表)
  pin_nets : Array[(String, String)]
}

///|
/// 子串查找(手扫——String index_of 面不依赖)。
fn find_sub(hay : String, needle : String, from : Int32) -> Int32? {
  let n = hay.length()
  let m = needle.length()
  if m == 0 || from > n - m {
    return None
  }
  let mut i = from
  while i <= n - m {
    let mut ok = true
    let mut k = 0
    while k < m {
      if hay[i + k] != needle[k] {
        ok = false
        break
      }
      k = k + 1
    }
    if ok {
      return Some(i)
    }
    i = i + 1
  }
  None
}

///|
/// 行内字符串字段提取: "key": "value" 形(值域无转义词面——
/// designator/page/basis 皆词表 ASCII)。
fn str_field(line : String, key : String) -> String? {
  let needle = "\"" + key + "\": \""
  match find_sub(line, needle, 0) {
    Some(start) => {
      let vstart = start + needle.length()
      let mut i = vstart
      let n = line.length()
      while i < n {
        if line[i].to_int() == 34 {
          return Some(line[vstart:i].to_owned())
        }
        i = i + 1
      }
      None
    }
    None => None
  }
}

///|
/// 行内 Bool 字段提取: "key": true|false。
fn bool_field(line : String, key : String) -> Bool? {
  let needle = "\"" + key + "\": "
  match find_sub(line, needle, 0) {
    Some(start) => {
      let vstart = start + needle.length()
      if find_sub(line, "true", vstart) == Some(vstart) {
        Some(true)
      } else if find_sub(line, "false", vstart) == Some(vstart) {
        Some(false)
      } else {
        None
      }
    }
    None => None
  }
}

///|
/// 行内字符串数组字段提取: "key": ["a", "b"] 形(值域词表 ASCII——
/// nets/zone 名; 缺键=None, 消费面定缺省)。
fn str_array_field(line : String, key : String) -> Array[String]? {
  let needle = "\"" + key + "\": ["
  match find_sub(line, needle, 0) {
    Some(start) => {
      let out : Array[String] = []
      let n = line.length()
      let mut i = start + needle.length()
      while i < n {
        let c = line[i].to_int()
        if c == 93 {
          // ']' 收数组
          return Some(out)
        } else if c == 34 {
          // '"' 词元起
          let vstart = i + 1
          let mut j = vstart
          while j < n && line[j].to_int() != 34 {
            j = j + 1
          }
          out.push(line[vstart:j].to_owned())
          i = j + 1
        } else {
          i = i + 1
        }
      }
      Some(out)
    }
    None => None
  }
}

///|
/// 行内脚级网表提取: "pin_nets": {"1": "5V", "2": "GND"} 形(缺键=空表
/// ——旧报告契约兼容)。
fn pin_nets_field(line : String, key : String) -> Array[(String, String)] {
  let needle = "\"" + key + "\": {"
  match find_sub(line, needle, 0) {
    Some(start) => {
      let out : Array[(String, String)] = []
      let n = line.length()
      let mut i = start + needle.length()
      let mut closed = false
      while i < n && !closed {
        let c = line[i].to_int()
        if c == 125 {
          closed = true
        } else if c == 34 {
          let ks = i + 1
          let mut j = ks
          while j < n && line[j].to_int() != 34 {
            j = j + 1
          }
          let k = line[ks:j].to_owned()
          let mut m = j + 1
          while m < n && line[m].to_int() != 58 {
            m = m + 1
          }
          // 冒号后跳空白到值引号("1": "GND" 形)
          let mut vs = m + 1
          while vs < n && line[vs].to_int() != 34 {
            vs = vs + 1
          }
          // 值终点=起点引号的下一字符起搜闭合引号
          let mut q = vs + 1
          while q < n && line[q].to_int() != 34 {
            q = q + 1
          }
          out.push((k, line[vs + 1:q].to_owned()))
          i = q + 1
        } else {
          i = i + 1
        }
      }
      out
    }
    None => []
  }
}

///|
/// 布点报告解析: placement[] 每件一行形(rules emit_plan 行结构)。
/// 红形=行字段缺(designator/page)。
pub fn parse_suggest(text : String) -> Result[Array[SuggestPlace], String] {
  let out : Array[SuggestPlace] = []
  for line0 in split_lines(text) {
    let line = trim_cr(line0)
    if find_sub(line, "\"designator\"", 0) == None {
      continue
    }
    let d = match str_field(line, "designator") {
      Some(v) => v
      None => return Err("布点行 designator 缺: \{line}")
    }
    let pg = match str_field(line, "page") {
      Some(v) => v
      None => return Err("布点行 page 缺: \{line}")
    }
    let basis = match str_field(line, "basis") {
      Some(v) => v
      None => ""
    }
    let resolved = match bool_field(line, "resolved") {
      Some(v) => v
      None => return Err("布点行 resolved 缺: \{line}")
    }
    let nets = match str_array_field(line, "nets") {
      Some(a) => a
      None => []
    }
    let pin_nets = pin_nets_field(line, "pin_nets")
    out.push({ designator: d, page: pg, basis, resolved, nets, pin_nets, })
  }
  Ok(out)
}

///|
/// 本地字典序刀(sem.lex_cmp 同形拷贝——域 import 边纪律: schplace
/// 不 import sem, 罐不跨包同款)。
fn lex_cmp2(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for k in 0..<n {
    let ca = a[k].to_int()
    let cb = b[k].to_int()
    if ca != cb {
      return ca - cb
    }
  }
  a.length() - b.length()
}

///|
/// 计划主刀 v2: 布点分页→页内栅格槽→冲突/出框检→批=页组(拍板④,
/// 页内超 20 切——批律 25 硬)。红形(全计 conflicts→verdict FAIL
/// ——执行面比 v1 stderr 形更严): 布点缺席(现态有而报告无)/
/// 布点未解(resolved=false)/布点重名(报告面重)/出框/重叠/批超。
pub fn plan_with_suggest(
  parts : Array[PartPos],
  suggest : Array[SuggestPlace],
) -> Result[PlanReport, String] {
  let errs : Array[String] = []
  let mut conflicts = 0
  let smap : Map[String, SuggestPlace] = Map([])
  for s in suggest {
    match smap.get(s.designator) {
      Some(_) => {
        errs.push("布点重名红: \{s.designator} 报告面重复")
        conflicts = conflicts + 1
      }
      None => smap[s.designator] = s
    }
  }
  // 布点分页(页序=lex 序——01<02<03<04 规范页序)
  let by_page : Map[String, Array[PartPos]] = Map([])
  let pages : Array[String] = []
  for p in parts {
    match smap.get(p.designator) {
      None => {
        errs.push("布点缺席红: \{p.designator} 建议报告无此件")
        conflicts = conflicts + 1
      }
      Some(s) =>
        if s.resolved && s.page != "" {
          match by_page.get(s.page) {
            Some(arr) => arr.push(p)
            None => {
              by_page[s.page] = [p]
              pages.push(s.page)
            }
          }
        } else {
          errs.push("布点未解红: \{p.designator} 二义红未拍板")
          conflicts = conflicts + 1
        }
    }
  }
  pages.sort_by(lex_cmp2)
  // 页内栅格槽(同 v1 机器: 确定性无重叠按构造)+出框/重叠检
  let targets : Map[String, Array[PartPos]] = Map([])
  let slot_occupied : Map[String, String] = Map([])
  for pg in pages {
    let arr = by_page[pg]
    let mut idx = 0
    for p in arr {
      let col = idx % GRID_COLS
      let row = idx / GRID_COLS
      let x = 100 + col * GRID_DX
      let y = 100 + row * GRID_DY
      if x > FRAME_X || y > FRAME_Y {
        errs.push("出框红: \{p.designator} (\{x},\{y}) 越界")
        conflicts = conflicts + 1
      }
      let slot_key = "\{pg}@\{x},\{y}"
      match slot_occupied.get(slot_key) {
        Some(prev) => {
          errs.push("重叠红: \{p.designator} 与 \{prev} 同槽 \{slot_key}")
          conflicts = conflicts + 1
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
  // 批=页组(拍板④): 页内连续, 超 20 页内切——批不跨页(漂移归因
  // 按页好查); 批律 25 硬
  let batches : Array[Array[String]] = []
  for pg in pages {
    let arr = targets[pg]
    let mut cur : Array[String] = []
    for t in arr {
      if cur.length() >= BATCH_CHUNK {
        batches.push(cur)
        cur = []
      }
      cur.push(t.designator)
    }
    if cur.length() > 0 {
      batches.push(cur)
    }
  }
  for b in batches {
    if b.length() > BATCH_MAX {
      errs.push("批超红: 批 \{b.length()} > 25")
      conflicts = conflicts + 1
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
  for pg in pages {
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
