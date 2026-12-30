///|
/// 版本串钉罐(EDAFAB_VERSION 住 version.mbt; air 发版链坑账 6:
/// 升版必红提醒——moon.mod 升了版本串留旧, moonx 拉到资产报旧版)。
test "version_pinned" {
  assert_eq(EDAFAB_VERSION, "0.0.1")
}

///|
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

///|
test "parse_pinplan_no_header_red" {
  let csv = "1,PA08,,J1-12,\n"
  assert_true(parse_pinplan(csv) is Err(__))
}

///|
test "semantics_green" {
  let rows : Array[PinRow] = [
    { pin: 5, name: "VDD_SOC", function: "VDD_SOC", net: "VDD_SOC", note: "", },
    { pin: 6, name: "VSS", function: "VSS", net: "GND", note: "", },
    { pin: 7, name: "VIO_B00", function: "VIO_B00", net: "3V3", note: "", },
    { pin: 1, name: "PA08", function: "JTAG_TRST", net: "J1-12", note: "", },
  ]
  assert_eq(check_semantics(rows).length(), 0)
}

///|
test "semantics_red_three_kinds" {
  let rows : Array[PinRow] = [
    {
      pin: 44,
      name: "VANA",
      function: "VANA",
      net: "",
      note: "势查红: net 空",
    },
    {
      pin: 44,
      name: "VANA",
      function: "VANA",
      net: "3V3",
      note: "类型查红: 挂数字轨",
    },
    {
      pin: 2,
      name: "PA09",
      function: "",
      net: "PA09",
      note: "词表查红: 非针位形",
    },
  ]
  let errs = check_semantics(rows)
  assert_eq(errs.length(), 3)
}

///|
test "valid_pin_net_domain" {
  assert_true(valid_pin_net("J1-01"))
  assert_true(valid_pin_net("J2-22"))
  assert_true(!valid_pin_net("J1-00"))
  assert_true(!valid_pin_net("J1-23"))
  assert_true(!valid_pin_net("J3-01"))
  assert_true(!valid_pin_net("J1-1"))
}

///|
test "complete_check" {
  let rows : Array[PinRow] = [
    { pin: 1, name: "PA08", function: "", net: "J1-12", note: "", },
    { pin: 1, name: "PA09", function: "", net: "J1-18", note: "", },
  ]
  assert_true(check_complete(rows, 2) is Some(__))
  assert_true(check_complete(rows, 3) is Some(__))
  let ok_rows : Array[PinRow] = [
    { pin: 1, name: "PA08", function: "", net: "J1-12", note: "", },
    { pin: 2, name: "PA09", function: "", net: "J1-18", note: "", },
  ]
  assert_true(check_complete(ok_rows, 2) is None)
}

///|
test "derive_expect_nets" {
  let rows : Array[PinRow] = [
    { pin: 5, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "", },
    { pin: 12, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "", },
    { pin: 6, name: "VSS", function: "", net: "GND", note: "", },
  ]
  let nets = derive_expect_nets(rows)
  assert_eq(nets.count(), 2)
  assert_eq(nets.members.get("VDD_SOC"), Some([5, 12]))
  assert_eq(check_expect_nets(nets).length(), 0)
}

///|
test "expect_pairs_view" {
  let rows : Array[PinRow] = [
    { pin: 5, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "", },
    { pin: 12, name: "VDD_SOC", function: "", net: "VDD_SOC", note: "", },
    { pin: 28, name: "PY00", function: "", net: "J2-04", note: "", },
  ]
  let nets = derive_expect_nets(rows)
  let pairs = nets.pairs()
  assert_eq(pairs.length(), 2)
  assert_eq(pairs[0].0, "VDD_SOC")
  assert_eq(pairs[0].1, [5, 12])
  assert_eq(pairs[1].1, [28])
}

///|
test "scaffold_green" {
  let plan = make_scaffold("hpm5361-core").unwrap()
  assert_eq(plan.rev, "A")
  assert_eq(plan.pages.length(), 4)
  assert_eq(plan.pages[0].file, "01-power.esch2")
  assert_eq(plan.pages[3].file, "04-headers.esch2")
  assert_eq(plan.schematic_dir, "sch/hpm5361-core-A")
  assert_eq(plan.pcb, "pcb/hpm5361-core-A.epcb2")
  assert_eq(plan.panel, "panel/hpm5361-core-A.epan2")
}

///|
test "scaffold_red_blank_and_whitespace" {
  assert_true(make_scaffold("") is Err(__))
  assert_true(make_scaffold("my proj") is Err(__))
}

///|
test "scaffold_emit_json" {
  let plan = make_scaffold("demo").unwrap()
  let j = emit_scaffold_json(plan)
  assert_true(has_prefix(j, "{\"project\":\"demo\",\"rev\":\"A\""))
  assert_true(has_sub(j, "\"pcb\":\"pcb/demo-A.epcb2\""))
}

///|
/// 前缀判(wbtest 本地小刀)。
fn has_prefix(s : String, pre : String) -> Bool {
  let m = pre.length()
  if s.length() < m {
    return false
  }
  let mut i = 0
  while i < m {
    if s[i] != pre[i] {
      return false
    }
    i = i + 1
  }
  true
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

///|
test "parse_pinout_shape" {
  let csv = "# 头注\npin,name,type,io_power,alt,alt_iomux,analog\n1,PA08,gpio,VIO_B00,GPIO_A_08(ALT0),,\n5,VDD_SOC,power,,,\n6,VSS,ground,,,,\n"
  let (map, total) = parse_pinout(csv)
  assert_eq(total, 3)
  assert_eq(map.get(1), Some("PA08"))
  assert_eq(map.get(5), Some("VDD_SOC"))
  assert_eq(map.get(6), Some("VSS"))
  assert_true(map.get(9) is None)
}

///|
test "check_pinout_green_and_red" {
  let (map, _total) = parse_pinout("1,PA08,gpio,VIO_B00,,,\n6,VSS,ground,,,,\n")
  let green : Array[PinRow] = [
    { pin: 1, name: "PA08", function: "", net: "J1-12", note: "", },
    { pin: 6, name: "VSS", function: "VSS", net: "GND", note: "", },
  ]
  assert_eq(check_pinout(green, map).length(), 0)
  let drift : Array[PinRow] = [
    { pin: 1, name: "PA99", function: "", net: "J1-12", note: "", },
  ]
  let errs = check_pinout(drift, map)
  assert_eq(errs.length(), 1)
  assert_true(errs[0].contains("名面漂移"))
  let outside : Array[PinRow] = [
    { pin: 64, name: "PA04", function: "", net: "J1-08", note: "", },
  ]
  assert_eq(check_pinout(outside, map).length(), 1)
}
