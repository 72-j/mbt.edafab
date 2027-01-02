// panes: 视图(Model→Node)——Browse 相账帧/向导步进帧/Confirm 拍板帧。
// 判词人话行=v.line(verdict.assess 现成); 愿望表=widgets table 现成;
// 状态图=is_sealed/volumes 封卷新维度(t1 勘定卷)+emit_status 同款
// 相账行。

///|
/// Browse 浏览帧: 标题+相账行+愿望表+判词行+键提示状态行。
pub fn browse_view(model : TuiModel) -> Node {
  let doc = model.doc
  // 相账行(节头序列——emit_status 同款)
  let mut sec_line = ""
  for sc in doc.sections {
    if sec_line != "" {
      sec_line = sec_line + " "
    }
    sec_line = sec_line + "\{sc.phase}@\{sc.num}"
  }
  let cols : Array[@widgets.TableColumn] = [
    { title: "id", width: 5, },
    { title: "类目", width: 13, },
    { title: "属性", width: 10, },
    { title: "值", width: 12, },
    { title: "形", width: 6, },
    { title: "出处", width: 8, },
  ]
  let rows : Array[Array[String]] = []
  for r in doc.rows {
    rows.push([r.id, r.category, r.attr, r.value, r.kind, r.source])
  }
  let total_w = model.term.width
  let right_w = total_w * 3 / 10
  let left_w = total_w - right_w
  let tbl_h = model.term.height - 8
  // 表域恒 tbl_h 行(宿主硬截/填——widget height 参=软限实证 61 截图:
  // 行多溢出撕裂 border/行少域缩=composer 浮——硬域=composer 钉底)
  let shown : Array[Array[String]] = []
  for i in 0..<tbl_h {
    if i < rows.length() {
      shown.push(rows[i])
    } else {
      shown.push(["", "", "", "", "", ""])
    }
  }
  let tbl = if rows.length() > 0 {
    @widgets.table(columns=cols, rows=shown, size={
      width: left_w - 2,
      height: tbl_h,
    })
  } else {
    text("(零愿望行——composer 敲 长@1 内容 建节)")
  }
  let main_h = model.term.height - 1
  let left = panel("生命卷 \{model.path}", left_w, main_h, [
    text("相节: \{sec_line} · 待转写 \{doc.oral_user + doc.oral_agent}"),
    tbl,
    @widgets.status_line(
      left="e 向导 · q 退 · Tab 切源文 · Enter 提交",
      right=model.status,
      width=left_w - 2,
    ),
    composer_view(model, left_w - 4),
  ])
  hstack(gap=0, [left, src_view(model, right_w, main_h)])
}

///|
/// 全屏总装(t4): hstack 双窗(左 70% 编辑/右 30% 真源浏览, gap=0 紧贴)
/// +底部状态区(全宽一行——判词/w5/相/status 四读数)。
pub fn fullscreen_view(model : TuiModel) -> Node {
  let total = model.term.width
  let main = match model.mode {
    Browse =>
      match model.view_mode {
        VTable => browse_view(model)
        VSource => source_view(model)
      }
    AppendStep(_) => step_view(model)
    AppendConfirm => confirm_view(model)
  }
  vstack(gap=0, [main, status_bar(model, total)])
}

///|
/// 向导步进帧: 步进标题+当前列 TextInput+已收集列回显+Esc 提示。
pub fn step_view(model : TuiModel) -> Node {
  let mut collected = ""
  for i, c in model.draft {
    if i > 0 {
      collected = collected + " | "
    }
    collected = collected + "\{field_labels[i]}=\{c}"
  }
  let n = match model.mode {
    AppendStep(n) => n
    _ => 0
  }
  vstack(gap=1, [
    text("== 追加 长@N —— 第 \{n + 1}/\{field_labels.length()} 列 =="),
    text("\{field_labels[n]}:"),
    model.field.view(width=40),
    text("已收: \{collected}"),
    text("Enter 下一列 · Esc 放弃"),
    @widgets.status_line(left="", right=model.status, width=60),
  ])
}

///|
/// Confirm 拍板帧: 六列预览(id 机派+五列)+拍板提示。
pub fn confirm_view(model : TuiModel) -> Node {
  let id = next_wish_id(model.doc)
  let lines : Array[Node] = []
  lines.push(text("== 拍板预览 —— \{id} =="))
  for i, c in model.draft {
    lines.push(text("\{field_labels[i]}: \{c}"))
  }
  lines.push(text(" "))
  lines.push(
    text("Enter 拍板追加(实时三门+写讫对账) · Esc 放弃"),
  )
  lines.push(@widgets.status_line(left="", right=model.status, width=60))
  vstack(gap=0, lines)
}

///|
/// panel 组装(init-cli 同款——Rounded 边框+size 面; 零色=终端本色
/// 简洁形)。
fn panel(title : String, w : Int32, h : Int32, nodes : Array[Node]) -> Node {
  vstack(
    gap=0,
    style=@rabbita_tui.Style::default()
      .border(kind=Rounded)
      .size(width=w, height=h),
  ) <| [text(title), ..nodes]
}

