// invoke 黑盒罐: 假信封回放(spawn→stdout→parse_envelope 全链)——
// 稳命令零真客户端(单实例律: 真会话候借, 机器不代开)。async test
// 授权=moon.pkg for "test" 面(白盒罐不带 async——AGENTS 钉面)。

///|
async test "invoke: 假信封回放全链(spawn→stdout→信封 OkEnv)" {
  let plan : @easyeda.InvokePlan = {
    prog: "sh",
    args: ["-c", "printf '%s' '{\"ok\":true,\"v\":1}'"],
  }
  match @easyeda.execute(plan) {
    Ok(env) =>
      match env {
        @easyeda.OkEnv(_) => ()
        @easyeda.FailEnv(_) => fail("ok:true 假信封应 OkEnv")
      }
    Err(msg) => fail("应信封讫: \{msg}")
  }
}

///|
async test "invoke: exit 非 0=Err 带 stderr 摘" {
  let plan : @easyeda.InvokePlan = {
    prog: "sh",
    args: ["-c", "echo boom-evidence >&2; exit 2"],
  }
  match @easyeda.execute(plan) {
    Err(msg) => {
      assert_true(msg.contains("exit=2"))
      assert_true(msg.contains("boom-evidence"))
    }
    Ok(_) => fail("应 Err")
  }
}

///|
async test "invoke: stdout 非信封=Err 违章+原文摘" {
  let plan : @easyeda.InvokePlan = { prog: "echo", args: ["not-json"], }
  match @easyeda.execute(plan) {
    Err(msg) => {
      assert_true(msg.contains("信封违章"))
      assert_true(msg.contains("not-json"))
    }
    Ok(_) => fail("应 Err")
  }
}
