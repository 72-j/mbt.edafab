// tui 白盒罐: 键击流全链(headless——cell+step+帧快照, 同包全见
// TuiMsg/cell/tui_update——库方 init_cli_wbtest 同款形)。键击罐
// 走白盒=黑盒 exe driver 对 rabbita cell 链 PanicError 实钉的修正形。
// 金样本径相对仓根(moon test CWD=模块根——sem_test 钉面)。

///|
/// 金样本加载(白盒重定义——跨罐 helper 不跨伪包)。
fn wb_golden() -> TuiModel raise {
  let path = "boards/A/wish-A.md"
  let text = @fs.read_file_to_string(path) catch {
    _ => fail("金样本读红")
  }
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(msg) => fail("金样本解析红: \{msg}")
  }
  probe_model(path, text, doc, assess(text))
}

///|
test "tui: 键击追加流——五列填到 Confirm 帧显形(零写盘段)" {
  let model = wb_golden()
  let app = cell(
    model~,
    update=tui_update,
    view=tui_view,
    subscriptions=tui_subscriptions,
  )
  let emit = Emit::new(_ => ())
  // e 进追加→类目列 Region→Enter(步进)
  let keys : Array[Key] = [Char("e"), Char("R"), Char("e"), Char("g"), Enter]
  for k in keys {
    ignore(app.step(emit, TuiMsg::KeyPressed(k)))
  }
  let snap = Frame::from_node(app.view(), { width: 92, height: 20, }).to_string()
  assert_true(snap.contains("追加 长@N"))
  assert_true(snap.contains("属性"))
  assert_true(snap.contains("已收: 类目（EDA 术语）=Reg"))
}

///|
/// 冲突红脸罐(原黑盒迁入——executable 包黑盒罐面将废, 官方告警实钉):
/// 同键异值拍板预演拒收——W-11 Crystal Frequency 已在册 24MHz。
test "tui: 冲突红脸当场显形——同键异值拍板拒收" {
  let model = wb_golden()
  let r = precheck(model.text, [
    "Crystal（晶振）", "Frequency", "48 MHz", "结构化", "冲突罐面",
  ])
  match r {
    Err(msg) => assert_true(msg.contains("三门红"))
    Ok(_) => fail("冲突应红")
  }
}

///|
/// 写盘对账罐(原黑盒迁入): 发射+读回等——假绿堵刀实弹(tmp 径, 真源不碰)。
test "tui: 写盘对账罐——发射+写讫读回等" {
  let model = wb_golden()
  let new_text = match
    append_wish_row(model.text, model.doc, [
      "Region", "Silk Zone", "罐面演练", "口头", "写盘罐面",
    ]) {
    Ok(t) => t
    Err(msg) => fail("发射红: \{msg}")
  }
  let doc2 = match verify_roundtrip(new_text) {
    Ok(d) => d
    Err(msg) => fail("对账红: \{msg}")
  }
  assert_eq(doc2.rows.length(), model.doc.rows.length() + 1)
  let tmp = "/tmp/edafab-tui-probe.md"
  match write_text(tmp, new_text) {
    Ok(_) => ()
    Err(msg) => fail("写盘红: \{msg}")
  }
  let back = @fs.read_file_to_string(tmp) catch { _ => fail("读回红") }
  assert_eq(back, new_text)
}

///|
/// t3.1 分派四读数: 块标/口语行/:: 拒收/空行+词表内外相提示。
test "t3: composer 分派四读数" {
  match dispatch_input("长@2 加 CAN 接口") {
    OralBlock(cjk, tick, content) => {
      assert_eq(cjk, "长")
      assert_eq(tick, 2)
      assert_eq(content, "加 CAN 接口")
    }
    _ => fail("应 OralBlock")
  }
  match dispatch_input(": 有点发热") {
    OralPlain(c) => assert_eq(c, "有点发热")
    _ => fail("应 OralPlain")
  }
  match dispatch_input(":: 我来转写") {
    AgentReject => ()
    _ => fail("应 AgentReject")
  }
  match dispatch_input("") {
    Empty => ()
    _ => fail("应 Empty")
  }
  match dispatch_input("生@3 试试") {
    Hint(msg) => assert_true(msg.contains("只开 长相"))
    _ => fail("应 Hint(词表内他相)")
  }
  match dispatch_input("缘起@9 试试") {
    Hint(_) => ()
    _ => fail("应 Hint(词表外)")
  }
}

