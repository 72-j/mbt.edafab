// stub 白盒罐: 网表恒不变/幂等/批计数/drc 形。

///|
test "stub_netlist_constant" {
  let port = helper()
  let r1 = (port.netlist_export)()
  let r2 = (port.netlist_export)()
  assert_eq(r1, r2)
  assert_true(r1 is Ok(_))
}

///|
test "stub_move_batch_counts" {
  let port = helper()
  let ops : Array[@machine.MoveOp] = [
    { designator: "U1", to_page: "02-mcu", to_x: 100, to_y: 100 },
    { designator: "R5", to_page: "02-mcu", to_x: 160, to_y: 100 },
  ]
  assert_eq((port.move_batch)("b1", ops), Ok(2))
  // 幂等: 同批重发同结果(重试≤3 面的 stub 形)
  assert_eq((port.move_batch)("b1", ops), Ok(2))
}

///|
test "stub_persist_and_drc" {
  let port = helper()
  assert_eq((port.persist)(), Ok(true))
  assert_eq((port.drc_check)(), Ok((0, "warn:0")))
}

///|
/// 罐本地 helper(不跨包——基线网表最小形)。
fn helper() -> @machine.AdapterPort {
  stub_port("PROTEL NETLIST 2.0\n(\nGND \nU1-6 X Passive \n)\n")
}
