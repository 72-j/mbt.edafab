///|
test "wish-fill: replay 同 id 后批覆盖(修正留痕)" {
  let md = "## 生@1 —— 创立\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-02 | Header | Count | 44 | 结构化 | x |\n\n## 生@2 —— 修正批次\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-02 | Header | Count | 48 | 结构化 | 修正(旧: 44) |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let rp = wish_replay(d)
  assert_eq(rp.length(), 1)
  assert_eq(rp[0].value, "48")
}

///|
test "wish-fill: 三模式(no-op/delta/drift)+delta 节" {
  let md = "## 生@1 —— 创立\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | Board Outline | Size | 62×22 mm | 结构化 | x |\n| W-02 | Header | Count | 44 | 结构化 | x |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let truth_same = [
    {
      id: "W-01",
      category: "Board Outline",
      attr: "Size",
      value: "62×22 mm",
      kind: "结构化",
      source: "x",
    },
    {
      id: "W-02",
      category: "Header",
      attr: "Count",
      value: "44",
      kind: "结构化",
      source: "x",
    },
  ]
  let v0 = wish_fill_report(d, truth_same)
  assert_eq(v0.mode, "no-op")
  assert_eq(emit_fill_section(v0), "")
  let truth_delta = [
    {
      id: "W-01",
      category: "Board Outline",
      attr: "Size",
      value: "62×22 mm",
      kind: "结构化",
      source: "x",
    },
    {
      id: "W-02",
      category: "Header",
      attr: "Count",
      value: "48",
      kind: "结构化",
      source: "y",
    },
    {
      id: "W-03",
      category: "Crystal",
      attr: "Osc Pins",
      value: "XTALI,XTALO",
      kind: "口头",
      source: "z",
    },
  ]
  let v1 = wish_fill_report(d, truth_delta)
  assert_eq(v1.mode, "delta")
  assert_eq(v1.delta_new.length(), 1)
  assert_eq(v1.delta_fix.length(), 1)
  assert_eq(v1.next_num, 2)
  let sec = emit_fill_section(v1)
  assert_true(sec.contains("## 生@2"))
  assert_true(sec.contains("W-03"))
  assert_true(sec.contains("修正(旧: 44)"))
  let truth_less = [
    {
      id: "W-01",
      category: "Board Outline",
      attr: "Size",
      value: "62×22 mm",
      kind: "结构化",
      source: "x",
    },
  ]
  let v2 = wish_fill_report(d, truth_less)
  assert_eq(v2.mode, "drift")
  assert_true(v2.drift[0].contains("W-02"))
}

///|
test "wish-fill: TOML 保守行扫描(未知键忽略+缺键空串)" {
  let toml = "[wish]\n\n[[wish.rows]]\nid = \"W-01\"\ncategory = \"A\"\nattr = \"B\"\nvalue = \"c\"\nkind = \"结构化\"\nsource = \"x\"\nunknown_key = \"忽略\"\n\n[[wish.rows]]\nid = \"W-02\"\ncategory = \"C\"\n"
  let rows = parse_wish_toml(toml)
  assert_eq(rows.length(), 2)
  assert_eq(rows[0].id, "W-01")
  assert_eq(rows[0].value, "c")
  assert_eq(rows[1].id, "W-02")
  assert_eq(rows[1].attr, "")
}
