// app: Elm 组装(cell/update/view/subscriptions)+main 入口——
// rabbita_tui 官方形(init-cli 模板)。v1 path 硬编码金样本径
// (CWD=仓根跑 moon run tui --target native; --file 旗候拍)。

///|
using @rabbita_tui {
  cell,
  delay,
  hstack,
  text,
  vstack,
  type Size,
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
/// 视图模式(Table=愿望表 / Source=md 源文末窗)——Tab 切。
pub(all) enum ViewMode {
  VTable
  VSource
}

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
  input_line : String // composer 输入行(Browse 常驻——t3.1)
  view_mode : ViewMode // Table/Source 切(Tab——t3.2)
  term : Size // 终端尺寸(全屏布局——resize 订阅; 非 tty={92,20})
  src_idx : Int32 // 真源文档清单轮切(o 键)
  src_scroll : Int32 // 真源文档内容滚(Up/Down)
}

///|
/// Msg v1 单键流(resize/paste 候拍——Sub 三面库方现成)。
#derive(Eq, Debug)
enum TuiMsg {
  KeyPressed(Key)
  Tick
  Resized(Size)
}

///|
/// update: Browse(e 进追加/q 退)/AppendStep(编辑+Enter 步进+Esc) /
/// AppendConfirm(Enter 拍板+Esc)——Cmd::quit 照 init-cli Ctrl("c")。
fn tui_update(
  emit : Emit[TuiMsg],
  msg : TuiMsg,
  model : TuiModel,
) -> (Cmd, TuiModel) {
  match msg {
    TuiMsg::KeyPressed(key) =>
      match model.mode {
        Browse =>
          match key {
            Enter => (Cmd::none(), composer_enter(model))
            Escape => (Cmd::none(), { ..model, input_line: "", status: "", })
            Backspace =>
              (
                Cmd::none(),
                { ..model, input_line: drop_last_char(model.input_line), },
              )
            Tab =>
              (
                Cmd::none(),
                { ..model, view_mode: toggle_view(model.view_mode), },
              )
            Ctrl("c") => (Cmd::quit(), model)
            Char("o") =>
              if model.input_line.length() == 0 {
                // 真源文档轮切(清单循环)
                let n = src_doc_count(model)
                (Cmd::none(), { ..model, src_idx: (model.src_idx + 1) % n, })
              } else {
                (Cmd::none(), { ..model, input_line: model.input_line + "o", })
              }
            Char(c) =>
              if model.input_line.length() == 0 && c == "e" {
                let field = TextInput(placeholder=field_labels[0])
                (
                  Cmd::none(),
                  { ..model, mode: AppendStep(0), field, status: "", },
                )
              } else if model.input_line.length() == 0 && c == "q" {
                (Cmd::quit(), model)
              } else {
                (Cmd::none(), { ..model, input_line: model.input_line + c, })
              }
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
    TuiMsg::Resized(size) =>
      // 全屏随终端(resize 订阅——term 更新, 编辑态保)
      (Cmd::none(), { ..model, term: size, })
    TuiMsg::Tick =>
      // t3.3: 内容比较判变 reload(编辑态保)——agents 行过门(内联
      // 三门+w5 违例红帧)——tick 链 re-arm(init-cli GenerateTick 同款)
      match reload_if_changed(model) {
        Some(m2) => (delay(emit(TuiMsg::Tick), 2000), m2)
        None => (delay(emit(TuiMsg::Tick), 2000), model)
      }
  }
}

///|
/// view: 模式分帧(浏览/步进/拍板)。
fn tui_view(model : TuiModel) -> Node {
  fullscreen_view(model)
}

///|
/// subscriptions: 键订阅 v1 唯一面。
fn tui_subscriptions(_model : TuiModel) -> Sub[TuiMsg] {
  Sub::batch([
    Sub::keys(key => TuiMsg::KeyPressed(key)),
    Sub::resize(size => TuiMsg::Resized(size)),
  ])
}

///|
/// composer 删尾(String 切片按 UTF-16 unit——CJK BMP 单 unit ✓,
/// emoji 双 unit 破=v1 候证注)。
fn drop_last_char(s : String) -> String {
  let n = s.length()
  if n == 0 {
    return s
  }
  s[0:n - 1].to_owned()
}

///|
/// 视图切换。
fn toggle_view(v : ViewMode) -> ViewMode {
  match v {
    VTable => VSource
    VSource => VTable
  }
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
  Frame::from_node(app.view(), {
    width: model.term.width,
    height: model.term.height,
  }).to_string()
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
  // term 缺省={92,20}(罐/非 tty 形——真机 main 填 terminal_size)
  probe_model_with(path, text, doc, verdict, { width: 92, height: 20, })
}

///|
/// term 显式构造(真机 main——terminal_size 面)。
pub fn probe_model_with(
  path : String,
  text : String,
  doc : @wishlib.WishDoc,
  verdict : TuiVerdict,
  term : Size,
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
    input_line: "",
    view_mode: VTable,
    term,
    src_idx: 0,
    src_scroll: 0,
  }
}

///|
/// main: 加载→cell 跑——NotATty 三臂降级照 init-cli 官方形。
#coverage.skip
fn main {
  // argv 决策链: -- wish <origin> [--slug <s>]=立卷→TUI / 无参=目录扫
  // (boards/*/wish-A.md 字母序首——零命中=现役径显形)
  let argv = @env.args()
  let path = match parse_tui_args(argv) {
    Err(msg) => {
      println("edafab-tui: \{msg}")
      return
    }
    Ok(Scaffold(origin, slug)) => {
      let dir = "boards/\{slug}"
      let p = "\{dir}/wish-A.md"
      // is_file 对缺径 raise(x/fs 面语义——非 false)——catch 归 false
      let exists = @fs.is_file(p) catch { _ => false }
      if exists {
        println("edafab-tui: 径已在 \{p}——换 --slug 或直接进")
      } else {
        @fs.create_dir(dir) catch {
          _ => {
            println("edafab-tui: 建目录红 \{dir}")
            return
          }
        }
        @fs.write_string_to_file(p, scaffold_wish(origin, slug))
        println(
          "edafab-tui: 立卷讫 \{p}(缘起@0 照录——composer 敲 长@1 内容 续)",
        )
      }
      p
    }
    Ok(Default) => {
      let scanned = default_wish_path() catch { _ => None }
      match scanned {
        Some(p) => p
        None => "boards/A/wish-A.md"
      }
    }
  }
  let term = @rabbita_tui.terminal_size() catch {
    _ => { width: 92, height: 20, }
  }
  let model = match load_wish(path) {
    Ok((text, doc, verdict)) => probe_model_with(path, text, doc, verdict, term)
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
