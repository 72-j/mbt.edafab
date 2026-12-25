///|
/// rules suggest 薄启动器(根包同款): argv[1:] 交 suggest 主面,
/// 本件只管进程出口。
fn main {
  let argv = @env.args()
  let args : Array[String] = []
  for i in 1..<argv.length() {
    args.push(argv[i])
  }
  let code = suggest_main(args)
  if code != 0 {
    @sys.exit(code)
  }
}
