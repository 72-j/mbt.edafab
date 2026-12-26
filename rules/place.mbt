// place 放置建议面(r5): 锚网分簇+值信号解歧+例外表兜底(最优先)。
// 投票设计(2026-12-25 实勘定形):
//   ①全局轨(GND/3V3)不投票——接一切, 投票即全票糊;
//   ②排针网(J1-*)是引出总线——只给**自前缀宿主件**投票(J1 件的
//     J1-* 网), 他件(如 U1 经 GPIO 接排针)不吃排针票——否则 U1 被
//     自己的 GPIO 票拉去 headers 页(分簇病灶面);
//   ③链序=例外表 > 锚网多数票(平票拒绝) > 值信号 > 二义红。
// 建议与执行分账: advisory 页建议(page+依据), 坐标面归 schplace。

///|
pub(all) struct Placement {
  designator : String
  page : String
  basis : String // exception / vote / value / unresolved
  reason : String // 证据面(投票明细/值/例外)
  resolved : Bool // false=二义红(待拍板)
  // 件网成员表(2026-12-25 p-v3 扩形: schplace place-page zone 投票
  // 真源——文件拷贝律, 零 import 边; JSON 契约可选键, 旧消费面兼容)
  nets : Array[String]
  // 脚级网表(2026-12-26 p5d 扩形: 脚号→网名, 金样本成员串直出——
  // 旗点/引线计划真源; 拍甲事故「幻网吞 GND」病根=执行面自拼脚网表)
  pin_nets : Array[(String, String)]
}

///|
/// 成员串脚号(末'-'后段——component_of_member 对偶; "C2-1"→"1")。
fn pin_number_of_member(m : String) -> String? {
  let n = m.length()
  let mut cut = -1
  for k in 0..<n {
    if m[k].to_int() == 45 {
      cut = k
    }
  }
  if cut >= 0 && cut < n - 1 {
    Some(m[cut + 1:].to_owned())
  } else {
    None
  }
}

///|
/// 投票明细(证据面): "01-power x2,03-ifaces x2" 首票序。
fn vote_detail(order : Array[String], tally : Map[String, Int32]) -> String {
  let parts : Array[String] = []
  for p in order {
    match tally.get(p) {
      Some(c) => parts.push("\{p}x\{c}")
      None => ()
    }
  }
  parts.join(",")
}

///|
/// 单网投票: 轨不投/自前缀宿主票/锚表票/无票。
fn vote_page(d : String, net : String, b : BoardRules) -> String? {
  if b.rail_nets.contains(net) {
    return None
  }
  let self_prefix = d + "-"
  if net.has_prefix(self_prefix) {
    for pair in b.prefix_rules {
      let (pfx, page) = pair
      if net.has_prefix(pfx) {
        return Some(page)
      }
    }
  }
  match b.anchor_pages.get(net) {
    Some(p) => Some(p)
    None => None
  }
}

///|
/// 单件解歧链: 例外表 > 多数票 > 值信号 > 二义红。
fn place_one(
  d : String,
  comp_nets : Map[String, Array[String]],
  comp_pin_nets : Map[String, Array[(String, String)]],
  parts : Parts,
  b : BoardRules,
) -> Placement {
  let pin_nets : Array[(String, String)] = match comp_pin_nets.get(d) {
    Some(a) => a
    None => []
  }
  match b.exceptions.get(d) {
    Some(p) =>
      return {
        designator: d,
        page: p,
        basis: "exception",
        reason: "exception table",
        resolved: true,
        nets: match comp_nets.get(d) {
          Some(a) => a
          None => []
        },
        pin_nets,
      }
    None => ()
  }
  let nets : Array[String] = match comp_nets.get(d) {
    Some(a) => a
    None => []
  }
  let tally : Map[String, Int32] = Map([])
  let vote_order : Array[String] = []
  for net in nets {
    match vote_page(d, net, b) {
      Some(p) =>
        match tally.get(p) {
          Some(c) => tally[p] = c + 1
          None => {
            tally[p] = 1
            vote_order.push(p)
          }
        }
      None => ()
    }
  }
  let mut best = ""
  let mut best_n = 0
  let mut second_n = 0
  for p in vote_order {
    match tally.get(p) {
      Some(c) =>
        if c > best_n {
          second_n = best_n
          best_n = c
          best = p
        } else if c > second_n {
          second_n = c
        }
      None => ()
    }
  }
  if best_n > 0 && best_n > second_n {
    return {
      designator: d,
      page: best,
      basis: "vote",
      reason: "votes " + vote_detail(vote_order, tally),
      resolved: true,
      nets,
      pin_nets,
    }
  }
  match (b.value_threshold, parts.values.get(d)) {
    (Some(thr), Some(v)) =>
      match farad_of(v) {
        Some(f) => {
          let page = if f >= thr {
            b.value_power_page
          } else {
            b.value_mcu_page
          }
          let rel = if f >= thr { ">=" } else { "<" }
          return {
            designator: d,
            page,
            basis: "value",
            reason: "value \{v} \{rel} threshold (\{thr.to_string()})",
            resolved: true,
            nets,
            pin_nets,
          }
        }
        None => ()
      }
    _ => ()
  }
  {
    designator: d,
    page: "",
    basis: "unresolved",
    reason: "nets=\{nets.join(",")} unanchored (no exception/vote/value)",
    resolved: false,
    nets,
    pin_nets,
  }
}

///|
/// 全件放置建议: 域=器件块 designator 全量(含零网件——二义红正位);
/// comp→nets=成员前缀推导。首见序确定性。
pub fn place_suggestions(
  blocks : Array[@auditlib.NetBlock],
  parts : Parts,
  b : BoardRules,
) -> Array[Placement] {
  let comp_nets : Map[String, Array[String]] = Map([])
  for blk in blocks {
    for m in blk.members {
      match @sem.component_of_member(m) {
        Some(c) =>
          match comp_nets.get(c) {
            Some(arr) => if !arr.contains(blk.name) { arr.push(blk.name) }
            None => comp_nets[c] = [blk.name]
          }
        None => ()
      }
    }
  }
  // 脚级网表(首见序确定性; 同脚多网=重连漂移如实双记)
  let comp_pin_nets : Map[String, Array[(String, String)]] = Map([])
  for blk in blocks {
    for m in blk.members {
      match (@sem.component_of_member(m), pin_number_of_member(m)) {
        (Some(c), Some(pn)) =>
          match comp_pin_nets.get(c) {
            Some(arr) => {
              let mut dup = false
              for pair in arr {
                let (p0, n0) = pair
                if p0 == pn && n0 == blk.name {
                  dup = true
                }
              }
              if !dup {
                arr.push((pn, blk.name))
              }
            }
            None => comp_pin_nets[c] = [(pn, blk.name)]
          }
        _ => ()
      }
    }
  }
  let out : Array[Placement] = []
  for d in parts.designators {
    out.push(place_one(d, comp_nets, comp_pin_nets, parts, b))
  }
  out
}
