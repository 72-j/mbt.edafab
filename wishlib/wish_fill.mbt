///|
/// wish-fill 回灌面(裁定四拍落地): TOML [wish] 现值真源 → MD 批次
/// delta 节。replay=MD 全部生/长表按序重放(同 id 后批覆盖前批=修正
/// 留痕); **REGEN 门=replay ≡ TOML 现值**(漂移=红——MD 有 TOML 无=
/// 手编或漏入库)。产出: delta 节 markdown(stdout, no-op/drift 空),
/// 锚 stderr; 三模式=no-op/delta/drift。--apply=候拍(stdout-only v1,
/// 追加动作=人触发拍板)。

///|
/// MD 批次重放: id→末见行(现值), 输出按 id 首见序(稳定面)。
pub fn wish_replay(doc : WishDoc) -> Array[WishRow] {
  let order : Array[String] = []
  let map : Map[String, WishRow] = Map([])
  for r in doc.rows {
    match map.get(r.id) {
      Some(_) => map.set(r.id, r)
      None => {
        map.set(r.id, r)
        order.push(r.id)
      }
    }
  }
  let out : Array[WishRow] = []
  for id in order {
    match map.get(id) {
      Some(r) => out.push(r)
      None => ()
    }
  }
  out
}

///|
pub(all) struct FillReport {
  mode : String
  truth : Int32
  delta_new : Array[WishRow]
  delta_fix : Array[(WishRow, WishRow)]
  drift : Array[String]
  next_num : Int32
}

///|
/// 回灌对账: TOML 真源 vs MD 重放。TOML 新行/同 id 异值=delta(回灌
/// 材料); MD 有 TOML 无=漂移(红)。next_num=下一生@N(现最大+1)。
pub fn wish_fill_report(doc : WishDoc, truth : Array[WishRow]) -> FillReport {
  let replay = wish_replay(doc)
  let mut mx = 0
  for sc in doc.sections {
    if sc.phase == "生" && sc.num > mx {
      mx = sc.num
    }
  }
  let tmap : Map[String, WishRow] = Map([])
  for r in truth {
    tmap.set(r.id, r)
  }
  let rmap : Map[String, WishRow] = Map([])
  for r in replay {
    rmap.set(r.id, r)
  }
  let delta_new : Array[WishRow] = []
  let delta_fix : Array[(WishRow, WishRow)] = []
  let drift : Array[String] = []
  for r in truth {
    match rmap.get(r.id) {
      Some(m) =>
        if m.category != r.category ||
          m.attr != r.attr ||
          m.value != r.value ||
          m.kind != r.kind {
          delta_fix.push((r, m))
        }
      None => delta_new.push(r)
    }
  }
  for r in replay {
    match tmap.get(r.id) {
      Some(_) => ()
      None =>
        drift.push(
          "漂移: \{r.id} 在 MD 账本而 TOML 真源缺行(手编或漏入库)",
        )
    }
  }
  let mode = if drift.length() > 0 {
    "drift"
  } else if delta_new.length() + delta_fix.length() > 0 {
    "delta"
  } else {
    "no-op"
  }
  {
    mode,
    truth: truth.length(),
    delta_new,
    delta_fix,
    drift,
    next_num: mx + 1,
  }
}

///|
/// delta 节 markdown(no-op/drift → 空串)。修正行出处=「修正(旧: v);
/// 原 source」(裁定四拍: 同 id 留痕修正)。
pub fn emit_fill_section(rep : FillReport) -> String {
  if rep.mode != "delta" {
    return ""
  }
  let mut r = "\n## 生@\{rep.next_num} —— 回灌批次（wish-fill delta：TOML 真源→MD 账本）\n\n"
  r = r + "| id | 类目 | 属性 | 值 | 形 | 出处 |\n"
  r = r + "|---|---|---|---|---|---|\n"
  for row in rep.delta_new {
    r = r +
      "| \{row.id} | \{row.category} | \{row.attr} | \{row.value} | \{row.kind} | \{row.source} |\n"
  }
  for pair in rep.delta_fix {
    let t = pair.0
    let m = pair.1
    r = r +
      "| \{t.id} | \{t.category} | \{t.attr} | \{t.value} | \{t.kind} | 修正(旧: \{m.value}); \{t.source} |\n"
  }
  r
}

///|
/// TOML [[wish.rows]] 保守行扫描(机器发射形; 兼容演化: 未知键忽略,
/// 缺键=空串; 非本节 [[...]] 收束当前行)。
pub fn parse_wish_toml(text : String) -> Array[WishRow] {
  let out : Array[WishRow] = []
  let mut cur_id = ""
  let mut cur_category = ""
  let mut cur_attr = ""
  let mut cur_value = ""
  let mut cur_kind = ""
  let mut cur_source = ""
  let mut in_row = false
  for line0 in w_split_lines(text) {
    let line = w_trim(w_trim_cr(line0))
    if line.has_prefix("[[") {
      if in_row {
        out.push({
          id: cur_id,
          category: cur_category,
          attr: cur_attr,
          value: cur_value,
          kind: cur_kind,
          source: cur_source,
        })
      }
      in_row = line == "[[wish.rows]]"
      cur_id = ""
      cur_category = ""
      cur_attr = ""
      cur_value = ""
      cur_kind = ""
      cur_source = ""
      continue
    }
    if !in_row ||
      line.length() == 0 ||
      line.has_prefix("#") ||
      line.has_prefix("[") {
      continue
    }
    let eq = w_find_eq(line)
    if eq < 0 {
      continue
    }
    let key = w_trim(line[0:eq].to_owned())
    let mut val = w_trim(line[eq + 1:line.length()].to_owned())
    if val.length() >= 2 &&
      val[0].to_int() == 34 &&
      val[val.length() - 1].to_int() == 34 {
      val = val[1:val.length() - 1].to_owned()
    }
    match key {
      "id" => cur_id = val
      "category" => cur_category = val
      "attr" => cur_attr = val
      "value" => cur_value = val
      "kind" => cur_kind = val
      "source" => cur_source = val
      _ => ()
    }
  }
  if in_row {
    out.push({
      id: cur_id,
      category: cur_category,
      attr: cur_attr,
      value: cur_value,
      kind: cur_kind,
      source: cur_source,
    })
  }
  out
}

///|
/// 首个 '=' 位(键内无等号——机器发射形)。
fn w_find_eq(line : String) -> Int32 {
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
