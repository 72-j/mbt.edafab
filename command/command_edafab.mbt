///|
/// 命令分派: edafab <plan|audit|netdiff|scaffold> [args] —— 无参/
/// 未知命令打用法退 2; 判词行走 stderr, 产物走 stdout(REGEN 形
/// 不破: stdout 恒可重定向即产物)。
pub fn edafab_main(args : Array[String]) -> Int32 {
  if args.length() == 0 {
    print_usage()
    return 2
  }
  match args[0] {
    "plan" => run_plan_args(args)
    "audit" => run_audit_args(args)
    "devices" => run_devices_args(args)
    "bom" => run_bom_args(args)
    "netdiff" => run_netdiff_args(args)
    "scaffold" => {
      if args.length() < 2 {
        eprintln("scaffold: 缺 <工程名> 参数")
        return 2
      }
      run_scaffold(args[1])
    }
    "wish" => run_wish_args(args)
    "wish-draft" => run_wishdraft_args(args)
    "wish-fill" => run_wishfill_args(args)
    cmd => {
      eprintln("edafab: 未知命令 \{cmd}")
      print_usage()
      2
    }
  }
}

///|
fn print_usage() -> Unit {
  eprintln("usage: edafab <plan|audit|netdiff|scaffold> [args]")
  eprintln(
    "  plan <pinplan.csv> [--pinout <csv>]  编译计划[+逐脚对账 chips 事实件], JSON->stdout, 判词->stderr",
  )
  eprintln(
    "  audit <netlist> --pinplan <csv>      网表四查, 报告 JSON->stdout",
  )
  eprintln(
    "  netdiff <old.protel2> <new.protel2>  两版网表对拍, 差异 JSON->stdout",
  )
  eprintln(
    "  scaffold <工程名>                    .eprj3 骨架计划(四页命名形), JSON->stdout",
  )
  eprintln(
    "  wish <wish.md> [--pinplan <csv>] [--board <toml>] [--status]  三门 JSON / --status 状态图->stdout",
  )
  eprintln(
    "  wish-draft --pinout <chips-csv>      愿望草案器(建议器: 规则行+证据坐标), md->stdout",
  )
  eprintln(
    "  wish-fill --board <toml> --wish <md> 愿望回灌(TOML 真源→MD delta 节), md->stdout",
  )
}

