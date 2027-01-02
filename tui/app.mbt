// app: Elm 组装(cell/update/view/subscriptions)+main 入口——
// rabbita_tui 官方形(init-cli 模板)。v1 path 硬编码金样本径
// (CWD=仓根跑 moon run tui --target native; --file 旗候拍)。

///|
using @rabbita_tui {
  cell,
  text,
  vstack,
  type Cmd,
  type Emit,
  type Frame,
  type Key,
  type Node,
  type ProgramOptions,
  type Sub,
}

///|
using @widgets {type TextInput}

///|
/// TUI 全局态(编辑器全局——Mode/TextInput/draft 住本 struct)。
pub(all) struct TuiModel {
  path : String
  text : String // 现卷全文(写讫对账真源)
  doc : @wishlib.WishDoc
  mode : Mode
  field : @widgets.TextInput // 当前步进列(placeholder=列标签)
  draft : Array[String] // 五列收集(类目/属性/值/形/出处)
  verdict : TuiVerdict
  status : String // 状态行(红脸/讫行)
}

///|
/// Msg v1 单键流(resize/paste 候拍——Sub 三面库方现成)。
#derive(Eq, Debug)
enum TuiMsg {
  KeyPressed(Key)
}

///|
/// update: Browse(e 进追加/q 退)/AppendStep(编辑+Enter 步进+Esc) /
/// AppendConfirm(Enter 拍板+Esc)——Cmd::quit 照 init-cli Ctrl("c")。
fn tui_update(
  _emit : Emit[TuiMsg],
  msg : TuiMsg,
  model : TuiModel,
) -> (Cmd, TuiModel) {
  match msg {
    TuiMsg::KeyPressed(key) =>
      match model.mode {
        Browse =>
          match key {
            Char("e") => {
              let field = TextInput(placeholder=field_labels[0])
              (
                Cmd::none(),
                { ..model, mode: AppendStep(0), field, status: "", },
              )
            }
            Char("q") => (Cmd::quit(), model)
            Ctrl("c") => (Cmd::quit(), model)
            _ => (Cmd::none(), model)
          }
        AppendStep(_) =>
          match key {
            Enter => (Cmd::none(), step_enter(model))
            Escape => (Cmd::none(), step_cancel(model))
            _ => (Cmd::none(), step_edit(model, key))
          }
        AppendConfirm =>
          match key {
            Enter => (Cmd::none(), confirm_commit(model))
            Escape => (Cmd::none(), step_cancel(model))
            _ => (Cmd::none(), model)
          }
      }
  }
}

///|
/// view: 模式分帧(浏览/步进/拍板)。
fn tui_view(model : TuiModel) -> Node {
  match model.mode {
    Browse => browse_view(model)
    AppendStep(_) => step_view(model)
    AppendConfirm => confirm_view(model)
  }
}

///|
/// subscriptions: 键订阅 v1 唯一面。
fn tui_subscriptions(_model : TuiModel) -> Sub[TuiMsg] {
  Sub::batch([Sub::keys(key => TuiMsg::KeyPressed(key))])
}

///|
/// 静态快照(罐/headless 断言面——init-cli fallback 同款形)。
pub fn tui_snapshot(model : TuiModel, keys : Array[Key]) -> String {
  let app = cell(
    model~,
    update=tui_update,
    view=tui_view,
    subscriptions=tui_subscriptions,
  )
  let emit = Emit::new(_ => ())
  for k in keys {
    ignore(app.step(emit, TuiMsg::KeyPressed(k)))
  }
  Frame::from_node(app.view(), { width: 92, height: 20, }).to_string()
}

///|
/// 罐分段插桩面(T2~T4 逐段定位——崩点二分刀): cell 构造+单 step。
pub fn probe_cell(model : TuiModel) -> @rabbita_tui.Program[TuiModel, TuiMsg] {
  cell(
    model~,
    update=tui_update,
    view=tui_view,
    subscriptions=tui_subscriptions,
  )
}

///|
/// headless 罐构造面(黑盒罐用——加载金样本→Model)。
pub fn probe_model(
  path : String,
  text : String,
  doc : @wishlib.WishDoc,
  verdict : TuiVerdict,
) -> TuiModel {
  {
    path,
    text,
    doc,
    mode: Browse,
    field: TextInput(placeholder=field_labels[0]),
    draft: [],
    verdict,
    status: "",
  }
}

///|
/// main: 加载→cell 跑——NotATty 三臂降级照 init-cli 官方形。
#coverage.skip
fn main {
  let path = "boards/A/wish-A.md"
  let model = match load_wish(path) {
    Ok((text, doc, verdict)) => probe_model(path, text, doc, verdict)
    Err(msg) => {
      println("edafab-tui: \{msg}")
      return
    }
  }
  let app = cell(
    model~,
    update=tui_update,
    view=tui_view,
    subscriptions=tui_subscriptions,
  )
  app.run_with_options(ProgramOptions::inline().hide_cursor(true)) catch {
    NotATty(_) => println(tui_snapshot(model, []))
    NativeError(message) =>
      println("终端错: \{message}\n\{tui_snapshot(model, [])}")
    UnsupportedPlatform => println("需 POSIX native 终端")
  }
}
