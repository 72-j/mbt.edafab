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