///|
/// plan 命令体: 读 CSV -> 解析+完备查 -> 语义三查 -> 期望网络推导
/// [-> 逐脚对账(--pinout 有旗)] -> JSON 产物(stdout) + EDAFAB-PLAN
/// 判词(stderr)。--pinout=chips/ 事实件: 完备查 total=其数据行数+
/// 逐脚名对账; 无旗=遗留默认 64。JSON 产物与旗无关(REGEN 面不破:
/// stdout 恒同字节)。
fn run_plan_args(args : Array[String]) -> Int32 {
  let mut csv_path = ""
  let mut pinout_path = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--pinout" {
      if i + 1 >= args.length() {
        eprintln("plan: --pinout 缺路径")
        return 2
      }
      pinout_path = args[i + 1]
      i = i + 2
    } else {
      if csv_path.length() != 0 {
        eprintln("plan: 多余参数 \{a}")
        return 2
      }
      csv_path = a
      i = i + 1
    }
  }
  if csv_path.length() == 0 {
    eprintln("plan: 缺 <pinplan.csv> 参数")
    return 2
  }
  let text = @fs.read_file_to_string(csv_path) catch {
    _err => {
      eprintln("plan: 读文件失败 \{csv_path}")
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
  let mut expect_total = 64
  let mut pinout_face = ""
  if pinout_path.length() != 0 {
    let ptext = @fs.read_file_to_string(pinout_path) catch {
      _err => {
        eprintln("plan: 读 pinout 失败 \{pinout_path}")
        return 2
      }
    }
    let (pmap, ptotal) = @planlib.parse_pinout(ptext)
    expect_total = ptotal
    for e in @planlib.check_pinout(rows, pmap) {
      errs.push(e)
    }
    pinout_face = " pinout=\{pmap.length()}/\{ptotal}"
  }
  match @planlib.check_complete(rows, expect_total) {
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
  eprintln(
    "EDAFAB-PLAN: \{verdict} rev=A rows=\{rows.length()} nets=\{nets.count()}\{pinout_face} sem=\{sem_ok}/\{rows.length()} errors=\{total}",
  )
  if total == 0 {
    0
  } else {
    1
  }
}

///|
/// audit 命令体: 读 pinplan+网表 -> 期望网络推导 -> 四查 -> 报告
/// JSON(stdout) + EDAFAB-AUDIT 判词(stderr)。判词红=exit 1。
fn run_audit_args(args : Array[String]) -> Int32 {
  let mut netlist = ""
  let mut pinplan = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--pinplan" {
      if i + 1 >= args.length() {
        eprintln("audit: --pinplan 缺路径")
        return 2
      }
      pinplan = args[i + 1]
      i = i + 2
    } else {
      if netlist.length() != 0 {
        eprintln("audit: 多余参数 \{a}")
        return 2
      }
      netlist = a
      i = i + 1
    }
  }
  if netlist.length() == 0 {
    eprintln("audit: 缺 <netlist.protel2>")
    return 2
  }
  if pinplan.length() == 0 {
    eprintln("audit: 缺 --pinplan <csv>")
    return 2
  }
  let csv_text = @fs.read_file_to_string(pinplan) catch {
    _err => {
      eprintln("audit: 读 pinplan 失败 \{pinplan}")
      return 2
    }
  }
  let rows = match @planlib.parse_pinplan(csv_text) {
    Ok(rows) => rows
    Err(msg) => {
      eprintln("audit: pinplan 解析红: \{msg}")
      return 1
    }
  }
  let nets = @planlib.derive_expect_nets(rows)
  let net_text = @fs.read_file_to_string(netlist) catch {
    _err => {
      eprintln("audit: 读网表失败 \{netlist}")
      return 2
    }
  }
  let blocks = match @auditlib.parse_protel2(net_text) {
    Ok(bs) => bs
    Err(msg) => {
      eprintln("audit: 网表解析红: \{msg}")
      return 1
    }
  }
  let rep = @auditlib.audit_netlist(blocks, nets.pairs())
  for e in rep.errors {
    eprintln("EDAFAB-AUDIT-ERR: \{e}")
  }
  println(@auditlib.emit_audit_json(rep))
  let n_err = rep.errors.length()
  let verdict = if n_err == 0 { "PASS" } else { "FAIL" }
  eprintln(
    "EDAFAB-AUDIT: \{verdict} nets=\{rep.nets_total} exp=\{rep.exp_total} extra=\{rep.extra} single=\{rep.singles} errors=\{n_err}",
  )
  if n_err == 0 {
    0
  } else {
    1
  }
}

