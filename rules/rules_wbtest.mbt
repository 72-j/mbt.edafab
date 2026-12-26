// rules 白盒罐: TOML 装载+型红/直算面/JSON+锚形/数据面计数/单形
// 装载(lit_term 全形)。金样本全链走黑盒(rules_test.mbt)。

///|
test "load_board_text: 型全装载" {
  let text = "[meta]\nboard = \"B1\"\nrevision = \"A\"\n\n[rule.required_nets]\nnets = [\"GND\", \"3V3\"]\nseverity = \"violation\"\n\n[rule.single_member]\nallow = [\"W1\"]\nseverity = \"info\"\n"
  match load_board_text(text) {
    Ok(b) => {
      assert_eq(b.board, "B1")
      assert_eq(b.revision, "A")
      assert_eq(b.required_nets.length(), 2)
      assert_eq(b.required_nets[0], "GND")
      assert_eq(b.required_severity, "violation")
      assert_eq(b.singles_allow.length(), 1)
      assert_eq(b.singles_severity, "info")
    }
    Err(msg) => fail(msg)
  }
}

///|
test "load_board_text: 型红三连(缺键/型不符/root 非表)" {
  match load_board_text("[[[bad\n") {
    Ok(_) => fail("坏语法未红")
    Err(msg) => assert_true(msg.contains("board toml parse"))
  }
  match load_board_text("[meta]\nboard = \"B\"\n") {
    Ok(_) => fail("缺键未红")
    Err(msg) => assert_true(msg.contains("missing"))
  }
  match load_board_text("[meta]\nboard = 5\n") {
    Ok(_) => fail("型不符未红")
    Err(msg) => assert_true(msg.contains("not a string"))
  }
}

///|
test "board_hits: 直算(缺网红 violation+白名单外 info)" {
  let text = "(\nGND\nU1-1 P\nU1-3 P\n)\n(\nWAKEUP\nU1-2 P\n)\n(\nLONELY\nR5-1 P\n)\n"
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let b = match
    load_board_text(
      "[meta]\nboard = \"B\"\nrevision = \"A\"\n\n[rule.required_nets]\nnets = [\"GND\", \"NOPE\"]\nseverity = \"violation\"\n\n[rule.single_member]\nallow = [\"WAKEUP\"]\nseverity = \"info\"\n",
    ) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let hits = board_hits(blocks, b)
  // 缺网 1(violation)+白名单外单成员 1(info, LONELY; WAKEUP 在单)
  let mut req = 0
  let mut sm = 0
  for h in hits {
    if h.rule == "board:required_nets" {
      req = req + 1
      assert_eq(h.focus, "NOPE")
      assert_eq(h.severity, "violation")
      assert_true(h.message.contains("required net absent: NOPE"))
    }
    if h.rule == "board:single_member" {
      sm = sm + 1
      assert_eq(h.focus, "LONELY")
      assert_eq(h.severity, "info")
    }
  }
  assert_eq(req, 1)
  assert_eq(sm, 1)
}

///|
test "shacl_data_of: mini 计数(类型形+inNet+hasPin)" {
  let text = "(\n3V3\nU1-6 P\n)\n(\nGND\nU1-6 P\nR5-2 P\n)\n"
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  // comps=2(U1,R5)+nets=2+members=3+hasPin=3 = 10
  assert_eq(shacl_data_of(blocks).length(), 10)
}

///|
test "load_pack_text: 单形装载+字面量全形(lit_term 三臂走通)" {
  let ttl = "@prefix sh: <http://www.w3.org/ns/shacl#> .\n@prefix ex: <http://edafab.example/#> .\nex:S a sh:NodeShape ;\n  sh:targetSubjectsOf ex:inNet ;\n  sh:property [ sh:path ex:inNet ; sh:maxCount 1 ; sh:message \"m1\" ] .\n"
  match load_pack_text(ttl) {
    Ok(ts) => assert_true(ts.length() >= 5)
    Err(msg) => fail(msg)
  }
}

///|
test "load_pack_text: 坏 TTL 红(未闭合显形)" {
  match load_pack_text("ex:S a sh:NodeShape ;\n") {
    Ok(_) => fail("坏 TTL 未红")
    Err(msg) => assert_true(msg.contains("turtle"))
  }
}

