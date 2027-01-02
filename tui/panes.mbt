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
    { title: "id", width: 6, },
    { title: "类目", width: 18, },
    { title: "属性", width: 14, },
    { title: "值", width: 22, },
    { title: "形", width: 8, },
    { title: "出处", width: 20, },
  ]
  let rows : Array[Array[String]] = []
  for r in doc.rows {
    rows.push([r.id, r.category, r.attr, r.value, r.kind, r.source])
  }
  let tbl = if rows.length() > 0 {
    @widgets.table(columns=cols, rows~, size={ width: 88, height: 16, })
  } else {
    text("(零愿望行)")
  }
  vstack(gap=0, [
    text("== 生命卷编辑器 \{model.path} =="),
    text("相节: \{sec_line}"),
    text(
      "口语待转写: 用户 \{doc.oral_user} / agent \{doc.oral_agent}(写 `: ` 行=亲笔)",
    ),
    tbl,
    text("\{verdict_mark} \{v.line}"),
    text("w5: \{seal_mark} 卷代=\{v.w5_volumes} 违例=\{v.w5_violations}"),
    @widgets.status_line(
      left="e 追加 长@N · q 退出",
      right=model.status,
      width=88,
    ),
  ])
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
