// devices 白盒罐: 交替制解析五读数(守恒/字段面/空值形/未知键忽略/
// 违章红脸×4)——金样本黑盒罐另件(devices_test.mbt)。

///|
test "devices: 交替制解析守恒+字段面(含空值形)" {
  let text = "PROTEL NETLIST 2.0\n[\nDESIGNATOR\nU2\nFOOTPRINT\nSOT-223-3_X\nPARTTYPE\nAMS1117-3.3\nDESCRIPTION\n输出极性:正极;60dB@(120Hz)\nComponent Kind\nStandard\nAdd into BOM\nyes\nDevice\nAMS1117-3.3\nPCB Layer\nDefault\nSymbol\nAMS1117-3.3_C2891839\nDesignator\nU2\nChannel ID\n\nGroup ID\n\nReuse Block\n\n]\n(\n$1N\nU2-3 R1-1\n)\n"
  match parse_devices_records(text) {
    Ok(rs) => {
      assert_eq(rs.length(), 1)
      assert_eq(rs[0].designator, "U2")
      assert_eq(rs[0].value, "AMS1117-3.3")
      assert_eq(rs[0].footprint, "SOT-223-3_X")
      // DESCRIPTION 括号噪声免疫: 整行值收, 不咬块界
      assert_eq(rs[0].description, "输出极性:正极;60dB@(120Hz)")
      assert_eq(rs[0].symbol, "AMS1117-3.3_C2891839")
      assert_eq(rs[0].kind, "Standard")
      assert_eq(rs[0].bom, "yes")
    }
    Err(m) => fail("应收: \{m}")
  }
}

///|
test "devices: DESIGNATOR 缺席红+重复红+嵌套红+未闭合红" {
  // 缺 DESIGNATOR
  let t1 = "[\nFOOTPRINT\nX\n]\n"
  match parse_devices_records(t1) {
    Err(m) => assert_true(m.contains("缺 DESIGNATOR"))
    Ok(_) => fail("应红")
  }
  // 重复
  let t2 = "[\nDESIGNATOR\nU2\n]\n[\nDESIGNATOR\nU2\n]\n"
  match parse_devices_records(t2) {
    Err(m) => assert_true(m.contains("重复"))
    Ok(_) => fail("应红")
  }
  // 嵌套
  let t3 = "[\nDESIGNATOR\nU2\n[\nDESIGNATOR\nU9\n]\n"
  match parse_devices_records(t3) {
    Err(m) => assert_true(m.contains("嵌套"))
    Ok(_) => fail("应红")
  }
  // 未闭合
  let t4 = "[\nDESIGNATOR\nU2\n"
  match parse_devices_records(t4) {
    Err(m) => assert_true(m.contains("未闭合"))
    Ok(_) => fail("应红")
  }
}

///|
test "devices: 键位空行/块尾标记容差跳+未知键忽略" {
  // 方言容差: 键位空气行=分隔噪声(金样本 79 行形), 跳过收齐
  let t1 = "[\nDESIGNATOR\nU2\n\nFOOTPRINT\nX\n\n*\n]\n"
  match parse_devices_records(t1) {
    Ok(rs) => {
      assert_eq(rs.length(), 1)
      assert_eq(rs[0].designator, "U2")
      assert_eq(rs[0].footprint, "X")
    }
    Err(m) => fail("容差应收: \{m}")
  }
  // 未知键(PCB Layer/Convert to PCB/Channel ID 族)忽略恒可读
  let t2 = "[\nDESIGNATOR\nU3\nConvert to PCB\nyes\nPCB Layer\nDefault\n]\n"
  match parse_devices_records(t2) {
    Ok(rs) => {
      assert_eq(rs.length(), 1)
      assert_eq(rs[0].designator, "U3")
      assert_eq(rs[0].footprint, "")
      assert_eq(rs[0].value, "")
    }
    Err(m) => fail("应收: \{m}")
  }
}

///|
test "devices: 发射面——空值键缺省+page 联接+转义垫背" {
  let recs = match
    parse_devices_records(
      "[\nDESIGNATOR\nU2\nPARTTYPE\nAMS1117-3.3\n]\n[\nDESIGNATOR\nU9\nFOOTPRINT\nX\"Y\\Z\n]\n",
    ) {
    Ok(rs) => rs
    Err(m) => fail("应收: \{m}")
  }
  let pages : Map[String, String] = Map([("U2", "01-power")])
  let toml = emit_devices_toml(recs, pages)
  // 有值键发射
  assert_true(toml.contains("designator = \"U2\""))
  assert_true(toml.contains("value = \"AMS1117-3.3\""))
  assert_true(toml.contains("page = \"01-power\""))
  // 空值键缺省(U2 无 FOOTPRINT 键)
  assert_true(!toml.contains("footprint = \"\""))
  // 联接缺项=page 键缺省(U9)
  assert_true(!toml.contains("U9") || !toml.contains("page = \"\""))
  // TOML 转义垫背(引号/反斜杠)
  assert_true(toml.contains("X\\\"Y\\\\Z"))
}
