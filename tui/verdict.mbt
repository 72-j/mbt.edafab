// verdict: 判词面——wishlib 三门+w5 封卷门→TuiVerdict(红/绿/info 级
// 映射)。内联判(同一 wishlib=同一真源无两份语义——单实例律自洽);
// w5 门只报违例不拦写——宿主(本壳)决定处置: 违例=红帧显形, 追加
// 面不拦(与 CLI 门同判词不同载体)。

///|
/// TUI 判词读数(帧渲染面)。
pub(all) struct TuiVerdict {
  errors : Int32 // wishlib 三门红脸数
  infos : Int32 // info 级(待转写/追登记)
  orals : Int32 // 口语行计数(用户+agent——待转写面)
  shou_accept : Int32 // 收@N 受理计数(w5 verdict 判词面——d5 接驳)
  shou_abandon : Int32 // 收@N 不收计数
  w5_sealed : Bool // w5 封卷读数
  w5_violations : Int32 // w5 违例数(Backward/SealWithoutShou/…)
  w5_volumes : Int32 // 卷代数
  line : String // 单行人话判词行(帧底)
}

///|
/// 内联判: 全文→三门+w5 封卷门双读数。
pub fn assess(text : String) -> TuiVerdict {
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(msg) =>
      return {
        errors: 1,
        infos: 0,
        orals: 0,
        shou_accept: 0,
        shou_abandon: 0,
        w5_sealed: false,
        w5_violations: 0,
        w5_volumes: 0,
        line: "解析红: \{msg}",
      }
  }
  let v = @wishlib.check_wish(doc, None, None)
  // w5 封卷门: 宿主切节喂块序列
  let blocks = split_blocks(text)
  let rep = @w5.check(blocks)
  // 收@N 判词计数(d5 接驳——w5 scan verdict 面: 受理/不收二值机器
  // 不猜, 判词词入标题=人唯笔——「受理」前缀=Accept/「不收」=Abandon)
  let marks = @w5.scan(blocks)
  let mut acc = 0
  let mut aba = 0
  for m in marks {
    match m.verdict {
      Some(@w5.Accept) => acc = acc + 1
      Some(@w5.Abandon) => aba = aba + 1
      _ => ()
    }
  }
  let errs = v.errors.length()
  let verb = if errs > 0 { "FAIL" } else { "PASS" }
  let w5_line = if rep.is_sealed { "已封卷" } else { "未封卷" }
  let line = "三门 \{verb} 愿=\{doc.rows.length()} 待转写=\{v.oral_user + v.oral_agent} · w5 \{w5_line} 卷代=\{rep.volumes} 违例=\{rep.violations.length()}"
  {
    errors: errs,
    infos: v.infos.length(),
    orals: v.oral_user + v.oral_agent,
    shou_accept: acc,
    shou_abandon: aba,
    w5_sealed: rep.is_sealed,
    w5_violations: rep.violations.length(),
    w5_volumes: rep.volumes,
    line,
  }
}

///|
/// 追加行冲突预查(拍板前): 提交 draft 前跑三门——红脸当场显形
/// (TUI 独有增量=实时判词; 同键异值=冲突门咬)。
pub fn precheck(text : String, cells : Array[String]) -> Result[String, String] {
  // 组新文本(发射器 dry 面)→parse→三门——零写盘预演
  let doc = match @wishlib.parse_wish(text) {
    Ok(d) => d
    Err(msg) => return Err("解析红: \{msg}")
  }
  match append_wish_row(text, doc, cells) {
    Ok(new_text) => {
      let v = assess(new_text)
      if v.errors > 0 {
        Err("三门红: \{v.line}")
      } else {
        Ok(v.line)
      }
    }
    Err(msg) => Err(msg)
  }
}
