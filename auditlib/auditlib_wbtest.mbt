// auditlib 白盒罐: 解析绿红/四查绿红四形/netdiff/转义/针位端剥零。

///|
/// 子串判(wbtest 本地小刀——不依赖 String API 面)。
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
test "parse_protel2_green" {
  // 器件块含括号噪声(60dB@(120Hz) 形)+网名独占行+成员行尾随列不收
  let text = "PROTEL NETLIST 2.0\n[\nDESIGNATOR\nU2\nDESCRIPTION\n60dB@(120Hz)\n]\n(\nGND \nU2-1 AMS1117-3.3-GND Passive \nU1-6 HPM5361-VSS Passive \n)\n(\nJ2-04 \nU1-28 HPM5361-PY00 Passive \nJ2-4 KH-4 Passive \n)\n"
  let blocks = parse_protel2(text).unwrap()
  assert_eq(blocks.length(), 2)
  assert_eq(blocks[0].name, "GND")
  assert_eq(blocks[0].members.length(), 2)
  assert_eq(blocks[0].members[0], "U2-1")
  assert_eq(blocks[0].members[1], "U1-6")
  assert_eq(blocks[1].name, "J2-04")
  assert_eq(blocks[1].members[1], "J2-4")
}

///|
test "parse_protel2_inline_open_green" {
  // "( 网名" 同行形也收(此罐网名行在括号行内)
  let text = "( 3V3 \nU1-7 HPM-VPMC Passive \n)\n"
  let blocks = parse_protel2(text).unwrap()
  assert_eq(blocks.length(), 1)
  assert_eq(blocks[0].name, "3V3")
  assert_eq(blocks[0].members.length(), 1)
}

///|
test "parse_protel2_red_unclosed" {
  let text = "(\nGND\nU1-6 HPM-VSS Passive \n"
  assert_true(parse_protel2(text) is Err(__))
}

///|
test "parse_protel2_red_nested" {
  let text = "(\nGND\n(\n3V3\n)\n)\n"
  assert_true(parse_protel2(text) is Err(__))
}

///|
test "audit_green_mini" {
  // 期望 2 网; 实 3 网(WAKEUP 白名单单成员); 针位网双端齐
  let blocks : Array[NetBlock] = [
    { name: "GND", members: ["U2-1", "U1-6", "U1-13"], },
    { name: "J2-04", members: ["U1-28", "J2-4"], },
    { name: "WAKEUP", members: ["U1-18"], },
  ]
  let expect : Array[(String, Array[Int32])] = [
    ("GND", [6, 13]),
    ("J2-04", [28]),
  ]
  let rep = audit_netlist(blocks, expect)
  assert_eq(rep.errors.length(), 0)
  assert_eq(rep.nets_total, 3)
  assert_eq(rep.exp_total, 2)
  assert_eq(rep.extra, 1)
  assert_eq(rep.singles, 1)
}

///|
test "audit_red_missing_net" {
  // 期望网缺席红+④查单成员红(3V3 不在白名单)——两红
  let blocks : Array[NetBlock] = [{ name: "3V3", members: ["U1-7"], }]
  let expect : Array[(String, Array[Int32])] = [("GND", [6])]
  let rep = audit_netlist(blocks, expect)
  assert_eq(rep.errors.length(), 2)
  assert_true(has_sub(rep.errors[0], "期望网缺席红: GND"))
  assert_true(has_sub(rep.errors[1], "白名单外单成员网红: 3V3"))
}

///|
test "audit_red_member_missing_and_extra" {
  let blocks : Array[NetBlock] = [{ name: "GND", members: ["U1-6", "U1-99"], }]
  let expect : Array[(String, Array[Int32])] = [("GND", [6, 13])]
  let rep = audit_netlist(blocks, expect)
  assert_eq(rep.errors.length(), 2)
  assert_true(has_sub(rep.errors[0], "U1 脚缺席红: GND 缺 U1-13"))
  assert_true(has_sub(rep.errors[1], "U1 脚多余红: GND 多 U1-99"))
}

