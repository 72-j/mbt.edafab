// stub EDA 适配器: 确定性假 Source API——同脚本必同轨迹(p4 差分砧台
// 的地基); 网表恒不变(摆位是几何操作, 生不伤根)。

///|
/// stub 适配器: 基线网表注入, 四效应全确定性。
/// move_batch=纯计数(coverage 增量=批件数, 无隐状态);
/// netlist_export=恒返基线(网表恒不变罐锚); drc_check=恒 (0, warn 空)。
pub fn stub_port(baseline_netlist : String) -> @machine.AdapterPort {
  {
    move_batch: fn(batch_id, ops) { let _ = batch_id; Ok(ops.length()) },
    persist: fn() { Ok(true) },
    netlist_export: fn() { Ok(baseline_netlist) },
    drc_check: fn() { Ok((0, "warn:0")) },
  }
}