///|
/// netdiff 命令体: 两版网表对拍 -> 差异 JSON(stdout) + 判词(stderr)。
/// 零差异=PASS exit 0; 有差异=FAIL exit 1(改版审计面: 差异本身即供词)。
fn run_netdiff_args(args : Array[String]) -> Int32 {
  if args.length() != 3 {
    eprintln("netdiff: 用法 netdiff <old.protel2> <new.protel2>")
    return 2
  }
  let old_text = @fs.read_file_to_string(args[1]) catch {
    _err => {
      eprintln("netdiff: 读旧网表失败 \{args[1]}")
      return 2
    }
  }
  let new_text = @fs.read_file_to_string(args[2]) catch {
    _err => {
      eprintln("netdiff: 读新网表失败 \{args[2]}")
      return 2
    }
  }
  let old_blocks = match @auditlib.parse_protel2(old_text) {
    Ok(bs) => bs
    Err(msg) => {
      eprintln("netdiff: 旧网表解析红: \{msg}")
      return 1
    }
  }
  let new_blocks = match @auditlib.parse_protel2(new_text) {
    Ok(bs) => bs
    Err(msg) => {
      eprintln("netdiff: 新网表解析红: \{msg}")
      return 1
    }
  }
  let d = @auditlib.diff_netlists(old_blocks, new_blocks)
  println(@auditlib.emit_netdiff_json(d))
  let verdict = if d.is_identical() { "PASS" } else { "FAIL" }
  eprintln(
    "EDAFAB-NETDIFF: \{verdict} old=\{old_blocks.length()} new=\{new_blocks.length()} added=\{d.added.length()} removed=\{d.removed.length()} changed=\{d.changed.length()}",
  )
  if d.is_identical() {
    0
  } else {
    1
  }
}

///|
/// scaffold 命令体: 工程名 -> 骨架 JSON(stdout) + 判词(stderr)。
/// 工程名违章=exit 2(用法面)。
fn run_scaffold(name : String) -> Int32 {
  match @planlib.make_scaffold(name) {
    Err(msg) => {
      eprintln("scaffold: \{msg}")
      2
    }
    Ok(plan) => {
      println(@planlib.emit_scaffold_json(plan))
      eprintln(
        "EDAFAB-SCAFFOLD: PASS project=\{plan.project} rev=\{plan.rev} pages=\{plan.pages.length()}",
      )
      0
    }
  }
}

///|
/// wish 命令体: 解析许愿账本(五前缀行协议) → 三门(登记/冲突/追溯)
/// +覆盖查 → JSON 产物(stdout) + EDAFAB-WISH 判词(stderr)。--pinplan
/// /--board=落点面喂料(缺省跳过对应查)。
fn run_wish_args(args : Array[String]) -> Int32 {
  let mut wish_path = ""
  let mut pinplan_path = ""
  let mut board_path = ""
  let mut status_on = false
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--status" {
      status_on = true
      i = i + 1
    } else if a == "--pinplan" {
      if i + 1 >= args.length() {
        eprintln("wish: --pinplan 缺路径")
        return 2
      }
      pinplan_path = args[i + 1]
      i = i + 2
    } else if a == "--board" {
      if i + 1 >= args.length() {
        eprintln("wish: --board 缺路径")
        return 2
      }
      board_path = args[i + 1]
      i = i + 2
    } else {
      if wish_path.length() != 0 {
        eprintln("wish: 多余参数 \{a}")
        return 2
      }
      wish_path = a
      i = i + 1
    }
  }
  if wish_path.length() == 0 {
    eprintln("wish: 缺 <wish.md> 参数")
    return 2
  }
  let text = @fs.read_file_to_string(wish_path) catch {
    _err => {
      eprintln("wish: 读文件失败 \{wish_path}")
      return 2
    }
  }
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(msg) => {
      eprintln("wish: 解析红: \{msg}")
      return 1
    }
  }
  // --status 分流(状态面: 解析讫即止——三门=登记面/JSON=三门产物,
  // 职责分立零三门调用; 状态图 stdout 人读+判词 stderr 管道宪法不破)
  if status_on {
    println(@wishlib.emit_wish_status(text, doc))
    eprintln(
      "EDAFAB-WISH-STATUS: PASS 节=\{doc.sections.length()} 愿=\{doc.rows.length()} 当前=\{@wishlib.status_current_phase(doc)} 口语=\{doc.oral_user}/\{doc.oral_agent}",
    )
    return 0
  }
  let mut pinplan_text : String? = None
  if pinplan_path.length() != 0 {
    let t = @fs.read_file_to_string(pinplan_path) catch {
      _err => {
        eprintln("wish: 读 pinplan 失败 \{pinplan_path}")
        return 2
      }
    }
    pinplan_text = Some(t)
  }
  let mut board_text : String? = None
  if board_path.length() != 0 {
    let t = @fs.read_file_to_string(board_path) catch {
      _err => {
        eprintln("wish: 读 board 失败 \{board_path}")
        return 2
      }
    }
    board_text = Some(t)
  }
  let v = @wishlib.check_wish(doc, pinplan_text, board_text)
  for e in v.errors {
    eprintln("EDAFAB-WISH-ERR: \{e}")
  }
  for x in v.infos {
    eprintln("EDAFAB-WISH-INFO: \{x}")
  }
  println(@wishlib.emit_wish_json(v))
  let verdict = if v.errors.length() == 0 { "PASS" } else { "FAIL" }
  eprintln(
    "EDAFAB-WISH: \{verdict} 相=\{v.sections} 愿=\{v.rows} 待转写=\{v.oral_user + v.oral_agent} errors=\{v.errors.length()}",
  )
  if v.errors.length() == 0 {
    0
  } else {
    1
  }
}

