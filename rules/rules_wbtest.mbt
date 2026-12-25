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
    }
    Err(msg) => fail(msg)
  }
}

///|
test "golden 全链: 三面零违例+对照面读数钉(52/60/238/0)" {
  let r = build_report(
    "examples/netlist-A.protel2", "rules/board-A.toml", "rules/packs",
  )
  assert_true(r.conforms)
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
  assert_true(emit_anchor(r).has_prefix("RULES-REPORT: PASS"))
  assert_true(emit_anchor(r).contains("board_hits=0"))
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
