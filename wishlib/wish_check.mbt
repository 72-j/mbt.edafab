///|
/// wish 三门(登记/冲突/追溯)+覆盖查——wishlib 叶子自持, 落点面文本由
/// 命令侧读入传入(纯函数面)。覆盖查 v1 词表=落点词表首批两钉:
/// Required Nets↔[rule.required_nets] nets / Single-node Allowlist↔
/// [rule.single_member] allow(保守行扫描, 兼容演化新节可后补)。
/// 追溯查: 落点文本引用的 W-N 必须已登记(悬空锚=红); 零引用=追登记
/// 态 info。REGEN 面预留: MD 批次重放≡TOML 现值(裁定四拍, 候 [wish]
/// 立节后接线)。

///|
pub(all) struct WishVerdict {
  errors : Array[String]
  infos : Array[String]
  sections : Int32
  rows : Int32
  oral_user : Int32
  oral_agent : Int32
}

///|
/// 落点文本里被引用的 W-N(首次出现序去重)。
fn w_scan_refs(text : String) -> Array[String] {
  let refs : Array[String] = []
  let n = text.length()
  let mut i = 0
  while i < n {
    let hit = text[i].to_int() == 87 && i + 1 < n && text[i + 1].to_int() == 45
    if hit {
      let mut j = i + 2
      let mut digits = 0
      while j < n && text[j].to_int() >= 48 && text[j].to_int() <= 57 {
        digits = digits + 1
        j = j + 1
      }
      if digits > 0 {
        let id = text[i:j].to_owned()
        if !refs.contains(id) {
          refs.push(id)
        }
        i = j
      } else {
        i = i + 1
      }
    } else {
      i = i + 1
    }
  }
  refs
}

///|
/// TOML 节内数组提取(保守行扫描): 定位节头行, 向后到下一个 '[' 行
/// 之间找 key = [ "a", "b" ] 行, 收引号内串。缺席=None。
fn w_toml_array(
  text : String,
  section : String,
  key : String,
) -> Array[String]? {
  let lines = w_split_lines(text)
  let n = lines.length()
  let mut i = 0
  while i < n {
    let t = w_trim(lines[i])
    if t == section {
      let mut j = i + 1
      while j < n {
        let t2 = w_trim(lines[j])
        if t2.has_prefix("[") {
          return None
        }
        let is_key = t2.has_prefix(key) &&
          t2.length() > key.length() &&
          (t2[key.length()].to_int() == 32 || t2[key.length()].to_int() == 61)
        if is_key {
          let out : Array[String] = []
          let m = t2.length()
          let mut k = 0
          let mut inq = false
          let mut start = 0
          while k < m {
            let c = t2[k].to_int()
            if c == 34 {
              if inq {
                out.push(t2[start:k].to_owned())
                inq = false
              } else {
                inq = true
                start = k + 1
              }
            }
            k = k + 1
          }
          return Some(out)
        }
        j = j + 1
      }
      return None
    }
    i = i + 1
  }
  None
}

///|
/// 集合等(序不敏感, 双向 contains)。
fn w_set_eq(a : Array[String], b : Array[String]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for x in a {
    if !b.contains(x) {
      return false
    }
  }
  true
}

///|
/// 逗号值串→去空trim数组。
fn w_split_values(s : String) -> Array[String] {
  let out : Array[String] = []
  for seg in s.split(",").collect() {
    let t = w_trim(seg.to_owned())
    if t != "" {
      out.push(t)
    }
  }
  out
}

///|
/// 覆盖查单钉: 愿望行(按属性名首见) vs 板规节数组, 缺席面 info。
fn w_cover_one(
  errors : Array[String],
  infos : Array[String],
  doc : WishDoc,
  attr : String,
  section : String,
  key : String,
  board_text : String,
) -> Unit {
  let mut row : WishRow? = None
  for r in doc.rows {
    if r.attr == attr && row is None {
      row = Some(r)
    }
  }
  let board = w_toml_array(board_text, section, key)
  if row is Some(_) && board is Some(_) {
    let r = row.unwrap()
    let b = board.unwrap()
    let wv = w_split_values(r.value)
    if !w_set_eq(wv, b) {
      errors.push("覆盖查红: \{attr} 愿望(\{r.value}) ≠ \{section}")
    } else {
      infos.push("覆盖查绿: \{attr} ≡ \{section}(\{b.length()} 项)")
    }
  } else if row is Some(_) {
    infos.push("覆盖查: \{attr} 落点节 \{section} 缺席(候拍)")
  } else if board is Some(_) {
    infos.push("覆盖查: \{section} 在板规而愿望未登记")
  }
}

