// plan 黑盒罐: planner v2 布点面(golden 批形 16+20+8+7+3/页组不跨页/
// 缺席与未解红必咬/parse 行形红)。布点 handoff=rules 双跑产物(真源
// 对账面); CWD=module root。

///|
/// 54 件现态 fixture(白盒同形拷贝——罐不跨包纪律)。
fn fixture_parts() -> Array[@plan.PartPos] {
  let ds = [
    "U1", "U2", "U3", "FB1", "FB2", "FB3", "R5", "R6", "R7", "R8", "R9", "R10", "R11",
    "R12", "Y1", "SW1", "SW2", "LED1", "LED2", "J1", "J2", "J3", "J4", "Q1", "Q2",
  ]
  let parts : Array[@plan.PartPos] = []
  for d in ds {
    parts.push({ designator: d, page: "00-scratch", x: 13, y: 7, })
  }
  for i in 0..<29 {
    parts.push({
      designator: "C\{i + 1}",
      page: "00-scratch",
      x: i * 13 + 5,
      y: i * 7 + 3,
    })
  }
  parts
}

///|
fn has_sub(s : String, sub : String) -> Bool {
  let n = s.length()
  let m = sub.length()
  if m == 0 {
    return true
  }
  let mut i = 0
  while i + m <= n {
    let mut ok = true
    let mut j = 0
    while j < m {
      if s[i + j] != sub[j] {
        ok = false
        break
      }
      j = j + 1
    }
    if ok {
      return true
    }
    i = i + 1
  }
  false
}

///|
fn sp_of(
  sp : Array[@plan.SuggestPlace],
  d : String,
) -> @plan.SuggestPlace raise {
  for s in sp {
    if s.designator == d {
      return s
    }
  }
  fail("布点缺席: \{d}")
}

///|
test "plan_v2_golden: 布点批形 16+20+8+7+3(页组不跨页)" {
  let text = @fs.read_file_to_string("schplace/workflow/placement-suggest.json")
  let sp = match @plan.parse_suggest(text) {
    Ok(s) => s
    Err(msg) => fail(msg)
  }
  assert_eq(sp.length(), 54)
  // 真值钉: U1=vote/LED1=exception(拍①落笔面)
  let u1 = sp_of(sp, "U1")
  assert_eq(u1.page, "02-mcu")
  assert_eq(u1.basis, "vote")
  assert_true(u1.resolved)
  let led1 = sp_of(sp, "LED1")
  assert_eq(led1.page, "02-mcu")
  assert_eq(led1.basis, "exception")
  let j4 = sp_of(sp, "J4")
  assert_eq(j4.page, "04-headers")
  assert_eq(j4.basis, "exception")
  // 计划: 批形+守恒+页组
  let rep = match @plan.plan_with_suggest(fixture_parts(), sp) {
    Ok(r) => r
    Err(msg) => fail(msg)
  }
  assert_eq(rep.parts_total, 54)
  assert_eq(rep.conflicts, 0)
  assert_eq(rep.batches.length(), 5)
  let sizes : Array[Int32] = []
  let mut total = 0
  for b in rep.batches {
    sizes.push(b.length())
    total = total + b.length()
  }
  assert_eq(total, 54)
  assert_eq(sizes[0], 16)
  assert_eq(sizes[1], 20)
  assert_eq(sizes[2], 8)
  assert_eq(sizes[3], 7)
  assert_eq(sizes[4], 3)
  // 批不跨页(拍板④): 每批件同页+首批 01-power(lex 页序)
  let smap : Map[String, @plan.SuggestPlace] = Map([])
  for s in sp {
    smap[s.designator] = s
  }
  for b in rep.batches {
    let mut pg = ""
    for d in b {
      match smap.get(d) {
        Some(s) =>
          if pg == "" {
            pg = s.page
          } else {
            assert_true(pg == s.page)
          }
        None => fail("布点缺 \{d}")
      }
    }
  }
  match smap.get(rep.batches[0][0]) {
    Some(s) => assert_eq(s.page, "01-power")
    None => ()
  }
}

///|
test "plan_v2_red: 缺席/未解红必咬(conflicts 计=verdict FAIL)" {
  let text = @fs.read_file_to_string("schplace/workflow/placement-suggest.json")
  let sp = match @plan.parse_suggest(text) {
    Ok(s) => s
    Err(msg) => fail(msg)
  }
  // 缺席红: 少 U1 → conflicts>0+moves 53
  let sp_less : Array[@plan.SuggestPlace] = []
  for s in sp {
    if s.designator != "U1" {
      sp_less.push(s)
    }
  }
  let rep1 = match @plan.plan_with_suggest(fixture_parts(), sp_less) {
    Ok(r) => r
    Err(msg) => fail(msg)
  }
  assert_true(rep1.conflicts > 0)
  assert_eq(rep1.moves.length(), 53)
  // 未解红: U1 拍 resolved=false → conflicts>0
  let sp_bad : Array[@plan.SuggestPlace] = []
  for s in sp {
    if s.designator == "U1" {
      sp_bad.push({
        designator: s.designator,
        page: s.page,
        basis: s.basis,
        resolved: false,
        nets: s.nets,
        pin_nets: s.pin_nets,
      })
    } else {
      sp_bad.push(s)
    }
  }
  let rep2 = match @plan.plan_with_suggest(fixture_parts(), sp_bad) {
    Ok(r) => r
    Err(msg) => fail(msg)
  }
  assert_true(rep2.conflicts > 0)
}

///|
test "parse_suggest: 行形红(resolved 缺显形)" {
  match
    @plan.parse_suggest("{ \"designator\": \"U1\", \"page\": \"02-mcu\" }\n") {
    Ok(_) => fail("resolved 缺未红")
    Err(msg) => assert_true(has_sub(msg, "resolved"))
  }
}
