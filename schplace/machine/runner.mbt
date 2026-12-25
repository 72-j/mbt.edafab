// 串行泵(p0 勘定组合形的最小形): 事件注入→typed step→效应→端口派发
// →轨迹行。单实例律=泵本身串行(一次一事件); None=未接事件→Err 显形
// (p0 坑账 2, 不吞)。轨迹=回放输入全量落盘律(藏精面)。

///|
/// 泵状态: typed 状态+Ctx+轨迹行+拍号。
pub(all) struct RunState {
  mut state : @typed.PlacementState
  mut ctx : @typed.PlacementCtx
  lines : Array[String] // 只 push 不重绑——无需 mut(0015 坑)
  mut idx : Int
}

///|
pub fn RunState::new() -> RunState {
  {
    state: @typed.PlacementState::initial(),
    ctx: { batch_id: None, coverage: None, note: None },
    lines: [],
    idx: 0,
  }
}

///|
/// 终态判(Done/Halted=泵停)。
pub fn RunState::is_final(self : RunState) -> Bool {
  self.state is Done || self.state is Halted
}

///|
/// 事件显形串(轨迹/差分面对)。
fn event_repr(ev : @typed.PlacementEvent) -> String {
  match ev {
    StateLoaded(c) => "StateLoaded(coverage=\{c})"
    UserApprove(b) => "UserApprove(\{b})"
    BatchOk(b, c) => "BatchOk(\{b},coverage=\{c})"
    BatchRetry(b) => "BatchRetry(\{b})"
    BatchDead => "BatchDead"
    PersistOk => "PersistOk"
    PersistTimeout => "PersistTimeout"
    NetlistDrift => "NetlistDrift"
    NextBatch(b) => "NextBatch(\{b})"
    AllDone => "AllDone"
    DrcGreen(w) => "DrcGreen(\{w})"
    DrcErrors => "DrcErrors"
  }
}

///|
/// 状态显形串。
fn state_repr(s : @typed.PlacementState) -> String {
  match s {
    Survey => "Survey"
    Planned => "Planned"
    MoveBatch => "MoveBatch"
    Barrier => "Barrier"
    Verify => "Verify"
    Drc => "Drc"
    Done => "Done"
    Halted => "Halted"
  }
}

///|
/// 泵一拍: 事件→step→效应派发→轨迹; Err=未接事件/端口红(显形)。
pub fn RunState::pump(
  self : RunState,
  ev : @typed.PlacementEvent,
  port : AdapterPort,
  batches : Map[String, Array[MoveOp]],
) -> Result[Unit, String] {
  self.idx = self.idx + 1
  self.lines.push("[\{self.idx}] ev=\{event_repr(ev)}")
  let guards = fn(_name, _ctx) { true }
  match @typed.PlacementState::step(self.state, self.ctx, ev, guards) {
    None =>
      return Err(
        "unhandled: \{event_repr(ev)} 在 \{state_repr(self.state)}",
      )
    Some((s2, c2, fx)) => {
      self.lines.push(
        "[\{self.idx}] st=\{state_repr(self.state)}->\{state_repr(s2)}",
      )
      self.state = s2
      self.ctx = c2
      match fx {
        None => ()
        Some(f) =>
          match dispatch(f, port, batches) {
            Ok(line) => self.lines.push("[\{self.idx}] \{line}")
            Err(msg) => return Err(msg)
          }
      }
    }
  }
  Ok(())
}

///|
/// 效应派发(四效应→端口; 批操作表由 host 从计划组装)。
fn dispatch(
  fx : @typed.PlacementEffect,
  port : AdapterPort,
  batches : Map[String, Array[MoveOp]],
) -> Result[String, String] {
  match fx {
    EdaMove(batch_id) =>
      match batches.get(batch_id) {
        None => Err("no ops for batch \{batch_id}")
        Some(ops) =>
          match port.run_move(batch_id, ops) {
            Ok(cov) =>
              Ok("fx=EdaMove(\{batch_id}) ops=\{ops.length()} -> cov=+\{cov}")
            Err(msg) => Err("move_batch 红: \{msg}")
          }
      }
    EdaPersist =>
      match (port.persist)() {
        Ok(_) => Ok("fx=EdaPersist -> ok")
        Err(msg) => Err("persist 红: \{msg}")
      }
    EdaNetlist =>
      match (port.netlist_export)() {
        Ok(text) => Ok("fx=EdaNetlist -> identical len=\{text.length()}")
        Err(msg) => Err("netlist 红: \{msg}")
      }
    EdaDrc =>
      match (port.drc_check)() {
        Ok((errors, warns)) => Ok("fx=EdaDrc -> errors=\{errors} \{warns}")
        Err(msg) => Err("drc 红: \{msg}")
      }
  }
}
