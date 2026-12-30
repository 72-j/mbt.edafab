///|
/// a2 几何熟面——sizes.toml 冻结形 ADT(单位纪律: Mil10 newtype, 混算
/// 编译期不可表达; 真源=sch_SourcePin.getGeometry 一次性导出, proven
/// 32 件)。机器发射形保守行扫描([[part]]/[[part.pin]], 兼容演化=
/// 未知键忽略缺键零值); 金样本对拍=sizes 32 件/66 脚(wbtest 内联实
/// 迹——live/自含律)。

///|
/// 10mil 单位 newtype(真源单位; 原点=符号原点)——原始 Int 不可冒充。
pub(all) struct Mil10 {
  v : Int32
}

///|
pub(all) struct PinGeom {
  n : String
  dx : Mil10
  dy : Mil10
  side : String
}

///|
pub(all) struct PartGeom {
  designator : String
  w : Mil10
  h : Mil10
  pins : Array[PinGeom]
}

///|
/// 按行切(拷贝律: wishlib/wish_parse 同款自持)。
fn g_split_lines(text : String) -> Array[String] {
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
fn g_trim_cr(s : String) -> String {
  let n = s.length()
  if n > 0 && s[n - 1].to_int() == 13 {
    return s[0:n - 1].to_owned()
  }
  s
}

///|
/// 去两端空格(拷贝律: pdfx/table.mbt trim_str 同款自持)。
fn g_trim(s : String) -> String {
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
/// 首个 '=' 位(键内无等号——机器发射形)。
fn g_find_eq(line : String) -> Int32 {
  let n = line.length()
  let mut i = 0
  while i < n {
    if line[i].to_int() == 61 {
      return i
    }
    i = i + 1
  }
  -1
}

///|
/// 带号整数解析(几何面有负偏移 dx=-20); 非整数=缺省。
fn g_int_or(s : String, dflt : Int32) -> Int32 {
  let n = s.length()
  if n == 0 {
    return dflt
  }
  let mut i = 0
  let mut neg = false
  if s[0].to_int() == 45 {
    neg = true
    i = 1
  }
  if i >= n {
    return dflt
  }
  let mut acc = 0
  while i < n {
    let c = s[i].to_int()
    if c < 48 || c > 57 {
      return dflt
    }
    acc = acc * 10 + (c - 48)
    i = i + 1
  }
  if neg {
    -acc
  } else {
    acc
  }
}

///|
/// 冻结形填充累积器(mutable 面——mut 字段显式声明律)。
priv struct SizesAcc {
  mut desig : String
  mut w : Int32
  mut h : Int32
  mut pins : Array[PinGeom]
  mut pin_n : String
  mut pin_dx : Int32
  mut pin_dy : Int32
  mut pin_side : String
  mut pin_open : Bool
  mut part_open : Bool
  parts : Array[PartGeom]
}

///|
fn SizesAcc::flush_pin(self : SizesAcc) -> Unit {
  if self.pin_open && self.part_open {
    self.pins.push({
      n: self.pin_n,
      dx: { v: self.pin_dx, },
      dy: { v: self.pin_dy, },
      side: self.pin_side,
    })
  }
  self.pin_open = false
  self.pin_n = ""
  self.pin_dx = 0
  self.pin_dy = 0
  self.pin_side = ""
}

///|
fn SizesAcc::flush_part(self : SizesAcc) -> Unit {
  self.flush_pin()
  if self.part_open {
    self.parts.push({
      designator: self.desig,
      w: { v: self.w, },
      h: { v: self.h, },
      pins: self.pins,
    })
  }
  self.part_open = false
  self.desig = ""
  self.w = 0
  self.h = 0
  self.pins = []
}

///|
/// sizes.toml 冻结形解析([[part]]/[[part.pin]]; 兼容演化=未知键忽略
/// 缺键零值; 他节 [x] 收束现件)。
pub fn parse_sizes(text : String) -> Array[PartGeom] {
  let acc = {
    desig: "",
    w: 0,
    h: 0,
    pins: [],
    pin_n: "",
    pin_dx: 0,
    pin_dy: 0,
    pin_side: "",
    pin_open: false,
    part_open: false,
    parts: [],
  }
  for line0 in g_split_lines(text) {
    let line = g_trim(g_trim_cr(line0))
    if line.has_prefix("[[part.pin]]") {
      acc.flush_pin()
      acc.pin_open = true
      continue
    }
    if line.has_prefix("[[part]]") {
      acc.flush_part()
      acc.part_open = true
      continue
    }
    if line.has_prefix("[") {
      acc.flush_part()
      continue
    }
    if line.length() == 0 || line.has_prefix("#") {
      continue
    }
    let eq = g_find_eq(line)
    if eq < 0 {
      continue
    }
    let key = g_trim(line[0:eq].to_owned())
    let mut val = g_trim(line[eq + 1:line.length()].to_owned())
    if val.length() >= 2 &&
      val[0].to_int() == 34 &&
      val[val.length() - 1].to_int() == 34 {
      val = val[1:val.length() - 1].to_owned()
    }
    if acc.pin_open {
      if key == "n" {
        acc.pin_n = val
      } else if key == "dx" {
        acc.pin_dx = g_int_or(val, 0)
      } else if key == "dy" {
        acc.pin_dy = g_int_or(val, 0)
      } else if key == "side" {
        acc.pin_side = val
      }
    } else if acc.part_open {
      if key == "designator" {
        acc.desig = val
      } else if key == "w" {
        acc.w = g_int_or(val, 0)
      } else if key == "h" {
        acc.h = g_int_or(val, 0)
      }
    }
  }
  acc.flush_part()
  acc.parts
}
