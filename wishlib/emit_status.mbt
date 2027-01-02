// emit_status: wish --status 状态图发射器——WishDoc+原 text → 人读
// 状态图(-> stdout)。纯派生视图(丢失可重生——卡=律文与门的衍生视
// 图同款); 零三门(status=生命卷状态面, 三门=wish 本体登记面, 职责
// 分立)。缘起@0 原话从 text 重扫(## 缘起@ 节内第一非空正文行——
// 解析层 WishSection 只记 phase/num 不携正文, 状态层自取不扩解析面)。

///|
/// 缘起原话抽取: ## 缘起@ 节内第一非空正文行(跳 ## 节头/<!-- 注释/
/// | 表行/空行); 缺席="("空)——缺席如实显形不猜。
fn status_origin(text : String) -> String {
  let mut origin = ""
  let mut in_origin = false
  for line0 in text.split("\n") {
    let line = line0.to_owned()
    let t = w_trim_lead(line)
    // 相节头切: 入节(缘起@)/出节(他相头收扫)
    if t.has_prefix("## ") {
      let rest = t[3:t.length()].to_owned()
      if w_parse_section_header(rest) is Some(sc) {
        in_origin = sc.phase == "缘起"
        continue
      }
    }
    if !in_origin {
      continue
    }
    if t.length() == 0 {
      continue
    }
    if t.has_prefix("<!--") {
      continue
    }
    if t.has_prefix("|") {
      continue
    }
    if origin.length() == 0 {
      origin = t
    }
  }
  origin
}

///|
/// 逐节相账: [(相@N 标签, 节内愿望数据行数)]——愿望行判据=| 开头+
/// 首列 W-N 词形(解析层 Err 已验全卷词形——重扫同判据); 表头(id 首
/// 列)/|--- 分隔行不咬; 化/收/藏 节内如有 W-N 数据行照数(逐节计数
// 不猜语义——数的是实际行)。
fn status_sections(text : String) -> Array[(String, Int32)] {
  let out : Array[(String, Int32)] = []
  let mut cur_label = ""
  let mut cur_count = 0
  for line0 in text.split("\n") {
    let line = line0.to_owned()
    let t = w_trim_lead(line)
    if t.has_prefix("## ") {
      let rest = t[3:t.length()].to_owned()
      match w_parse_section_header(rest) {
        Some(sc) => {
          if cur_label != "" {
            out.push((cur_label, cur_count))
          }
          cur_label = "\{sc.phase}@\{sc.num}"
          cur_count = 0
        }
        None => ()
      }
    } else if cur_label != "" && t.has_prefix("|") && w_is_wish_row(t) {
      cur_count = cur_count + 1
    }
  }
  if cur_label != "" {
    out.push((cur_label, cur_count))
  }
  out
}

///|
/// 愿望数据行判据: | 开头+首列(第一分隔内)W-N 词形(表头 id 列与
/// |--- 分隔行不咬)。解析层同判据(Err 已验全卷)——重扫一致性
/// 由同词表保证。
fn w_is_wish_row(t : String) -> Bool {
  // 拆列+首列词形判据=解析层同刀(w_split_row/w_is_wid——重扫一致
  // 性由同词表保证; 表头 id 首列/|--- 分隔行不咬)
  let cells = w_split_row(t)
  cells.length() > 0 && w_is_wid(cells[0])
}

///|
/// 末节相标签(当前相=卷头机器注「状态回显」同款判据; 判词面消费故
/// pub): sections 末
/// 节 phase@num; 零节="(无)"如实显形。
pub fn status_current_phase(doc : WishDoc) -> String {
  if doc.sections.length() == 0 {
    return "(无)"
  }
  let last = doc.sections[doc.sections.length() - 1]
  "\{last.phase}@\{last.num}"
}

///|
/// 状态图发射(人读): 缘起原话+逐节相账+当前相+口语行计数+表头计数。
pub fn emit_wish_status(text : String, doc : WishDoc) -> String {
  let buf : Array[String] = []
  buf.push("== 生命卷状态(wish --status 派生视图) ==")
  buf.push("缘起@0: \{status_origin(text)}")
  let secs = status_sections(text)
  let mut sec_line = ""
  for s in secs {
    if sec_line != "" {
      sec_line = sec_line + " "
    }
    sec_line = sec_line + "\{s.0}(愿 \{s.1})"
  }
  buf.push("相节: \{sec_line}")
  buf.push("当前相: \{status_current_phase(doc)}")
  buf.push("口语待转写: 用户 \{doc.oral_user} / agent \{doc.oral_agent}")
  buf.join("\n") + "\n"
}
