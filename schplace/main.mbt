///|
/// schplace —— 摆位执行循环（moonspace 解空间形）：placement_space.toml
/// 合同=数据面真源；typed/ 为 moonx 再生产物（禁手写，REGEN≡DISK）。
/// p1 立卷面：合同装载门绿+typed 三件+版本账；runner 装配候 p3/p4。
fn main {
  let args = @env.args()
  if args.length() > 0 && args[0] == "--version" {
    println("schplace 0.1 (p1: 合同立卷 1.1)")
    return
  }
  println("usage: moon run schplace -- [--version]")
  println("contract: placement_space.toml (moonspace 2.0 Mealy, space_version=1.1)")
  println("regen: cwd=schplace && moonx thy1016/space placement_space.toml")
}