///|
test "emit_anchor+emit_rules_json: 形面(PASS/FAIL 两态+JSON 键)" {
  let hits1 : Array[RuleHit] = [
    { rule: "board:single_member", severity: "info", focus: "W", message: "m", },
  ]
  let rep1 : RulesReport = {
    board: "B",
    revision: "A",
    netlist: "n.protel2",
    comps: 1,
    nets: 2,
    pins: 3,
    hits: hits1,
    bgp_reconnect: 0,
    bgp_singles: ["W"],
    placements: [],
    sparql: [],
    conforms: true,
  }
  assert_true(emit_anchor(rep1).has_prefix("RULES-REPORT: PASS"))
  assert_true(emit_anchor(rep1).contains("info=1"))
  let j1 = emit_rules_json(rep1)
  assert_true(j1.contains("\"conforms\": true"))
  assert_true(j1.contains("\"board\": \"B\""))
  let hits2 : Array[RuleHit] = [
    {
      rule: "pack:PinSingleNetShape",
      severity: "violation",
      focus: "U1-6",
      message: "reconnect: pin in more than one net",
    },
  ]
  let rep2 : RulesReport = { ..rep1, hits: hits2, conforms: false, }
  assert_true(emit_anchor(rep2).has_prefix("RULES-REPORT: FAIL"))
  assert_true(emit_anchor(rep2).contains("pack_hits=1"))
}

///|
test "packs 目录装载: common-net-1.0 三形(shapes 全量钉)" {
  match load_pack_dir("rules/packs") {
    Ok(shapes) =>
      // 三形 TTL 展开全量(装载序治理面——改 pack 升版本此钉同笔)
      assert_eq(shapes.length(), 19)
    Err(msg) => fail(msg)
  }
}

///|
test "board 文件装载: fixture 真值钉" {
  match load_board_file("rules/board-A.toml") {
    Ok(b) => {
      assert_eq(b.board, "hpm5361-core-A")
      assert_eq(b.revision, "A")
      assert_eq(b.required_nets.length(), 5)
      assert_eq(b.singles_allow.length(), 8)
      // r5 放置面(fixture 真值钉)
      assert_eq(b.rail_nets.length(), 2)
      assert_eq(b.prefix_rules.length(), 2)
      match b.value_threshold {
        Some(f) => assert_true(f == 0.000001)
        None => fail("value_threshold 缺席")
      }
      match b.anchor_pages.get("XTALI") {
        Some(pg) => assert_eq(pg, "02-mcu")
        None => fail("XTALI 锚缺席")
      }
    }
    Err(msg) => fail(msg)
  }
}

///|
test "golden 全链: 三面零违例+对照面读数钉(52/60/238/0)" {
  let r = build_report(
    "examples/netlist-A.protel2",
    "rules/board-A.toml",
    "rules/packs",
    shapes_path="rules/net_shapes-A.ttl",
  )
  // 拍①落笔(2026-12-25 用户拍): 五件二义红例外入表(LED1/LED2/R9/
  // SW2→02-mcu, J4→04-headers)→布点 54/54 全 resolved, 二义红清零
  // ——advisory PASS(拍板前形: FAIL+viol=5, r5 罐史在案)
  assert_true(r.conforms)
  assert_eq(r.placements.length(), 54)
  assert_eq(r.comps, 52)
  assert_eq(r.nets, 60)
  assert_eq(r.pins, 238)
  assert_eq(r.bgp_reconnect, 0)
  assert_eq(r.bgp_singles.length(), 2)
  assert_eq(r.bgp_singles[0], "DCDC_LP")
  assert_eq(r.bgp_singles[1], "WAKEUP")
  // pack 面零咬(golden)
  let mut pack_hits = 0
  let mut viol = 0
  let mut info = 0
  for h in r.hits {
    if h.rule.has_prefix("pack:") {
      pack_hits = pack_hits + 1
    }
    if h.severity == "violation" {
      viol = viol + 1
    } else {
      info = info + 1
    }
  }
  assert_eq(pack_hits, 0)
  assert_eq(viol, 0)
  // 政策面: allow 八件(auditlib 白名单同源)吞单成员 → info=0;
  // 证据面: bgp_singles=2 在案——两账分立
  assert_eq(info, 0)
  // 布点钉(r5 实弹): U1 票胜 mcu 签名网 7>6(排针不拉票病灶规避)/
  // J1 自前缀票 18/C9 值信号 mcu/C2 值信号 power
  assert_eq(pl_of(r.placements, "U1").page, "02-mcu")
  assert_eq(pl_of(r.placements, "U1").basis, "vote")
  assert_eq(pl_of(r.placements, "J1").page, "04-headers")
  assert_eq(pl_of(r.placements, "J1").basis, "vote")
  assert_eq(pl_of(r.placements, "C9").page, "02-mcu")
  assert_eq(pl_of(r.placements, "C9").basis, "value")
  assert_eq(pl_of(r.placements, "C2").page, "01-power")
  assert_eq(pl_of(r.placements, "C2").basis, "value")
  // 脚级网表钉(p5d): 金样本成员串直出——拍甲幻网事故的反面钉
  // (GND 脚必须落 GND, 不得出现幻网)
  let c2 = pl_of(r.placements, "C2")
  assert_true(c2.pin_nets.contains(("1", "3V3")))
  assert_true(c2.pin_nets.contains(("2", "GND")))
  let u2 = pl_of(r.placements, "U2")
  assert_true(u2.pin_nets.contains(("3", "5V")))
  assert_true(u2.pin_nets.contains(("1", "GND")))
  for pl in r.placements {
    for pair in pl.pin_nets {
      let (_pn, net) = pair
      assert_false(net.has_prefix("PROTEL"))
    }
  }
  // 拍①真值: LED1 例外页 02-mcu(basis=exception——例外最优先面)
  let led1 = pl_of(r.placements, "LED1")
  assert_true(led1.resolved)
  assert_eq(led1.page, "02-mcu")
  assert_eq(led1.basis, "exception")
  let a = emit_anchor(r)
  assert_true(a.has_prefix("RULES-REPORT: PASS"))
  assert_true(a.contains("board_hits=0"))
  assert_true(a.contains("place_unresolved=0"))
  assert_true(a.contains("sparql_ok=4/4"))
  // netshapes 面(r6): 五必需网全在位=零咬
  let mut ns_hits = 0
  for h in r.hits {
    if h.rule.has_prefix("netshapes:") {
      ns_hits = ns_hits + 1
    }
  }
  assert_eq(ns_hits, 0)
  // SPARQL 证据面(r6): 四查询全 ok+三引擎对账读数钉
  assert_eq(r.sparql.length(), 4)
  for e in r.sparql {
    assert_true(e.ok)
  }
  assert_eq(ev_of(r.sparql, "nets").rows, 60)
  assert_eq(ev_of(r.sparql, "reconnect").rows, 0)
  assert_eq(ev_of(r.sparql, "dangling").rows, 0)
  assert_eq(ev_of(r.sparql, "singles").rows, 2)
}

