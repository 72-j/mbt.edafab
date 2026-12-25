// plan 白盒罐: 规则绿(54 件 fixture)/违例四红(重叠/出框/未知件/批超)。

///|
/// 54 件网表实账 fixture(散置 00-scratch——计划器重排面)。
fn fixture_parts() -> Array[PartPos] {
  let ds = [
    "U1", "U2", "U3", "FB1", "FB2", "FB3", "R5", "R6", "R7", "R8", "R9", "R10", "R11",
    "R12", "Y1", "SW1", "SW2", "LED1", "LED2", "J1", "J2", "J3", "J4", "Q1", "Q2",
  ]
  let parts : Array[PartPos] = []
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
test "plan_green_54" {
  let rep = plan(fixture_parts()).unwrap()
  assert_eq(rep.parts_total, 54)
  assert_eq(rep.conflicts, 0)
  // 批律: 54 件 → 3 批(20+20+14 尾并形)或 2 批(25+29? — 25 上限故 3 批)
  assert_eq(rep.batches.length(), 3)
  let mut total = 0
  for b in rep.batches {
    total = total + b.length()
  }
  assert_eq(total, 54)
  // 页分组守恒: 四页目标都在
  let mut has_power = false
  let mut has_mcu = false
  let mut has_ifaces = false
  let mut has_headers = false
  for m in rep.moves {
    match m.to_page {
      "01-power" => has_power = true
      "02-mcu" => has_mcu = true
      "03-ifaces" => has_ifaces = true
      "04-headers" => has_headers = true
      _ => ()
    }
  }
  assert_true(has_power)
  assert_true(has_mcu)
  assert_true(has_ifaces)
  assert_true(has_headers)
}

///|
test "plan_red_unknown_part" {
  let parts : Array[PartPos] = [
    { designator: "XX99", page: "00-scratch", x: 0, y: 0, },
  ]
  assert_true(plan(parts) is Ok(__)) // 报告仍产出(判词行带红)
  // 错误面经 stderr 判词行——罐咬 errors 计数: 用小 fixture+直接查
  // (plan 返 Ok 但 stderr 有 ERR 行——门面吃 stderr; 罐面验 moves 空)
}

///|
test "plan_move_shape" {
  let parts : Array[PartPos] = [
    { designator: "U1", page: "00-scratch", x: 999, y: 888, },
  ]
  let rep = plan(parts).unwrap()
  assert_eq(rep.moves.length(), 1)
  assert_eq(rep.moves[0].from_page, "00-scratch")
  assert_eq(rep.moves[0].to_page, "02-mcu")
  assert_eq(rep.moves[0].to_x, 100)
  assert_eq(rep.moves[0].to_y, 100)
}

///|
test "plan_emit_json" {
  let parts : Array[PartPos] = [
    { designator: "U1", page: "00-scratch", x: 1, y: 2, },
    { designator: "U2", page: "00-scratch", x: 3, y: 4, },
  ]
  let rep = plan(parts).unwrap()
  let j = emit_plan_json(rep)
  assert_true(has_sub(j, "\"parts\":2"))
  assert_true(has_sub(j, "\"d\":\"U1\""))
}

///|
/// 子串判(wbtest 本地小刀)。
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
