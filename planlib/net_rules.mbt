///|
/// 语义三查(针序三面对账门同语义的 MoonBit 自持版):
/// ①势查——非 GPIO 脚 net 必填; ②类型查——net 必须落在脚型允许集;
/// ③词表查——GPIO 脚 net=J[12]-01..22 针位形。
/// 返回错误清单(空=全绿), 每条带脚号+脚名供门红定位。
pub fn check_semantics(rows : Array[PinRow]) -> Array[String] {
  let errs : Array[String] = []
  for r in rows {
    match pin_kind(r.name) {
      Some(allowed) => {
        // 势查: 电源/固定功能脚 net 必填
        if r.net.length() == 0 {
          errs.push(
            "势查红: 脚 \{r.pin} \{r.name} net 空(电源/固定功能脚必填)",
          )
          continue
        }
        // 类型查: net 在脚型允许集
        if !allowed.contains(r.net) {
          errs.push(
            "类型查红: 脚 \{r.pin} \{r.name} net=\{r.net} 不在允许集 [\{allowed.join(",")}]",
          )
        }
      }
      None =>
        // 词表查: GPIO 脚 net=针位形
        if !valid_pin_net(r.net) {
          errs.push(
            "词表查红: 脚 \{r.pin} \{r.name} net=\{r.net} 非 J[12]-01..22 针位形",
          )
        }
    }
  }
  errs
}

///|
/// 期望网络推导: net 列聚合——net 名序稳定(首见序), 成员=脚号列表。
pub fn derive_expect_nets(rows : Array[PinRow]) -> ExpectNets {
  let names : Array[String] = []
  let members : Map[String, Array[Int32]] = Map([])
  for r in rows {
    if r.net.length() == 0 {
      continue
    }
    match members.get(r.net) {
      Some(arr) => arr.push(r.pin)
      None => {
        names.push(r.net)
        members[r.net] = [r.pin]
      }
    }
  }
  { names, members, }
}

///|
/// 期望网络自反查: 每 net 至少 1 成员(推导形保底); 孤立白名单网
/// (WAKEUP/VREFL/VREFH/DCDC_LP/DCDC_GND/DCDC_IN/VDD_OTPCAP/
/// VDD_PMCCAP——外围件在原理图侧承载, CSV 单端是设计形)记录
/// 进 JSON 产物供 AUDIT 门对表。
pub fn check_expect_nets(nets : ExpectNets) -> Array[String] {
  let errs : Array[String] = []
  for name in nets.names {
    let m = nets.members.get(name)
    if m is None {
      errs.push("期望网红: \{name} 无成员(推导形破损)")
    }
  }
  errs
}
