// editor: 长@N 追加向导步进状态机(纯函数——零 I/O 可罐)。五列步进
// [类目/属性/值/形/出处]+Confirm 拍板——init-cli step 状态机同款;
// 只增不改=本状态机只有追加流, 无编辑流(宪法 UI 化非旁路); `: `
// 口语行=Browse 帧提示用户在卷文件写(亲笔面只引导不代写)。

///|
/// 壳模式: Browse=浏览帧 / AppendStep(n)=追加向导第 n 列 /
/// AppendConfirm=六列预览拍板。
pub(all) enum Mode {
  Browse
  AppendStep(Int32)
  AppendConfirm
}

///|
/// 向导五列标签(id 自动递增不入向导——W-xx 全局唯一机派)。
pub let field_labels : Array[String] = [
  "类目（EDA 术语）", "属性", "值", "形（结构化/口头）", "出处",
]

///|
/// 步进键接线: 字符/Backspace 进当前列 TextInput——init-cli
/// edit_current 同款分发形。
pub fn step_edit(model : TuiModel, key : Key) -> TuiModel {
  {
    ..model,
    field: model.field.update(@widgets.TextInputMsg::TextInputKey(key)),
  }
}

///|
/// Enter 步进: n<4 收列进下一步; n=4 收列进 Confirm; 空值列=红脸
/// 状态行(拒进——空类目/空值列=登记违章面)。
pub fn step_enter(model : TuiModel) -> TuiModel {
  match model.mode {
    AppendStep(n) => {
      let v = model.field.value
      if v.length() == 0 {
        return {
          ..model,
          status: "\{field_labels[n]} 为空——空值列拒收(登记违章面)",
        }
      }
      let draft = model.draft
      draft.push(v)
      let field = TextInput(placeholder=field_labels[n + 1])
      if n + 1 < field_labels.length() {
        { ..model, draft, field, mode: AppendStep(n + 1), status: "", }
      } else {
        let field2 = TextInput(placeholder="拍板")
        { ..model, draft, field: field2, mode: AppendConfirm, status: "", }
      }
    }
    _ => model
  }
}

///|
/// Esc 回浏览(丢 draft)。
pub fn step_cancel(model : TuiModel) -> TuiModel {
  {
    ..model,
    mode: Browse,
    draft: [],
    field: TextInput(placeholder=field_labels[0]),
    status: "",
  }
}

///|
/// 拍板(Confirm+Enter): 冲突预查(三门红脸当场显形=TUI 独有增量)→
/// 发射→写讫对账→写盘→全卷重载。写盘 IOError=红脸拒收(原卷不动)。
/// 全链任一红=留 Confirm 带红脸行; 绿=回 Browse+status 讫行。
pub fn confirm_commit(model : TuiModel) -> TuiModel {
  let cells = model.draft
  match precheck(model.text, cells) {
    Err(msg) => { ..model, status: msg, }
    Ok(_) =>
      match append_wish_row(model.text, model.doc, cells) {
        Err(msg) => { ..model, status: "发射红: \{msg}", }
        Ok(new_text) =>
          match verify_roundtrip(new_text) {
            Err(msg) => { ..model, status: "对账红(拒写): \{msg}", }
            Ok(new_doc) =>
              // 写盘——真源写入权面(写=发射器+对账+读回三半齐)
              match write_text(model.path, new_text) {
                Err(msg) => { ..model, status: msg, }
                Ok(_) => {
                  let v = assess(new_text)
                  {
                    ..model,
                    text: new_text,
                    doc: new_doc,
                    verdict: v,
                    mode: Browse,
                    draft: [],
                    field: TextInput(placeholder=field_labels[0]),
                    status: "追加 \{next_wish_id(model.doc)} 讫(写讫对账绿)",
                  }
                }
              }
          }
      }
  }
}

