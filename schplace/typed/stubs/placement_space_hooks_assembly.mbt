// ===== placement_space hooks 装配 stub（生成；拷贝到消费者包填空，禁回写）=====
// 再生：moon run moonspace/cmd（黄金门 typed/gen_gate_test.mbt 逐字节）
// 口径（moongrd 思路回灌）：回调收数据面，控制面（转移序/守卫
// 分派/短路序）框架自有不开放——换观测 ≠ 改校验。单构造点收拢 =
// 下列 run 一次调用装配全部钩子。
// 合同 [space.hooks] 读数：snapshot=true  effect_timeout_ms=0  max_retries=0
//   观测点：step effect finish
// 查看面：合同声明 snapshot=true——快照句柄挂账中（步进会话评估卷
//   orchestration_ming §三）；现役查看面 = 观测点 + LoopReport.final_ctx
// 落点要求：本包须 import thy1016/moonspace/runtime 与 thy1016/moonspace/machine。

///|
/// 单构造点装配（handler 可为任意 EffectHandler 实现，如 HandlerStub）
pub async fn[T : @runtime.EffectHandler] run_placement_space(
  space : @machine.EffectSpace,
  handler : T,
  clock : () -> Int64,
  guards : Map[String, (Map[String, @machine.CtxValue]) -> Bool],
  boot : @machine.LoopEvent,
) -> @runtime.LoopReport raise {
  // 观测 sink（数据面；Unit 不可失败——D-G11 对位；禁重入 run）。
  // 多 sink 编排 = 函数体内顺序串接（终点组合，monoid 式拼接）。
  let observer : (@runtime.Observation) -> Unit = fn(obs) {
    // 填空：轨迹落盘/指标/上报（按合同观测点过滤）
    ignore(obs)
  }
  // 取消令牌（控制面输入；效应边界协作式生效——true 即 Cancelled）
  let should_cancel : () -> Bool = fn() {
    // 填空：接取消通道/超时意志
    false
  }
  @runtime.run(
    space,
    handler,
    boot,
    @runtime.RunSpec::{
      limits: { max_rounds: 0, timeout_ms: 0, effect_timeout_ms: 0, max_retries: 0, },
      clock,
      guards,
    },
    observer=Some(observer),
    should_cancel=Some(should_cancel),
  )
}
