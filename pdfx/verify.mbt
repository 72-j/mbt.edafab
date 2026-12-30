///|
/// m2 保真门对账面: 词表笔原点 vs pymupdf 字符 origin 参照(CSV 保守
/// 行扫描, parse_suggest 同族——零 JSON 依赖)。度量=我方已出词的首字
/// 笔原点在参照同页同字符容差窗内命中——度量的是**可解码面保真**,
/// 我方乱码排除段不计(乱码对乱码不可比, AGENTS 坑账 ⑦)。
/// 气密面(fixture 词文本集全等)住 wbtest; 本面=真册勘定仪。

///|
pub(all) struct RefIndex {
  pages : Int32
  map : Map[Int32, Map[Char, Array[(Double, Double)]]]
}

///|
/// 参照装载: 注释行(#)与表头(page,char,x,y)跳过, 余行三列。
pub fn load_ref(path : String) -> RefIndex raise {
  let text = @fs.read_file_to_string(path)
  let map : Map[Int32, Map[Char, Array[(Double, Double)]]] = Map([])
  let mut pages = 0
  let lines = text.split("\n")
  for line in lines {
    let ln = line.to_owned()
    if ln.length() == 0 || ln.has_prefix("#") {
      continue
    }
    if ln.has_prefix("page,") {
      continue
    }
    let cols = ln.split(",").collect()
    if cols.length() < 4 {
      continue
    }
    let page = parse_int(cols[0].to_owned())
    let cstr = cols[1].to_owned()
    if cstr == "" {
      continue
    }
    let ch = {
      let mut fc = ' '
      for c in cstr {
        fc = c
        break
      }
      fc
    }
    let x = parse_double(cols[2].to_owned())
    let y = parse_double(cols[3].to_owned())
    let pm = match map.get(page) {
      Some(m) => m
      None => {
        let m : Map[Char, Array[(Double, Double)]] = Map([])
        map.set(page, m)
        m
      }
    }
    match pm.get(ch) {
      Some(arr) => arr.push((x, y))
      None => pm.set(ch, [(x, y)])
    }
    if page > pages {
      pages = page
    }
  }
  { pages, map, }
}

///|
fn parse_int(s : String) -> Int32 {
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
fn parse_double(s : String) -> Double {
  let mut v = 0.0
  let mut neg = false
  let mut seen_dot = false
  let mut scale = 0.1
  for ch in s {
    if ch == '-' {
      neg = true
    } else if ch == '.' {
      seen_dot = true
    } else {
      let ci = ch.to_int()
      if ci >= 0x30 && ci <= 0x39 {
        let d = (ci - 0x30).to_double()
        if seen_dot {
          v = v + d * scale
          scale = scale / 10.0
        } else {
          v = v * 10.0 + d
        }
      }
    }
  }
  if neg {
    -v
  } else {
    v
  }
}

///|
/// 对账: 逐运行首字笔原点 vs 参照容差窗(3, 4)。返回 (hits, total,
/// 逐页命中表)。
pub fn verify_runs(
  runs : Array[TextRun],
  refidx : RefIndex,
) -> (Int32, Int32, Map[Int32, (Int32, Int32)]) {
  let per : Map[Int32, (Int32, Int32)] = Map([])
  let mut hits = 0
  let mut total = 0
  for r in runs {
    let txt = r.text
    if txt == "" {
      continue
    }
    total = total + 1
    let mut hit = false
    let first = {
      let mut fc = ' '
      for ch in txt {
        fc = ch
        break
      }
      fc
    }
    match refidx.map.get(r.page) {
      Some(pm) =>
        match pm.get(first) {
          Some(arr) =>
            for xy in arr {
              let rx = xy.0
              let ry = xy.1
              let dx = r.x - rx
              let dy = r.y - ry
              if dx * dx < 9.0 && dy * dy < 16.0 {
                hit = true
                break
              }
            }
          None => ()
        }
      None => ()
    }
    let dh = if hit { 1 } else { 0 }
    let dm = if hit { 0 } else { 1 }
    hits = hits + dh
    let ph = match per.get(r.page) {
      Some(pair) => (pair.0 + dh, pair.1 + dm)
      None => (dh, dm)
    }
    per.set(r.page, ph)
  }
  (hits, total, per)
}
