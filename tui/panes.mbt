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
  let v = model.verdict
  let verdict_mark = if v.errors > 0 { "[FAIL]" } else { "[PASS]" }
  let seal_mark = if v.w5_sealed { "已封卷" } else { "未封卷" }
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
  let tbl = if rows.length() > 0 {
    @widgets.table(columns=cols, rows~, size={ width: 56, height: 10, })
  } else {
    text("(零愿望行——composer 敲 长@1 内容 建节)")
  }
  let left = panel(
    "生命卷 \{model.path}",
    58,
    20,
    [
      text("相节: \{sec_line} · 待转写 \{doc.oral_user + doc.oral_agent}"),
      tbl,
      text("\{verdict_mark} \{v.line}"),
      text("w5: \{seal_mark} 卷代=\{v.w5_volumes} 违例=\{v.w5_violations}"),
      composer_view(model),
      @widgets.status_line(
        left="e 向导 · q 退 · Tab 切源文 · Enter 提交",
        right=model.status,
        width=56,
      ),
    ],
  )
  hstack(gap=1, [left, info_view(model)])
}

///|
/// 真源信息窗(右窗——径/卷名/板键/真源链位次/门/当前相——简要说
/// 明常驻)。真源链=第一性原理卷三层+意图/元器件层(d 系)——
/// wish 行=本卷位次标。
pub fn info_view(model : TuiModel) -> Node {
  // 径拆: boards/<板键>/wish-A.md——文件名/板键
  let path = model.path
  let mut file_name = path
  let mut board = "?"
  if path.contains("/") {
    let segs : Array[String] = []
    for seg in path.split("/") {
      segs.push(seg.to_string())
    }
    if segs.length() >= 2 {
      file_name = segs[segs.length() - 1]
      board = segs[segs.length() - 2]
    }
  }
  let v = model.verdict
  let cur = @wishlib.status_current_phase(model.doc)
  let phase_line = match v.w5_sealed {
    true => "已封卷"
    false => "未封卷"
  }
  panel(
    "真源",
    28,
    20,
    [
      text("径: \{path}"),
      text("卷: \{file_name}"),
      text("板: \{board}"),
      text("──────────────"),
      text("真源链:"),
      text(" chips pinout 事实"),
      text(" pinplan 决策"),
      text(" wish 意图◀本卷"),
      text(" devices 元器件"),
      text(" netlist 网块"),
      text("──────────────"),
      text("门: wish <md>"),
      text("锚: EDAFAB-WISH"),
      text("相: \{cur} · \{phase_line}"),
    ],
  )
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
/// composer 输入行渲染(Browse 帧底——"> " 前缀+光标符)。
fn composer_view(model : TuiModel) -> Node {
  text("> \{model.input_line}_")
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
