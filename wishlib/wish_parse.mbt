///|
/// wish 生命卷解析(五前缀行协议+相节切+相感知表行)。
/// 相节: `## <相>@<N>`(缘起@0+五相, 每相从 1 起; 非相节头忽略且复位
/// 相态——兼容演化)。行协议: `: `/`：` 用户口语 / `:: `/`：：` agent
/// 行 / `| ` 表行 / `<!--` 机器注(整段跳过) / 其余=普通行。
/// **相感知表行语义(裁定四拍)**: 生/长 节内表行=愿望行(六列校验, 进
/// 登记面); 其余相(缘起口语层/化评审判据表/收交付清单/藏沉淀账)的
/// 表行=记录行(不校验不登记, 计数显形)。

///|
/// 按行切(CRLF/LF 兼容; 拷贝律: planlib/csv_parse.mbt 同款自持)。
fn w_split_lines(text : String) -> Array[String] {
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
/// 去尾 \r(拷贝律同款)。
fn w_trim_cr(s : String) -> String {
  let n = s.length()
  if n > 0 && s[n - 1].to_int() == 13 {
    return s[0:n - 1].to_owned()
  }
  s
}

///|
/// 去两端空格(拷贝律: pdfx/table.mbt trim_str 同款自持)。
fn w_trim(s : String) -> String {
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
/// 去行首空格。
fn w_trim_lead(s : String) -> String {
  let n = s.length()
  let mut i = 0
  while i < n && s[i].to_int() == 32 {
    i = i + 1
  }
  s[i:n].to_owned()
}

///|
/// 相词表(缘起=相 0 口语层; 五相从 1 起)。
let w_phases : Array[String] = ["缘起", "生", "长", "化", "收", "藏"]

///|
pub(all) struct WishSection {
  phase : String
  num : Int32
}

///|
/// wish 愿望行(六列 schema: id|类目|属性|值|形|出处)。
pub(all) struct WishRow {
  id : String
  category : String
  attr : String
  value : String
  kind : String
  source : String
}

///|
pub(all) struct WishDoc {
  sections : Array[WishSection]
  rows : Array[WishRow]
  oral_user : Int32
  oral_agent : Int32
  table_headers : Int32
  record_rows : Int32
}

///|
/// 相节头解析: "生@1 —— …" → Some(生@1); 非相节/形违章 → None。
fn w_parse_section_header(rest : String) -> WishSection? {
  let n = rest.length()
  let mut k = 0
  while k < n && rest[k].to_int() != 32 {
    k = k + 1
  }
  let token = rest[0:k].to_owned()
  let m = token.length()
  let mut at = -1
  for i in 0..<m {
    if token[i].to_int() == 64 {
      at = i
      break
    }
  }
  if at <= 0 {
    return None
  }
  let phase = token[0:at].to_owned()
  if !w_phases.contains(phase) {
    return None
  }
  let mut num = 0
  let mut digits = 0
  for j in (at + 1)..<m {
    let c = token[j].to_int()
    if c >= 48 && c <= 57 {
      num = num * 10 + (c - 48)
      digits = digits + 1
    } else {
      return None
    }
  }
  if digits == 0 {
    return None
  }
  Some({ phase, num, })
}

///|
/// id 词形: W-<数字>(全局键)。
fn w_is_wid(s : String) -> Bool {
  let n = s.length()
  if n < 3 || s[0].to_int() != 87 || s[1].to_int() != 45 {
    return false
  }
  for i in 2..<n {
    let c = s[i].to_int()
    if c < 48 || c > 57 {
      return false
    }
  }
  true
}

///|
/// 表行切列: "| a | b | … |" → ["a","b",…](剥首尾管道, 逐格 trim)。
fn w_split_row(line : String) -> Array[String] {
  let n = line.length()
  let mut lo = 0
  let mut hi = n
  if n > 0 && line[0].to_int() == 124 {
    lo = 1
  }
  if hi > lo && line[hi - 1].to_int() == 124 {
    hi = hi - 1
  }
  let body = line[lo:hi].to_owned()
  let segs = body.split("|").collect()
  let cells : Array[String] = []
  for seg in segs {
    cells.push(w_trim(seg.to_owned()))
  }
  cells
}

///|
pub fn parse_wish(text : String) -> Result[WishDoc, String] {
  let sections : Array[WishSection] = []
  let rows : Array[WishRow] = []
  let mut oral_user = 0
  let mut oral_agent = 0
  let mut table_headers = 0
  let mut record_rows = 0
  let mut in_comment = false
  let mut cur_phase = ""
  let mut lineno = 0
  for line0 in w_split_lines(text) {
    lineno = lineno + 1
    let raw = w_trim_cr(line0)
    if in_comment {
      if raw.contains("-->") {
        in_comment = false
      }
      continue
    }
    let line = w_trim_lead(raw)
    if line.length() == 0 {
      continue
    }
    if line.contains("<!--") {
      if !line.contains("-->") {
        in_comment = true
      }
      continue
    }
    if line.has_prefix("## ") {
      let sec = w_parse_section_header(line[3:line.length()].to_owned())
      match sec {
        Some(sc) => {
          sections.push(sc)
          cur_phase = sc.phase
        }
        None => cur_phase = ""
      }
      continue
    }
    if line.has_prefix(":: ") || line.has_prefix("：：") {
      oral_agent = oral_agent + 1
      continue
    }
    if line.has_prefix(": ") || line.has_prefix("：") {
      oral_user = oral_user + 1
      continue
    }
    if line.has_prefix("|") {
      let cells = w_split_row(line)
      let mut sep_only = cells.length() > 0
      for c in cells {
        if c != "---" && c != "" {
          sep_only = false
          break
        }
      }
      if cells.length() == 6 &&
        cells[0] == "id" &&
        (cur_phase == "生" || cur_phase == "长") {
        table_headers = table_headers + 1
        continue
      }
      if sep_only {
        continue
      }
      let is_wish_face = cur_phase == "生" || cur_phase == "长"
      if !is_wish_face {
        record_rows = record_rows + 1
        continue
      }
      if cells.length() != 6 {
        return Err(
          "行 \{lineno}: 愿望行非六列(id|类目|属性|值|形|出处), 得 \{cells.length()}",
        )
      }
      if !w_is_wid(cells[0]) {
        return Err("行 \{lineno}: id 非 W-N 词形: \{cells[0]}")
      }
      if cells[4] != "结构化" && cells[4] != "口头" {
        return Err("行 \{lineno}: 形违章(结构化/口头): \{cells[4]}")
      }
      rows.push({
        id: cells[0],
        category: cells[1],
        attr: cells[2],
        value: cells[3],
        kind: cells[4],
        source: cells[5],
      })
      continue
    }
  }
  Ok({ sections, rows, oral_user, oral_agent, table_headers, record_rows, })
}
