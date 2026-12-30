///|
/// 金样本内联(placement_state-live.csv 实迹摘录——live 罩件自含律)。
fn p_placement_sample() -> String {
  "designator,page,x,y\nU1,02-mcu,820,495\nU2,01-power,440,440\nU3,03-ifaces,1600,1800\n"
}

///|
test "placement: 实迹摘录三行+畸形行显形" {
  let md = p_placement_sample() + "U4,bad,abc,10\n\n"
  let sc = parse_placement_csv(md)
  assert_eq(sc.rows.length(), 3)
  assert_eq(sc.skipped, 1)
  assert_eq(sc.rows[0].designator, "U1")
  assert_eq(sc.rows[0].page, "02-mcu")
  assert_eq(sc.rows[0].x, 820)
  assert_eq(sc.rows[0].y, 495)
  assert_eq(sc.rows[1].page, "01-power")
  assert_eq(sc.rows[2].designator, "U3")
  let sc2 = parse_placement_csv(p_placement_sample())
  assert_eq(sc2.rows.length(), 3)
  assert_eq(sc2.skipped, 0)
}

///|
test "placement: 无表头保守面+空输入" {
  let sc = parse_placement_csv("U1,02-mcu,820,495\n")
  assert_eq(sc.rows.length(), 1)
  assert_eq(sc.skipped, 0)
  let empty = parse_placement_csv("")
  assert_eq(empty.rows.length(), 0)
  assert_eq(empty.skipped, 0)
}