///|
test "audit_red_double_connect" {
  // U1-6 一脚两网=叠线病
  let blocks : Array[NetBlock] = [
    { name: "GND", members: ["U1-6"], },
    { name: "3V3", members: ["U1-6"], },
  ]
  let expect : Array[(String, Array[Int32])] = [("GND", [6]), ("3V3", [7])]
  let rep = audit_netlist(blocks, expect)
  let mut saw = false
  for e in rep.errors {
    if has_sub(e, "U1 脚重连红") {
      saw = true
    }
  }
  assert_true(saw)
}

///|
test "audit_red_3n_residue" {
  let blocks : Array[NetBlock] = [{ name: "$3N1", members: ["U1-6", "U1-13"], }]
  let expect : Array[(String, Array[Int32])] = []
  let rep = audit_netlist(blocks, expect)
  assert_true(has_sub(rep.errors[0], "自动散网残留红: $3N1"))
}

///|
test "audit_red_single_not_whitelisted" {
  // WAKEUP 在白名单=绿; 孤网单成员不在=红
  let blocks : Array[NetBlock] = [
    { name: "WAKEUP", members: ["U1-18"], },
    { name: "FOO", members: ["R9-1"], },
  ]
  let expect : Array[(String, Array[Int32])] = []
  let rep = audit_netlist(blocks, expect)
  assert_eq(rep.errors.length(), 1)
  assert_true(has_sub(rep.errors[0], "白名单外单成员网红: FOO"))
}

///|
test "audit_red_pin_merge_and_alias" {
  // 针位网缺排针端=未合并红; 异名针位形网=别名红; J2-04 单成员
  // (仅 U1 端)不在白名单=④查第三红
  let blocks : Array[NetBlock] = [
    { name: "J2-04", members: ["U1-28"], },
    { name: "J2-05", members: ["U1-29", "J2-5"], },
  ]
  let expect : Array[(String, Array[Int32])] = [("J2-04", [28])]
  let rep = audit_netlist(blocks, expect)
  assert_eq(rep.errors.length(), 3)
  assert_true(
    has_sub(rep.errors[0], "针位网未合并红: J2-04 缺排针端 J2-4"),
  )
  assert_true(has_sub(rep.errors[1], "针位网别名红: J2-05"))
  assert_true(has_sub(rep.errors[2], "白名单外单成员网红: J2-04"))
}

///|
test "header_token_strip_zero" {
  assert_eq(header_token("J2-04"), "J2-4")
  assert_eq(header_token("J1-09"), "J1-9")
  assert_eq(header_token("J1-22"), "J1-22")
  assert_eq(header_token("J2-10"), "J2-10")
}

///|
test "netdiff_identical" {
  let a : Array[NetBlock] = [{ name: "GND", members: ["U1-6"], }]
  let d = diff_netlists(a, a)
  assert_true(d.is_identical())
  assert_eq(
    emit_netdiff_json(d),
    "{\"added\":[],\"removed\":[],\"changed\":[]}",
  )
}

///|
test "netdiff_added_removed_changed" {
  let old_blocks : Array[NetBlock] = [
    { name: "GND", members: ["U1-6", "U1-13"], },
    { name: "OLD_NET", members: ["R9-1"], },
  ]
  let new_blocks : Array[NetBlock] = [
    { name: "GND", members: ["U1-6", "U1-13", "R9-2"], },
    { name: "NEW_NET", members: ["U1-42"], },
  ]
  let d = diff_netlists(old_blocks, new_blocks)
  assert_true(!d.is_identical())
  assert_eq(d.added, ["NEW_NET"])
  assert_eq(d.removed, ["OLD_NET"])
  assert_eq(d.changed.length(), 1)
  assert_eq(d.changed[0].net, "GND")
  assert_eq(d.changed[0].added, ["R9-2"])
  assert_eq(d.changed[0].removed.length(), 0)
}

///|
test "json_escape_quote_backslash" {
  assert_eq(json_escape("a\"b"), "a\\\"b")
  assert_eq(json_escape("a\\b"), "a\\\\b")
  assert_eq(json_escape("plain"), "plain")
}
