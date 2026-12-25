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
    // --suggest <path>(planner v2 布点面, 可选; 缺席=v1 规则表 fallback)
    let mut suggest = ""
    let mut i = 2
    while i + 1 < args.length() {
      if args[i] == "--suggest" {
        suggest = args[i + 1]
      }
      i = i + 2
    }
    let code = run_plan(args[1], suggest)
    if code != 0 {
      abort("")
    }
    return
  }
  if args.length() >= 2 && args[0] == "trace" {
    let code = run_trace(args[1])
    if code != 0 {
      abort("")
    }
    return
  }
  if args.length() >= 2 && args[0] == "pageplan" {
    // p-v3 页内布局引擎(拍板 2026-12-25: 方案甲四层确定性+三区试点):
    // --pagespec <toml>(必需) --suggest <json>(必需) --sizes <toml>(可选)
    let mut suggest = ""
    let mut pagespec = ""
    let mut sizes = ""
    let mut i = 2
    while i + 1 < args.length() {
      if args[i] == "--suggest" {
        suggest = args[i + 1]
      } else if args[i] == "--pagespec" {
        pagespec = args[i + 1]
      } else if args[i] == "--sizes" {
        sizes = args[i + 1]
      }
      i = i + 2
    }
    let code = run_pageplan(args[1], suggest, pagespec, sizes)
    if code != 0 {
      abort("")
    }
    return
  }
  if args.length() > 0 && args[0] == "--version" {
    println("schplace 0.1 (p4: 装配+回放砧台)")
    return
  }
  println(
    "usage: moon run schplace -- plan <state.csv> [--suggest <report.json>] | pageplan <state.csv> --pagespec <toml> --suggest <json> [--sizes <toml>] | trace <state.csv>",
  )
  println("contract: placement_space.toml (space_version=1.1)")
}

///|
/// pageplan 命令体(p-v3): 现态 CSV+布点 JSON+pagespec/sizes TOML→
/// 页内四层布局→JSON v3 产物(stdout)+判词锚(stderr)。verdict FAIL=
/// exit 1(执行面比 advisory 更严, 同 plan_with_suggest 红计律)。
fn run_pageplan(
  path : String,
  suggest : String,
  pagespec : String,
  sizes : String,
) -> Int32 {
  let text = @fs.read_file_to_string(path) catch {
    _err => {
      eprintln("schplace pageplan: 读现态失败 \{path}")
      return 2
    }
  }
  let parts = match @plan.parse_state(text) {
    Ok(parts) => parts
    Err(msg) => {
      eprintln("schplace pageplan: 现态解析红: \{msg}")
      return 1
    }
  }
  if suggest == "" || pagespec == "" {
    eprintln(
      "schplace pageplan: 用法: pageplan <state.csv> --pagespec <toml> --suggest <json> [--sizes <toml>]",
    )
    return 2
  }
  let stext = @fs.read_file_to_string(suggest) catch {
    _err => {
      eprintln("schplace pageplan: 读布点失败 \{suggest}")
      return 2
    }
  }
  let sp = match @plan.parse_suggest(stext) {
    Ok(sp) => sp
    Err(msg) => {
      eprintln("schplace pageplan: 布点解析红: \{msg}")
      return 1
    }
  }
  let ptext = @fs.read_file_to_string(pagespec) catch {
    _err => {
      eprintln("schplace pageplan: 读 pagespec 失败 \{pagespec}")
      return 2
    }
  }
  let spec = match @plan.parse_pagespec(ptext) {
    Ok(spec) => spec
    Err(msg) => {
      eprintln("schplace pageplan: pagespec 装载红: \{msg}")
      return 1
    }
  }
  let mut size_rows : Array[@plan.SizeRow] = []
  if sizes != "" {
    let sztext = @fs.read_file_to_string(sizes) catch {
      _err => {
        eprintln("schplace pageplan: 读 sizes 失败 \{sizes}")
        return 2
      }
    }
    match @plan.parse_sizes(sztext) {
      Ok(rows) => size_rows = rows
      Err(msg) => {
        eprintln("schplace pageplan: sizes 装载红: \{msg}")
        return 1
      }
    }
  }
  let plan = match @plan.plan_page(parts, sp, spec, size_rows) {
    Ok(plan) => plan
    Err(msg) => {
      eprintln("schplace pageplan: 布局红: \{msg}")
      return 1
    }
  }
  println(@plan.emit_page_plan_json(plan, spec))
  eprintln(@plan.emit_page_anchor(plan))
  if plan.conflicts == 0 {
    0
  } else {
    1
  }
}

