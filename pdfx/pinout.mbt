///|
/// m5 CSV 出面: 配对面(table-face+rotated-face)合账→pin↔name→
/// chips 七列 schema CSV(NyaCSV 出面; 后四列 v1 空=PINMUX 表解析候
/// 役)。旋转面配对: 同 x(±3)邻 y(<60)最近名↔号——实勘三包旋转面
/// name/num 数恰等(50+50/32+32/24+24)。类型词表=chips 卷同款本地
/// 件(零 import 边拷贝律)。

///|
fn str_has_prefix(s : String, p : String) -> Bool {
  let ss : Array[Char] = []
  for ch in s {
    ss.push(ch)
  }
  let ps : Array[Char] = []
  for ch in p {
    ps.push(ch)
  }
  if ss.length() < ps.length() {
    return false
  }
  for k in 0..<ps.length() {
    if ss[k] != ps[k] {
      return false
    }
  }
  true
}

///|
/// 类型词表(chips/ 卷同款; 返回词表名, 未知=空)。复合名(X/USB_y,
/// LQFP64 合并脚)取斜杠前基名进词表。
fn name_type(name : String) -> String {
  let base = {
    let mut b = ""
    for ch in name {
      if ch == '/' {
        break
      }
      b = b + "\{ch}"
    }
    b
  }
  let name = base
  if str_has_prefix(name, "P") && name.length() == 4 {
    // PAxx/PBxx/PYxx: P+组字母+两数字
    let ss : Array[Char] = []
    for ch in name {
      ss.push(ch)
    }
    let c1 = ss[1].to_int()
    let c2 = ss[2].to_int()
    let c3 = ss[3].to_int()
    let grp = (c1 >= 0x41 && c1 <= 0x5A) || c1 == 0x59
    let d2 = c2 >= 0x30 && c2 <= 0x39
    let d3 = c3 >= 0x30 && c3 <= 0x39
    if grp && d2 && d3 {
      return "gpio"
    }
  }
  if name == "VDD_SOC" {
    return "power"
  }
  if name == "VSS" {
    return "ground"
  }
  if str_has_prefix(name, "VIO_") {
    return "io_power"
  }
  if name == "VANA" {
    return "analog_power"
  }
  if name == "VREFH" {
    return "vref_p"
  }
  if name == "VREFL" {
    return "vref_n"
  }
  if name == "XTALI" || name == "XTALO" {
    return "xtal"
  }
  if name == "RESETN" {
    return "reset_n"
  }
  if name == "WAKEUP" {
    return "wakeup"
  }
  if str_has_prefix(name, "DCDC_") {
    return "dcdc"
  }
  if name == "VPMC" {
    return "pmc_power"
  }
  if str_has_prefix(name, "VDD_") && has_suffix(name, "CAP") {
    return "cap"
  }
  if name == "VPLL" {
    return "vpll"
  }
  if name == "USBVBUS" {
    return "usb_vbus"
  }
  if str_has_prefix(name, "USB_D") {
    return "usb"
  }
  ""
}

///|
fn has_suffix(s : String, suf : String) -> Bool {
  let sl = s.length()
  let fl = suf.length()
  if sl < fl {
    return false
  }
  let ss : Array[Char] = []
  for ch in s {
    ss.push(ch)
  }
  let fs : Array[Char] = []
  for ch in suf {
    fs.push(ch)
  }
  let mut ok = true
  for k in 0..<fl {
    if ss[sl - fl + k] != fs[k] {
      ok = false
      break
    }
  }
  ok
}

///|
/// 旋转面配对: 号为锚, 同 x(±3)取最近纵距名(|dy|<60)。
/// 返回 (page, pin, name)——冲突(同页同号异名)计数入账。
pub fn rotated_pairs(
  runs : Array[TextRun],
) -> (Array[(Int32, Int32, String)], Int32) {
  let pairs : Array[(Int32, Int32, String)] = []
  let mut conflicts = 0
  let mut i = 0
  let n = runs.length()
  while i < n {
    // 分页段(词表页序天然分段)
    let page = runs[i].page
    let names : Array[TextRun] = []
    let nums : Array[TextRun] = []
    while i < n && runs[i].page == page {
      let r = runs[i]
      if r.rot {
        let cls = cell_class(r.text)
        if cls == 1 {
          nums.push(r)
        } else if cls == 2 {
          names.push(r)
        }
      }
      i = i + 1
    }
    for num in nums {
      let mut best : TextRun? = None
      let mut best_dy = 0.0
      for nm in names {
        let dx = num.x - nm.x
        let dy = num.y - nm.y
        let adx = if dx < 0.0 { -dx } else { dx }
        let ady = if dy < 0.0 { -dy } else { dy }
        if adx < 3.0 && ady < 110.0 {
          let take = match best {
            None => true
            Some(_) => ady < best_dy
          }
          if take {
            best = Some(nm)
            best_dy = ady
          }
        }
      }
      match best {
        Some(nm) => {
          let pin = str_to_int(num.text)
          let dup = pairs
            .iter()
            .any(fn(p) { p.0 == page && p.1 == pin && p.2 != nm.text })
          if dup {
            conflicts = conflicts + 1
          } else {
            pairs.push((page, pin, nm.text))
          }
        }
        None => ()
      }
    }
  }
  (pairs, conflicts)
}

