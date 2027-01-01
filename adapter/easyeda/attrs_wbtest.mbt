///|
test "attrs: 路由五变体+properties 边界双保险" {
  let foot : ComponentAttr = Reserved(
    Foot("SOT-223-3_L6.5-W3.4-P2.30-LS7.0-BR"),
  )
  let bom : ComponentAttr = Custom("Add into BOM", "yes")
  match attr_route(foot) {
    ViaUpdateAttribute => ()
    _ => fail("Foot 应 updateAttribute 面")
  }
  match attr_route(bom) {
    ViaProperties => ()
    _ => fail("Custom 应 properties 面")
  }
  let props = properties_of([foot, bom])
  match props {
    Ok(p) => {
      assert_eq(p.length(), 1)
      assert_eq(p[0].0, "Add into BOM")
      assert_eq(p[0].1, "yes")
    }
    Err(_) => fail("不应拒")
  }
  match properties_of([Reserved(Sym("AMS1117-3.3"))]) {
    Ok(p) => assert_eq(p.length(), 0)
    Err(_) => fail("Reserved 变体应类型安全跳过")
  }
  match properties_of([Custom("Footprint", "x")]) {
    Err(m) => assert_true(m.contains("撞保留名"))
    Ok(_) => fail("Custom 撞保留名应拒")
  }
  let res = reserved_of([foot, bom])
  assert_eq(res.length(), 1)
  assert_eq(res[0].0, "Footprint")
  assert_eq(res[0].1, "SOT-223-3_L6.5-W3.4-P2.30-LS7.0-BR")
}

///|
test "attrs: 防呆构造拒保留键真名" {
  match custom_attr("Footprint", "x") {
    Err(m) => assert_true(m.contains("保留键"))
    Ok(_) => fail("应拒")
  }
  match custom_attr("Unique ID", "guid-1") {
    Err(_) => ()
    Ok(_) => fail("应拒")
  }
  match custom_attr("Add into BOM", "yes") {
    Ok(Custom(k, v)) => {
      assert_eq(k, "Add into BOM")
      assert_eq(v, "yes")
    }
    Ok(Reserved(_)) => fail("custom_attr 不产 Reserved")
    Err(_) => fail("应收")
  }
}

///|
test "attrs: 保留键真名面(Unique ID 带空格)" {
  let r : ReservedAttr = Uid("guid-1")
  assert_eq(r.key(), "Unique ID")
  assert_eq(r.value(), "guid-1")
  let d : ReservedAttr = Dev("AMS1117-3.3")
  assert_eq(d.key(), "Device")
  let s : ReservedAttr = Sym("AMS1117-Symbol")
  assert_eq(s.key(), "Symbol")
}
