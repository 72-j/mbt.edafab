// 值信号真源刀(r5): 器件块 [ ] walk——DESIGNATOR 域+Value 键提取。
// 器件块形=键值交替对("Value | 22uF"——2026-12-25 金样本实勘: R6 0Ω/
// C1 22uF/C8 100nF; U2/FB1 无 Value 键=如实面)。值解析=farad 刀
// (pF/nF/uF/F——阈值比较面; 电阻 kΩ/R 形返 None=非电容信号)。
// 本地 split/trim 小刀: auditlib 私件不跨包(罐不跨包纪律同款)。

///|
/// 器件块 walk 产物: designator 首见序(54 域全量, 含零网件 LED1/2)+
/// Value 键面(designator→value 词面)。
pub(all) struct Parts {
  designators : Array[String]
  values : Map[String, String]
}

///|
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
fn trim_both(s : String) -> String {
  let n = s.length()
  let mut a = 0
  while a < n {
    let c = s[a].to_int()
    if c != 32 && c != 9 && c != 13 {
      break
    }
    a = a + 1
  }
  let mut b = n
  while b > a {
    let c = s[b - 1].to_int()
    if c != 32 && c != 9 && c != 13 {
      break
    }
    b = b - 1
  }
  s[a:b].to_owned()
}

///|
/// 器件块 walk: [ ] 独占行块界(auditlib 同语义); 块内键值交替对,
/// DESIGNATOR=域成员, Value 键=值词面。
pub fn parts_of(text : String) -> Parts {
  let designators : Array[String] = []
  let values : Map[String, String] = Map([])
  let mut in_block = false
  let mut cur : Array[String] = []
  for line0 in split_lines(text) {
    let t = trim_both(line0)
    if t.length() == 0 {
      continue
    }
    let c0 = t[0].to_int()
    if c0 == 91 {
      // '[' 开器件块
      in_block = true
      cur = []
      continue
    }
    if c0 == 93 {
      // ']' 收块: 键值交替对单趟提取(DESIGNATOR=域成员, Value=值宿主)
      if in_block {
        let mut d = ""
        let mut v = ""
        let mut k = 0
        while k + 1 < cur.length() {
          if cur[k] == "DESIGNATOR" {
            d = cur[k + 1]
          }
          if cur[k] == "Value" {
            v = cur[k + 1]
          }
          k = k + 2
        }
        if d != "" {
          designators.push(d)
          if v != "" {
            values[d] = v
          }
        }
        in_block = false
      }
      continue
    }
    if in_block {
      cur.push(t)
    }
    // 块外: 网块/头行——跳
  }
  { designators, values, }
}

///|
/// 值词面 → 法拉(电容信号面): [数][.数]?[pF|nF|uF|UF|F]; 非电容形
/// (kΩ/R/Red)返 None。科学计数法不在词面域(LCSC 用 uF/nF 形)。
pub fn farad_of(s : String) -> Double? {
  let n = s.length()
  let mut i = 0
  let mut seen_dot = false
  while i < n {
    let c = s[i].to_int()
    if c >= 48 && c <= 57 {
      i = i + 1
    } else if c == 46 && !seen_dot {
      seen_dot = true
      i = i + 1
    } else {
      break
    }
  }
  if i == 0 {
    return None
  }
  let unit = s[i:n].to_owned()
  let mult : Double? = match unit {
    "pF" | "PF" | "pf" => Some(0.000000000001)
    "nF" | "NF" | "nf" => Some(0.000000001)
    "uF" | "UF" | "µF" => Some(0.000001)
    "F" => Some(1.0)
    _ => None
  }
  match mult {
    None => None
    Some(m) => {
      // 数字面组装(int+frac 手拼——不依赖 strconv)
      let mut acc = 0.0
      let mut div = 0.0
      for k in 0..<i {
        let c = s[k].to_int()
        if c == 46 {
          div = 0.1
        } else {
          let d = (c - 48).to_double()
          if div > 0.0 {
            acc = acc + d * div
            div = div * 0.1
          } else {
            acc = acc * 10.0 + d
          }
        }
      }
      Some(acc * m)
    }
  }
}