///|
/// t3.1 发射器四读数: 新节/首节非 1 Err/续节/新节 tick+1/乱序 Err。
test "t3: append_oral_line 续节/新节/乱序/首节对账" {
  let base = "## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  match append_oral_line(base, "长", 1, "加 CAN 接口") {
    Ok(t) => {
      assert_true(t.contains("## 长@1 —— 功能追加"))
      assert_true(t.contains(": 加 CAN 接口"))
    }
    Err(m) => fail("应讫: \{m}")
  }
  match append_oral_line(base, "长", 3, "x") {
    Err(m) => assert_true(m.contains("首节须 长@1"))
    Ok(_) => fail("应红")
  }
  let with_long = match append_oral_line(base, "长", 1, "第一笔") {
    Ok(t) => t
    Err(m) => fail("\{m}")
  }
  match append_oral_line(with_long, "长", 1, "第二笔") {
    Ok(t) => assert_true(t.contains(": 第二笔"))
    Err(m) => fail("应续: \{m}")
  }
  match append_oral_line(with_long, "长", 2, "下一节") {
    Ok(t) => assert_true(t.contains("## 长@2 —— 功能追加"))
    Err(m) => fail("应新节: \{m}")
  }
  match append_oral_line(with_long, "长", 3, "x") {
    Err(m) => assert_true(m.contains("刻度乱序"))
    Ok(_) => fail("应红")
  }
}

///|
/// t3.1 键击全链——纯 update 链(零 cell 零渲染——状态机直调罐正形;
/// 帧渲染面=T-GATE 快照烟测盖; cell×深链崩=t2 实钉面绕行)。
/// 盘面真身+status 断言。
test "t3: composer 键击全链——口语块写盘讫" {
  let tmp = "/tmp/edafab-tui-t3.md"
  let base = "## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  match write_text(tmp, base) {
    Err(m) => fail("底座写红: \{m}")
    Ok(_) => ()
  }
  let doc = match @wishlib.parse_wish(base) {
    Ok(d) => d
    Err(m) => fail("\{m}")
  }
  let model = probe_model(tmp, base, doc, assess(base))
  let keys : Array[Key] = [
    Char("长"),
    Char("@"),
    Char("1"),
    Char(" "),
    Char("加"),
    Char(" "),
    Char("C"),
    Char("A"),
    Char("N"),
    Char(" "),
    Char("接"),
    Char("口"),
    Enter,
  ]
  let emit = Emit::new(_ => ())
  let mut m = model
  for k in keys {
    let (_, m2) = tui_update(emit, TuiMsg::KeyPressed(k), m)
    m = m2
  }
  if !m.status.contains("口语块讫") {
    fail("status=[\{m.status}] input=[\{m.input_line}] disk-check-next")
  }
  let disk = @fs.read_file_to_string(tmp) catch { _ => fail("盘面读红") }
  assert_true(disk.contains("## 长@1 —— 功能追加"))
  assert_true(disk.contains(": 加 CAN 接口"))
  assert_eq(m.doc.rows.length(), 1)
  assert_true(m.verdict.orals == 1)
}

///|
/// t3.1 :: 冒充拒收——纯 update 链(治理律红脸 status 断言)。
test "t3: :: 冒充拒收红脸帧" {
  let tmp = "/tmp/edafab-tui-t3.md"
  let base = "## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  let doc = match @wishlib.parse_wish(base) {
    Ok(d) => d
    Err(m) => fail("\{m}")
  }
  let model = probe_model(tmp, base, doc, assess(base))
  let keys : Array[Key] = [
    Char(":"),
    Char(":"),
    Char(" "),
    Char("我"),
    Char("来"),
    Enter,
  ]
  let emit = Emit::new(_ => ())
  let mut m = model
  for k in keys {
    let (_, m2) = tui_update(emit, TuiMsg::KeyPressed(k), m)
    m = m2
  }
  if !m.status.contains("agents 禁冒充") {
    fail("status=[\{m.status}] input=[\{m.input_line}]")
  }
}

///|
/// t3.3 tick reload 罐: 盘面外改(agents 行)→reload→编辑态保。
test "t3: tick reload——agents 行显形+draft 保" {
  let tmp = "/tmp/edafab-tui-t3.md"
  let base = "## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  let doc = match @wishlib.parse_wish(base) {
    Ok(d) => d
    Err(m) => fail("\{m}")
  }
  let model = probe_model(tmp, base, doc, assess(base))
  let mid = {
    ..model,
    mode: AppendStep(2),
    draft: ["Crystal（晶振）", "Frequency"],
    input_line: "半行",
  }
  let agent_text = base + ": agents 补充一行\n"
  @fs.write_string_to_file(tmp, agent_text) catch {
    _ => fail("agents 写红")
  }
  match reload_if_changed(mid) {
    Some(m2) => {
      assert_true(m2.text.contains("agents 补充一行"))
      assert_eq(m2.draft.length(), 2)
      assert_eq(m2.input_line, "半行")
      let is_step = match m2.mode {
        AppendStep(_) => true
        _ => false
      }
      assert_true(is_step)
    }
    None => fail("盘面变了应 reload")
  }
  let m2 = match reload_if_changed(mid) {
    Some(x) => x
    None => mid
  }
  assert_true(reload_if_changed(m2) is None)
}

