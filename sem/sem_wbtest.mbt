// sem 白盒罐: 成员切割边缘形+发射确定性+mini 面端到端(装配→BGP→
// 重连红)。金样本面走黑盒(sem_test.mbt)。

///|
test "component_of_member: 末 '-' 前缀/畸形 None" {
  assert_eq(component_of_member("U1-6"), Some("U1"))
  assert_eq(component_of_member("J3-A1B12"), Some("J3"))
  assert_eq(component_of_member("FB3-2"), Some("FB3"))
  assert_eq(component_of_member("A-B-C"), Some("A-B"))
  assert_eq(component_of_member("nopin"), None)
  assert_eq(component_of_member("-lead"), None)
}

///|
test "emit_turtle: 同料两跑恒等(确定性)+形抽查(前缀对齐 packs ex:)" {
  let text = "(\n3V3\nU1-6 Passive\nR5-2 Passive\n)\n(\nGND\nU1-13 Passive\n)\n"
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail("mini 解析红: \{msg}")
  }
  let a = emit_turtle(blocks)
  let b = emit_turtle(blocks)
  assert_eq(a, b)
  assert_true(a.contains("@prefix ex: <http://edafab.example/#> ."))
  assert_true(a.contains("ex:U1 rdf:type ex:Component ."))
  assert_true(a.contains("ex:U1 ex:hasPin ex:U1-6 ."))
  assert_true(a.contains("ex:U1-6 ex:inNet ex:3V3 ."))
  assert_true(a.contains("ex:3V3 rdf:type ex:Net ."))
  assert_true(a.contains("ex:R5-2 ex:inNet ex:3V3 ."))
}

///|
test "build_dataset+帮手: mini 面端到端(装配→BGP 四帮手→重连红)" {
  let text = "(\n3V3\nU1-6 Passive\n)\n(\nGND\nU1-6 Passive\nU1-13 Passive\n)\n"
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail("mini 解析红: \{msg}")
  }
  let ds = build_dataset(blocks)
  assert_eq(distinct_nets(ds).length(), 2)
  assert_eq(components(ds).length(), 1)
  let rc = reconnect_pairs(ds)
  assert_eq(rc.length(), 1)
  match rc[0] {
    (pin, n1, n2) => {
      assert_eq(pin, "U1-6")
      assert_true((n1 == "3V3" && n2 == "GND") || (n1 == "GND" && n2 == "3V3"))
    }
  }
  let mbn = members_by_net(ds)
  match mbn.get("GND") {
    Some(m) => {
      assert_eq(m.length(), 2)
      assert_eq(m[0], "U1-13")
      assert_eq(m[1], "U1-6")
    }
    None => fail("GND 缺席红")
  }
  assert_eq(single_member_nets(ds).length(), 1)
}
