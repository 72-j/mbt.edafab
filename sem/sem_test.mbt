// sem 黑盒罐: 对拍(BGP 判词 ↔ auditlib 网块恒等)+回环验(Turtle 发射
// →gen_trig 再解析守恒)+红脸(重连注入必咬)。金样本=examples/
// netlist-A.protel2(spec §七 真源链, 只读不拷贝); moon test CWD=
// module root(/tmp/cwdprobe 实勘 2026-12-25)——径相对仓根写。

///|
/// 金样本网块(真源直读)。
fn golden_blocks() -> Array[@auditlib.NetBlock] raise {
  let text = @fs.read_file_to_string("examples/netlist-A.protel2")
  match @auditlib.parse_protel2(text) {
    Ok(b) => b
    Err(msg) => fail("金样本解析红: \{msg}")
  }
}

///|
test "对拍: BGP 判词 ↔ auditlib 网块恒等(金样本 60/54/2/0)" {
  let blocks = golden_blocks()
  let seen : Map[String, Bool] = Map([])
  let mut uniq_nets = 0
  for b in blocks {
    match seen.get(b.name) {
      None => {
        seen[b.name] = true
        uniq_nets = uniq_nets + 1
      }
      Some(_) => ()
    }
  }
  assert_eq(uniq_nets, 60)
  let ds = @sem.build_dataset(blocks)
  // ① 网集恒等
  let nets = @sem.distinct_nets(ds)
  assert_eq(nets.length(), uniq_nets)
  // ② 逐网成员集恒等(RDF 集合语义: 序不敏感+去重对账)
  let mbn = @sem.members_by_net(ds)
  for b in blocks {
    let got = match mbn.get(b.name) {
      Some(a) => a
      None => fail("网缺席红: \{b.name}")
    }
    let want : Array[String] = []
    let wseen : Map[String, Bool] = Map([])
    for m in b.members {
      match wseen.get(m) {
        None => {
          wseen[m] = true
          want.push(m)
        }
        Some(_) => ()
      }
    }
    want.sort_by(@sem.lex_cmp)
    assert_eq(got.length(), want.length())
    for i in 0..<want.length() {
      assert_eq(got[i], want[i])
    }
  }
  // ③ 重连恒等(audit ①全局 U1 脚重连查语义对拍——双面 0)
  assert_eq(@sem.reconnect_pairs(ds).length(), 0)
  // ④ 单成员网恒等(audit singles=2 钉, spec §二)
  let singles = @sem.single_member_nets(ds)
  let audit_singles : Array[String] = []
  for b in blocks {
    if b.members.length() == 1 {
      audit_singles.push(b.name)
    }
  }
  audit_singles.sort_by(@sem.lex_cmp)
  assert_eq(singles.length(), audit_singles.length())
  assert_eq(singles.length(), 2)
  for i in 0..<singles.length() {
    assert_eq(singles[i], audit_singles[i])
  }
  // ⑤ 组件恒等(连通图 52=推导面=BGP 面; DESIGNATOR 面 54 差
  // LED1/LED2 零网未接线——摆位役「LED1/2 接 GPIO 候定」设计事实)
  let comps = @sem.components(ds)
  assert_eq(comps.length(), 52)
  let derived = @sem.components_of(blocks)
  assert_eq(derived.length(), 52)
  derived.sort_by(@sem.lex_cmp)
  for i in 0..<comps.length() {
    assert_eq(comps[i], derived[i])
  }
}

///|
test "红脸: 重连注入必咬(一脚两网——probe 漂移案同形)" {
  let blocks = golden_blocks()
  let mut injected = false
  for b in blocks {
    if b.name == "3V3" {
      b.members.push("U1-6")
      injected = true
    }
  }
  assert_true(injected)
  let ds = @sem.build_dataset(blocks)
  let rc = @sem.reconnect_pairs(ds)
  assert_eq(rc.length(), 1)
  match rc[0] {
    (pin, n1, n2) => {
      assert_eq(pin, "U1-6")
      assert_true(n1 == "3V3" || n2 == "3V3")
    }
  }
}

///|
test "回环验: Turtle 发射 → gen_trig 再解析 → 三元组守恒" {
  let blocks = golden_blocks()
  let comps = @sem.components_of(blocks)
  let seen : Map[String, Bool] = Map([])
  let mut uniq_nets = 0
  let mut member_total = 0
  for b in blocks {
    member_total = member_total + b.members.length()
    match seen.get(b.name) {
      None => {
        seen[b.name] = true
        uniq_nets = uniq_nets + 1
      }
      Some(_) => ()
    }
  }
  let ttl = @sem.emit_turtle(blocks)
  // ASCII 面逐字节(词表全 ASCII——发射刀契约)
  let bytes : Array[Byte] = []
  for k in 0..<ttl.length() {
    bytes.push(ttl[k].to_int().to_byte())
  }
  let engine = @gen_trig.TrigEngine::from_bytes(bytes, dialect=@gen_trig.Turtle)
  let slice = @gen_trig.TrigSliceParser::new(engine, bytes[:], lenient=true)
  let (spans, perrs) = slice.parse_all()
  assert_eq(perrs.length(), 0)
  let mat = @gen_trig.TrigMaterializer::new(
    bytes[:],
    slice.prefixes(),
    bases=slice.bases(),
  )
  let (quads, merrs) = mat.materialize_all(spans)
  assert_eq(merrs.length(), 0)
  // 守恒: 组件 type + 网 type + inNet + hasPin(发射行=逐成员一行,
  // 计数按行守恒)
  assert_eq(quads.length(), comps.length() + uniq_nets + member_total * 2)
  assert_true(quads.length() > 0)
}