///|
pub fn check_wish(
  doc : WishDoc,
  pinplan_text : String?,
  board_text : String?,
) -> WishVerdict {
  let errors : Array[String] = []
  let infos : Array[String] = []
  // 查一·登记: id 全局唯一(全局键只增不复用)
  for i in 0..<doc.rows.length() {
    for j in (i + 1)..<doc.rows.length() {
      if doc.rows[i].id == doc.rows[j].id {
        errors.push("登记查红: \{doc.rows[i].id} 重复登记")
      }
    }
  }
  // 查一·相号: 每相连续(缘起从 @0 起, 余相从 @1 起)
  for phase in w_phases {
    let nums : Array[Int32] = []
    for sc in doc.sections {
      if sc.phase == phase {
        nums.push(sc.num)
      }
    }
    if nums.length() > 0 {
      nums.sort()
      let want0 = if phase == "缘起" { 0 } else { 1 }
      if nums[0] != want0 {
        errors.push("登记查红: 相\{phase} 轮号须从 @\{want0} 起")
      }
      for k in 0..<(nums.length() - 1) {
        if nums[k] + 1 != nums[k + 1] {
          errors.push(
            "登记查红: 相\{phase} 轮号跳号(缺 @\{nums[k] + 1})",
          )
        }
      }
    }
  }
  // 查二·冲突: 同(类目|属性)键异值=红, 同值重复=注
  for i in 0..<doc.rows.length() {
    for j in (i + 1)..<doc.rows.length() {
      let a = doc.rows[i]
      let b = doc.rows[j]
      if a.category == b.category && a.attr == b.attr {
        if a.value != b.value {
          errors.push(
            "冲突查红: \{a.category}|\{a.attr} 多值(\{a.value} / \{b.value})",
          )
        } else {
          infos.push("冲突查注: \{a.category}|\{a.attr} 同值重复行")
        }
      }
    }
  }
  // 查三·追溯: 落点引用的 W-N 必须已登记(悬空锚=红)
  let ids : Array[String] = []
  for r in doc.rows {
    ids.push(r.id)
  }
  let mut refs = 0
  match pinplan_text {
    Some(t) =>
      for id in w_scan_refs(t) {
        refs = refs + 1
        if !ids.contains(id) {
          errors.push(
            "追溯查红: 悬空锚 \{id} 被落点引用但未登记",
          )
        }
      }
    None => ()
  }
  match board_text {
    Some(t) =>
      for id in w_scan_refs(t) {
        refs = refs + 1
        if !ids.contains(id) {
          errors.push(
            "追溯查红: 悬空锚 \{id} 被落点引用但未登记",
          )
        }
      }
    None => ()
  }
  if refs == 0 {
    infos.push("追溯查注: 落点零 W- 引用(追登记态)")
  }
  // 覆盖查(词表=落点词表首批两钉)
  match board_text {
    Some(bt) => {
      w_cover_one(
        errors, infos, doc, "Required Nets", "[rule.required_nets]", "nets", bt,
      )
      w_cover_one(
        errors, infos, doc, "Single-node Allowlist", "[rule.single_member]", "allow",
        bt,
      )
    }
    None => ()
  }
  // 口语账(意图流显形, 不许静默积压)
  infos.push(
    "待转写口语行: 用户 \{doc.oral_user} / agent \{doc.oral_agent}",
  )
  if doc.record_rows > 0 {
    infos.push(
      "记录行(非生/长表): \{doc.record_rows}——不进登记面",
    )
  }
  {
    errors,
    infos,
    sections: doc.sections.length(),
    rows: doc.rows.length(),
    oral_user: doc.oral_user,
    oral_agent: doc.oral_agent,
  }
}

///|
/// JSON 串转义(保守面: 引号/反斜杠/换行)。
fn w_json_escape(s : String) -> String {
  let mut r = ""
  for ch in s {
    let c = ch.to_int()
    if c == 34 {
      r = r + "\\\""
    } else if c == 92 {
      r = r + "\\\\"
    } else if c == 10 {
      r = r + "\\n"
    } else {
      r = r + "\{ch}"
    }
  }
  r
}

///|
/// JSON 产物(stdout 判词链宪法)——确定性: 数组按入序。
pub fn emit_wish_json(v : WishVerdict) -> String {
  let mut r = "{\"sections\":"
  r = r + "\{v.sections}"
  r = r + ",\"rows\":\{v.rows}"
  r = r + ",\"oral_user\":\{v.oral_user}"
  r = r + ",\"oral_agent\":\{v.oral_agent}"
  r = r + ",\"errors\":["
  for i in 0..<v.errors.length() {
    if i > 0 {
      r = r + ","
    }
    r = r + "\"\{w_json_escape(v.errors[i])}\""
  }
  r = r + "],\"infos\":["
  for i in 0..<v.infos.length() {
    if i > 0 {
      r = r + ","
    }
    r = r + "\"\{w_json_escape(v.infos[i])}\""
  }
  r = r + "]}"
  r
}