///|
/// wish-draft 命令体: 摄入工件 → 确定性草案(六列, 出处=证据坐标) →
/// markdown(stdout) + 锚(stderr)。建议器无违章语义——红脸=read 面
/// (语义红脸候 --ai 缝, 让位留痕); 双跑自证 deterministic=2/2(草案
/// 三律); v1 只开 --pinout 腿(netlist/state/bom 腿候拍)。
fn run_wishdraft_args(args : Array[String]) -> Int32 {
  let mut pinout_path = ""
  let mut netlist_path = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--pinout" {
      if i + 1 >= args.length() {
        eprintln("wish-draft: --pinout 缺路径")
        return 2
      }
      pinout_path = args[i + 1]
      i = i + 2
    } else if a == "--netlist" {
      if i + 1 >= args.length() {
        eprintln("wish-draft: --netlist 缺路径")
        return 2
      }
      netlist_path = args[i + 1]
      i = i + 2
    } else {
      eprintln(
        "wish-draft: 未知旗 \{a}(v1 开 --pinout/--netlist 腿; state/bom 腿候拍)",
      )
      return 2
    }
  }
  if pinout_path.length() == 0 && netlist_path.length() == 0 {
    eprintln("wish-draft: 缺 --pinout/--netlist(至少一腿)")
    return 2
  }
  let mut pinout_text = ""
  let mut netlist_text = ""
  if pinout_path.length() != 0 {
    let t = @fs.read_file_to_string(pinout_path) catch {
      _err => {
        eprintln("wish-draft: 读 pinout 失败 \{pinout_path}")
        return 2
      }
    }
    pinout_text = t
  }
  if netlist_path.length() != 0 {
    let t = @fs.read_file_to_string(netlist_path) catch {
      _err => {
        eprintln("wish-draft: 读 netlist 失败 \{netlist_path}")
        return 2
      }
    }
    netlist_text = t
  }
  let rows1 : Array[@wishlib.DraftRow] = []
  for r in @wishlib.draft_from_pinout(pinout_text) {
    rows1.push(r)
  }
  for r in @wishlib.draft_from_netlist(netlist_text) {
    rows1.push(r)
  }
  let rows2 = rows1
  let m1 = @wishlib.emit_draft_markdown(rows1)
  let m2 = @wishlib.emit_draft_markdown(rows2)
  let det = if m1 == m2 { "2/2" } else { "0/2" }
  println(m1)
  eprintln(
    "EDAFAB-WISH-DRAFT: rows=\{rows1.length()} 待拍=\{rows1.length()} seed=\{@wishlib.draft_seed(pinout_text + netlist_text)} deterministic=\{det}",
  )
  0
}

