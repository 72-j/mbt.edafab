///|
/// 命令分派: edafab <plan|scaffold|audit> [args] —— 无参/未知命令
/// 打用法退出 2; plan 真实现, scaffold/audit 役 2 落码(占位退出 2)。
pub fn edafab_main(args : Array[String]) -> Int {
  if args.length() == 0 {
    eprintln("usage: edafab <plan|scaffold|audit> [args]")
    eprintln("  plan <pinplan.csv>              编译计划, JSON 产物->stdout, 判词->stderr")
    eprintln("  scaffold <name> [--pages ..]    .eprj3 骨架计划 (役 2)")
    eprintln("  audit <netlist> --pinplan <csv>  网表四查 (役 2)")
    return 2
  }
  match args[0] {
    "plan" => {
      if args.length() < 2 {
        eprintln("plan: 缺 <pinplan.csv> 参数")
        return 2
      }
      run_plan(args[1])
    }
    "scaffold" => {
      eprintln("scaffold: 役 2 落码(占位)")
      2
    }
    "audit" => {
      eprintln("audit: 役 2 落码(占位)")
      2
    }
    cmd => {
      eprintln("edafab: 未知命令 \{cmd}")
      2
    }
  }
}

///|
/// plan 命令体: 读 CSV -> 解析+完备查 -> 语义三查 -> 期望网络推导
/// -> JSON 产物(stdout) + EDAFAB-PLAN 判词(stderr)。
fn run_plan(path : String) -> Int {
  let text = try {
    @fs.read_file_to_string(path)
  } catch {
    _err => {
      eprintln("plan: 读文件失败 \{path}")
      return 2
    }
  }
  let rows = match @planlib.parse_pinplan(text) {
    Ok(rows) => rows
    Err(msg) => {
      eprintln("plan: 解析红: \{msg}")
      return 1
    }
  }
  let errs : Array[String] = []
  match @planlib.check_complete(rows, 64) {
    Some(msg) => errs.push(msg)
    None => ()
  }
  let sem_errs = @planlib.check_semantics(rows)
  for e in sem_errs {
    errs.push(e)
  }
  let nets = @planlib.derive_expect_nets(rows)
  for e in @planlib.check_expect_nets(nets) {
    errs.push(e)
  }
  let total = errs.length()
  if total > 0 {
    for e in errs {
      eprintln("EDAFAB-PLAN-ERR: \{e}")
    }
  }
  println(@planlib.emit_plan_json(rows, nets))
  let sem_ok = rows.length() - sem_errs.length()
  let verdict = if total == 0 { "PASS" } else { "FAIL" }
  eprintln("EDAFAB-PLAN: \{verdict} rev=A rows=\{rows.length()} nets=\{nets.count()} sem=\{sem_ok}/\{rows.length()} errors=\{total}")
  if total == 0 {
    0
  } else {
    1
  }
}