///|
/// 全档 pin↔name 合账: table 面(PinPair)+旋转面合账, (page,pin) 键
/// 冲突显形计数。返回 CSV 行(七列 schema, 后四列空)。
pub fn build_pinout(
  tablepairs : Array[PinPair],
  rot : Array[TextRun],
  pages : Int32,
) -> (Array[Array[String]], Array[Int32], Int32, Int32) {
  let (rpairs, conflicts0) = rotated_pairs(rot)
  let mut conflicts = conflicts0
  let map : Map[Int32, Map[Int32, String]] = Map([])
  let put = fn(page : Int32, pin : Int32, name : String) -> Unit {
    let pm = match map.get(page) {
      Some(m) => m
      None => {
        let m : Map[Int32, String] = Map([])
        map.set(page, m)
        m
      }
    }
    match pm.get(pin) {
      Some(old) => if old != name { conflicts = conflicts + 1 }
      None => pm.set(pin, name)
    }
  }
  for p in tablepairs {
    put(p.page, p.left_num, p.left_name)
    put(p.page, p.right_num, p.right_name)
  }
  for p in rpairs {
    let (page, pin, name) = p
    put(page, pin, name)
  }
  let rows : Array[Array[String]] = []
  let rowpages : Array[Int32] = []
  rows.push(["pin", "name", "type", "io_power", "alt", "alt_iomux", "analog"])
  rowpages.push(0)
  let mut pins = 0
  for page in 1..<=pages {
    match map.get(page) {
      Some(pm) => {
        let plist : Array[Int32] = []
        for kv in pm {
          plist.push(kv.0)
        }
        plist.sort()
        for pin in plist {
          let name = match pm.get(pin) {
            Some(nm) => nm
            None => ""
          }
          rows.push(["\{pin}", name, name_type(name), "", "", "", ""])
          rowpages.push(page)
          pins = pins + 1
        }
      }
      None => ()
    }
  }
  (rows, rowpages, pins, conflicts)
}

///|
/// crosscheck: 参照 CSV 文本(剥 # 注释行)→(pin,name,type) 对账。
/// 返回 (rows=总行, pinname_ok, type_ok)。
pub fn crosscheck(
  rows : Array[Array[String]],
  rowpages : Array[Int32],
  ref_text : String,
) -> (Int32, Int32, Int32, Int32) {
  let mut body = ""
  for ln in ref_text.split("\n") {
    let l = ln.to_owned()
    if l != "" && !l.has_prefix("#") {
      body = body + l + "\n"
    }
  }
  let csv = @nyacsv.CSV::parse_string(body)
  let data : Array[Array[String]] = csv.data()
  let refmap : Map[Int32, (String, String)] = Map([])
  for row in data {
    let r : Array[String] = row
    if r.length() >= 3 {
      let pin = str_to_int(r[0])
      refmap.set(pin, (r[1], r[2]))
    }
  }
  let mut total : Int32 = 0
  let mut pn_ok : Int32 = 0
  let mut ty_ok : Int32 = 0
  // 页定位: 我的页中互异脚数==参照互异脚数的页(恰一才比, 多页=歧
  // 义显形)
  let refpins : Map[Int32, String] = Map([])
  for kv in refmap {
    refpins.set(kv.0, kv.1.0)
  }
  // 候选页=互异脚数==参照互异脚数(嵌套包含面下唯一可判据)
  let cand : Array[Int32] = []
  let percnt : Map[Int32, Map[Int32, String]] = Map([])
  for k in 0..<rows.length() {
    if rows[k][0] == "pin" {
      continue
    }
    let page = rowpages[k]
    let pin = str_to_int(rows[k][0])
    let pm = match percnt.get(page) {
      Some(m) => m
      None => {
        let m : Map[Int32, String] = Map([])
        percnt.set(page, m)
        m
      }
    }
    match pm.get(pin) {
      Some(_) => ()
      None => pm.set(pin, rows[k][1])
    }
  }
  let reff = refpins.length()
  for kv in percnt {
    if kv.1.length() == reff {
      cand.push(kv.0)
    }
  }
  cand.sort()
  let mut cpage : Int32 = 0
  if cand.length() == 1 {
    cpage = cand[0]
  } else {
    return (0, 0, 0, cand.length())
  }
  for k in 0..<rows.length() {
    if rows[k][0] == "pin" {
      continue
    }
    if rowpages[k] != cpage {
      continue
    }
    let pin = str_to_int(rows[k][0])
    match refmap.get(pin) {
      Some(pair) => {
        total = total + 1
        let (rname, rtype) = pair
        if rname == rows[k][1] {
          pn_ok = pn_ok + 1
          if rtype == rows[k][2] {
            ty_ok = ty_ok + 1
          }
        }
      }
      None => ()
    }
  }
  (total, pn_ok, ty_ok, cpage)
}