///|
/// t4 立卷发射器罐: 缘起照录/骨架/机器注——金样本对账形。
test "t4: scaffold_wish 缘起照录+骨架+机器注" {
  let doc = scaffold_wish("esp的电子手表", "espw")
  assert_true(doc.contains("# wish-A —— espw 生命卷"))
  assert_true(doc.contains("## 缘起@0 —— 口语许愿"))
  assert_true(doc.contains("esp的电子手表"))
  assert_true(doc.contains("追加勿改史"))
  assert_true(doc.contains("行协议：`: `=用户口语行"))
  assert_true(doc.contains("状态回显：当前相=末节相 → 缘起@0"))
  // 立卷=合法生命卷（解析绿——零门红）
  match @wishlib.parse_wish(doc) {
    Ok(d) => {
      assert_eq(d.sections.length(), 1)
      // 缘起=裸正文行(不计数——金样本同形: 口语计数=: 前缀行)
      assert_eq(d.oral_user, 0)
    }
    Err(m) => fail("立卷解析红: \{m}")
  }
  // w5 门绿（缘起=词表外容差不判）
  let rep = @w5.check(split_blocks(doc))
  assert_eq(rep.violations.length(), 0)
}

///|
/// t4 args 决策罐: 立卷/无参/slug 缺省/缺 origin 四读数。
test "t4: parse_tui_args 四读数" {
  let argv0 = ["tui.exe"]
  match parse_tui_args(argv0) {
    Ok(Default) => ()
    _ => fail("应 Default")
  }
  let argv1 = ["tui.exe", "--", "wish", "esp的电子手表", "--slug", "espw"]
  match parse_tui_args(argv1) {
    Ok(Scaffold(origin, slug)) => {
      assert_eq(origin, "esp的电子手表")
      assert_eq(slug, "espw")
    }
    _ => fail("应 Scaffold")
  }
  let argv2 = ["tui.exe", "--", "wish", "电子表"]
  match parse_tui_args(argv2) {
    Ok(Scaffold(origin, slug)) => {
      assert_eq(origin, "电子表")
      assert_eq(slug, "new")
    }
    _ => fail("应缺省 slug=new")
  }
  match parse_tui_args(["tui.exe", "--", "wish"]) {
    Err(m) => assert_true(m.contains("缺缘起"))
    _ => fail("应红")
  }
}

///|
/// t4 默认扫罐: boards/A 命中（CWD=仓根——sem_test 钉面）。
test "t4: default_wish_path 命中 boards/A" {
  let p = default_wish_path() catch { _ => fail("扫红") }
  match p {
    Some(p) => assert_true(p.has_prefix("boards/") && p.contains("wish-A.md"))
    None => fail("boards/A 应命中")
  }
}

///|
/// t4 真源清单罐: 九件位次+板键插值。
test "t4: src_doc_list 九件+板键插值" {
  let docs = src_doc_list("espw")
  assert_eq(docs.length(), 9)
  assert_eq(docs[0].0, "芯片事实")
  assert_true(docs[0].1.contains("chips/"))
  assert_true(docs[2].1 == "boards/espw/wish-A.md")
  assert_true(docs[2].0 == "意图")
  assert_true(docs[4].1 == "boards/espw/sizes.toml")
  assert_eq(docs[8].0, "宪法")
}

///|
/// t4 doc_tail 罐: 末窗/scroll 到顶/缺席显形三读数。
test "t4: doc_tail 末窗/scroll/缺席" {
  let tmp = "/tmp/edafab-tui-src.md"
  let body = "L1\nL2\nL3\nL4\nL5"
  @fs.write_string_to_file(tmp, body) catch {
    _ => fail("写红")
  }
  // 末 2 行
  let t2 = doc_tail(tmp, 2, 0)
  assert_eq(t2.length(), 2)
  assert_eq(t2[0], "L4")
  assert_eq(t2[1], "L5")
  // scroll=3→到顶咬合
  let t3 = doc_tail(tmp, 2, 3)
  assert_eq(t3[0], "L1")
  // scroll 超顶=到顶显形
  let t4 = doc_tail(tmp, 2, 99)
  assert_true(t4[1] == "(到顶)")
  // 缺席径=显形不猜
  let miss = doc_tail("/tmp/edafab-absent-x.csv", 2, 0)
  assert_eq(miss[0], "(缺席)")
}

///|
/// t5 收@N 判词读数罐: 受理/不收计数(判词词入标题=人唯笔——w5
/// parse_verdict 面对账)。
test "t5: 收@N 判词读数——受理/不收/未收" {
  let text = "## 缘起@0 —— 口语\n\n想。\n\n## 收@1 受理 —— 交付收割\n\n清单。\n\n## 收@2 不收 —— 拒因\n\n内容。\n"
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(m) => fail("\{m}")
  }
  let v = assess(text)
  assert_eq(v.shou_accept, 1)
  assert_eq(v.shou_abandon, 1)
  ignore(doc)
}

///|
test "t5: 未收卷=零收计数" {
  let text = "## 缘起@0 —— 口语\n\n想。\n\n## 生@1 —— 创立\n\n| W-01 | Board | Size | 62 | 结构化 | 卷 |\n"
  let v = assess(text)
  assert_eq(v.shou_accept, 0)
  assert_eq(v.shou_abandon, 0)
}