///|
/// composer 输入条渲染(框底嵌入——Rounded 边框 3 行条形, init-cli
/// TextInput border 同款渲染面; "> " 前缀+光标符)。
fn composer_view(model : TuiModel, w : Int32) -> Node {
  text(
    style=@rabbita_tui.Style::default()
      .border(kind=Rounded)
      .size(width=w, height=3),
    "> \{model.input_line}_",
  )
}

///|
/// Source 源文面板(t3.2): 全文末 17 行窗(追加流最新在底——行号锚
/// 供对账; 滚动候 v2)。
pub fn source_view(model : TuiModel) -> Node {
  let lines : Array[String] = []
  for l in model.text.split("\n") {
    lines.push(l.to_owned())
  }
  let total = lines.length()
  let win = 17
  let start = if total > win { total - win } else { 0 }
  let body : Array[Node] = [
    text(
      "== 源文(末 \{if total < win { total } else { win }} 行 / 全 \{total} 行) · Tab 切表视图 ==",
    ),
  ]
  for i in start..<total {
    body.push(text("\{i + 1} | \{lines[i]}"))
  }
  body.push(
    @widgets.status_line(
      left="e 向导 · q 退出 · Tab 切表",
      right=model.status,
      width=88,
    ),
  )
  vstack(gap=0, body)
}

///|
/// 真源文档清单(确定性硬表——板键插值; 径缺席=读数显形不猜)。
/// 清单序=真源链位次(芯片事实→决策→意图→元器件→网块→契约)。
fn src_doc_list(board : String) -> Array[(String, String)] {
  [
    ("芯片事实", "chips/hpm5361-lqfp64/pinout-hpm5361-lqfp64.csv"),
    ("决策", "boards/\{board}/pinplan.csv"),
    ("意图", "boards/\{board}/wish-A.md"),
    ("规则", "boards/\{board}/board.toml"),
    ("几何冻结", "boards/\{board}/sizes.toml"),
    ("元器件", "boards/\{board}/devices.toml"),
    ("网块", "boards/\{board}/netlist.protel2"),
    ("契约", "spec.md"),
    ("宪法", "const.md"),
  ]
}

///|
/// 清单计数(o 键循环模)。
pub fn src_doc_count(model : TuiModel) -> Int32 {
  src_doc_list(src_board(model)).length()
}

///|
/// 板键拆(径→boards/<板键>/ 段——t3.5 info 同款刀提净)。
pub fn src_board(model : TuiModel) -> String {
  let path = model.path
  let segs : Array[String] = []
  for seg in path.split("/") {
    segs.push(seg.to_owned())
  }
  if segs.length() >= 2 {
    segs[segs.length() - 2]
  } else {
    "?"
  }
}

///|
/// 文档末窗读数(径→内容末 N 行——缺席=「(缺席)」显形; scroll=底部
/// 偏移——Up 看前/Down 回底)。
fn doc_tail(path : String, rows : Int32, scroll : Int32) -> Array[String] {
  let empty = ["(缺席)"]
  let text = @fs.read_file_to_string(path) catch { _ => return empty }
  let lines : Array[String] = []
  for l in text.split("\n") {
    lines.push(l.to_owned())
  }
  let total = lines.length()
  let v = scroll
  if total <= rows {
    return lines
  }
  let end = total - v
  if end <= 0 {
    return [lines[0], "(到顶)"]
  }
  let start = if end - rows < 0 { 0 } else { end - rows }
  let out : Array[String] = []
  for i in start..<end {
    out.push(lines[i])
  }
  out
}

///|
/// 真源浏览窗(右窗——清单标位+当前文档末窗+键提示)。
pub fn src_view(model : TuiModel, w : Int32, h : Int32) -> Node {
  let board = src_board(model)
  let docs = src_doc_list(board)
  let idx = if model.src_idx < docs.length() { model.src_idx } else { 0 }
  let cur = docs[idx]
  let rows = h - 12
  let tail = doc_tail(cur.1, rows, model.src_scroll)
  let list : Array[Node] = []
  for i, d in docs {
    let mark = if i == idx { "▶" } else { " " }
    list.push(text("\{mark}\{d.0} \{d.1}"))
  }
  list.push(text("──────────────"))
  list.push(text("o 轮切 · ↑↓ 滚"))
  list.push(text("── \{cur.0} ──"))
  for l in tail {
    list.push(text(l))
  }
  panel("真源文档", w, h, list)
}

///|
/// 状态区(全宽底条——判词/w5/相/status 四读数一行)。
pub fn status_bar(model : TuiModel, w : Int32) -> Node {
  let v = model.verdict
  let cur = @wishlib.status_current_phase(model.doc)
  let seal = if v.w5_sealed { "已封卷" } else { "未封卷" }
  let mark = if v.errors > 0 { "[FAIL]" } else { "[PASS]" }
  @widgets.status_line(
    left="\{mark} \{v.line} · \{cur} · \{seal} · 收: 受理 \{v.shou_accept}/不收 \{v.shou_abandon}",
    right=model.status,
    width=w,
  )
}
