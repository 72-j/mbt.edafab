///|
/// m4 表格带解析: 方言 v1 的 GFM 表→列语义认领→结构行记录。
/// 语义类: 0=空 1=脚号(纯数字) 2=名(大写起, [A-Z][A-Za-z0-9_]*)
/// 3=异(乱码/杂)。行接受律(pinout 配对形): 恰 2 脚号+恰 2 名+余空
/// +序守恒(名<号<号<名)——不合=拒(歧义三类显形: 跨页表头/合并格/
/// 列认领, 候 AI 缝 --ai 增强面)。脚号域=1..999 松界, 1..N 覆盖守
/// 恒住 m5 合账。

///|
pub(all) struct PinPair {
  page : Int32
  left_name : String
  left_num : Int32
  right_num : Int32
  right_name : String
}

///|
pub(all) struct TableScan {
  tables : Int32
  rows : Int32
  accepted : Int32
  pairs : Array[PinPair]
}

///|
/// 语义类判定(全 ASCII 面保守形)。
fn cell_class(s : String) -> Int32 {
  let t = trim_str(s)
  if t == "" {
    return 0
  }
  let chars : Array[Char] = []
  for ch in t {
    chars.push(ch)
  }
  let mut all_digits = chars.length() > 0
  for ch in chars {
    let ci = ch.to_int()
    if ci < 0x30 || ci > 0x39 {
      all_digits = false
      break
    }
  }
  if all_digits {
    return 1
  }
  // 名面: 首字符 A-Z, 余 A-Za-z0-9_
  let c0 = chars[0].to_int()
  if c0 >= 0x41 && c0 <= 0x5A {
    let mut ok = true
    for ch in chars {
      let ci = ch.to_int()
      let okc = (ci >= 0x41 && ci <= 0x5A) ||
        (ci >= 0x61 && ci <= 0x7A) ||
        (ci >= 0x30 && ci <= 0x39) ||
        ci == 0x5F ||
        ci == 0x2F
      if !okc {
        ok = false
        break
      }
    }
    if ok {
      return 2
    }
  }
  3
}

///|
fn trim_str(s : String) -> String {
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  let n = chars.length()
  let mut lo = 0
  let mut hi = n
  while lo < hi && chars[lo] == ' ' {
    lo = lo + 1
  }
  while hi > lo && chars[hi - 1] == ' ' {
    hi = hi - 1
  }
  let out : Array[Char] = []
  for k in lo..<hi {
    out.push(chars[k])
  }
  let mut r = ""
  for ch in out {
    r = r + "\{ch}"
  }
  r
}

///|
/// GFM 分隔行判别(| --- | ... |)——gfm_cells 对分隔行返 None(与
/// 普通非表行同形), 本判别专供表头后下一行认表用。
fn is_gfm_sep(line : String) -> Bool {
  let t = trim_str(line)
  if t.length() < 3 {
    return false
  }
  let chars : Array[Char] = []
  for ch in t {
    chars.push(ch)
  }
  if chars[0] != '|' || chars[chars.length() - 1] != '|' {
    return false
  }
  let segs = t.split("|").collect()
  let mut sep_only = segs.length() > 0
  for s in segs {
    let c = trim_str(s.to_owned())
    if c != "" && c != "---" {
      sep_only = false
      break
    }
  }
  sep_only
}

///|
fn str_to_int(s : String) -> Int32 {
  let mut v = 0
  for ch in s {
    let ci = ch.to_int()
    if ci >= 0x30 && ci <= 0x39 {
      v = v * 10 + (ci - 0x30)
    }
  }
  v
}

///|
/// GFM 行→格子(去首尾空段, 分隔行返 None)。
fn gfm_cells(line : String) -> Array[String]? {
  let t = trim_str(line)
  if t.length() < 2 {
    return None
  }
  let chars : Array[Char] = []
  for ch in t {
    chars.push(ch)
  }
  if chars[0] != '|' || chars[chars.length() - 1] != '|' {
    return None
  }
  let mut body = ""
  for k in 1..<(chars.length() - 1) {
    body = body + "\{chars[k]}"
  }
  let segs = body.split("|").collect()
  let cells : Array[String] = []
  let mut sep_only = segs.length() > 0
  for s in segs {
    let c = trim_str(s.to_owned())
    cells.push(c)
    if c != "" && c != "---" {
      sep_only = false
    }
  }
  if sep_only {
    return None
  }
  Some(cells)
}

///|

///|
/// MD→表扫描: 逐页头定位+GFM 表收集+逐行列语义+配对律。
pub fn scan_tables(md : String) -> TableScan {
  let lines = md.split("\n").collect()
  let mut page = 0
  let mut tables : Int32 = 0
  let mut rows : Int32 = 0
  let mut accepted : Int32 = 0
  let pairs : Array[PinPair] = []
  let mut i = 0
  while i < lines.length() {
    let ln = lines[i].to_owned()
    if ln.has_prefix("## Page ") {
      page = str_to_int(ln)
      i = i + 1
      continue
    }
    let first = gfm_cells(ln)
    match first {
      Some(_) =>
        // 表头行候选: 下一行须为分隔行
        if i + 1 < lines.length() && is_gfm_sep(lines[i + 1].to_owned()) {
          // 表: 头行=数据行(方言 v1 初判无真表头)+分隔行跳过
          tables = tables + 1
          // 头行留位——循环自吃(头行=数据行)
          while i < lines.length() {
            let rcells = gfm_cells(lines[i].to_owned())
            match rcells {
              Some(cs) => {
                rows = rows + 1
                // 列语义认领+配对律
                let classes : Array[Int32] = []
                for c in cs {
                  classes.push(cell_class(c))
                }
                let nums : Array[Int32] = []
                let names : Array[Int32] = []
                for k in 0..<classes.length() {
                  if classes[k] == 1 {
                    nums.push(k)
                  } else if classes[k] == 2 {
                    names.push(k)
                  }
                }
                if nums.length() == 2 && names.length() == 2 {
                  let lnum = nums[0]
                  let rnum = nums[1]
                  let lname = names[0]
                  let rname = names[1]
                  if lname < lnum && lnum < rnum && rnum < rname && page > 0 {
                    accepted = accepted + 1
                    pairs.push({
                      page,
                      left_name: cs[lname],
                      left_num: str_to_int(cs[lnum]),
                      right_num: str_to_int(cs[rnum]),
                      right_name: cs[rname],
                    })
                  }
                }
                i = i + 1
              }
              None =>
                // 分隔行跳过不破表; 非表行收表
                if is_gfm_sep(lines[i].to_owned()) {
                  i = i + 1
                } else {
                  break
                }
            }
          }
          continue
        } else {
          i = i + 1
        }
      None => i = i + 1
    }
  }
  { tables, rows, accepted, pairs, }
}
