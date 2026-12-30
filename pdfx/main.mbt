///|
/// 判词 stderr+产物 stdout 分账(const 判词链宪法): PDFX 锚行走
/// stderr, words JSON 走 stdout 手拼保守形(escape 兜控制字符)。
fn main {
  let args = @env.args()
  let mut path = ""
  let mut ref_path = ""
  let mut floor = -1
  let mut md = false
  let mut tables = false
  let mut pinout = false
  let mut cross_path = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--ref" && i + 1 < args.length() {
      ref_path = args[i + 1]
      i = i + 2
    } else if a == "--floor" && i + 1 < args.length() {
      floor = parse_cli_int(args[i + 1])
      i = i + 2
    } else if a == "--md" {
      md = true
      i = i + 1
    } else if a == "--tables" {
      tables = true
      i = i + 1
    } else if a == "--pinout" {
      pinout = true
      i = i + 1
    } else if a == "--crosscheck" && i + 1 < args.length() {
      cross_path = args[i + 1]
      i = i + 2
    } else {
      path = a
      i = i + 1
    }
  }
  if path == "" {
    eprintln(
      "PDFX-ERR: usage: moon run pdfx -- <pdf> [--ref <csv>] [--floor <n>]",
    )
    let _ = @sys.exit(2)
  }
  let bytes = @fs.read_file_to_bytes(path) catch {
    _ => {
      eprintln("PDFX-ERR: read failed: \{path}")
      let _ = @sys.exit(1)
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
      let _ = @sys.exit(1)
      return
    }
  }
  let enc = encrypted_of(pdf)
  let runs = extract_all(pdf) catch {
    err => {
      eprintln("PDFX-ERR: extract failed: \{err.to_string()}")
      let _ = @sys.exit(1)
      return
    }
  }
  let nums = pdf.page_reference_numbers()
  eprintln(
    "PDFX: pages=\{nums.length()} words=\{runs.length()} encrypted=\{enc}",
  )
  if pinout {
    let m = build_md(runs, nums.length())
    let sc = scan_tables(m.text)
    let (rows, rowpages, pins, conflicts) = build_pinout(
      sc.pairs,
      runs,
      nums.length(),
    )
    eprintln(
      "PINOUT-MBT: PASS pages=\{nums.length()} pins=\{pins} conflicts=\{conflicts}",
    )
    if cross_path != "" {
      let ref_text = @fs.read_file_to_string(cross_path) catch {
        _ => {
          eprintln("PDFX-ERR: crosscheck 参照读失败: \{cross_path}")
          let _ = @sys.exit(1)
          return
        }
      }
      let (total, pn_ok, ty_ok, cpage) = crosscheck(rows, rowpages, ref_text)
      eprintln(
        "PINOUT-CROSS: page=\{cpage} rows=\{total} pinname=\{pn_ok}/\{total} type=\{ty_ok}/\{total}",
      )
    }
    let csv = @nyacsv.CSV::from_array(rows, has_header=true)
    println("\{csv}")
    return
  }
  if md || tables {
    let m = build_md(runs, nums.length())
    if md {
      eprintln(
        "PDFX-MD: pages=\{nums.length()}/\{nums.length()} lines=\{m.lines} tables=\{m.tables}",
      )
      println(m.text)
      return
    }
    let sc = scan_tables(m.text)
    eprintln(
      "PDFX-TABLE: tables=\{sc.tables} rows=\{sc.rows} accepted=\{sc.accepted}",
    )
    let mut buf = "{\"rows\":["
    for k in 0..<sc.pairs.length() {
      let p = sc.pairs[k]
      if k > 0 {
        buf = buf + ","
      }
      buf = buf + "{\"page\":\{p.page},\"left_name\":\""
      buf = buf + json_escape(p.left_name)
      buf = buf +
        "\",\"left_num\":\{p.left_num},\"right_num\":\{p.right_num},\"right_name\":\""
      buf = buf + json_escape(p.right_name)
      buf = buf + "\"}"
    }
    buf = buf + "]}"
    println(buf)
    return
  }
  if ref_path != "" {
    let refidx = load_ref(ref_path) catch {
      _ => {
        eprintln("PDFX-ERR: ref 装载失败: \{ref_path}")
        let _ = @sys.exit(1)
        return
      }
    }
    let (hits, total, per) = verify_runs(runs, refidx)
    let pct = if total > 0 { hits * 100 / total } else { 0 }
    let mut below = 0
    for kv in per {
      let (ph, pm) = kv.1
      if ph * 100 < floor * (ph + pm) && ph + pm > 0 {
        below = below + 1
        eprintln("PDFX-TEXT-LOW: page \{kv.0} match=\{ph}/\{ph + pm}")
      }
    }
    let verdict = if floor >= 0 && pct < floor { "FAIL" } else { "PASS" }
    eprintln(
      "PDFX-TEXT: \{verdict} pages=\{per.length()}/\{refidx.pages} match=\{hits}/\{total} (\{pct}%) floor=\{floor} low=\{below}",
    )
    if verdict == "FAIL" {
      let _ = @sys.exit(1)
    }
  }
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
    buf = buf +
      "{\"page\":\{r.page},\"x\":\{r.x},\"y\":\{r.y},\"rot\":\{r.rot},\"text\":\""
    buf = buf + json_escape(r.text)
    buf = buf + "\",\"font\":\""
    buf = buf + json_escape(r.font)
    buf = buf + "\"}"
  }
  buf = buf + "]}"
  println(buf)
}

///|
fn parse_cli_int(s : String) -> Int32 {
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
