// version 白盒罐: 版本闸三面(parse_version 形违章/at_least 全序/
// cli_supported 地板)+能力表(method_available 表缺=候证 Err 不冒充)
// +--help header 抽取(a6 接线面)。a4 罐面缺口(a4 役罐计数未覆盖
// version 面)a6 收官补——如实记账。

///|
test "version: parse_version 形违章四读数" {
  match parse_version("4.1.91") {
    Some(v) => {
      assert_eq(v.major, 4)
      assert_eq(v.minor, 1)
      assert_eq(v.patch, 91)
    }
    None => fail("应解")
  }
  assert_true(parse_version("4.1") is None)
  assert_true(parse_version("4.1.x") is None)
  assert_true(parse_version("a.b.c") is None)
}

///|
test "version: at_least 全序+cli_supported 地板(4.1.70)" {
  let floor = match parse_version("4.1.70") {
    Some(v) => v
    None => fail("应解")
  }
  let lo = match parse_version("4.1.69") {
    Some(v) => v
    None => fail("应解")
  }
  let hi = match parse_version("4.2.0") {
    Some(v) => v
    None => fail("应解")
  }
  let same = match parse_version("4.1.70") {
    Some(v) => v
    None => fail("应解")
  }
  assert_true(!lo.at_least(floor))
  assert_true(same.at_least(floor))
  assert_true(hi.at_least(floor))
  assert_true(cli_supported("4.1.70"))
  assert_true(cli_supported("5.0.1"))
  assert_true(!cli_supported("4.1.69"))
  assert_true(!cli_supported("bad"))
}

///|
test "version: method_available 表缺=候证 Err 不冒充" {
  match method_available("4.1.91", "SCH_SourcePin.getGeometry") {
    Ok(true) => ()
    Ok(false) => fail("4.1.91 应过 getGeometry 地板")
    Err(m) => fail("应真: \{m}")
  }
  match method_available("4.1.90", "SCH_SourcePin.getGeometry") {
    Ok(false) => ()
    _ => fail("4.1.90 应红")
  }
  match method_available("4.1.91", "SCH_Nothing.foo") {
    Err(m) => assert_true(m.contains("候证"))
    _ => fail("表缺应 Err 候证")
  }
}

///|
test "version: --help header 抽取(a6 接线面, skill 207 行形)" {
  match parse_help_version("EasyEDA Pro 4.1.91.abcdef01\nusage lines") {
    Some(v) => {
      assert_eq(v.major, 4)
      assert_eq(v.minor, 1)
      assert_eq(v.patch, 91)
    }
    None => fail("应抽")
  }
  // 多空格剥头
  assert_true(parse_help_version("EasyEDA Pro   4.1.70.abc") is Some(_))
  // 前缀缺席=None(国内分布 LCEDA header=Tier-2 候证——不锚死就猜)
  assert_true(parse_help_version("LCEDA Pro 4.1.91.x") is None)
  // 版本段形违章(buildid 断面/段数不足)
  assert_true(parse_help_version("EasyEDA Pro 4.1.abc") is None)
  assert_true(parse_help_version("EasyEDA Pro 4.1") is None)
}