///|
/// 证据行查找器(罐面 helper)。
fn ev_of(
  evidence : Array[SparqlEvidence],
  name : String,
) -> SparqlEvidence raise {
  for e in evidence {
    if e.query == name {
      return e
    }
  }
  fail("sparql evidence 缺席: \{name}")
}

///|
/// 布点查找器(罐面 helper)。
fn pl_of(placements : Array[Placement], d : String) -> Placement raise {
  for p in placements {
    if p.designator == d {
      return p
    }
  }
  fail("placement 缺席: \{d}")
}

///|
test "红脸: 重连漂移两刀同判(SHACL 咬+BGP 咬)" {
  let text = @fs.read_file_to_string("examples/netlist-A.protel2")
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let mut injected = false
  for b in blocks {
    if b.name == "3V3" {
      b.members.push("U1-6")
      injected = true
    }
  }
  assert_true(injected)
  let shapes = match load_pack_dir("rules/packs") {
    Ok(s) => s
    Err(msg) => fail(msg)
  }
  let rep = @shacl.validate(shacl_data_of(blocks), shapes)
  let mut recon_hits = 0
  for r in rep.results {
    for m in r.messages {
      if m.contains("reconnect") {
        recon_hits = recon_hits + 1
      }
    }
  }
  assert_true(recon_hits >= 1)
  // 对照面: BGP 刀同判(r3 对拍律延展——两引擎必同咬)
  let ds = @sem.build_dataset(blocks)
  let rc = @sem.reconnect_pairs(ds)
  assert_eq(rc.length(), 1)
  // 第三刀: sparql 引擎同判(r6 三刀同判——四层链全落点)
  let ev = sparql_evidence(@sem.emit_turtle(blocks))
  assert_eq(ev_of(ev, "reconnect").rows, 1)
}

