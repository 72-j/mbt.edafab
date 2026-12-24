///|
/// 按行切(CRLF/LF 兼容: \r 由 trim_cr 收)。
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
/// 去尾 \r。
fn trim_cr(s : String) -> String {
  let n = s.length()
  if n > 0 && s[n - 1].to_int() == 13 {
    return s[0:n - 1].to_owned()
  }
  s
}

///|
/// pinplan CSV 解析: '#' 注释行跳过; 首数据行=表头(pin,name,
/// function,net,note); note 含逗号——前 4 列严格切, 余全归 note。
/// 返回 Err(行号+缘由) 供门红清单。
pub fn parse_pinplan(text : String) -> Result[Array[PinRow], String] {
  let rows : Array[PinRow] = []
  let mut seen_header = false
  let mut lineno = 0
  for line0 in split_lines(text) {
    lineno = lineno + 1
    let line = trim_cr(line0)
    if line.length() == 0 || line[0].to_int() == 35 {
      continue
    }
    if !seen_header {
      if line != "pin,name,function,net,note" {
        return Err(
          "行 \{lineno}: 表头非 pin,name,function,net,note 形: \{line}",
        )
      }
      seen_header = true
      continue
    }
    let fields = split4(line)
    if fields[0].length() == 0 {
      return Err("行 \{lineno}: 脚号空")
    }
    let pin = match parse_int_small(fields[0]) {
      Ok(n) => n
      Err(msg) => return Err("行 \{lineno}: 脚号 \{fields[0]} \{msg}")
    }
    rows.push({
      pin,
      name: fields[1],
      function: fields[2],
      net: fields[3],
      note: fields[4],
    })
  }
  if !seen_header {
    return Err("无表头行(pin,name,function,net,note)")
  }
  Ok(rows)
}

///|
/// 切 5 列: 前 4 逗号严格切, 余全归尾列(note 可含逗号); 不足补空
/// 保形(门在完备查红)。
fn split4(line : String) -> Array[String] {
  let out : Array[String] = []
  let n = line.length()
  let mut seg_start = 0
  for i in 0..<n {
    if out.length() < 4 && line[i].to_int() == 44 {
      out.push(line[seg_start:i].to_owned())
      seg_start = i + 1
    }
  }
  out.push(line[seg_start:n].to_owned())
  while out.length() < 5 {
    out.push("")
  }
  out
}

///|
/// 小整数解析(1..999 域——脚号); 精确报错词。
fn parse_int_small(s : String) -> Result[Int32, String] {
  if s.length() == 0 || s.length() > 3 {
    return Err("非 1..999 域")
  }
  let mut acc = 0
  for i in 0..<s.length() {
    match digit_val(s[i]) {
      Some(d) => acc = acc * 10 + d
      None => return Err("含非数字字符")
    }
  }
  Ok(acc)
}

///|
/// 完备查: 行数=期望总数 + 脚号 1..N 全覆盖无重。
pub fn check_complete(rows : Array[PinRow], expect_total : Int32) -> String? {
  if rows.length() != expect_total {
    return Some("完备查红: 行数 \{rows.length()} != \{expect_total}")
  }
  let seen : Array[Int32] = []
  for r in rows {
    if r.pin < 1 || r.pin > expect_total {
      return Some("完备查红: 脚号越域 \{r.pin}")
    }
    if seen.contains(r.pin) {
      return Some("完备查红: 脚号重复 \{r.pin}")
    }
    seen.push(r.pin)
  }
  None
}
