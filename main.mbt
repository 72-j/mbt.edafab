///|
/// edafab —— 薄启动器(air 形): argv[1:] 交 command 库解析分派;
/// 成功自然退 0, 非零码经可移植 exit 出进程。
fn main {
  let argv = @env.args()
  let args : Array[String] = []
  for i in 1..<argv.length() {
    args.push(argv[i])
  }
  let code = @command.edafab_main(args)
  if code != 0 {
    @sys.exit(code)
  }
}