///|
/// 写盘刀——**假绿堵刀=读回对账**(写=发射器+对账+读回三半:
/// write 面读回不等即红, 静默吞错无处藏); IOError 印刷=带径。
pub fn write_text(path : String, text : String) -> Result[Unit, String] {
  // catch 臂 return 转接=错误面三律①缝形(臂 Unit 型齐); IOError
  // 印刷面=带径不带 err(x/fs.IOError 无 to_string——判词面径即坐标)
  @fs.write_string_to_file(path, text) catch {
    _ => return Err("写盘红: \{path}")
  }
  let back = @fs.read_file_to_string(path) catch {
    _ => return Err("读回红: \{path}")
  }
  if back == text {
    Ok(())
  } else {
    Err("写盘假绿(读回不等)")
  }
}

///|
/// 加载面(main 用): 读盘→parse——红=Err 带原话(帧显形)。
pub fn load_wish(
  path : String,
) -> Result[(String, @wishlib.WishDoc, TuiVerdict), String] {
  let text = @fs.read_file_to_string(path) catch {
    _ => return Err("读盘红: \{path}")
  }
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(msg) => return Err("解析红: \{msg}")
  }
  Ok((text, doc, assess(text)))
}

///|
/// reload 纯函数面(盘面文本→重载 Model——draft/input_line/mode 保,
/// 编辑态不动; 解析红=None 如实显形)。t3.3 tick 与写前乐观锁共用。
pub fn reload_model(model : TuiModel, disk_text : String) -> TuiModel? {
  match @wishlib.parse_wish(disk_text) {
    Ok(d) =>
      Some({ ..model, text: disk_text, doc: d, verdict: assess(disk_text), })
    Err(_) => None
  }
}

///|
/// 盘面变更判+重载(tick 面——内容比较判变, x/fs 无 stat/mtime 面零新
/// API 依赖; 8KB/2s 零负担)。IOError(盘暂缺)=None 保态续链。
pub fn reload_if_changed(model : TuiModel) -> TuiModel? {
  let disk = @fs.read_file_to_string(model.path) catch { _ => return None }
  if disk == model.text {
    return None
  }
  reload_model(model, disk)
}

///|
/// composer 分派臂(Browse 模式 Enter)——前缀咬判词→写盘链。
/// :: 拒收=agents 禁冒充(治理律 UI 化); 写盘链=乐观锁(写前盘面对账
/// ——变了=重载拒写)+发射+对账+读回三半+重载。
pub fn composer_enter(model : TuiModel) -> TuiModel {
  match dispatch_input(model.input_line) {
    Empty => { ..model, status: "", }
    AgentReject =>
      {
        ..model,
        status: "红脸: :: 前缀=agent 代笔层(治理律——agents 禁冒充)",
      }
    Hint(msg) => { ..model, status: msg, }
    OralPlain(content) =>
      match append_plain_last(model.text, model.doc, content) {
        Err(msg) => { ..model, status: msg, }
        Ok(new_text) => commit_reload(model, new_text, "口语行讫")
      }
    OralBlock(phase, tick, content) =>
      match append_oral_line(model.text, phase, tick, content) {
        Err(msg) => { ..model, status: msg, }
        Ok(new_text) => commit_reload(model, new_text, "口语块讫")
      }
  }
}

///|
/// 写盘链公共面(confirm_commit 同款抽): 乐观锁(盘面 vs 工作本——变了
/// =重载拒写)→对账→写盘→重载(编辑态保)。
pub fn commit_reload(
  model : TuiModel,
  new_text : String,
  done : String,
) -> TuiModel {
  let disk = @fs.read_file_to_string(model.path) catch { _ => model.text }
  if disk != model.text {
    match reload_model(model, disk) {
      Some(m2) =>
        {
          ..m2,
          status: "盘面已更新(agents 写入)——已重载, 请重敲",
        }
      None => { ..model, status: "盘面已更新且解析红——重敲", }
    }
  } else {
    match verify_roundtrip(new_text) {
      Err(msg) => { ..model, status: "对账红(拒写): \{msg}", }
      Ok(_new_doc) =>
        match write_text(model.path, new_text) {
          Err(msg) => { ..model, status: msg, }
          Ok(_) =>
            match reload_model(model, new_text) {
              Some(m2) => { ..m2, status: "\{done}(写讫对账绿)", }
              None => { ..model, status: "\{done} 但重载红", }
            }
        }
    }
  }
}