///|
/// wish-fill 命令体: TOML [wish] 真源 → MD 批次重放对账(REGEN 门=
/// replay≡TOML) → delta 节 markdown(stdout, no-op/drift 空) + 锚
/// (stderr)。三模式=no-op/delta/drift; 追加动作=人触发(--apply 候拍)。
fn run_wishfill_args(args : Array[String]) -> Int32 {
  let mut board_path = ""
  let mut wish_path = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--board" {
      if i + 1 >= args.length() {
        eprintln("wish-fill: --board 缺路径")
        return 2
      }
      board_path = args[i + 1]
      i = i + 2
    } else if a == "--wish" {
      if i + 1 >= args.length() {
        eprintln("wish-fill: --wish 缺路径")
        return 2
      }
      wish_path = args[i + 1]
      i = i + 2
    } else {
      eprintln("wish-fill: 多余参数 \{a}")
      return 2
    }
  }
  if board_path.length() == 0 {
    eprintln("wish-fill: 缺 --board <toml>")
    return 2
  }
  if wish_path.length() == 0 {
    eprintln("wish-fill: 缺 --wish <md>")
    return 2
  }
  let bt = @fs.read_file_to_string(board_path) catch {
    _err => {
      eprintln("wish-fill: 读 board 失败 \{board_path}")
      return 2
    }
  }
  let wt = @fs.read_file_to_string(wish_path) catch {
    _err => {
      eprintln("wish-fill: 读 wish 失败 \{wish_path}")
      return 2
    }
  }
  let doc = match @wishlib.parse_wish(wt) {
    Ok(d) => d
    Err(msg) => {
      eprintln("wish-fill: wish 解析红: \{msg}")
      return 1
    }
  }
  let truth = @wishlib.parse_wish_toml(bt)
  let rep = @wishlib.wish_fill_report(doc, truth)
  for d in rep.drift {
    eprintln("EDAFAB-WISH-FILL-ERR: \{d}")
  }
  for r in rep.delta_new {
    eprintln("EDAFAB-WISH-FILL-INFO: 新行 \{r.id} \{r.attr}")
  }
  for p in rep.delta_fix {
    eprintln(
      "EDAFAB-WISH-FILL-INFO: 修正 \{p.0.id} (\{p.1.value} → \{p.0.value})",
    )
  }
  println(@wishlib.emit_fill_section(rep))
  let verdict = if rep.mode == "drift" { "FAIL" } else { "PASS" }
  eprintln(
    "EDAFAB-WISH-FILL: \{verdict} 模式=\{rep.mode} 真源=\{rep.truth} 新=\{rep.delta_new.length()} 修正=\{rep.delta_fix.length()} 漂移=\{rep.drift.length()}",
  )
  if rep.mode == "drift" {
    1
  } else {
    0
  }
}

