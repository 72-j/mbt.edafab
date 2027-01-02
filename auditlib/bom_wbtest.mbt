// bom 白盒罐: 门三读数(yes 过滤/no 跳/违章红)+CSV 形/转义。

///|
test "bom: 门三读数——yes 过滤/no 跳/违章红" {
  let rs = match
    parse_devices_records(
      "[\nDESIGNATOR\nU2\nPARTTYPE\nAMS1117-3.3\nAdd into BOM\nyes\n]\n[\nDESIGNATOR\nTP1\nPARTTYPE\n测试点\nAdd into BOM\nno\n]\n",
    ) {
    Ok(r) => r
    Err(m) => fail("\{m}")
  }
  match bom_gate(rs) {
    Ok(rows) => {
      assert_eq(rows.length(), 1)
      assert_eq(rows[0].designator, "U2")
      assert_eq(rows[0].value, "AMS1117-3.3")
      assert_eq(rows[0].quantity, 1)
    }
    Err(m) => fail("应过滤: \{m}")
  }
  // 违章: bom=「y」(手改破门面)
  let bad = match
    parse_devices_records("[\nDESIGNATOR\nR1\nAdd into BOM\ny\n]\n") {
    Ok(r) => r
    Err(m) => fail("\{m}")
  }
  match bom_gate(bad) {
    Err(m) => assert_true(m.contains("BOM 值违章") && m.contains("R1"))
    Ok(_) => fail("违章应红")
  }
}

///|
test "bom: CSV 形/转义垫背/quantity 恒" {
  let rs = match
    parse_devices_records(
      "[\nDESIGNATOR\nU2\nPARTTYPE\nAMS1117-3.3\nFOOTPRINT\nSOT-223\nAdd into BOM\nyes\n]\n[\nDESIGNATOR\nC1\nPARTTYPE\n值,含逗号\nAdd into BOM\nyes\n]\n",
    ) {
    Ok(r) => r
    Err(m) => fail("\{m}")
  }
  match bom_gate(rs) {
    Ok(rows) => {
      let csv = emit_bom_csv(rows)
      assert_true(csv.contains("designator,value,footprint,quantity"))
      assert_true(csv.contains("U2,AMS1117-3.3,SOT-223,1"))
      // 含逗号值=引号包
      assert_true(csv.contains("\"值,含逗号\""))
    }
    Err(m) => fail("\{m}")
  }
}
