///|
/// 判词 stderr+产物 stdout 分账(const 判词链宪法): PDFX 锚行走
/// stderr, words JSON 走 stdout 手拼保守形(escape 兜控制字符)。
fn main {
  let args = @env.args()
  let mut path = ""
  let mut i = 1
  while i < args.length() {
    path = args[i]
    i = i + 1
  }
  if path == "" {
    eprintln("PDFX-ERR: usage: moon run pdfx -- <pdf>")
    return
  }
  let bytes = @fs.read_file_to_bytes(path) catch {
    _ => {
      eprintln("PDFX-ERR: read failed: \{path}")
      return
    }
  }
  let arr : Array[Byte] = []
  for k in 0..<bytes.length() {
    arr.push(bytes[k])
  }
  let pdf = open_pdf(arr) catch {
    err => {
      eprintln("PDFX-ERR: parse failed: \{err.to_string()}")
      return
    }
  }
  let enc = encrypted_of(pdf)
  let runs = extract_all(pdf) catch {
    err => {
      eprintln("PDFX-ERR: extract failed: \{err.to_string()}")
      return
    }
  }
  let nums = pdf.page_reference_numbers()
  eprintln(
    "PDFX: pages=\{nums.length()} words=\{runs.length()} encrypted=\{enc}",
  )
  // 产物: 手拼保守形(JSON)——判词链宪法 stdout=产物
  let mut buf = "{\"pdf\":\""
  buf = buf + json_escape(path)
  buf = buf +
    "\",\"pages\":\{nums.length()},\"words\":\{runs.length()},\"runs\":["
  for k in 0..<runs.length() {
    let r = runs[k]
    if k > 0 {
      buf = buf + ","
    }
    buf = buf + "{\"page\":\{r.page},\"x\":\{r.x},\"y\":\{r.y},\"text\":\""
    buf = buf + json_escape(r.text)
    buf = buf + "\",\"font\":\""
    buf = buf + json_escape(r.font)
    buf = buf + "\"}"
  }
  buf = buf + "]}"
  println(buf)
}

///|
/// JSON 字符串转义(保守形: 引号/反斜杠/控制符, spec §六习惯)。
fn json_escape(s : String) -> String {
  let mut out = ""
  for ch in s {
    let ci = ch.to_int()
    if ch == '"' {
      out = out + "\\\""
    } else if ch == '\\' {
      out = out + "\\\\"
    } else if ci < 0x20 {
      out = out + "\\u\{ci}"
    } else {
      out = out + char_str(ch)
    }
  }
  out
}
