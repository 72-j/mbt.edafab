///|
/// m3 MD 方言 v1 词表重组(方言文档=pdfx/MD-DIALECT.md): 行聚带(y 容
/// 差 3)+行内 x 排序+表格带初判(连续带列锚共享→GFM)+旋转行 [R] 标
/// 记。全序比较器自持(家法 16: String::compare 长度优先, 输出序敏
/// 感面禁用)——lex_cmp 本地件(sem 先例, 零 import 边不跨包)。

///|
pub(all) struct MdOut {
  text : String
  lines : Int32
  tables : Int32
}

///|
fn lex_cmp(a : String, b : String) -> Int32 {
  let ab : Array[Int32] = []
  for ch in a {
    ab.push(ch.to_int())
  }
  let bb : Array[Int32] = []
  for ch in b {
    bb.push(ch.to_int())
  }
  let n = if ab.length() < bb.length() { ab.length() } else { bb.length() }
  let mut i = 0
  while i < n {
    if ab[i] != bb[i] {
      return ab[i] - bb[i]
    }
    i = i + 1
  }
  ab.length() - bb.length()
}

///|
/// 全序: y 降序(阅读序自顶向下), x 升序, text 升序——同入同出钉确定性。
fn cmp_run(a : TextRun, b : TextRun) -> Int32 {
  if a.y != b.y {
    if a.y > b.y {
      return -1
    }
    return 1
  }
  if a.x != b.x {
    if a.x < b.x {
      return -1
    }
    return 1
  }
  lex_cmp(a.text, b.text)
}

///|
/// 带内运行 x 桶集(4 单位格, 去重升序后排序交由调用面)。
fn xkeys_of(band : Array[TextRun]) -> Array[Int32] {
  let ks : Array[Int32] = []
  for r in band {
    let k = (r.x / 4.0).to_int()
    if !ks.contains(k) {
      ks.push(k)
    }
  }
  ks
}

///|
/// 带内行组装: 运行按 x 升序, 空隙>8 发两空格(词界), 否则单空格。
fn band_line(band : Array[TextRun]) -> String {
  let mut out = ""
  let mut prev_x = 0.0
  let mut first = true
  for r in band {
    if first {
      first = false
    } else {
      let gap = r.x - prev_x
      out = out + (if gap > 8.0 { "  " } else { " " })
    }
    out = out + r.text
    prev_x = r.x
  }
  out
}

///|
/// 表格带初判: 连续带各≥2 运行且 x 桶(4 单位格)相邻共享→GFM 表。
/// 列锚=组内全部桶并集升序; 带内运行按最近桶归列, 同列拼接。
/// 返回 (md 片, 是否构成表, 组占带数)。
fn try_table(
  bands : Array[Array[TextRun]],
  start : Int32,
) -> (String, Bool, Int32) {
  let n = bands.length()
  if start + 1 >= n {
    return ("", false, 0)
  }
  let k0 = xkeys_of(bands[start])
  let k1 = xkeys_of(bands[start + 1])
  if bands[start].length() < 2 || bands[start + 1].length() < 2 {
    return ("", false, 0)
  }
  let mut shared = false
  for k in k0 {
    if k1.contains(k) {
      shared = true
      break
    }
  }
  if !shared {
    return ("", false, 0)
  }
  // 扩组: 后续带逐一带共享+≥2 运行则延
  let mut end = start + 2
  let all_keys = k0
  for k in k1 {
    if !all_keys.contains(k) {
      all_keys.push(k)
    }
  }
  while end < n && bands[end].length() >= 2 {
    let ke = xkeys_of(bands[end])
    let mut sh = false
    for k in ke {
      if all_keys.contains(k) {
        sh = true
        break
      }
    }
    if !sh {
      break
    }
    for k in ke {
      if !all_keys.contains(k) {
        all_keys.push(k)
      }
    }
    end = end + 1
  }
  all_keys.sort()
  let mut md = ""
  for bi in start..<end {
    let band = bands[bi]
    let cells : Array[String] = []
    for _k in all_keys {
      cells.push("")
    }
    for r in band {
      let k = (r.x / 4.0).to_int()
      let mut ci = -1
      for j in 0..<all_keys.length() {
        if all_keys[j] == k {
          ci = j
          break
        }
      }
      if ci >= 0 {
        cells[ci] = cells[ci] +
          (if cells[ci] == "" { "" } else { " " }) +
          r.text
      } else {
        cells[0] = cells[0] + r.text
      }
    }
    md = md + "|"
    for c in cells {
      md = md + " \{c} |"
    }
    md = md + "\n"
    if bi == start {
      let mut sep = "|"
      for _c in all_keys {
        sep = sep + " --- |"
      }
      md = md + sep + "\n"
    }
  }
  (md, true, end - start)
}

///|
/// 全档 MD: 逐页分面(旋转/普通)→聚带→初判→方言 v1 组装。
/// 判词面随 MdOut.lines(普通带+旋转行)/tables(表组) 计数返回。
pub fn build_md(runs : Array[TextRun], pages : Int32) -> MdOut {
  let mut out = "# ds.md —— pdfx MD 方言 v1(生成物勿手编; 再生=moon run pdfx -- <pdf> --md)\n\n"
  let mut lines = 0
  let mut tables = 0
  let mut i = 0
  for page in 1..<=pages {
    let normal : Array[TextRun] = []
    let rot : Array[TextRun] = []
    while i < runs.length() && runs[i].page == page {
      if runs[i].rot {
        rot.push(runs[i])
      } else {
        normal.push(runs[i])
      }
      i = i + 1
    }
    out = out + "## Page \{page}\n\n"
    normal.sort_by(cmp_run)
    rot.sort_by(cmp_run)
    // 聚带: y 容差 3
    let bands : Array[Array[TextRun]] = []
    let mut j = 0
    while j < normal.length() {
      let band : Array[TextRun] = [normal[j]]
      let band_y = normal[j].y
      j = j + 1
      while j < normal.length() && band_y - normal[j].y < 3.0 {
        band.push(normal[j])
        j = j + 1
      }
      bands.push(band)
    }
    // 表格带初判扫描
    let mut bi = 0
    while bi < bands.length() {
      let (md, is_table, used) = try_table(bands, bi)
      if is_table {
        out = out + md + "\n"
        tables = tables + 1
        lines = lines + used
        bi = bi + used
      } else {
        out = out + band_line(bands[bi]) + "\n"
        lines = lines + 1
        bi = bi + 1
      }
    }
    // 旋转行: [R] 前缀+坐标注(方言 v1: 逐运行一行, m4 列语义不依赖)
    if rot.length() > 0 {
      out = out + "\n### Rotated\n\n"
      for r in rot {
        out = out + "[R] (\{r.x}, \{r.y}) \{r.text}\n"
        lines = lines + 1
      }
    }
    out = out + "\n"
  }
  { text: out, lines, tables, }
}