///|
test "红脸: required_nets 缺席必咬(board 直算面)" {
  let text = "[meta]\nboard = \"B\"\nrevision = \"A\"\n\n[rule.required_nets]\nnets = [\"GHOST-NET\"]\nseverity = \"violation\"\n\n[rule.single_member]\nallow = []\nseverity = \"info\"\n"
  let b = match load_board_text(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let ntext = @fs.read_file_to_string("examples/netlist-A.protel2")
  let blocks = match @auditlib.parse_protel2(ntext) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let hits = board_hits(blocks, b)
  // 缺网 1(violation)+单成员 2(allow=[] 全咬 info)=3
  assert_eq(hits.length(), 3)
  let mut req = 0
  for h in hits {
    if h.rule == "board:required_nets" {
      req = req + 1
      assert_eq(h.severity, "violation")
      assert_true(h.message.contains("required net absent: GHOST-NET"))
    }
  }
  assert_eq(req, 1)
}

///|
test "farad_of: 电容值面(阈值比较域)" {
  match farad_of("1uF") {
    Some(f) => assert_true(f == 0.000001)
    None => fail("1uF 未解")
  }
  match farad_of("22uF") {
    Some(f) => assert_true(f > 0.000001)
    None => fail("22uF 未解")
  }
  match farad_of("100nF") {
    Some(f) => assert_true(f < 0.000001)
    None => fail("100nF 未解")
  }
  match farad_of("0.1uF") {
    Some(f) => assert_true(f < 0.000001)
    None => fail("0.1uF 未解")
  }
  match farad_of("10k") {
    Some(_) => fail("电阻形误解")
    None => ()
  }
  match farad_of("Red") {
    Some(_) => fail("非值形误解")
    None => ()
  }
}

///|
test "parts_of: 器件块域+Value 键面(金样本钉)" {
  let text = @fs.read_file_to_string("examples/netlist-A.protel2")
  let parts = parts_of(text)
  assert_eq(parts.designators.length(), 54)
  match parts.values.get("C1") {
    Some(v) => assert_eq(v, "22uF")
    None => fail("C1 Value 缺席")
  }
  match parts.values.get("R6") {
    Some(v) => assert_eq(v, "0Ω")
    None => fail("R6 Value 缺席")
  }
  assert_eq(parts.values.get("U2"), None)
}

///|
test "放置建议: 例外表最优先(覆盖值信号)+值信号解歧" {
  let text = "[\nDESIGNATOR\nC1\nValue\n22uF\n]\n(\n3V3\nC1-1 P\n)\n(\nGND\nC1-2 P\n)\n"
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let parts = parts_of(text)
  let board_text = "[meta]\nboard = \"B\"\nrevision = \"A\"\n\n[rule.required_nets]\nnets = []\nseverity = \"violation\"\n\n[rule.single_member]\nallow = []\nseverity = \"info\"\n\n[anchor]\n\"01-power\" = [\"3V3A\"]\n\n[anchor.rails]\nnets = [\"GND\", \"3V3\"]\n\n[rule.value_signal]\nthreshold_farad = 0.000001\npower_page = \"01-power\"\nmcu_page = \"02-mcu\"\n"
  let b1 = match load_board_text(board_text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let p1 = place_suggestions(blocks, parts, b1)
  assert_eq(p1.length(), 1)
  assert_eq(p1[0].page, "01-power")
  assert_eq(p1[0].basis, "value")
  let b2 = match
    load_board_text(board_text + "\n[exception]\nC1 = \"02-mcu\"\n") {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let p2 = place_suggestions(blocks, parts, b2)
  assert_eq(p2[0].page, "02-mcu")
  assert_eq(p2[0].basis, "exception")
}

///|
test "旧形兼容: r4 板件(无放置节)装载+放置面降级(无锚无值信号)" {
  let text = "[meta]\nboard = \"B\"\nrevision = \"A\"\n\n[rule.required_nets]\nnets = []\nseverity = \"violation\"\n\n[rule.single_member]\nallow = []\nseverity = \"info\"\n"
  match load_board_text(text) {
    Ok(b) => {
      assert_eq(b.rail_nets.length(), 0)
      match b.value_threshold {
        None => ()
        Some(_) => fail("应缺省 None")
      }
      let mini = "[\nDESIGNATOR\nC9\nValue\n100nF\n]\n(\n3V3\nC9-1 P\n)\n(\nGND\nC9-2 P\n)\n"
      let blocks = match @auditlib.parse_protel2(mini) {
        Ok(x) => x
        Err(msg) => fail(msg)
      }
      let parts = parts_of(mini)
      let p = place_suggestions(blocks, parts, b)
      assert_eq(p.length(), 1)
      assert_true(!p[0].resolved)
    }
    Err(msg) => fail(msg)
  }
}

///|
test "红脸: targetNode 缺席网必咬(能力实测)+板级 shapes 装载钉" {
  let text = @fs.read_file_to_string("examples/netlist-A.protel2")
  let blocks = match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail(msg)
  }
  let ghost = "@prefix sh: <http://www.w3.org/ns/shacl#> .\n@prefix ex: <http://edafab.example/#> .\n@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .\nex:RequiredNet_GHOST a sh:NodeShape ;\n  sh:targetNode ex:GHOST-24V ;\n  sh:property [ sh:path rdf:type ; sh:hasValue ex:Net ; sh:minCount 1 ;\n    sh:message \"required net absent: GHOST-24V\" ] .\n"
  match load_pack_text(ghost) {
    Ok(shapes) => {
      let rep = @shacl.validate(shacl_data_of(blocks), shapes)
      assert_true(!rep.conforms)
      let mut hits = 0
      for r in rep.results {
        for m in r.messages {
          if m.contains("required net absent: GHOST-24V") {
            hits = hits + 1
          }
        }
      }
      assert_true(hits >= 1)
    }
    Err(msg) => fail(msg)
  }
  let ntext = @fs.read_file_to_string("rules/net_shapes-A.ttl")
  match load_pack_text(ntext) {
    Ok(shapes) => assert_eq(shapes.length(), 35)
    Err(msg) => fail(msg)
  }
}
