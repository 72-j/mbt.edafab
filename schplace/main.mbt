///|
/// schplace —— 摆位执行循环（moonspace 解空间形）：placement_space.toml
/// 合同=数据面真源；typed/ 为 moonx 再生产物（禁手写，REGEN≡DISK）。
/// p1 立卷面：合同装载门绿+typed 三件+版本账；runner 装配候 p3/p4。
///|
/// schplace 命令面: plan <现态.csv>(p2)/run|trace(p4 候)——判词 stderr,
/// 产物 stdout(宪法形)。合同: placement_space.toml(moonspace 2.0,
/// space_version=1.1); 再生: cwd=schplace && moonx thy1016/space。
fn main {
  // moonrun argv 形: argv[0]=wasm 路径——剥首参交分派(主树薄启动器同款)
  let args : Array[String] = []
  let argv = @env.args()
  for i in 1..<argv.length() {
    args.push(argv[i])
  }
  if args.length() >= 2 && args[0] == "plan" {
    let code = run_plan(args[1])
    if code != 0 {
      abort("")
    }
    return
  }
  if args.length() > 0 && args[0] == "--version" {
    println("schplace 0.1 (p2: 计划器)")
    return
  }
  println("usage: moon run schplace -- plan <placement_state.csv>")
  println("contract: placement_space.toml (space_version=1.1)")
}

///|
/// plan 命令体: 读现态 CSV→规则计划→JSON 产物(stdout)+判词(stderr)。
fn run_plan(path : String) -> Int {
  let text = try {
    @fs.read_file_to_string(path)
  } catch {
    _err => {
      eprintln("schplace plan: 读现态失败 \{path}")
      return 2
    }
  }
  let parts = match @plan.parse_state(text) {
    Ok(parts) => parts
    Err(msg) => {
      eprintln("schplace plan: 现态解析红: \{msg}")
      return 1
    }
  }
  let rep = match @plan.plan(parts) {
    Ok(rep) => rep
    Err(msg) => {
      eprintln("schplace plan: 计划红: \{msg}")
      return 1
    }
  }
  println(@plan.emit_plan_json(rep))
  let verdict = if rep.conflicts == 0 { "PASS" } else { "FAIL" }
  eprintln("SCHPLACE-PLAN: \{verdict} parts=\{rep.parts_total} batches=\{rep.batches.length()} conflicts=\{rep.conflicts}")
  if rep.conflicts == 0 {
    0
  } else {
    1
  }
}
