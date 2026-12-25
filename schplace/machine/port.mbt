// AdapterPort 型面(p0 勘定组合形): 四效应的宿主派发签名——效应即消息,
// stub(native 实弹)各实现一份。函数值字段调用须括号形(4021 坑)。

///|
/// 单件挪位指令(目标面)。
#derive(Debug)
pub(all) struct MoveOp {
  designator : String
  to_page : String
  to_x : Int
  to_y : Int
}

///|
/// 适配器端口: 四效应签名(p0 勘定 EdaMove/Persist/Netlist/Drc)。
pub(all) struct AdapterPort {
  move_batch : (String, Array[MoveOp]) -> Result[Int, String] // → coverage 增量
  persist : () -> Result[Bool, String] // 落盘屏障
  netlist_export : () -> Result[String, String] // 网表文本(对拍面)
  drc_check : () -> Result[(Int, String), String] // (errors, warn 清单)
}

///|
/// 批挪位派发(括号形调函数值字段)。
pub fn AdapterPort::run_move(
  self : AdapterPort,
  batch_id : String,
  ops : Array[MoveOp],
) -> Result[Int, String] {
  (self.move_batch)(batch_id, ops)
}