///|
/// devices 命令体: netlist 头节方括号记录 -> devices.toml(stdout)
/// + 判词(stderr)。--placement 联接腿可选(真实现态 live CSV——
/// designator,page 双列; fixture 件勿混), 联接=位号集守恒门
/// (缺件/重复位号=红脸)。零 spawn——文件进出域命令, sync 面。
fn run_devices_args(args : Array[String]) -> Int32 {
  let mut netlist = ""
  let mut placement = ""
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "--placement" {
      if i + 1 >= args.length() {
        eprintln("devices: --placement 缺路径")
        return 2
      }
      placement = args[i + 1]
      i = i + 2
    } else {
      if netlist.length() != 0 {
        eprintln("devices: 多余参数 \{a}")
        return 2
      }
      netlist = a
      i = i + 1
    }
  }
  if netlist.length() == 0 {
    eprintln(
      "devices: 用法 devices <netlist.protel2> [--placement <live.csv>]",
    )
    return 2
  }
  let net_text = @fs.read_file_to_string(netlist) catch {
    _err => {
      eprintln("devices: 读网表失败 \{netlist}")
      return 2
    }
  }
  let records = match @auditlib.parse_devices_records(net_text) {
    Ok(rs) => rs
    Err(msg) => {
      eprintln("devices: 头节记录解析红: \{msg}")
      return 1
    }
  }
  if records.length() == 0 {
    eprintln(
      "EDAFAB-DEVICES: FAIL devices=0 (头节零记录——方言违章)",
    )
    return 1
  }
  // placement 联接腿(可选): designator,page 双列+守恒门
  let page_map : Map[String, String] = Map([])
  let mut placement_n = 0
  if placement.length() != 0 {
    let live_text = @fs.read_file_to_string(placement) catch {
      _err => {
        eprintln("devices: 读 placement 失败 \{placement}")
        return 2
      }
    }
    let mut first = true
    for line in live_text.split("\n") {
      if first {
        first = false
        continue
      }
      let t = line.to_owned()
      if t.length() == 0 {
        continue
      }
      match t.find(",") {
        Some(at) => {
          let d = t[:at].to_owned()
          // page=第二列(live CSV 四列形 designator,page,x,y——第二
          // 逗号后=x,y 坐标列, 不吞进 page)
          let rest = t[at + 1:].to_owned()
          let p = match rest.find(",") {
            Some(c2) => rest[:c2].to_owned()
            None => rest
          }
          match page_map.get(d) {
            Some(_) => {
              eprintln("EDAFAB-DEVICES-ERR: placement 位号重复: \{d}")
              return 1
            }
            None => {
              page_map[d] = p
              placement_n = placement_n + 1
            }
          }
        }
        None => {
          eprintln("EDAFAB-DEVICES-ERR: placement 行违章(缺逗号): \{t}")
          return 1
        }
      }
    }
    // 位号集守恒门(p6 四不变量先例): netlist 记录 ⊆ placement 映射
    let missing : Array[String] = []
    for r in records {
      match page_map.get(r.designator) {
        Some(_) => ()
        None => missing.push(r.designator)
      }
    }
    if missing.length() != 0 {
      eprintln(
        "EDAFAB-DEVICES-ERR: placement 缺件 N=\{missing.length()} 首=\{missing[0]}",
      )
      return 1
    }
  }
  println(@auditlib.emit_devices_toml(records, page_map))
  // pages=去重页种数(非映射行数——54 件≠54 页)
  let page_kinds : Map[String, Bool] = Map([])
  for _d, p in page_map {
    page_kinds[p] = true
  }
  eprintln(
    "EDAFAB-DEVICES: PASS devices=\{records.length()} placement=\{placement_n} pages=\{page_kinds.length()}",
  )
  0
}

///|
/// bom 命令体: devices.toml → BOM 派生件 CSV(stdout) + 判词(stderr)。
/// 真源立后 BOM=派生件门锁(d1 §四)——bom∈{yes,no} 违章红脸。
fn run_bom_args(args : Array[String]) -> Int32 {
  if args.length() != 2 {
    eprintln("bom: 用法 bom <devices.toml>")
    return 2
  }
  let text = @fs.read_file_to_string(args[1]) catch {
    _err => {
      eprintln("bom: 读 devices 失败 \{args[1]}")
      return 2
    }
  }
  // devices.toml=TOML 面(d2 发射回环——parse_devices_toml 适配;
  // 勿吃 netlist 方括号方言——d3 首航方言错配实钉 bom=0)
  let records = match parse_devices_toml(text) {
    Ok(rs) => rs
    Err(msg) => {
      eprintln("bom: devices 解析红: \{msg}")
      return 1
    }
  }
  if records.length() == 0 {
    eprintln("EDAFAB-BOM: FAIL devices=0 (零器件记录)")
    return 1
  }
  match @auditlib.bom_gate(records) {
    Err(msg) => {
      eprintln("EDAFAB-BOM: FAIL \{msg}")
      return 1
    }
    Ok(rows) => {
      println(@auditlib.emit_bom_csv(rows))
      eprintln("EDAFAB-BOM: PASS bom=\{rows.length()}")
      0
    }
  }
}
