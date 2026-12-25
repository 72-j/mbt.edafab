// replay 白盒罐: 差分(同脚本两跑逐字节等)/全循环 golden 走通/halted
// 显形(unhandled 事件=Err)/coverage 守恒(54=20+20+14)。

///|
/// golden 十二拍脚本(三批全循环: Survey→Done)——罐自含 mini 批表。
fn golden_events() -> Array[@typed.PlacementEvent] {
  [
    @typed.StateLoaded(0),
    @typed.UserApprove("b1"),
    @typed.BatchOk("b1", 20),
    PersistOk,
    @typed.NextBatch("b2"),
    @typed.BatchOk("b2", 40),
    PersistOk,
    @typed.NextBatch("b3"),
    @typed.BatchOk("b3", 54),
    PersistOk,
    AllDone,
    @typed.DrcGreen("warn:0"),
  ]
}

///|
fn golden_batches() -> Map[String, Array[@machine.MoveOp]] {
  let m : Map[String, Array[@machine.MoveOp]] = Map([])
  m["b1"] = [
    { designator: "U1", to_page: "02-mcu", to_x: 100, to_y: 100 },
  ]
  m["b2"] = [
    { designator: "U2", to_page: "01-power", to_x: 100, to_y: 100 },
    { designator: "FB1", to_page: "01-power", to_x: 160, to_y: 100 },
  ]
  m["b3"] = [
    { designator: "J1", to_page: "04-headers", to_x: 100, to_y: 100 },
  ]
  m
}

///|
fn run_golden() -> RunResult {
  let st = @machine.RunState::new()
  let port = @eda.stub_port("BASELINE-NETLIST")
  let batches = golden_batches()
  for ev in golden_events() {
    match st.pump(ev, port, batches) {
      Ok(_) => ()
      Err(msg) => return { ok: false, err: msg, lines: st.lines }
    }
  }
  { ok: st.is_final() && st.state is Done, err: "", lines: st.lines }
}

///|
/// RunResult 罐本地形(差分/守恒面)。
#derive(Debug)
struct RunResult {
  ok : Bool
  err : String
  lines : Array[String]
}

///|
test "golden_loop_done" {
  let r = run_golden()
  assert_true(r.ok)
}

///|
test "coverage_conserved_54" {
  let r = run_golden()
  // coverage 守恒: BatchOk 三连 20+20+14=54(host 面读数, Ctx 面对账)
  // (扫描式断言——轨迹行号随派发行数浮动, 不索引脸)
  let joined = r.lines.join("\n")
  assert_true(has_sub(joined, "BatchOk(b2,coverage=40)"))
  assert_true(has_sub(joined, "BatchOk(b3,coverage=54)"))
}

///|
test "replay_identical_two_runs" {
  let a = run_golden()
  let b = run_golden()
  assert_true(@replay.replay_identical(a.lines, b.lines))
  // JSON 发射同字节
  assert_eq(@replay.emit_trace_json(a.lines), @replay.emit_trace_json(b.lines))
}

///|
test "halted_path_unhandled_err" {
  // 漂移停手: Verify 态 NetlistDrift→Halted; 再注入事件=unhandled Err 显形
  let st = @machine.RunState::new()
  let port = @eda.stub_port("BASELINE")
  let batches = golden_batches()
  let seq = [
    @typed.StateLoaded(0),
    @typed.UserApprove("b1"),
    @typed.BatchOk("b1", 1),
    PersistOk,
    NetlistDrift,
  ]
  for ev in seq {
    let _ = st.pump(ev, port, batches)
  }
  assert_true(st.state is Halted)
  let r = st.pump(AllDone, port, batches)
  assert_true(r is Err(_))
  // unhandled 显形: Err 行+轨迹终态行(扫描式)
  match r {
    Err(msg) => assert_true(has_sub(msg, "unhandled"))
    Ok(_) => assert_true(false)
  }
  assert_true(has_sub(st.lines.join("\n"), "st=Verify->Halted"))
}

///|
fn has_sub(s : String, sub : String) -> Bool {
  let n = s.length()
  let m = sub.length()
  if m == 0 {
    return true
  }
  let mut i = 0
  while i + m <= n {
    let mut ok = true
    let mut j = 0
    while j < m {
      if s[i + j] != sub[j] {
        ok = false
        break
      }
      j = j + 1
    }
    if ok {
      return true
    }
    i = i + 1
  }
  false
}
