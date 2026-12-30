// suggest 主面: netlist+board+packs → rules_report(建议与执行分账:
// advisory 报告面, 零执行零门语义)。对照面: BGP(sem)↔SHACL(owl)
// 两刀同判——重连漂移双面必同咬(r3 对拍律延展到规则面)。

///|
pub(all) struct RulesReport {
  board : String
  revision : String
  netlist : String
  comps : Int32
  nets : Int32
  pins : Int32
  hits : Array[RuleHit]
  bgp_reconnect : Int32
  bgp_singles : Array[String]
  placements : Array[Placement]
  sparql : Array[SparqlEvidence]
  conforms : Bool
}

///|
/// severity 规一(pack 面 result_severity 词形→小写域)。
fn norm_sev(s : String) -> String {
  if s == "violation" || s == "Violation" {
    "violation"
  } else {
    s
  }
}

///|
fn json_escape(s : String) -> String {
  let buf : Array[String] = []
  let n = s.length()
  for i in 0..<n {
    let c = s[i].to_int()
    if c == 34 {
      buf.push("\\\"")
    } else if c == 92 {
      buf.push("\\\\")
    } else {
      buf.push(s[i:i + 1].to_owned())
    }
  }
  buf.join("")
}

///|
/// 全链装配(库面入口——罐面/CLI 共用): 红形=Err 显形。
pub fn build_report(
  netlist_path : String,
  board_path : String,
  packs_dir : String,
  shapes_path? : String,
) -> RulesReport raise {
  let text = @fs.read_file_to_string(netlist_path)
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail("netlist parse: \{msg}")
  }
  let shapes = match load_pack_dir(packs_dir) {
    Ok(s) => s
    Err(msg) => fail("packs load: \{msg}")
  }
  let board = match load_board_file(board_path) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let data = shacl_data_of(blocks)
  let rep = @shacl.validate(data, shapes)
  let hits : Array[RuleHit] = []
  for r in rep.results {
    hits.push({
      rule: "pack:" + local_of(r.source_shape),
      severity: norm_sev(r.result_severity),
      focus: local_of_term(r.focus_node),
      message: r.messages.join("; "),
    })
  }
  // 板级 shapes 面(r6): --shapes 给定即装载(SHACL targetNode 形)
  match shapes_path {
    Some(p) =>
      if p != "" {
        let shapes_text = @fs.read_file_to_string(p)
        match load_pack_text(shapes_text) {
          Ok(bshapes) => {
            let brep = @shacl.validate(data, bshapes)
            for r in brep.results {
              hits.push({
                rule: "netshapes:" + local_of(r.source_shape),
                severity: norm_sev(r.result_severity),
                focus: local_of_term(r.focus_node),
                message: r.messages.join("; "),
              })
            }
          }
          Err(msg) => fail("shapes load: \{msg}")
        }
      }
    None => ()
  }
  for h in board_hits(blocks, board) {
    hits.push(h)
  }
  // 放置建议面(r5): 值信号+锚网分簇+例外表; 二义红入 hits
  let parts = parts_of(text)
  let placements = place_suggestions(blocks, parts, board)
  for pl in placements {
    if !pl.resolved {
      hits.push({
        rule: "board:placement_ambiguous",
        severity: "violation",
        focus: pl.designator,
        message: "ambiguous placement: \{pl.designator} (\{pl.reason})",
      })
    }
  }
  // SPARQL 证据面(r6): 四层链落点——emit_turtle→bridge→eval_query
  let evidence = sparql_evidence(@sem.emit_turtle(blocks))
  // 对照面: BGP 两读数(sem 数据面)
  let ds = @sem.build_dataset(blocks)
  let reconnect = @sem.reconnect_pairs(ds)
  let singles = @sem.single_member_nets(ds)
  // 统计面(合并网数=同名块合并, pins=成员原始计数)
  let seen : Map[String, Bool] = Map([])
  let mut nets = 0
  let mut pins = 0
  for b in blocks {
    pins = pins + b.members.length()
    match seen.get(b.name) {
      None => {
        seen[b.name] = true
        nets = nets + 1
      }
      Some(_) => ()
    }
  }
  let mut viol = 0
  for h in hits {
    if h.severity == "violation" {
      viol = viol + 1
    }
  }
  {
    board: board.board,
    revision: board.revision,
    netlist: netlist_path,
    comps: @sem.components_of(blocks).length(),
    nets,
    pins,
    hits,
    bgp_reconnect: reconnect.length(),
    bgp_singles: singles,
    placements,
    sparql: evidence,
    conforms: viol == 0,
  }
}

