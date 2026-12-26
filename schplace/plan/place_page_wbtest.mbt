// place_page 白盒罐(v3.2, 2026-12-26 power 试点实勘回灌+渲染模型订正):
// 装载面(y_up/title/origin/缺省外延/违章红)+名册=现态页归属+锚件居中+
// zone 票/例外最优先/锚前缀 fallback/平票红/elsewhere 计数+视觉外延四红
// (说明栏/出框/槽溢出/重叠)+旗点计划(近距同侧脚外扇/旗名自撞自适应引线/
// 上下侧 rot/脚网缺席红)+旗可视盒(居中旗名半宽/地族不显名/rot 翻侧/旗
// 自撞红)+批=页组≤20+emit 形钉(wire_net:false)+pin_nets 解析。

///|
/// 试点 pagespec 同形(功率树真拓扑三区, y 向上)。
fn spec_text() -> String {
  "[meta]\npage = \"01-power\"\ny_axis = \"up\"\n\n[frame]\nw = 1160\nh = 820\nmargin = 20\npad = 20\ntitle = [460, 5, 1160, 185]\n\n[grid]\ndx = 125\ndy = 72\n\n[anchor]\nzone = \"center\"\nprefix = \"U\"\n\n[size.default]\nC = [21, 17]\nR = [20, 10]\n\n[zone.input]\nbox = [40, 200, 240, 800]\nnets = [\"5V\"]\norigin = [140, 460]\n\n[zone.center]\nbox = [260, 200, 620, 680]\nnets = []\n\n[zone.output]\nbox = [580, 190, 1150, 800]\nnets = [\"3V3\", \"3V3A\", \"VREFH\", \"VREFL\", \"GNDA\", \"DCDC_IN\", \"DCDC_GND\", \"VDD_SOC\", \"VDD_OTPCAP\", \"VDD_PMCCAP\"]\norigin = [680, 744]\n"
}

///|
fn mk_spec() -> PageSpec raise {
  match parse_pagespec(spec_text()) {
    Ok(s) => s
    Err(msg) => fail(msg)
  }
}

///|
fn mk_parts(ds : Array[String], page : String) -> Array[PartPos] {
  let out : Array[PartPos] = []
  for d in ds {
    out.push({ designator: d, page, x: 100, y: 100, })
  }
  out
}

///|
fn mk_sp(
  d : String,
  page : String,
  nets : Array[String],
  pin_nets : Array[(String, String)],
) -> SuggestPlace {
  { designator: d, page, basis: "vote", resolved: true, nets, pin_nets, }
}

///|
/// U2(AMS1117) 引脚几何冻结同形: 左三脚纵距 10+右一脚。
fn u2_pins() -> Array[PinGeo] {
  [
    { number: "1", dx: -60, dy: 10, side: "left", },
    { number: "2", dx: -60, dy: 0, side: "left", },
    { number: "3", dx: -60, dy: -10, side: "left", },
    { number: "4", dx: 50, dy: 0, side: "right", },
  ]
}

///|
fn u2_pin_nets() -> Array[(String, String)] {
  [("1", "GND"), ("2", "3V3"), ("3", "5V"), ("4", "3V3")]
}

///|
fn cap_pins() -> Array[PinGeo] {
  [
    { number: "1", dx: -20, dy: 0, side: "left", },
    { number: "2", dx: 20, dy: 0, side: "right", },
  ]
}

///|
/// 电容几何冻结行(U2 之外皆两脚被动件)。
fn cap_row(d : String) -> SizeRow {
  { designator: d, w: 21, h: 17, pins: cap_pins(), }
}

