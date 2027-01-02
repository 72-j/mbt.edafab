// invoke 白盒罐: 命令组装三面逐字符对账(skill 钉面 299/666 行形)。

///|
test "invoke: 组装三面对账——session list/--code/--code-file" {
  let p1 = plan_session_list("easyeda-pro")
  assert_eq(p1.prog, "easyeda-pro")
  assert_eq(p1.args, ["session", "list"])
  let p2 = plan_invoke_code("easyeda-pro", "s1", "return 1")
  assert_eq(p2.args, ["invoke", "--session", "s1", "--code", "return 1"])
  let p3 = plan_invoke_file("lceda-pro", "s2", "{\"k\":\"v\"}", "tmp/op.js")
  assert_eq(p3.args, [
    "invoke", "--session", "s2", "--args", "{\"k\":\"v\"}", "--code-file", "tmp/op.js",
  ])
}
