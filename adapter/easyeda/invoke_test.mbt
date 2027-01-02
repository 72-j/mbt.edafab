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

///|
async test "invoke: e2e 缝合——组装行×假 CLI 守门×信封回(a6)" {
  let script =
    #|#!/bin/sh
    #|if [ "$1" = "invoke" ] && [ "$2" = "--session" ] && [ "$4" = "--code" ]; then
    #|  printf '{"ok":true,"session":"%s"}' "$3"
    #|else
    #|  echo usage-error >&2
    #|  exit 3
    #|fi
  @fs.write_file("/tmp/edafab-fake-cli.sh", script)
  let assembled = @easyeda.plan_invoke_code(
    "easyeda-pro", "sess-42", "return 1",
  )
  let args : Array[String] = ["/tmp/edafab-fake-cli.sh"]
  for a in assembled.args {
    args.push(a)
  }
  let plan : @easyeda.InvokePlan = { prog: "sh", args, }
  match @easyeda.execute(plan) {
    Ok(env) =>
      match env {
        @easyeda.OkEnv(json) =>
          match json {
            Object(m) =>
              match m.get("session") {
                Some(String(s)) => assert_eq(s, "sess-42")
                _ =>
                  fail(
                    "信封 session 键缺席——--session 值未传到位",
                  )
              }
            _ => fail("信封应对象面")
          }
        @easyeda.FailEnv(_) => fail("假 CLI 应回 ok:true")
      }
    Err(msg) => fail("e2e 缝合应讫: \{msg}")
  }
}

///|
async test "invoke: 版本闸闭环——--help header→Version→cli_supported(a6)" {
  let script =
    #|#!/bin/sh
    #|printf 'EasyEDA Pro 4.1.91.abcdef01\nusage: easyeda-pro <cmd>\n'
  @fs.write_file("/tmp/edafab-fake-cli-help.sh", script)
  let base = @easyeda.plan_help("easyeda-pro")
  let args : Array[String] = ["/tmp/edafab-fake-cli-help.sh"]
  for a in base.args {
    args.push(a)
  }
  let plan : @easyeda.InvokePlan = { prog: "sh", args, }
  match @easyeda.execute_help(plan) {
    Ok(Some(v)) => {
      assert_eq(v.major, 4)
      assert_eq(v.minor, 1)
      assert_eq(v.patch, 91)
      assert_true(@easyeda.cli_supported("4.1.91"))
      match @easyeda.method_available("4.1.91", "SCH_SourcePin.getGeometry") {
        Ok(true) => ()
        _ => fail("4.1.91 应过 getGeometry 地板")
      }
    }
    Ok(None) => fail("header 有版本段应抽")
    Err(msg) => fail("应讫: \{msg}")
  }
}
