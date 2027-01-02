// emit_status 白盒罐: 缘起原话抽取+逐节相账(数据行计数/表头与分隔
// 行不咬)+当前相+零节形; 金样本黑盒面在 command 层门段对账。

///|
test "status: 缘起原话抽取(跳注释/表行/空行)+缺席形" {
  let text = "# 卷头\n\n## 缘起@0 —— 口语许愿\n\n想要做一个 HPM 的电机驱动板。\n<!--\n缘起=愿望的口语层\n-->\n| 表行 | 不咬 |\n\n## 生@1 —— 创立许愿\n\n| id | 类目 |\n|---|---|\n| W-01 | Board |\n"
  assert_eq(status_origin(text), "想要做一个 HPM 的电机驱动板。")
  // 无缘起节=空串(缺席如实显形不猜)
  assert_eq(status_origin("## 生@1\n\n| W-01 | X |\n"), "")
}

///|
test "status: 逐节相账——数据行计数+表头/分隔行不咬+多节形" {
  let text = "## 缘起@0 —— 口语\n\n想要做板。\n\n## 生@1 —— 创立\n\n| id | 类目 |\n|---|---|\n| W-01 | A |\n| W-02 | B |\n| W-03 | C |\n\n## 长@1 —— 追加\n\n| W-04 | D |\n\n## 化@1 —— 评审\n\n记审对象行(非表行)\n"
  let secs = status_sections(text)
  assert_eq(secs.length(), 4)
  assert_eq(secs[0].0, "缘起@0")
  assert_eq(secs[0].1, 0)
  assert_eq(secs[1].0, "生@1")
  assert_eq(secs[1].1, 3)
  assert_eq(secs[2].0, "长@1")
  assert_eq(secs[2].1, 1)
  // 化@N 节内非表行不计数
  assert_eq(secs[3].0, "化@1")
  assert_eq(secs[3].1, 0)
}

///|
test "status: 末节相(当前相)+零节形+发射图全形" {
  let doc = parse_wish(
    "## 缘起@0 —— 口语\n\n想。\n\n## 生@1 —— 创立\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n",
  )
  match doc {
    Ok(d) => {
      assert_eq(status_current_phase(d), "生@1")
      // 发射图全形: 缘起行+相节行+当前相+口语行
      let st = emit_wish_status(
        "## 缘起@0 —— 口语\n\n想。\n\n## 生@1 —— 创立\n\n| id | 类目 | 属性 | 值 | 形 | 出处 |\n|---|---|---|---|---|---|\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n",
        d,
      )
      assert_true(st.contains("缘起@0: 想。"))
      assert_true(st.contains("相节: 缘起@0(愿 0) 生@1(愿 1)"))
      assert_true(st.contains("当前相: 生@1"))
      assert_true(st.contains("口语待转写: 用户 0 / agent 0"))
    }
    Err(m) => fail("应收: \{m}")
  }
  // 零节形: (无)如实显形
  let d0 = match parse_wish("无节头文本\n") {
    Ok(x) => x
    Err(m) => fail("应收: \{m}")
  }
  assert_eq(status_current_phase(d0), "(无)")
}

///|
test "status: 口语行计数入图(:: agent/: 用户前缀咬)" {
  let text = "## 缘起@0 —— 口语\n\n想。\n: 用户口语追加\n:: agent 代采行\n\n## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  let doc = match parse_wish(text) {
    Ok(d) => d
    Err(m) => fail("应收: \{m}")
  }
  let st = emit_wish_status(text, doc)
  assert_true(st.contains("口语待转写: 用户 1 / agent 1"))
}