///|
/// rules_report JSON 发射(产物面——stdout 宪法; 手拼保守形,
/// 外来词面走 json_escape)。
pub fn emit_rules_json(r : RulesReport) -> String {
  let buf : Array[String] = []
  buf.push("{")
  buf.push("  \"board\": \"" + json_escape(r.board) + "\",")
  buf.push("  \"revision\": \"" + json_escape(r.revision) + "\",")
  buf.push("  \"netlist\": \"" + json_escape(r.netlist) + "\",")
  buf.push(
    "  \"graph\": { \"comps\": " +
    r.comps.to_string() +
    ", \"nets\": " +
    r.nets.to_string() +
    ", \"pins\": " +
    r.pins.to_string() +
    " },",
  )
  let hit_parts : Array[String] = []
  for h in r.hits {
    hit_parts.push(
      "    { \"rule\": \"" +
      json_escape(h.rule) +
      "\", \"severity\": \"" +
      h.severity +
      "\", \"focus\": \"" +
      json_escape(h.focus) +
      "\", \"message\": \"" +
      json_escape(h.message) +
      "\" }",
    )
  }
  buf.push("  \"hits\": [\n" + hit_parts.join(",\n") + "\n  ],")
  let singles_parts : Array[String] = []
  for s in r.bgp_singles {
    singles_parts.push("\"" + json_escape(s) + "\"")
  }
  buf.push(
    "  \"bgp_evidence\": { \"reconnect_pairs\": " +
    r.bgp_reconnect.to_string() +
    ", \"single_member_nets\": [" +
    singles_parts.join(", ") +
    "] },",
  )
  let pl_parts : Array[String] = []
  for p in r.placements {
    let net_parts : Array[String] = []
    for n in p.nets {
      net_parts.push("\"" + json_escape(n) + "\"")
    }
    // 脚级网表对象("1": "5V" 首见序)
    let pn_parts : Array[String] = []
    for pair in p.pin_nets {
      let (pn, net) = pair
      pn_parts.push("\"" + json_escape(pn) + "\": \"" + json_escape(net) + "\"")
    }
    pl_parts.push(
      "    { \"designator\": \"" +
      json_escape(p.designator) +
      "\", \"page\": \"" +
      json_escape(p.page) +
      "\", \"basis\": \"" +
      p.basis +
      "\", \"resolved\": " +
      (if p.resolved { "true" } else { "false" }) +
      ", \"nets\": [" +
      net_parts.join(", ") +
      "], \"pin_nets\": {" +
      pn_parts.join(", ") +
      "}, \"reason\": \"" +
      json_escape(p.reason) +
      "\" }",
    )
  }
  buf.push("  \"placement\": [\n" + pl_parts.join(",\n") + "\n  ],")
  let ev_parts : Array[String] = []
  for e in r.sparql {
    let msg_part = if e.message != "" {
      ", \"message\": \"" + json_escape(e.message) + "\""
    } else {
      ""
    }
    ev_parts.push(
      "    { \"query\": \"" +
      e.query +
      "\", \"rows\": " +
      e.rows.to_string() +
      ", \"ok\": " +
      (if e.ok { "true" } else { "false" }) +
      msg_part +
      " }",
    )
  }
  buf.push("  \"sparql_evidence\": [\n" + ev_parts.join(",\n") + "\n  ],")
  buf.push("  \"conforms\": " + (if r.conforms { "true" } else { "false" }))
  buf.push("}")
  buf.join("\n")
}

///|
/// 判词锚(建议面: advisory PASS/FAIL——violation 级零=PASS; exit 不抬,
/// 分账纪律)。
pub fn emit_anchor(r : RulesReport) -> String {
  let mut pack_hits = 0
  let mut board_hits = 0
  let mut viol = 0
  let mut info = 0
  for h in r.hits {
    if h.rule.has_prefix("pack:") {
      pack_hits = pack_hits + 1
    } else {
      board_hits = board_hits + 1
    }
    if h.severity == "violation" {
      viol = viol + 1
    } else {
      info = info + 1
    }
  }
  let mut unres = 0
  for p in r.placements {
    if !p.resolved {
      unres = unres + 1
    }
  }
  let mut ev_ok = 0
  for e in r.sparql {
    if e.ok {
      ev_ok = ev_ok + 1
    }
  }
  let verdict = if viol == 0 { "PASS" } else { "FAIL" }
  "RULES-REPORT: \{verdict} pack_hits=\{pack_hits} board_hits=\{board_hits} violations=\{viol} info=\{info} bgp_reconnect=\{r.bgp_reconnect} place_unresolved=\{unres} sparql_ok=\{ev_ok}/\{r.sparql.length()}"
}

///|
/// suggest CLI: <netlist> [--board <toml>] [--packs <dir>]
/// 判词走 stderr(RULES-REPORT 锚), 产物走 stdout(rules_report JSON);
/// advisory: 违例不抬 exit(报告讫=0; 读红=1; 用法违章=2)。
pub fn suggest_main(args : Array[String]) -> Int32 {
  let mut netlist = ""
  let mut board = "boards/A/board.toml"
  let mut packs = "rules/packs"
  let mut shapes = ""
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "--board" && i + 1 < args.length() {
      board = args[i + 1]
      i = i + 2
    } else if a == "--packs" && i + 1 < args.length() {
      packs = args[i + 1]
      i = i + 2
    } else if a == "--shapes" && i + 1 < args.length() {
      shapes = args[i + 1]
      i = i + 2
    } else if a.has_prefix("--") {
      eprintln("RULES-ERR: 未知旗 \{a}")
      return 2
    } else if netlist == "" {
      netlist = a
      i = i + 1
    } else {
      eprintln("RULES-ERR: 多余位置参 \{a}")
      return 2
    }
  }
  if netlist == "" {
    eprintln(
      "RULES-ERR: 用法: moon run rules -- <netlist.protel2> [--board <toml>] [--packs <dir>]",
    )
    return 2
  }
  let report = build_report(netlist, board, packs, shapes_path=shapes) catch {
    e => {
      eprintln("RULES-ERR: \{e.to_string()}")
      return 1
    }
  }
  println(emit_rules_json(report))
  eprintln(emit_anchor(report))
  0
}
