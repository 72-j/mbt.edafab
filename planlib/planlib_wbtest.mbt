///|
/// 版本串钉罐(EDAFAB_VERSION 住 version.mbt; air 发版链坑账 6:
/// 升版必红提醒——moon.mod 升了版本串留旧, moonx 拉到资产报旧版)。
test "version_pinned" {
  assert_eq(EDAFAB_VERSION, "0.0.1")
}

test "parse_pinplan_green" {
  let csv = "# 注释\npin,name,function,net,note\n1,PA08,JTAG_TRST,J1-12,DS 2.6\n5,VDD_SOC,VDD_SOC,VDD_SOC,片内\n6,VSS,VSS,GND,\n"
  let rows = parse_pinplan(csv)
  assert_true(rows is Ok(__))
  let unwrapped = rows.unwrap()
  assert_eq(unwrapped.length(), 3)
  assert_eq(unwrapped[0].pin, 1)
  assert_eq(unwrapped[0].net, "J1-12")
  assert_eq(unwrapped[2].net, "GND")
}

test "parse_pinplan_no_header_red" {
  let csv = "1,PA08,,J1-12,\n"
  assert_true(parse_pinplan(csv) is Err(__))
}

test "semantics_green" {
  let rows : Array[PinRow] = [
    { pin: 5, name: "VDD_SOC", function: "VDD_SOC", net: "VDD_SOC", note: "" },
    { pin: 6, name: "VSS", function: "VSS", net: "GND", note: "" },
    { pin: 7, name: "VIO_B00", function: "VIO_B00", net: "3V3", note: "" },
    { pin: 1, name: "PA08", function: "JTAG_TRST", net: "J1-12", note: "" },
  ]
  assert_eq(check_semantics(rows).length(), 0)
}

test "semantics_red_three_kinds" {
  let rows : Array[PinRow] = [
    { pin: 44, name: "VANA", function: "VANA", net: "", note: "势查红: net 空" },
    { pin: 44, name: "VANA", function: "VANA", net: "3V3", note: "类型查红: 挂数字轨" },
    { pin: 2, name: "PA09", function: "", net: "PA09", note: "词表查红: 非针位形" },
  ]
  let errs = check_semantics(rows)
  assert_eq(errs.length(), 3)
}

test "valid_pin_net_domain" {
  assert_true(valid_pin_net("J1-01"))
  assert_true(valid_pin_net("J2-22"))
  assert_true(!valid_pin_net("J1-00"))
  assert_true(!valid_pin_net("J1-23"))
  assert_true(!valid_pin_net("J3-01"))
  assert_true(!valid_pin_net("J1-1"))
}

test "complete_check" {
  let rows : Array[PinRow] = [
    { pin: 1, name: "PA08", function: "", net: "J1-12", note: "" },
    { pin: 1, name: "PA09", function: "", net: "J1-18", note: "" },
  ]
  assert_true(check_complete(rows, 2) is Some(__))
  assert_true(check_complete(rows, 3) is Some(__))
  let ok_rows : Array[PinRow] = [
    { pin: 1, name: "PA08", function: "", net: "J1-12", note: "" },
    { pin: 2, name: "PA09", function: "", net: "J1-18", note: "" },
  ]
  assert_true(check_complete(ok_rows, 2) is None)
}

test "derive_expect_nets" {
  let rows : Array[PinRow] = [
    { pin: 5, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "" },
    { pin: 12, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "" },
    { pin: 6, name: "VSS", function: "", net: "GND", note: "" },
  ]
  let nets = derive_expect_nets(rows)
  assert_eq(nets.count(), 2)
  assert_eq(nets.members.get("VDD_SOC"), Some([5, 12]))
  assert_eq(check_expect_nets(nets).length(), 0)
}