///|
fn has_sub_str(s : String, sub : String) -> Bool {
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

///|
/// 长网名构造器(n 个同字符)。
fn rep(ch : String, n : Int32) -> String {
  let mut buf = ""
  for _ in 0..<n {
    buf = buf + ch
  }
  buf
}

///|
test "parse_pagespec v3.1: y_up/说明栏实测位/origin/缺省外延/违章红" {
  let s = mk_spec()
  assert_true(s.y_up)
  assert_eq(s.zones.length(), 3)
  assert_eq(s.zones[0].name, "center")
  assert_eq(s.zones[1].name, "input")
  assert_eq(s.zones[1].origin, Some((140, 460)))
  assert_eq(s.zones[2].origin, Some((680, 744)))
  assert_eq(s.zones[2].nets[0], "3V3")
  // 说明栏=右下实测矩形(昨日右上猜测形纠正)
  assert_eq(s.title.x0, 460)
  assert_eq(s.title.y0, 5)
  assert_eq(s.title.x1, 1160)
  assert_eq(s.title.y1, 185)
  // 缺省: 视觉外延/引线/文字位/盒内缩
  assert_eq(s.ext_x, 30)
  assert_eq(s.ext_up, 36)
  assert_eq(s.ext_down, 28)
  assert_eq(s.stub, 10)
  assert_eq(s.stub_mid, 40)
  assert_eq(s.fan_gap, 20)
  assert_eq(s.attr_des, (0, -14))
  assert_eq(s.attr_val, (0, 22))
  assert_eq(s.pad, 20)
  // 违章红: y_axis 词外/zone 缺
  match parse_pagespec("[meta]\npage = \"p\"\ny_axis = \"sideways\"\n") {
    Ok(_) => fail("y_axis 词外未红")
    Err(msg) => assert_true(has_sub_str(msg, "y_axis"))
  }
  match
    parse_pagespec(
      "[meta]\npage = \"p\"\n[frame]\nw = 1\nh = 1\ntitle = [0, 0, 1, 1]\n[grid]\ndx = 1\ndy = 1\n[anchor]\nzone = \"c\"\nprefix = \"U\"\n",
    ) {
    Ok(_) => fail("zone 缺未红")
    Err(_) => ()
  }
}

///|
test "parse_sizes: [[part]]+[[part.pin]]+空表合法+违章红" {
  match parse_sizes("") {
    Ok(rows) => assert_eq(rows.length(), 0)
    Err(msg) => fail(msg)
  }
  let text = "[[part]]\ndesignator = \"U2\"\nw = 90\nh = 40\n[[part.pin]]\nn = \"1\"\ndx = -60\ndy = 10\nside = \"left\"\n[[part.pin]]\nn = \"3\"\ndx = -60\ndy = -10\nside = \"left\"\n"
  match parse_sizes(text) {
    Ok(rows) => {
      assert_eq(rows.length(), 1)
      assert_eq(rows[0].w, 90)
      assert_eq(rows[0].pins.length(), 2)
      assert_eq(rows[0].pins[1].number, "3")
      assert_eq(rows[0].pins[1].dy, -10)
    }
    Err(msg) => fail(msg)
  }
  match
    parse_sizes(
      "[[part]]\ndesignator = \"U2\"\nw = 90\nh = 40\n[[part.pin]]\nn = \"1\"\ndx = -60\ndy = 10\n",
    ) {
    Ok(_) => fail("pin.side 缺未红")
    Err(msg) => assert_true(has_sub_str(msg, "side"))
  }
}

///|
test "nat_cmp: 位号自然序(C2<C9<C10, FB1<FB2, 前缀序)" {
  assert_true(nat_cmp("C2", "C10") < 0)
  assert_true(nat_cmp("C9", "C10") < 0)
  assert_eq(nat_cmp("C10", "C10"), 0)
  assert_true(nat_cmp("FB1", "FB2") < 0)
  assert_true(nat_cmp("C24", "FB1") < 0)
  assert_true(nat_cmp("R6", "R7") < 0)
  assert_true(nat_cmp("C2", "C2A") < 0)
}

///|
test "plan_page L1+L2: 锚件居中+现态名册+zone 票+平票红+elsewhere 计数" {
  let spec = mk_spec()
  // C28 现态在 03-ifaces: 建议页=本页亦不排(跨页 update 不可行)→计数
  let parts = mk_parts(["U2", "C1", "C8", "R1"], "01-power")
  parts.push({ designator: "C28", page: "03-ifaces", x: 100, y: 100, })
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
    mk_sp("C8", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
    mk_sp("R1", "01-power", ["GND"], [("1", "GND"), ("2", "GND")]),
    mk_sp("C28", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
  ]
  let sizes = [
    { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    cap_row("C1"),
    cap_row("C8"),
  ]
  let plan = match plan_page(parts, sp, spec, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_eq(plan.anchor, "U2")
  // 锚区盒 [260,200,620,680] 中心 (440,440)——错开旧行(y=420)防脚点重合
  assert_eq(plan.anchor_x, 440)
  assert_eq(plan.anchor_y, 440)
  assert_eq(plan.parts_total, 4)
  assert_eq(plan.suggest_elsewhere, 1)
  assert_eq(plan.conflicts, 1) // R1 轨不投票+零票无前缀=二义红
  assert_eq(plan.moves.length(), 3)
  assert_eq(plan.moves[0].designator, "U2") // 锚件首位移
  // input 首槽原点 (140,460), y 向上→行自上而下铺: 次行 460-72
  assert_eq(plan.moves[1].designator, "C1")
  assert_eq((plan.moves[1].to_x, plan.moves[1].to_y), (140, 460))
  assert_eq((plan.moves[2].to_x, plan.moves[2].to_y), (140, 388))
  let mut input_parts : Array[String] = []
  for pair in plan.zone_parts {
    let (zn, members) = pair
    if zn == "input" {
      input_parts = members
    }
  }
  assert_eq(input_parts, ["C1", "C8"])
}

///|
test "plan_page L2: 例外表最优先+锚前缀 fallback+例外 zone 未知红" {
  let spec = mk_spec()
  let spec2 : PageSpec = {
    ..spec,
    exceptions: Map([("C3", "output"), ("C4", "nope")]),
  }
  let parts = mk_parts(["U2", "U9", "C3", "C4"], "01-power")
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("U9", "01-power", ["GND"], [("1", "GND"), ("2", "GND")]),
    mk_sp("C3", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
    mk_sp("C4", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
  ]
  let sizes = [
    { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    { designator: "U9", w: 40, h: 20, pins: cap_pins(), },
    cap_row("C3"),
  ]
  let plan = match plan_page(parts, sp, spec2, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_eq(plan.anchor, "U2") // 面积大者
  assert_eq(plan.conflicts, 1) // C4 例外 zone 未知
  let mut zone_c3 = ""
  let mut zone_u9 = ""
  for m in plan.moves {
    if m.designator == "C3" {
      zone_c3 = m.zone
    }
    if m.designator == "U9" {
      zone_u9 = m.zone
    }
  }
  assert_eq(zone_c3, "output") // 例外压过票面(input)
  assert_eq(zone_u9, "center") // 锚前缀 fallback
}

///|
test "plan_page L3: 说明栏红+出框红+槽溢出红+重叠红(视觉外延面)" {
  // C1 票 output(3V3): output 首槽由各变体指定
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["GND", "3V3"], [("1", "3V3"), ("2", "GND")]),
  ]
  let sizes = [
    { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    cap_row("C1"),
    cap_row("C9"),
    cap_row("C10"),
    cap_row("C11"),
    cap_row("C12"),
    cap_row("C13"),
  ]
  let base = "box = [580, 190, 1150, 800]"
  let orig = "origin = [680, 744]"
  fn spec_of(t : String) -> PageSpec raise {
    match parse_pagespec(t) {
      Ok(s) => s
      Err(msg) => fail(msg)
    }
  }
  // 说明栏红: 首槽落进右下说明栏带(盒下沿放到 20 令其盒内合法)
  let spec_title = spec_of(
    spec_text()
    .replace(old=base, new="box = [580, 20, 1140, 800]")
    .replace(old=orig, new="origin = [680, 150]"),
  )
  let p1 = match
    plan_page(mk_parts(["U2", "C1"], "01-power"), sp, spec_title, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(p1.conflicts > 0) // C1 (680,150) 视觉 bbox 压说明栏
  // 出框红: 盒右沿放到 1170(盒内界 1150), 首槽 (1110,744) 右地族旗符号
  // 右沿 1150 盒内合法而越框内缩界(1160-20=1140)
  let spec_frame = spec_of(
    spec_text()
    .replace(old=base, new="box = [580, 190, 1170, 800]")
    .replace(old=orig, new="origin = [1110, 744]"),
  )
  let p2 = match
    plan_page(mk_parts(["U2", "C1"], "01-power"), sp, spec_frame, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(p2.conflicts > 0)
  // 槽溢出红: 矮盒(2 行×2 列=4 容量)塞 5 件→第 5 件溢出
  let spec_over = spec_of(
    spec_text().replace(old=base, new="box = [580, 600, 900, 800]"),
  )
  let parts5 = mk_parts(["U2", "C9", "C10", "C11", "C12", "C13"], "01-power")
  let sp5 : Array[SuggestPlace] = [sp[0]]
  for d in ["C9", "C10", "C11", "C12", "C13"] {
    sp5.push(mk_sp(d, "01-power", ["GND", "3V3"], [("1", "3V3"), ("2", "GND")]))
  }
  let p3 = match plan_page(parts5, sp5, spec_over, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(p3.conflicts > 0)
  assert_eq(p3.moves.length(), 5) // U2+4 件在盒内, 第 5 件未排
  // 重叠红: 输出首槽压锚件原点(盒放宽到含锚区令槽盒内合法)
  let spec_ov = spec_of(
    spec_text()
    .replace(old=base, new="box = [260, 190, 1140, 800]")
    .replace(old=orig, new="origin = [450, 440]"),
  )
  let p4 = match
    plan_page(mk_parts(["U2", "C1"], "01-power"), sp, spec_ov, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(p4.conflicts > 0)
}

///|
test "旗点计划: 近距同侧脚外扇(U2)+引线自适应+上下侧 rot+脚网缺席红" {
  let spec = mk_spec()
  let errs : Array[String] = []
  let m : Map[String, String] = Map([])
  for pair in u2_pin_nets() {
    let (pn, net) = pair
    m[pn] = net
  }
  let flags = flag_plans(440, 440, u2_pins(), m, spec, errs)
  assert_eq(errs.length(), 0)
  assert_eq(flags.length(), 4)
  // 脚 1(GND 上脚): 地族背离本体=符号向上→rot 180
  assert_eq(flags[0].rot, 180)
  assert_eq((flags[0].spot_x, flags[0].spot_y), (370, 450))
  // 脚 3(5V 下脚): 电源族背离本体=符号向下→rot 180
  assert_eq(flags[2].rot, 180)
  assert_eq((flags[2].spot_x, flags[2].spot_y), (370, 430))
  // 脚 2(3V3 中脚): 加长直线引线(stub_mid=40)+rot 0
  assert_eq(flags[1].rot, 0)
  assert_eq((flags[1].spot_x, flags[1].spot_y), (340, 440))
  // 脚 4(3V3 右脚): 非近距→直线最短引线
  assert_eq(flags[3].rot, 0)
  assert_eq((flags[3].spot_x, flags[3].spot_y), (500, 440))
  // 非近距被动件: 左脚旗名自撞约束——7 字旗名居中半宽 22+2+(ox-20)-(ox+20)
  // = -16<10→最短引线; 右脚永不加长
  let m2 : Map[String, String] = Map([("1", "DCDC_IN"), ("2", "GND")])
  let errs2 : Array[String] = []
  let f2 = flag_plans(815, 678, cap_pins(), m2, spec, errs2)
  assert_eq((f2[0].spot_x, f2[0].spot_y), (815 - 20 - 10, 678))
  assert_eq((f2[1].spot_x, f2[1].spot_y), (815 + 30, 678))
  // 10 字(VDD_OTPCAP)×右 GND: 旗名居中——名半宽 31+2+(ox-20)-(ox+30-10)
  // = -7<10→最短引线(v3.1「自锚向右 6/字」旧模型要 22; 像素量测订正)
  let m3 : Map[String, String] = Map([("1", "VDD_OTPCAP"), ("2", "GND")])
  let f3 = flag_plans(0, 0, cap_pins(), m3, spec, errs2)
  assert_eq(f3[0].spot_x, -30)
  assert_eq(f3[1].spot_x, 30)
  // 左 16 字×右 10 字电源旗: 右界=(ox+30)-31; 49+2+(ox-20)-右界=32>10→自适应
  let m8 : Map[String, String] = Map([("1", rep("A", 16)), ("2", rep("B", 10))])
  let f8 = flag_plans(0, 0, cap_pins(), m8, spec, errs2)
  assert_eq(f8[0].spot_x, -52)
  assert_eq(f8[1].spot_x, 30)
  // 左 20 字×右 12 字: 需 50>stub_max 40→旗名自撞红+封顶 40; 封顶后本件
  // 两旗可视盒仍相交→旗自撞红随报(双红不许静默)
  let m9 : Map[String, String] = Map([("1", rep("A", 20)), ("2", rep("B", 12))])
  let f9 = flag_plans(0, 0, cap_pins(), m9, spec, errs2)
  assert_eq(f9[0].spot_x, -60)
  assert_eq(errs2.length(), 2)
  assert_true(has_sub_str(errs2[0], "旗名自撞红"))
  assert_true(has_sub_str(errs2[1], "旗自撞红"))
  // 地族左旗不显名=无自撞约束
  let m10 : Map[String, String] = Map([("1", "GNDA"), ("2", "VREFH")])
  let f10 = flag_plans(0, 0, cap_pins(), m10, spec, errs2)
  assert_eq(f10[0].spot_x, -30)
  // 无右脚件: 左脚无约束基准→最短引线
  let lp : Array[PinGeo] = [{ number: "1", dx: -20, dy: 0, side: "left", }]
  let f7 = flag_plans(0, 0, lp, m3, spec, errs2)
  assert_eq(f7[0].spot_x, -30)
  // 上/下侧脚 rot: 电源默认朝上(上脚 0/下脚 180), 地族相反
  let tb = [
    { number: "1", dx: 0, dy: 15, side: "top", },
    { number: "2", dx: 0, dy: -15, side: "bottom", },
  ]
  let m4 : Map[String, String] = Map([("1", "GND"), ("2", "GND")])
  let f4 = flag_plans(0, 0, tb, m4, spec, errs2)
  assert_eq(f4[0].rot, 180)
  assert_eq(f4[1].rot, 0)
  let m5 : Map[String, String] = Map([("1", "3V3"), ("2", "3V3")])
  let f5 = flag_plans(0, 0, tb, m5, spec, errs2)
  assert_eq(f5[0].rot, 0)
  assert_eq(f5[1].rot, 180)
  // 脚网缺席红: 该脚无旗
  let errs3 : Array[String] = []
  let m6 : Map[String, String] = Map([("1", "GND")])
  let f6 = flag_plans(0, 0, cap_pins(), m6, spec, errs3)
  assert_eq(f6.length(), 1)
  assert_eq(errs3.length(), 1)
  assert_true(has_sub_str(errs3[0], "脚网缺席"))
}

///|
test "旗可视盒 v3.2: 居中旗名半宽/地族不显名/rot 翻侧+旗自撞红(共位脚)" {
  let spec = mk_spec()
  let m3 : Map[String, String] = Map([("1", "VDD_OTPCAP"), ("2", "GND")])
  let errs : Array[String] = []
  let f = flag_plans(0, 0, cap_pins(), m3, spec, errs)
  assert_eq(errs.length(), 0)
  // 电源旗名居中: 锚 -30±31=[-61,1]; 符号朝上(rot 0) 纵 [0,21]
  let b0 = flag_box(f[0], spec)
  assert_eq((b0.x0, b0.x1, b0.y0, b0.y1), (-61, 1, 0, 21))
  // 地族不显名: 锚 30±符号半宽 10; 符号朝下(rot 0) 纵 [-21,0]
  let b1 = flag_box(f[1], spec)
  assert_eq((b1.x0, b1.x1, b1.y0, b1.y1), (20, 40, -21, 0))
  // rot 180 翻侧: 地族朝上
  let f1r = flag_plans(
    0,
    0,
    [{ number: "2", dx: 20, dy: 0, side: "right", }],
    m3,
    spec,
    errs,
  )
  let b1r = flag_box({ ..f1r[0], rot: 180, }, spec)
  assert_eq((b1r.y0, b1r.y1), (0, 21))
  // 视觉 bbox: 左端=旗名左端 -61(体左 -10 让位给旗名); 右端=地符号 40
  let bb = visual_bbox(0, 0, 21, 17, f, spec)
  assert_eq((bb.x0, bb.x1), (-61, 40))
  // 邻件旗名侵入=重叠红: 邻件 (-85,0) VREFH/GND 的右地符号右沿 -45 越
  // 本件旗名左端 -61→相交(旧模型本件左端按锚-10=-40 读=假绿)
  let left = flag_plans(
    -85,
    0,
    cap_pins(),
    Map([("1", "VREFH"), ("2", "GND")]),
    spec,
    errs,
  )
  assert_true(rects_intersect(bb, visual_bbox(-85, 0, 21, 17, left, spec)))
  // 净距够: 邻件 (100,0) GND/VREFH 不相交
  let far = flag_plans(
    100,
    0,
    cap_pins(),
    Map([("1", "GND"), ("2", "VREFH")]),
    spec,
    errs,
  )
  assert_true(!rects_intersect(bb, visual_bbox(100, 0, 21, 17, far, spec)))
  // 共位脚(两左脚同点)=两旗同锚→旗可视盒相交=旗自撞红
  let co : Array[PinGeo] = [
    { number: "1", dx: -20, dy: 0, side: "left", },
    { number: "2", dx: -20, dy: 0, side: "left", },
  ]
  let errs2 : Array[String] = []
  let fc = flag_plans(0, 0, co, Map([("1", "GND"), ("2", "GND")]), spec, errs2)
  assert_eq(fc.length(), 2)
  assert_true(has_sub_str(errs2[0], "旗自撞红"))
  // plan_page 面: 同件同网正常两脚=PASS; 共位脚(两左脚同点)=旗自撞红计
  // conflicts, 不得 PASS
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["VREFH"], [("1", "VREFH"), ("2", "VREFH")]),
  ]
  let parts = mk_parts(["U2", "C1"], "01-power")
  let u2row : SizeRow = { designator: "U2", w: 90, h: 40, pins: u2_pins(), }
  let normal = match plan_page(parts, sp, spec, [u2row, cap_row("C1")]) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_eq(normal.conflicts, 0)
  let co_row : SizeRow = { designator: "C1", w: 21, h: 17, pins: co, }
  let plan = match plan_page(parts, sp, spec, [u2row, co_row]) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(plan.conflicts > 0)
}

///|
test "plan_page L4: 批=页组≤20(锚件首件)" {
  let spec = mk_spec()
  let parts = mk_parts(["U2", "C1", "C8"], "01-power")
  let ds : Array[String] = []
  for i in 0..<25 {
    let d = "C\{i + 9}"
    ds.push(d)
  }
  let all = parts
  for d in ds {
    all.push({ designator: d, page: "01-power", x: 0, y: 0, })
  }
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
    mk_sp("C8", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
  ]
  let spall = sp
  for d in ds {
    spall.push(
      mk_sp(d, "01-power", ["GND", "3V3"], [("1", "3V3"), ("2", "GND")]),
    )
  }
  let sizes = [
    { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    cap_row("C1"),
    cap_row("C8"),
  ]
  for d in ds {
    sizes.push(cap_row(d))
  }
  let plan = match plan_page(all, spall, spec, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_eq(plan.conflicts, 0)
  assert_eq(plan.moves.length(), 28)
  assert_eq(plan.batches.length(), 2)
  assert_eq(plan.batches[0].length(), 20)
  assert_eq(plan.batches[1].length(), 8)
  assert_eq(plan.batches[0][0], "U2")
}

///|
test "emit_page_plan_json: v3.1 形钉(y_axis/flags/attrs/to 数组)+判词锚" {
  let spec = mk_spec()
  let parts = mk_parts(["U2", "C1"], "01-power")
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
  ]
  let sizes = [
    { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    cap_row("C1"),
  ]
  let plan = match plan_page(parts, sp, spec, sizes) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  let json = emit_page_plan_json(plan, spec)
  assert_true(has_sub_str(json, "\"kind\":\"place-page\""))
  assert_true(has_sub_str(json, "\"y_axis\":\"up\""))
  assert_true(has_sub_str(json, "\"wire_net\":false")) // v3.2: 引线不写 net
  assert_true(has_sub_str(json, "\"verdict\":\"PASS\""))
  assert_true(has_sub_str(json, "\"anchor\":{\"d\":\"U2\",\"at\":[440,440]"))
  assert_true(has_sub_str(json, "\"to\":[440,440]"))
  assert_true(
    has_sub_str(
      json, "\"n\":\"1\",\"net\":\"GND\",\"type\":\"Ground\",\"rot\":180,\"spot\":[370,450]",
    ),
  )
  assert_true(has_sub_str(json, "\"attrs\":{\"designator\":[440,406]"))
  let anchor = emit_page_anchor(plan)
  assert_true(has_sub_str(anchor, "SCHPLACE-PAGE: PASS"))
  assert_true(has_sub_str(anchor, "anchor=U2"))
}

///|
test "几何未冻结红: 无引脚面的件不得 PASS(执行面前提)" {
  let spec = mk_spec()
  let parts = mk_parts(["U2", "C1"], "01-power")
  let sp = [
    mk_sp("U2", "01-power", ["GND", "3V3", "5V"], u2_pin_nets()),
    mk_sp("C1", "01-power", ["GND", "5V"], [("1", "5V"), ("2", "GND")]),
  ]
  // C1 未冻结: 类默认尺寸但无引脚面→必须红
  let plan = match
    plan_page(parts, sp, spec, [
      { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
    ]) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_true(plan.conflicts > 0)
  let frozen = match
    plan_page(parts, sp, spec, [
      { designator: "U2", w: 90, h: 40, pins: u2_pins(), },
      cap_row("C1"),
    ]) {
    Ok(p) => p
    Err(msg) => fail(msg)
  }
  assert_eq(frozen.conflicts, 0)
}

///|
test "pin_nets 解析: 新报告带键/旧报告无键兼容" {
  let line = "{ \"designator\": \"U2\", \"page\": \"01-power\", \"resolved\": true, \"nets\": [\"GND\", \"3V3\"], \"pin_nets\": {\"1\": \"GND\", \"2\": \"3V3\", \"3\": \"5V\", \"4\": \"3V3\"}, \"reason\": \"x\" }"
  match parse_suggest(line) {
    Ok(sp) => {
      assert_eq(sp[0].pin_nets.length(), 4)
      assert_eq(sp[0].pin_nets[2], ("3", "5V"))
      assert_eq(sp[0].nets.length(), 2)
      assert_eq(sp[0].page, "01-power")
    }
    Err(msg) => fail(msg)
  }
  match
    parse_suggest(
      "{ \"designator\": \"U1\", \"page\": \"02-mcu\", \"resolved\": true }",
    ) {
    Ok(sp) => {
      assert_eq(sp[0].pin_nets.length(), 0)
      assert_eq(sp[0].nets.length(), 0)
    }
    Err(msg) => fail(msg)
  }
}
