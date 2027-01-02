// a5 spawn 缝——easyeda CLI 真身 invoke 层(2027-01-02 p5e 步 1 勘定
// 读数: spawn/fs/目录遍历三点全通, moonrun-wasm/native 双 target 皆
// 绿, native-only 分件预判撤销——真身缝双 target 同形, 零 extern "C",
// moonrun 宿主进程面 strings 实证)。通道面=skill 钉面(d1 勘定卷):
// `invoke --session <id> --code "..."` / `--args JSON --code-file <f>`;
// 应答=JSON 信封先验顶层 ok(a1 parse_envelope 接线)。罐面=假信封
// 回放(稳命令, 零真客户端——单实例律: 真会话候借, 机器不代开)。

///|
/// invoke 命令组装面(纯函数——决策面/执行面分离, 组装半边白盒罐
/// 逐字符对账, 执行半边黑盒 async 罐假信封回放)。
pub(all) struct InvokePlan {
  prog : String
  args : Array[String]
}

///|
/// session list——会话枚举(单实例律对接面: 一编辑窗=一 session,
/// 用讫 close——skill 298 行形)。
pub fn plan_session_list(prog : String) -> InvokePlan {
  { prog, args: ["session", "list"], }
}

///|
/// invoke --code——JS 内联主通道(skill 299 行形)。
pub fn plan_invoke_code(
  prog : String,
  session_id : String,
  code : String,
) -> InvokePlan {
  { prog, args: ["invoke", "--session", session_id, "--code", code], }
}

///|
/// invoke --args --code-file——JS 文件+参数面(skill 666-668 行形)。
pub fn plan_invoke_file(
  prog : String,
  session_id : String,
  args_json : String,
  code_file : String,
) -> InvokePlan {
  {
    prog,
    args: [
      "invoke", "--session", session_id, "--args", args_json, "--code-file", code_file,
    ],
  }
}

///|
/// 执行器——spawn 收 stdout/stderr/exit code, 信封先验接线(a1)。
/// 判词面: exit 非 0=Err(带 stderr); stdout 非信封=Err(违章+原文摘,
/// 如实显形不冒充)。信封内 ok 真值面(FailEnv=业务不收)透传消费面
/// ——判词二值不在本层猜。超时参(timeout_ms)=a6 门面留位
/// (Cmd::output 自带, 勘定卷裁定读数 5)。
pub async fn execute(plan : InvokePlan) -> Result[Envelope, String] {
  let cmd : @shell.Cmd = @shell.Cmd::Cmd(plan.prog, plan.args)
  let out = cmd.output()
  let code = out.exit_code()
  if code != 0 {
    return Err("CLI exit=\{code}: \{out.stderr()}")
  }
  let stdout_s = out.stdout()
  match parse_envelope(stdout_s) {
    Ok(env) => Ok(env)
    Err(msg) =>
      match head_for_evidence(stdout_s, 120) {
        head => Err("信封违章: \{msg}(stdout 摘: \{head})")
      }
  }
}

///|
/// 证据摘(信封违章时带原文头——防杜撰, 如实显形; 限长防洪流,
/// 仪器不自鸣律同源)。顶层 fn 不写 pub=包内私有(priv 仅 struct/field,
/// [3005] 实证)。
fn head_for_evidence(s : String, n : Int32) -> String {
  if s.length() <= n {
    return s
  }
  s[0:n].to_owned()
}
