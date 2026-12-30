///|
test "envelope: ok 先验四形" {
  match parse_envelope("{\"ok\":true,\"result\":1}") {
    Ok(OkEnv(_)) => ()
    _ => fail("应 Ok")
  }
  match
    parse_envelope("{\"ok\":false,\"error\":{\"code\":\"PARAM_INVALID\"}}") {
    Ok(FailEnv(_)) => ()
    _ => fail("应 Fail")
  }
  match parse_envelope("not json at all") {
    Err(_) => ()
    Ok(_) => fail("坏 JSON 应 Err")
  }
  match parse_envelope("[1,2]") {
    Err(m) => assert_true(m.contains("对象"))
    Ok(_) => fail("非对象应 Err")
  }
}

///|
test "envelope: 缺 ok/非布尔=Err 证据面" {
  match parse_envelope("{\"result\":1}") {
    Err(m) => assert_true(m.contains("缺 ok"))
    Ok(_) => fail("缺 ok 应 Err")
  }
  match parse_envelope("{\"ok\":\"yes\"}") {
    Err(m) => assert_true(m.contains("非布尔"))
    Ok(_) => fail("非布尔应 Err")
  }
  match parse_envelope("{\"ok\":null}") {
    Err(_) => ()
    Ok(_) => fail("null ok 应 Err")
  }
}

///|
test "envelope: 双跑确定性" {
  let a = parse_envelope("{\"ok\":true,\"data\":{\"x\":1}}")
  let b = parse_envelope("{\"ok\":true,\"data\":{\"x\":1}}")
  match (a, b) {
    (Ok(OkEnv(_)), Ok(OkEnv(_))) => ()
    _ => fail("双跑应同判")
  }
  match a {
    Ok(OkEnv(env)) =>
      // 取用面=Json 变体直配(勿杜撰键名; 此处验信封本体可达)
      match env {
        Object(m) => assert_true(m.get("ok") is Some(True))
        _ => fail("信封应对象")
      }
    _ => fail("应 Ok")
  }
}
