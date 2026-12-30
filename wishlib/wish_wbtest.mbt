///|
test "wish 解析: 相节/行协议/六列表" {
  let md = "<!-- 机器注 -->\n# wish-X —— 试板\n\n缘起说明散文\n\n## 生@1 —— 创立许愿\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | Board Outline | Size | 62×22 mm | 结构化 | 评审卷 |\n| W-02 | Net Rule | Required Nets | GND,3V3 | 结构化 | board.toml |\n\n: 用户口语行一\n: 用户口语行二\n:: agent 行\n\n## 生@2 —— 补充批次\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-03 | Header | Count | 44 | 口头 | — |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  assert_eq(d.sections.length(), 2)
  assert_eq(d.rows.length(), 3)
  assert_eq(d.oral_user, 2)
  assert_eq(d.oral_agent, 1)
  assert_eq(d.table_headers, 2)
  assert_eq(d.record_rows, 0)
}

///|
test "wish 登记: 重复 id 红" {
  let md = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | A | B | c | 结构化 | x |\n| W-01 | A | C | d | 结构化 | x |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v = check_wish(d, None, None)
  assert_true(v.errors.length() > 0)
  assert_true(v.errors[0].contains("重复登记"))
}

///|
test "wish 登记: 相号跳号红+缘起@0 绿" {
  let md1 = "## 缘起@0 —— 口语\n\n原话\n\n## 生@1 —— 创立\n"
  let d1 = match parse_wish(md1) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v1 = check_wish(d1, None, None)
  assert_eq(v1.errors.length(), 0)
  let md2 = "## 生@1 —— 创立\n\n## 生@3 —— 追加\n"
  let d2 = match parse_wish(md2) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v2 = check_wish(d2, None, None)
  assert_true(v2.errors.length() > 0)
  assert_true(v2.errors[0].contains("跳号"))
}

///|
test "wish 追溯: 悬空锚红+零引用追登记注" {
  let md = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | Net Rule | Required Nets | GND | 结构化 | x |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v0 = check_wish(d, Some("U1-1 net"), None)
  assert_eq(v0.errors.length(), 0)
  let mut has_note = false
  for x in v0.infos {
    if x.contains("追登记态") {
      has_note = true
    }
  }
  assert_true(has_note)
  let v1 = check_wish(d, Some("W-99 ref"), None)
  assert_true(v1.errors.length() > 0)
  assert_true(v1.errors[0].contains("悬空锚"))
}

///|
test "wish 覆盖查: 板规对账绿+漂移红" {
  let bt = "[rule.required_nets]\nnets = [\"GND\", \"3V3\"]\n\n[rule.single_member]\nallow = [\"WAKEUP\"]\n"
  let md_ok = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-05 | Net Rule | Required Nets | GND,3V3 | 结构化 | board.toml |\n| W-06 | Net Rule | Single-node Allowlist | WAKEUP | 结构化 | board.toml |\n"
  let d = match parse_wish(md_ok) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v = check_wish(d, None, Some(bt))
  assert_eq(v.errors.length(), 0)
  let md_bad = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-05 | Net Rule | Required Nets | GND | 结构化 | board.toml |\n"
  let d2 = match parse_wish(md_bad) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v2 = check_wish(d2, None, Some(bt))
  assert_true(v2.errors.length() > 0)
  assert_true(v2.errors[0].contains("覆盖查红"))
}

///|
test "wish 相感知: 生节愿望行/他相记录行" {
  let md = "## 化@1 —— 评审\n\n| 判据 | 读数 |\n|---|---|\n| 覆盖 | 绿 |\n\n## 生@1 —— 创立\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | A | B | c | 结构化 | x |\n| W-01 | A | B | c | 结构化 | x |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  assert_eq(d.rows.length(), 2)
  assert_eq(d.record_rows, 2)
  let v = check_wish(d, None, None)
  let mut has_rec = false
  for x in v.infos {
    if x.contains("记录行") {
      has_rec = true
    }
  }
  assert_true(has_rec)
}

///|
test "wish 解析红: 形违章/非六列(生节)" {
  let md_kind = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | A | B | c | 结构 | x |\n"
  match parse_wish(md_kind) {
    Err(m) => assert_true(m.contains("形违章"))
    Ok(_) => fail("形违章应红")
  }
  let md_wide = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | A | B | c | 结构化 | x | 多列 |\n"
  match parse_wish(md_wide) {
    Err(m) => assert_true(m.contains("非六列"))
    Ok(_) => fail("七列应红")
  }
}

///|
test "wish JSON: 确定性产物面" {
  let md = "## 生@1\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | A | B | c | 结构化 | x |\n"
  let d = match parse_wish(md) {
    Ok(d) => d
    Err(m) => fail("解析红: \{m}")
  }
  let v = check_wish(d, None, None)
  let j = emit_wish_json(v)
  assert_true(j.contains("\"sections\":1"))
  assert_true(j.contains("\"rows\":1"))
  let j2 = emit_wish_json(check_wish(d, None, None))
  assert_eq(j, j2)
}