///|
/// plan 命令体: 读现态 CSV→计划( suggest 给定=布点 v2/缺席=v1 规则表)
/// →JSON 产物(stdout)+判词(stderr)。
fn run_plan(path : String, suggest : String) -> Int32 {
  let text = @fs.read_file_to_string(path) catch {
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
  let rep = if suggest != "" {
    let stext = @fs.read_file_to_string(suggest) catch {
      _err => {
        eprintln("schplace plan: 读布点失败 \{suggest}")
        return 2
      }
    }
    let sp = match @plan.parse_suggest(stext) {
      Ok(sp) => sp
      Err(msg) => {
        eprintln("schplace plan: 布点解析红: \{msg}")
        return 1
      }
    }
    match @plan.plan_with_suggest(parts, sp) {
      Ok(rep) => rep
      Err(msg) => {
        eprintln("schplace plan: 计划红: \{msg}")
        return 1
      }
    }
  } else {
    match @plan.plan(parts) {
      Ok(rep) => rep
      Err(msg) => {
        eprintln("schplace plan: 计划红: \{msg}")
        return 1
      }
    }
  }
  println(@plan.emit_plan_json(rep))
  let verdict = if rep.conflicts == 0 { "PASS" } else { "FAIL" }
  eprintln(
    "SCHPLACE-PLAN: \{verdict} parts=\{rep.parts_total} batches=\{rep.batches.length()} conflicts=\{rep.conflicts}",
  )
  if rep.conflicts == 0 {
    0
  } else {
    1
  }
}

///|
/// trace 命令体: fixture 现态→计划→批表→stub 全循环→轨迹 JSON 产物
/// (stdout)+差分判词(stderr)——同脚本两跑逐字节等=PASS(回放砧台)。
fn run_trace(path : String) -> Int32 {
  let text = @fs.read_file_to_string(path) catch {
    _err => {
      eprintln("schplace trace: 读现态失败 \{path}")
      return 2
    }
  }
  let parts = match @plan.parse_state(text) {
    Ok(parts) => parts
    Err(msg) => {
      eprintln("schplace trace: 现态解析红: \{msg}")
      return 1
    }
  }
  let rep = match @plan.plan(parts) {
    Ok(rep) => rep
    Err(msg) => {
      eprintln("schplace trace: 计划红: \{msg}")
      return 1
    }
  }
  // 批表+事件流(host 由计划组装; 合同事件形)
  let moves_by_d : Map[String, @machine.MoveOp] = Map([])
  for m in rep.moves {
    moves_by_d[m.designator] = {
      designator: m.designator,
      to_page: m.to_page,
      to_x: m.to_x,
      to_y: m.to_y,
    }
  }
  let batches : Map[String, Array[@machine.MoveOp]] = Map([])
  let events : Array[@typed.PlacementEvent] = [@typed.StateLoaded(0)]
  let mut cum = 0
  let n = rep.batches.length()
  for i in 0..<n {
    let id = "b\{i + 1}"
    let ops : Array[@machine.MoveOp] = []
    for d in rep.batches[i] {
      match moves_by_d.get(d) {
        Some(m) => ops.push(m)
        None => ()
      }
    }
    batches[id] = ops
    // 入批事件形: 首批=UserApprove(计划拍板门, 收); 批 2+=NextBatch
    // (verify 后 host 发——合同唯一合法入批形)
    if i == 0 {
      let _ = events.push(@typed.UserApprove(id))
    } else {
      let _ = events.push(@typed.NextBatch(id))
    }
    cum = cum + ops.length()
    let _ = events.push(@typed.BatchOk(id, cum))
    let _ = events.push(@typed.PersistOk)
  }
  let _ = events.push(@typed.AllDone)
  let _ = events.push(@typed.DrcGreen("warn:0"))
  // 两跑差分(回放砧台)
  let lines_a = pump_all(events, batches)
  let lines_b = pump_all(events, batches)
  let identical = @replay.replay_identical(lines_a, lines_b)
  println(@replay.emit_trace_json(lines_a))
  let verdict = if identical { "PASS" } else { "FAIL" }
  eprintln(
    "SCHPLACE-TRACE: \{verdict} replay identical beats=\{events.length()} lines=\{lines_a.length()}",
  )
  if identical {
    0
  } else {
    1
  }
}

///|
/// 泵全脚本(stub 适配器+批表)——轨迹行序列。
fn pump_all(
  events : Array[@typed.PlacementEvent],
  batches : Map[String, Array[@machine.MoveOp]],
) -> Array[String] {
  let st = @machine.RunState::new()
  let port = @eda.stub_port("BASELINE-NETLIST")
  for ev in events {
    match st.pump(ev, port, batches) {
      Ok(_) => ()
      Err(msg) => {
        eprintln("SCHPLACE-TRACE-ERR: \{msg}")
        return st.lines
      }
    }
  }
  st.lines
}
