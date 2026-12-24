// audit_four: 网表四查(EDAFAB-AUDIT 门真源)——期望网对表/针位网合并/
// 自动散网残留/单成员网白名单。期望面=pinplan 推导的 (net, U1 脚号表)
// 序对(planlib.ExpectNets::pairs 桥接, auditlib 叶子零 import)。

///|
/// 四查报告: 判词面(errors)+统计面(REGEN 产物/判词行吃)。
/// pub(all): command 包判词行直读统计字段。
pub(all) struct AuditReport {
  errors : Array[String]
  nets_total : Int32 // 网表实网数(同名块合并后)
  exp_total : Int32 // 期望网数
  extra : Int32 // 网表有而期望无(信号网/外围件承载网=正常信息面)
  singles : Int32 // 单成员网数(白名单内外合计)
}

///|
/// 单成员网白名单: CSV 单端是设计形(外围件在原理图侧承载)的网——
/// 原理图侧还没挂外围件时允许单成员落网表(命名役/连线役议定清单)。
fn single_member_whitelist() -> Array[String] {
  [
    "WAKEUP", "DCDC_LP", "VREFL", "VREFH", "DCDC_GND", "DCDC_IN", "VDD_OTPCAP", "VDD_PMCCAP",
  ]
}

///|
/// GPIO 针位词表形判(与 planlib.valid_pin_net 同语义, 本包自持:
/// 对照守卫=门内金样本+罐——两版漂移则金样本 audit 必红)。
fn pin_net_form(net : String) -> Bool {
  if net.length() != 5 {
    return false
  }
  let head = net[0:3].to_owned()
  if head != "J1-" && head != "J2-" {
    return false
  }
  match (digit_val(net[3]), digit_val(net[4])) {
    (Some(a), Some(b)) => {
      let n = a * 10 + b
      n >= 1 && n <= 22
    }
    _ => false
  }
}

///|
/// 字节转数字('0'..'9' -> 0..9, 其外 None)。
fn digit_val(b : UInt16) -> Int32? {
  let v = b.to_int()
  if v >= 48 && v <= 57 {
    Some(v - 48)
  } else {
    None
  }
}

///|
/// 小整数解析(1..9999 域——脚号尾)。
fn parse_small_int(s : String) -> Int32? {
  if s.length() == 0 || s.length() > 4 {
    return None
  }
  let mut acc = 0
  for i in 0..<s.length() {
    match digit_val(s[i]) {
      Some(d) => acc = acc * 10 + d
      None => return None
    }
  }
  Some(acc)
}

///|
/// "U1-" 前缀判(成员令牌 U1-{脚号} 形)。
fn is_u1_member(m : String) -> Bool {
  m.length() > 3 && m[0:3].to_owned() == "U1-"
}

///|
/// 针位网名 → 排针端成员令牌: J2-04 形零垫位剥成 J2-4(网表成员
/// 用裸针号, 连线役实测形)。
fn header_token(net : String) -> String {
  let head = net[0:3].to_owned()
  let hi = net[3]
  let lo = net[4]
  let tail = if hi.to_int() == 48 {
    // "04" 形零垫位 → 个位
    match digit_val(lo) {
      Some(v) => v
      None => 0
    }
  } else {
    // "10".."22" 形
    let a = match digit_val(hi) {
      Some(v) => v
      None => 0
    }
    let b = match digit_val(lo) {
      Some(v) => v
      None => 0
    }
    a * 10 + b
  }
  "\{head}\{tail}"
}

///|
/// 网表四查:
/// ①期望网对表——每期望网在位, 其 U1 成员脚号集与期望全等
///   (缺/多余皆红); 外加全局 U1 脚重连查(一脚两网=叠线病);
/// ②针位网合并——每针位网(J[12]-NN 形)必须含排针端成员
///   (wire+label 双承载跨页合并的证据); 网表中针位形异名网=别名红;
/// ③自动散网残留——'$' 开头网名($3N 形)=红;
/// ④单成员网白名单——单成员网非白名单=红。
/// 期望网外的多成员网(外围件信号网)不红, 计入 extra 统计面。
pub fn audit_netlist(
  blocks : Array[NetBlock],
  expect : Array[(String, Array[Int32])],
) -> AuditReport {
  let errs : Array[String] = []
  // 实网表: 网名 -> 成员表(同名块合并=异常形, 合并后四查照走);
  // 唯一网名按文件首见序留列(REGEN 输出序稳定, 不依赖 Map 迭代序)。
  let actual : Map[String, Array[String]] = Map([])
  let uniq_names : Array[String] = []
  for b in blocks {
    match actual.get(b.name) {
      Some(m) =>
        for x in b.members {
          m.push(x)
        }
      None => {
        let m : Array[String] = []
        for x in b.members {
          m.push(x)
        }
        actual[b.name] = m
        uniq_names.push(b.name)
      }
    }
  }
  let nets_total = uniq_names.length()
  // 期望针位网名集(别名查吃)
  let expect_pin_nets : Map[String, Bool] = Map([])
  for pair in expect {
    let (name, _pins) = pair
    if pin_net_form(name) {
      expect_pin_nets[name] = true
    }
  }
  // ①全局 U1 脚重连查(一脚两网/一网两现=叠线病)
  let pin_owner : Map[Int32, String] = Map([])
  for b in blocks {
    for m in b.members {
      if is_u1_member(m) {
        match parse_small_int(m[3:m.length()].to_owned()) {
          Some(p) =>
            match pin_owner.get(p) {
              Some(prev) =>
                errs.push(
                  "U1 脚重连红: U1-\{p} 见于 \{prev} 与 \{b.name}",
                )
              None => pin_owner[p] = b.name
            }
          None => errs.push("U1 成员脚号非数红: \{b.name} \{m}")
        }
      }
    }
  }
  // ①期望网在位+U1 成员集全等
  let mut found = 0
  for pair in expect {
    let (name, pins) = pair
    match actual.get(name) {
      None =>
        errs.push("期望网缺席红: \{name} (U1 脚 \{pins.length()} 个)")
      Some(members) => {
        found = found + 1
        let got_pins : Array[Int32] = []
        for m in members {
          if is_u1_member(m) {
            match parse_small_int(m[3:m.length()].to_owned()) {
              Some(p) => got_pins.push(p)
              None => ()
            }
          }
        }
        for p in pins {
          if !got_pins.contains(p) {
            errs.push("U1 脚缺席红: \{name} 缺 U1-\{p}")
          }
        }
        for p in got_pins {
          if !pins.contains(p) {
            errs.push("U1 脚多余红: \{name} 多 U1-\{p}")
          }
        }
      }
    }
  }
  // ②针位网合并: 期望针位网须含排针端成员; 异名针位形网=别名红
  for pair in expect {
    let (name, _pins) = pair
    if pin_net_form(name) {
      match actual.get(name) {
        Some(members) => {
          let hdr = header_token(name)
          if !members.contains(hdr) {
            errs.push("针位网未合并红: \{name} 缺排针端 \{hdr}")
          }
        }
        None => () // 缺席已由①红, 不双报
      }
    }
  }
  for name in uniq_names {
    if pin_net_form(name) {
      match expect_pin_nets.get(name) {
        Some(_) => ()
        None => errs.push("针位网别名红: \{name} 不在期望针位集")
      }
    }
  }
  // ③自动散网残留: '$' 开头网名($3N 形)
  for name in uniq_names {
    if name.length() > 0 && name[0].to_int() == 36 {
      let members = match actual.get(name) {
        Some(m) => m
        None => []
      }
      errs.push("自动散网残留红: \{name} (\{members.length()} 成员)")
    }
  }
  // ④单成员网白名单
  let wl = single_member_whitelist()
  let mut singles = 0
  for name in uniq_names {
    let members = match actual.get(name) {
      Some(m) => m
      None => []
    }
    if members.length() == 1 {
      singles = singles + 1
      if !wl.contains(name) {
        errs.push("白名单外单成员网红: \{name} (\{members[0]})")
      }
    }
  }
  let extra = nets_total - found
  { errors: errs, nets_total, exp_total: expect.length(), extra, singles, }
}
