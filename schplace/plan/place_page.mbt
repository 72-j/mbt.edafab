// place_page: 页内布局引擎 v3.2(拍板 2026-12-25 方案甲四层确定性;
// v3.1=2026-12-26 power 试点实勘回灌; v3.2=同日渲染模型像素级订正)。链:
// pagespec/sizes TOML 装载
// →现态名册(页上实住件)→zone 投票(例外表>锚网多数票平票拒>锚前缀
// fallback>二义红——r5 机器同源)→原点槽+红计→批=页组≤20。
// 四层: L1 锚件居中(锚区盒中心)/L2 zone 投票/L3 槽+红计/L4 批组。
// v3.1 实勘七钉: ①页坐标 y 向上(EasyEDA Pro 页, 行序自上而下铺)
// ②名册=现态页归属(非建议页——跨页 update 不可行, 页上实住件才排)
// ③zone.nets 表序=轨序(rail rank), 组内按轨序+位号自然序排
// ④几何冻结带引脚(sizes [[part.pin]])——旗点/引线/文字位全由计划面
// 算出, 执行面零几何推断(死端旗构造性消除) ⑤视觉外延(旗+网名文字)
// 入出框/说明栏/重叠红计 ⑥近距同侧脚外扇(U2 左三脚纵距 10 案)
// ⑦左脚引线按自撞约束自适应(长网名自撞案)。
// v3.2 渲染模型订正(C6 单件实弹+PNG 像素量测, 2026-12-26):
// ⑧旗名=网名唯一显示面——引线不写 net(计划发 wire_net:false): 线 NET 标签
//   画在引线首段中点、向右延展, 与旗名双标且压脚名/脚号/邻标; 旗引脚落
//   导线即赋名线组, 网表不变(NETDIFF changed=0 实证) ⑨电源旗名**居中**于
//   锚(半宽 3/字), 非自锚向右 6/字; 地族旗不显名(符号半宽 10) ⑩本件旗
//   可视盒两两相交=旗自撞红(封顶仍撞不许静默重叠)。
// TOML 兼容演化: 新键可选, 未知键忽略; 红形=必需键缺/型不符。

///|
/// 矩形(页坐标; x0<x1, y0<y1)。y 轴向由 PageSpec.y_up 定。
pub(all) struct Rect {
  x0 : Int32
  y0 : Int32
  x1 : Int32
  y1 : Int32
}

///|
/// 开区间相交(贴边不咬——共位律: 相邻槽贴边合法)。
fn rects_intersect(a : Rect, b : Rect) -> Bool {
  a.x0 < b.x1 && b.x0 < a.x1 && a.y0 < b.y1 && b.y0 < a.y1
}

///|
/// zone 规格: 盒+锚网表(投票真源, 表序=流序)+首槽原点(可选)。
pub(all) struct ZoneSpec {
  name : String
  box : Rect
  nets : Array[String]
  origin : (Int32, Int32)?
}

///|
/// 引脚几何(相对器件原点偏移; side=left/right/top/bottom)。
pub(all) struct PinGeo {
  number : String
  dx : Int32
  dy : Int32
  side : String
}

///|
/// 件几何冻结行(sizes TOML; 缺席走 pagespec 类默认——无引脚面)。
pub(all) struct SizeRow {
  designator : String
  w : Int32
  h : Int32
  pins : Array[PinGeo]
}

///|
/// 页规格(pagespec TOML 手工面)。
pub(all) struct PageSpec {
  page : String
  y_up : Bool
  frame_w : Int32
  frame_h : Int32
  margin : Int32
  title : Rect
  pad : Int32
  zones : Array[ZoneSpec]
  anchor_zone : String
  anchor_prefix : String
  grid_dx : Int32
  grid_dy : Int32
  ext_x : Int32
  ext_up : Int32
  ext_down : Int32
  stub : Int32
  stub_char : Int32
  stub_max : Int32
  stub_mid : Int32
  fan_gap : Int32
  attr_des : (Int32, Int32)
  attr_val : (Int32, Int32)
  size_defaults : Array[(String, Int32, Int32)]
  exceptions : Map[String, String]
}

///|
/// 单脚旗点计划: 一脚一旗一引线(flag-per-pin——共锚雷区构造性消除)。
pub(all) struct FlagPlan {
  number : String
  net : String
  flag_type : String
  rot : Int32
  spot_x : Int32
  spot_y : Int32
  line : Array[(Int32, Int32)]
}

///|
/// 单件位移(目标=器件原点; flags/attrs=执行面照抄契约)。
pub(all) struct PageMove {
  designator : String
  zone : String
  from_page : String
  from_x : Int32
  from_y : Int32
  to_x : Int32
  to_y : Int32
  w : Int32
  h : Int32
  flags : Array[FlagPlan]
  attr_des : (Int32, Int32)
  attr_val : (Int32, Int32)
}

///|
pub(all) struct PagePlan {
  page : String
  parts_total : Int32
  suggest_elsewhere : Int32
  anchor : String
  anchor_x : Int32
  anchor_y : Int32
  anchor_cx : Int32
  anchor_cy : Int32
  moves : Array[PageMove]
  zone_parts : Array[(String, Array[String])]
  batches : Array[Array[String]]
  conflicts : Int32
}

///|
/// 自然序位号比较(字母前缀→数值段→余串): C2<C9<C10, FB1<FB2, R6<R7。
fn nat_cmp(a : String, b : String) -> Int32 {
  let na = a.length()
  let nb = b.length()
  let mut i = 0
  let mut j = 0
  while i < na && j < nb {
    let ca = a[i].to_int()
    let cb = b[j].to_int()
    let da = ca >= 48 && ca <= 57
    let db = cb >= 48 && cb <= 57
    if da && db {
      while i < na && a[i].to_int() == 48 {
        i = i + 1
      }
      while j < nb && b[j].to_int() == 48 {
        j = j + 1
      }
      let mut ka = i
      let mut kb = j
      while ka < na && a[ka].to_int() >= 48 && a[ka].to_int() <= 57 {
        ka = ka + 1
      }
      while kb < nb && b[kb].to_int() >= 48 && b[kb].to_int() <= 57 {
        kb = kb + 1
      }
      let la = ka - i
      let lb = kb - j
      let mut r = 0
      if la != lb {
        r = la - lb
      } else {
        let mut t = 0
        while t < la && r == 0 {
          if a[i + t] != b[j + t] {
            r = a[i + t].to_int() - b[j + t].to_int()
          }
          t = t + 1
        }
      }
      if r != 0 {
        return r
      }
      i = ka
      j = kb
    } else if ca != cb {
      return ca - cb
    } else {
      i = i + 1
      j = j + 1
    }
  }
  na - i - (nb - j)
}

///|
/// 网名→网络符号类型(EDA 词表: GND→Ground 地; GNDA→AnalogGround 模拟
/// 地; 余 Power——AGENTS 30 camelCase 律)。
fn flag_type_of(net : String) -> String {
  if net == "GND" {
    "Ground"
  } else if net == "GNDA" {
    "AnalogGround"
  } else {
    "Power"
  }
}

///|
fn is_ground_type(t : String) -> Bool {
  t != "Power"
}

///|
/// 引脚侧向单位向量(页坐标 y-up: top=+y, bottom=-y)。
fn side_dir(side : String) -> (Int32, Int32) {
  if side == "left" {
    (-1, 0)
  } else if side == "right" {
    (1, 0)
  } else if side == "top" {
    (0, 1)
  } else {
    (0, -1)
  }
}

///|
/// 旗符号横向半宽(实测 21 单位宽→10)。
const FLAG_SYMBOL_HALF : Int32 = 10

///|
/// 旗可视纵向深(符号 19+让位 2; 电源旗名在符号外侧 12..19 带内)。
const FLAG_VISUAL_DEPTH : Int32 = 21

///|
/// 旗名半宽: 电源旗名居中于锚(stub_char 6/字→半宽 3/字+1 让位); 地族不
/// 显名=0。
fn name_half(net : String, ground : Bool, char_half : Int32) -> Int32 {
  if ground {
    0
  } else {
    char_half * net.length() + 1
  }
}

///|
/// 旗横向可视半宽=符号半宽与名半宽取大。
fn flag_half(net : String, ground : Bool, char_half : Int32) -> Int32 {
  let nh = name_half(net, ground, char_half)
  if nh > FLAG_SYMBOL_HALF {
    nh
  } else {
    FLAG_SYMBOL_HALF
  }
}

///|
/// 旗可视盒(页坐标): 横=锚±可视半宽; 纵=符号侧自锚起深 21(电源旗朝上/
/// 地族旗朝下为 rot 0, rot 180 镜像到锚另一侧)。
fn flag_box(f : FlagPlan, spec : PageSpec) -> Rect {
  let ground = is_ground_type(f.flag_type)
  let half = flag_half(f.net, ground, spec.stub_char / 2)
  let up = if ground { f.rot == 180 } else { f.rot == 0 }
  let (y0, y1) = if up {
    (f.spot_y, f.spot_y + FLAG_VISUAL_DEPTH)
  } else {
    (f.spot_y - FLAG_VISUAL_DEPTH, f.spot_y)
  }
  { x0: f.spot_x - half, y0, x1: f.spot_x + half, y1, }
}

///|
/// 左脚引线自适应(旗名自撞约束): 电源旗名居中于锚, 其右端(锚+名半宽)不得
/// 触及本件右侧旗可视左沿(右界=右旗锚-右旗可视半宽的最小值)——留 2 让位:
/// s ≥ 名半宽+2+脚端x-右界。右界=None(无右脚)无约束; 右脚不加长(旗名
/// 居中, 加长两侧对称只撞邻件)。封顶 stub_max——仍不够=旗名自撞红。
fn left_stub_len(
  ex : Int32,
  net : String,
  right_limit : Int32?,
  spec : PageSpec,
  errs : Array[String],
  pin : String,
) -> Int32 {
  let mut len = spec.stub
  match right_limit {
    Some(limit) => {
      let need = name_half(net, false, spec.stub_char / 2) + 2 + ex - limit
      if need > len {
        len = need
      }
      if len > spec.stub_max {
        errs.push(
          "旗名自撞红: 左脚 \{pin} 网名 \{net} 需引线 \{len} > stub_max \{spec.stub_max}(旗名触及右侧旗)",
        )
        len = spec.stub_max
      }
    }
    None => ()
  }
  len
}

///|
/// 单器件旗点计划。近距同侧脚组(纵距<fan_gap)外扇: 上下脚符号背离
/// 本体生长(地族默认朝下/电源族默认朝上, 故 rot 分族), 中脚(dy==0)
/// 加长直线引线; 余脚直线引线, 左侧电源旗按旗名自撞约束自适应长度,
/// 上/下侧脚按符号朝向翻 rot。红: 脚网缺席(该脚无旗)/旗名封顶仍撞/
/// 本件旗可视盒两两相交(旗自撞)。引线不写 net(v3.2: 旗名即网名)。
fn flag_plans(
  ox : Int32,
  oy : Int32,
  pins : Array[PinGeo],
  pin_nets : Map[String, String],
  spec : PageSpec,
  errs : Array[String],
) -> Array[FlagPlan] {
  let out : Array[FlagPlan] = []
  for p in pins {
    if pin_nets.get(p.number) is None {
      errs.push(
        "脚网缺席红: 脚 \{p.number} 无网名(布点报告 pin_nets 缺)",
      )
      continue
    }
    let net = match pin_nets.get(p.number) {
      Some(n) => n
      None => abort("unreachable")
    }
    let ft = flag_type_of(net)
    let ground = is_ground_type(ft)
    let mut tight = false
    for q in pins {
      if q.number != p.number && q.side == p.side {
        let mut diff = p.dy - q.dy
        if diff < 0 {
          diff = -diff
        }
        if diff < spec.fan_gap {
          tight = true
        }
      }
    }
    let (sx, sy) = side_dir(p.side)
    let ex = ox + p.dx
    let ey = oy + p.dy
    // 右界(左脚旗名自撞约束基准)=右脚旗可视左沿的最小值; 无右脚=None。
    // 右脚网缺席(该脚另报红)按符号半宽计。
    let mut right_limit : Int32? = None
    for q in pins {
      if q.side == "right" {
        let qn = match pin_nets.get(q.number) {
          Some(n) => n
          None => ""
        }
        let edge = ox +
          q.dx +
          spec.stub -
          flag_half(qn, is_ground_type(flag_type_of(qn)), spec.stub_char / 2)
        match right_limit {
          Some(cur) => if edge < cur { right_limit = Some(edge) }
          None => right_limit = Some(edge)
        }
      }
    }
    let len = if tight {
      if p.dy != 0 {
        spec.stub
      } else {
        spec.stub_mid
      }
    } else if p.side == "left" && !ground {
      left_stub_len(ex, net, right_limit, spec, errs, p.number)
    } else {
      spec.stub
    }
    let rot = if tight {
      if p.dy == 0 {
        0
      } else if ground {
        if p.dy > 0 {
          180
        } else {
          0
        }
      } else if p.dy > 0 {
        0
      } else {
        180
      }
    } else if p.side == "top" {
      if ground {
        180
      } else {
        0
      }
    } else if p.side == "bottom" {
      if ground {
        0
      } else {
        180
      }
    } else {
      0
    }
    let spx = ex + sx * len
    let spy = ey + sy * len
    out.push({
      number: p.number,
      net,
      flag_type: ft,
      rot,
      spot_x: spx,
      spot_y: spy,
      line: [(ex, ey), (spx, spy)],
    })
  }
  // 旗自撞红: 本件旗可视盒(符号+居中旗名)两两相交=静默重叠, 不许 PASS
  let count = out.length()
  for i in 0..<count {
    for j in (i + 1)..<count {
      let bi = flag_box(out[i], spec)
      let bj = flag_box(out[j], spec)
      if rects_intersect(bi, bj) {
        errs.push(
          "旗自撞红: 脚 \{out[i].number}×脚 \{out[j].number} 旗可视盒相交(\{out[i].net}/\{out[j].net})",
        )
      }
    }
  }
  out
}

///|
/// TOML 取器(保守形: 型不符=None)。
fn spec_int(v : @toml.TomlValue) -> Int32? {
  match v {
    TomlInteger(n) => Some(n.to_int())
    _ => None
  }
}

///|
fn spec_string(v : @toml.TomlValue) -> String? {
  match v {
    TomlString(s) => Some(s)
    _ => None
  }
}

///|
fn spec_ints(v : @toml.TomlValue) -> Array[Int32]? {
  match v {
    TomlArray(arr) => {
      let out : Array[Int32] = []
      for x in arr {
        match spec_int(x) {
          Some(n) => out.push(n)
          None => return None
        }
      }
      Some(out)
    }
    _ => None
  }
}

///|
fn spec_strings(v : @toml.TomlValue) -> Array[String]? {
  match v {
    TomlArray(arr) => {
      let out : Array[String] = []
      for x in arr {
        match spec_string(x) {
          Some(s) => out.push(s)
          None => return None
        }
      }
      Some(out)
    }
    _ => None
  }
}

///|
fn spec_table(
  t : Map[String, @toml.TomlValue],
  key : String,
) -> Map[String, @toml.TomlValue]? {
  match t.get(key) {
    Some(TomlTable(sub)) => Some(sub)
    _ => None
  }
}

///|
fn spec_tables(v : @toml.TomlValue) -> Array[Map[String, @toml.TomlValue]]? {
  match v {
    TomlArray(arr) => {
      let out : Array[Map[String, @toml.TomlValue]] = []
      for x in arr {
        match x {
          TomlTable(t) => out.push(t)
          _ => return None
        }
      }
      Some(out)
    }
    _ => None
  }
}

///|
fn spec_rect4(t : Map[String, @toml.TomlValue], key : String) -> Rect? {
  match t.get(key) {
    Some(v) =>
      match spec_ints(v) {
        Some(a) =>
          if a.length() == 4 {
            Some({ x0: a[0], y0: a[1], x1: a[2], y1: a[3], })
          } else {
            None
          }
        None => None
      }
    None => None
  }
}

///|
/// 可选整数数组键(缺/型不符=None)。
fn spec_ints_opt(
  t : Map[String, @toml.TomlValue],
  key : String,
) -> Array[Int32]? {
  match t.get(key) {
    Some(v) => spec_ints(v)
    None => None
  }
}

///|
/// 必需整数取(缺/型不符=Err 带键名)。
fn need_int(
  t : Map[String, @toml.TomlValue],
  key : String,
  ctx : String,
) -> Result[Int32, String] {
  match t.get(key) {
    Some(v) =>
      match spec_int(v) {
        Some(n) => Ok(n)
        None => Err("\{ctx}.\{key} 型不符")
      }
    None => Err("\{ctx}.\{key} 缺")
  }
}

///|
/// 可选整数键读取(给定量, 缺/型不符=原值)。
fn opt_int(
  t : Map[String, @toml.TomlValue],
  key : String,
  dflt : Int32,
) -> Int32 {
  match t.get(key) {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => dflt
      }
    None => dflt
  }
}

///|
/// 可选二点键读取(缺/形非 2 元=原值)。
fn opt_pair(
  t : Map[String, @toml.TomlValue],
  key : String,
  dflt : (Int32, Int32),
) -> (Int32, Int32) {
  match spec_ints_opt(t, key) {
    Some(p) => if p.length() == 2 { (p[0], p[1]) } else { dflt }
    None => dflt
  }
}

///|
/// pagespec 装载。红形=meta.page/frame/zone/anchor 缺或型不符。
pub fn parse_pagespec(text : String) -> Result[PageSpec, String] {
  let root = @toml.parse(text) catch {
    e => return Err("pagespec toml parse: \{e.to_string()}")
  }
  let t = match root {
    TomlTable(t) => t
    _ => return Err("pagespec toml: root not a table")
  }
  let meta = match spec_table(t, "meta") {
    Some(m) => m
    None => return Err("pagespec: meta 缺")
  }
  let page = match meta.get("page") {
    Some(v) =>
      match spec_string(v) {
        Some(s) => s
        None => return Err("pagespec: meta.page 型不符")
      }
    None => return Err("pagespec: meta.page 缺")
  }
  let y_up = match meta.get("y_axis") {
    Some(v) =>
      match spec_string(v) {
        Some("up") => true
        Some("down") => false
        _ => return Err("pagespec: meta.y_axis 期待 up|down")
      }
    None => false
  }
  let frame = match spec_table(t, "frame") {
    Some(f) => f
    None => return Err("pagespec: frame 缺")
  }
  let frame_w = match need_int(frame, "w", "frame") {
    Ok(n) => n
    Err(e) => return Err("pagespec: \{e}")
  }
  let frame_h = match need_int(frame, "h", "frame") {
    Ok(n) => n
    Err(e) => return Err("pagespec: \{e}")
  }
  let margin = opt_int(frame, "margin", 40)
  let pad = opt_int(frame, "pad", 20)
  let title = match spec_rect4(frame, "title") {
    Some(r) => r
    None => return Err("pagespec: frame.title 缺或形非 [x0,y0,x1,y1]")
  }
  let grid = match spec_table(t, "grid") {
    Some(g) => g
    None => return Err("pagespec: grid 缺")
  }
  let grid_dx = match need_int(grid, "dx", "grid") {
    Ok(n) => n
    Err(e) => return Err("pagespec: \{e}")
  }
  let grid_dy = match need_int(grid, "dy", "grid") {
    Ok(n) => n
    Err(e) => return Err("pagespec: \{e}")
  }
  let empty : Map[String, @toml.TomlValue] = Map([])
  let layout = match spec_table(t, "layout") {
    Some(l) => l
    None => empty
  }
  let ext_x = opt_int(layout, "ext_x", 30)
  let ext_up = opt_int(layout, "ext_up", 36)
  let ext_down = opt_int(layout, "ext_down", 28)
  let flagt = match spec_table(t, "flag") {
    Some(f) => f
    None => empty
  }
  let stub = opt_int(flagt, "stub", 10)
  let stub_char = opt_int(flagt, "stub_char", 6)
  let stub_max = opt_int(flagt, "stub_max", 40)
  let stub_mid = opt_int(flagt, "stub_mid", 40)
  let fan_gap = opt_int(flagt, "fan_gap", 20)
  let attrst = match spec_table(t, "attrs") {
    Some(a) => a
    None => empty
  }
  let attr_val = opt_pair(attrst, "value", (0, 22))
  let attr_des = opt_pair(attrst, "designator", (0, -14))
  // [size.default] 类默认(可选)
  let defaults : Array[(String, Int32, Int32)] = []
  match spec_table(t, "size") {
    Some(sz) =>
      match spec_table(sz, "default") {
        Some(d) => {
          let names : Array[String] = []
          for k in d.keys() {
            names.push(k)
          }
          names.sort_by(lex_cmp2)
          for k in names {
            match d.get(k) {
              Some(v) =>
                match spec_ints(v) {
                  Some(p) =>
                    if p.length() == 2 {
                      defaults.push((k, p[0], p[1]))
                    }
                  None => ()
                }
              None => ()
            }
          }
        }
        None => ()
      }
    None => ()
  }
  // anchor(必需: zone+prefix)
  let anch = match spec_table(t, "anchor") {
    Some(a) => a
    None => return Err("pagespec: anchor 缺")
  }
  let anchor_zone = match anch.get("zone") {
    Some(v) =>
      match spec_string(v) {
        Some(s) => s
        None => return Err("pagespec: anchor.zone 型不符")
      }
    None => return Err("pagespec: anchor.zone 缺")
  }
  let anchor_prefix = match anch.get("prefix") {
    Some(v) =>
      match spec_string(v) {
        Some(s) => s
        None => return Err("pagespec: anchor.prefix 型不符")
      }
    None => return Err("pagespec: anchor.prefix 缺")
  }
  // zone.* (装载序=zone 名 lex 序——确定性)
  let zones_t = match spec_table(t, "zone") {
    Some(z) => z
    None => return Err("pagespec: zone 缺")
  }
  let zone_names : Array[String] = []
  for k in zones_t.keys() {
    zone_names.push(k)
  }
  zone_names.sort_by(lex_cmp2)
  let zones : Array[ZoneSpec] = []
  for name in zone_names {
    let zt = match zones_t.get(name) {
      Some(TomlTable(z)) => z
      Some(_) => return Err("pagespec: zone.\{name} 型不符")
      None => return Err("pagespec: zone.\{name} 缺")
    }
    let box = match spec_rect4(zt, "box") {
      Some(r) => r
      None =>
        return Err("pagespec: zone.\{name}.box 缺或形非 [x0,y0,x1,y1]")
    }
    let nets = match zt.get("nets") {
      Some(v) =>
        match spec_strings(v) {
          Some(a) => a
          None => return Err("pagespec: zone.\{name}.nets 型不符")
        }
      None => return Err("pagespec: zone.\{name}.nets 缺")
    }
    let origin : (Int32, Int32)? = match spec_ints_opt(zt, "origin") {
      Some(a) => if a.length() == 2 { Some((a[0], a[1])) } else { None }
      None => None
    }
    zones.push({ name, box, nets, origin, })
  }
  if zones.length() == 0 {
    return Err("pagespec: zone 全缺")
  }
  // 例外表(可选: 件→zone 名)
  let exceptions : Map[String, String] = Map([])
  match spec_table(t, "exception") {
    Some(e) =>
      for k in e.keys() {
        match e.get(k) {
          Some(v) =>
            match spec_string(v) {
              Some(s) => exceptions[k] = s
              None => return Err("pagespec: exception.\{k} 型不符")
            }
          None => ()
        }
      }
    None => ()
  }
  Ok({
    page,
    y_up,
    frame_w,
    frame_h,
    margin,
    title,
    pad,
    zones,
    anchor_zone,
    anchor_prefix,
    grid_dx,
    grid_dy,
    ext_x,
    ext_up,
    ext_down,
    stub,
    stub_char,
    stub_max,
    stub_mid,
    fan_gap,
    attr_des,
    attr_val,
    size_defaults: defaults,
    exceptions,
  })
}

///|
/// sizes 冻结表装载([[part]] designator/w/h + [[part.pin]] n/dx/dy/side;
/// 空表=全走类默认——无引脚面)。
pub fn parse_sizes(text : String) -> Result[Array[SizeRow], String] {
  let root = @toml.parse(text) catch {
    e => return Err("sizes toml parse: \{e.to_string()}")
  }
  let t = match root {
    TomlTable(t) => t
    _ => return Err("sizes toml: root not a table")
  }
  let out : Array[SizeRow] = []
  match t.get("part") {
    Some(v) => {
      let rows = match spec_tables(v) {
        Some(r) => r
        None => return Err("sizes: part 型不符(期待 [[part]] 表数组)")
      }
      for rt in rows {
        let d = match rt.get("designator") {
          Some(v) =>
            match spec_string(v) {
              Some(s) => s
              None => return Err("sizes: part.designator 型不符")
            }
          None => return Err("sizes: part.designator 缺")
        }
        let w = match need_int(rt, "w", "sizes: part.\{d}") {
          Ok(n) => n
          Err(e) => return Err(e)
        }
        let h = match need_int(rt, "h", "sizes: part.\{d}") {
          Ok(n) => n
          Err(e) => return Err(e)
        }
        let pins : Array[PinGeo] = []
        match rt.get("pin") {
          Some(pv) =>
            match spec_tables(pv) {
              Some(prs) =>
                for prt in prs {
                  let num = match prt.get("n") {
                    Some(v) =>
                      match spec_string(v) {
                        Some(s) => s
                        None => return Err("sizes: part.\{d}.pin.n 型不符")
                      }
                    None => return Err("sizes: part.\{d}.pin.n 缺")
                  }
                  let ctx = "sizes: part.\{d}.pin.\{num}"
                  let pdx = match need_int(prt, "dx", ctx) {
                    Ok(n) => n
                    Err(e) => return Err(e)
                  }
                  let pdy = match need_int(prt, "dy", ctx) {
                    Ok(n) => n
                    Err(e) => return Err(e)
                  }
                  let side = match prt.get("side") {
                    Some(v) =>
                      match spec_string(v) {
                        Some(s) => s
                        None => return Err("\{ctx}.side 型不符")
                      }
                    None => return Err("\{ctx}.side 缺")
                  }
                  pins.push({ number: num, dx: pdx, dy: pdy, side, })
                }
              None =>
                return Err(
                  "sizes: part.\{d}.pin 型不符(期待 [[part.pin]])",
                )
            }
          None => ()
        }
        out.push({ designator: d, w, h, pins, })
      }
    }
    None => ()
  }
  Ok(out)
}

///|
/// 件 bbox 三级: 冻结表 > pagespec 类默认(前缀首中) > 保守缺省(80x60)。
fn size_of(
  d : String,
  sizes : Map[String, SizeRow],
  spec : PageSpec,
) -> (Int32, Int32) {
  match sizes.get(d) {
    Some(r) => (r.w, r.h)
    None => {
      for tri in spec.size_defaults {
        let (pfx, w, h) = tri
        if d.has_prefix(pfx) {
          return (w, h)
        }
      }
      (80, 60)
    }
  }
}

///|
/// 轨序: 件网集中首中 zone.nets 的表序(未中=大数)。
fn rail_rank(z : ZoneSpec, nets : Array[String]) -> Int32 {
  let mut best = 1 << 30
  for j in 0..<z.nets.length() {
    if nets.contains(z.nets[j]) && j < best {
      best = j
    }
  }
  best
}

///|
/// 视觉 bbox(按实际旗点算: 引脚 reach+引线+旗可视半宽——电源旗名居中于锚
/// 取名半宽/地族取符号半宽; 纵向旗点两侧各留 26(符号深 19+让位), 并取
/// 属性文字位[体上沿+26/体下沿+18]的外包——固定外延低估 U2 左引线
/// reach=100 案)。
fn visual_bbox(
  ox : Int32,
  oy : Int32,
  w : Int32,
  h : Int32,
  flags : Array[FlagPlan],
  spec : PageSpec,
) -> Rect {
  let mut x0 = ox - w / 2
  let mut x1 = ox + w / 2
  let mut up = spec.ext_up
  let mut down = spec.ext_down
  if h / 2 + 26 > up {
    up = h / 2 + 26
  }
  if h / 2 + 18 > down {
    down = h / 2 + 18
  }
  for f in flags {
    let half = flag_half(f.net, is_ground_type(f.flag_type), spec.stub_char / 2)
    if f.spot_x - half < x0 {
      x0 = f.spot_x - half
    }
    if f.spot_x + half > x1 {
      x1 = f.spot_x + half
    }
    if f.spot_y - oy + 26 > up {
      up = f.spot_y - oy + 26
    }
    if oy - f.spot_y + 26 > down {
      down = oy - f.spot_y + 26
    }
  }
  { x0, y0: oy - down, x1, y1: oy + up, }
}

///|
/// 件脚级网表映射(布点报告 pin_nets→Map)。
fn pin_net_map(s : SuggestPlace) -> Map[String, String] {
  let m : Map[String, String] = Map([])
  for pair in s.pin_nets {
    let (pn, net) = pair
    m[pn] = net
  }
  m
}

///|
/// 四层引擎 v3.2 主刀。红形(全计 conflicts→verdict FAIL): 布点缺席/
/// 布点未解/zone 二义/例外 zone 未知/槽溢出/出框/说明栏/重叠/脚网缺席/
/// 旗名封顶仍撞/旗自撞/几何未冻结/居中守卫。锚件=锚前缀件中 bbox 面积
/// 最大者(平票位号自然序小者)。
pub fn plan_page(
  parts : Array[PartPos],
  suggest : Array[SuggestPlace],
  spec : PageSpec,
  sizes : Array[SizeRow],
) -> Result[PagePlan, String] {
  let errs : Array[String] = []
  let mut conflicts = 0
  let smap : Map[String, SuggestPlace] = Map([])
  for s in suggest {
    match smap.get(s.designator) {
      Some(_) => {
        errs.push("布点重名红: \{s.designator} 报告面重复")
        conflicts = conflicts + 1
      }
      None => smap[s.designator] = s
    }
  }
  let from_map : Map[String, PartPos] = Map([])
  for p in parts {
    from_map[p.designator] = p
  }
  // 名册=现态页归属(页上实住件)
  let roster : Array[String] = []
  for p in parts {
    if p.page == spec.page && !roster.contains(p.designator) {
      roster.push(p.designator)
    }
  }
  roster.sort_by(nat_cmp)
  let sizes_map : Map[String, SizeRow] = Map([])
  for r in sizes {
    sizes_map[r.designator] = r
  }
  // 建议页=本页而现态在他页: 跨页迁移动候拍(非红, 计数显形)
  let mut elsewhere = 0
  for s in suggest {
    if s.page == spec.page && s.resolved && !roster.contains(s.designator) {
      elsewhere = elsewhere + 1
    }
  }
  // 锚区盒(锚件居中基准)
  let mut anchor_box : Rect? = None
  for z in spec.zones {
    if z.name == spec.anchor_zone {
      anchor_box = Some(z.box)
    }
  }
  let abox = match anchor_box {
    Some(b) => b
    None =>
      return Err("pagespec: anchor.zone \{spec.anchor_zone} 不在 zone 表")
  }
  let cx = (abox.x0 + abox.x1) / 2
  let cy = (abox.y0 + abox.y1) / 2
  // L1 锚件: 锚前缀件中面积最大(平票位号自然序小)——居锚区盒中心
  let mut anchor = ""
  for d in roster {
    if d.has_prefix(spec.anchor_prefix) {
      if anchor == "" {
        anchor = d
      } else {
        let (wa, ha) = size_of(anchor, sizes_map, spec)
        let (wd, hd) = size_of(d, sizes_map, spec)
        if wd * hd > wa * ha || (wd * hd == wa * ha && nat_cmp(d, anchor) < 0) {
          anchor = d
        }
      }
    }
  }
  // L2 zone 归属(非锚件)
  let zone_of : Map[String, String] = Map([])
  let nets_of : Map[String, Array[String]] = Map([])
  let zone_names : Array[String] = []
  for z in spec.zones {
    zone_names.push(z.name)
  }
  for d in roster {
    if d == anchor {
      continue
    }
    if smap.get(d) is None {
      errs.push("布点缺席红: \{d} 布点报告无此件")
      conflicts = conflicts + 1
      continue
    }
    let s = match smap.get(d) {
      Some(s) => s
      None => abort("unreachable")
    }
    if !s.resolved {
      errs.push("布点未解红: \{d} 二义红未拍板")
      conflicts = conflicts + 1
      continue
    }
    nets_of[d] = s.nets
    match spec.exceptions.get(d) {
      Some(zn) =>
        if zone_names.contains(zn) {
          zone_of[d] = zn
          continue
        } else {
          errs.push("例外 zone 未知红: \{d}→\{zn}")
          conflicts = conflicts + 1
          continue
        }
      None => ()
    }
    let tally : Map[String, Int32] = Map([])
    let order : Array[String] = []
    for net in s.nets {
      for z in spec.zones {
        if z.nets.contains(net) {
          match tally.get(z.name) {
            Some(c) => tally[z.name] = c + 1
            None => {
              tally[z.name] = 1
              order.push(z.name)
            }
          }
        }
      }
    }
    let mut best = ""
    let mut best_n = 0
    let mut second_n = 0
    for zn in order {
      match tally.get(zn) {
        Some(c) =>
          if c > best_n {
            second_n = best_n
            best_n = c
            best = zn
          } else if c > second_n {
            second_n = c
          }
        None => ()
      }
    }
    if best_n > 0 && best_n > second_n {
      zone_of[d] = best
      continue
    }
    if d.has_prefix(spec.anchor_prefix) {
      zone_of[d] = spec.anchor_zone
      continue
    }
    errs.push(
      "zone 二义红: \{d} 平票或零票无前缀(nets=\{s.nets.join(",")})",
    )
    conflicts = conflicts + 1
  }
  // L3 原点槽: zone lex 序×(轨序, 位号自然序); 溢出/出框/说明栏/重叠红
  let moves : Array[PageMove] = []
  let boxes : Array[(String, Rect)] = []
  let zone_parts : Array[(String, Array[String])] = []
  for z in spec.zones {
    let members : Array[String] = []
    for d in roster {
      match zone_of.get(d) {
        Some(zn) => if zn == z.name { members.push(d) }
        None => ()
      }
    }
    members.sort_by(fn(a, b) {
      let ra = rail_rank(z, nets_of[a])
      let rb = rail_rank(z, nets_of[b])
      if ra != rb {
        ra - rb
      } else {
        nat_cmp(a, b)
      }
    })
    let placed_names : Array[String] = []
    let mut half = 0
    for d in members {
      let (w, _h) = size_of(d, sizes_map, spec)
      if w / 2 > half {
        half = w / 2
      }
    }
    // 缺省首槽原点=盒内缩 pad+外延+件半宽(y-up 自上而下/缺省自下而上)
    let (ox0, oy0) = match z.origin {
      Some(o) => o
      None =>
        if spec.y_up {
          (
            z.box.x0 + spec.pad + spec.ext_x + half,
            z.box.y1 - spec.pad - spec.ext_up,
          )
        } else {
          (
            z.box.x0 + spec.pad + spec.ext_x + half,
            z.box.y0 + spec.pad + spec.ext_down,
          )
        }
    }
    let span = z.box.x1 - spec.pad - spec.ext_x - ox0 - half
    let cols = if span <= 0 { 1 } else { 1 + span / spec.grid_dx }
    let n = members.length()
    for k in 0..<n {
      let d = members[k]
      let col = k % cols
      let row = k / cols
      let ox = ox0 + col * spec.grid_dx
      let oy = if spec.y_up {
        oy0 - row * spec.grid_dy
      } else {
        oy0 + row * spec.grid_dy
      }
      let (w, h) = size_of(d, sizes_map, spec)
      let geo_pins : Array[PinGeo] = match sizes_map.get(d) {
        Some(r) => r.pins
        None => []
      }
      // 执行面前提: 无冻结引脚面=无旗计划(拆旧旗后无新旗可挂→脚脱网)
      if geo_pins.length() == 0 {
        errs.push(
          "几何未冻结红: \{d} sizes 无引脚面(执行面无法重连)",
        )
        conflicts = conflicts + 1
      }
      let ferrs : Array[String] = []
      let flags = flag_plans(
        ox,
        oy,
        geo_pins,
        pin_net_map(smap[d]),
        spec,
        ferrs,
      )
      if ferrs.length() > 0 {
        conflicts = conflicts + 1
      }
      for e in ferrs {
        errs.push("\{d} \{e}")
      }
      let bb = visual_bbox(ox, oy, w, h, flags, spec)
      let fits_y = if spec.y_up {
        bb.y0 >= z.box.y0 + spec.pad
      } else {
        bb.y1 <= z.box.y1 - spec.pad
      }
      if !(bb.x0 >= z.box.x0 + spec.pad &&
        bb.x1 <= z.box.x1 - spec.pad &&
        fits_y) {
        errs.push("槽溢出红: \{d} 槽越 zone.\{z.name} 盒(\{ox},\{oy})")
        conflicts = conflicts + 1
        continue
      }
      let from = from_map[d]
      moves.push({
        designator: d,
        zone: z.name,
        from_page: from.page,
        from_x: from.x,
        from_y: from.y,
        to_x: ox,
        to_y: oy,
        w,
        h,
        flags,
        attr_des: (ox + spec.attr_des.0, oy - h / 2 + spec.attr_des.1),
        attr_val: (ox + spec.attr_val.0, oy + h / 2 + spec.attr_val.1),
      })
      boxes.push((d, bb))
      placed_names.push(d)
    }
    zone_parts.push((z.name, placed_names))
  }
  // 锚件位移(居中)——首件
  if anchor != "" {
    let (wa, ha) = size_of(anchor, sizes_map, spec)
    let anchor_pins : Array[PinGeo] = match sizes_map.get(anchor) {
      Some(r) => r.pins
      None => []
    }
    if anchor_pins.length() == 0 {
      errs.push(
        "几何未冻结红: \{anchor} sizes 无引脚面(执行面无法重连)",
      )
      conflicts = conflicts + 1
    }
    let aerrs : Array[String] = []
    let flags = flag_plans(
      cx,
      cy,
      anchor_pins,
      pin_net_map(smap[anchor]),
      spec,
      aerrs,
    )
    if aerrs.length() > 0 {
      conflicts = conflicts + 1
    }
    for e in aerrs {
      errs.push("\{anchor} \{e}")
    }
    let bb = visual_bbox(cx, cy, wa, ha, flags, spec)
    let from = from_map[anchor]
    moves.insert(0, {
      designator: anchor,
      zone: spec.anchor_zone,
      from_page: from.page,
      from_x: from.x,
      from_y: from.y,
      to_x: cx,
      to_y: cy,
      w: wa,
      h: ha,
      flags,
      attr_des: (cx + spec.attr_des.0, cy - ha / 2 + spec.attr_des.1),
      attr_val: (cx + spec.attr_val.0, cy + ha / 2 + spec.attr_val.1),
    })
    boxes.push((anchor, bb))
  }
  // 出框/说明栏/重叠(视觉 bbox 面)
  for pair in boxes {
    let (d, bb) = pair
    let in_frame = bb.x0 >= spec.margin &&
      bb.y0 >= spec.margin &&
      bb.x1 <= spec.frame_w - spec.margin &&
      bb.y1 <= spec.frame_h - spec.margin
    if !in_frame {
      errs.push("出框红: \{d} 视觉 bbox 越框内缩界")
      conflicts = conflicts + 1
    }
    if rects_intersect(bb, spec.title) {
      errs.push("说明栏红: \{d} 视觉 bbox 压说明栏")
      conflicts = conflicts + 1
    }
  }
  let nb = boxes.length()
  for i in 0..<nb {
    for j in (i + 1)..<nb {
      let (da, ba) = boxes[i]
      let (db, bbx) = boxes[j]
      if rects_intersect(ba, bbx) {
        errs.push("重叠红: \{da}×\{db} 视觉 bbox 相交")
        conflicts = conflicts + 1
      }
    }
  }
  if errs.length() > 0 {
    for e in errs {
      eprintln("SCHPLACE-PAGE-ERR: \{e}")
    }
  }
  // L4 批=页组≤20(批律 25 硬)
  let batches : Array[Array[String]] = []
  let mut cur : Array[String] = []
  for m in moves {
    if cur.length() >= BATCH_CHUNK {
      batches.push(cur)
      cur = []
    }
    cur.push(m.designator)
  }
  if cur.length() > 0 {
    batches.push(cur)
  }
  for b in batches {
    if b.length() > BATCH_MAX {
      return Err("批超红: 批 \{b.length()} > 25")
    }
  }
  Ok({
    page: spec.page,
    parts_total: roster.length(),
    suggest_elsewhere: elsewhere,
    anchor,
    anchor_x: if anchor != "" {
      moves[0].to_x
    } else {
      0
    },
    anchor_y: if anchor != "" {
      moves[0].to_y
    } else {
      0
    },
    anchor_cx: cx,
    anchor_cy: cy,
    moves,
    zone_parts,
    batches,
    conflicts,
  })
}

///|
/// 页计划 JSON 发射(产物面=执行面照抄契约; 手拼保守形)。wire_net:false=
/// 引线不写 net(旗名即网名唯一显示面), 执行面照抄。
pub fn emit_page_plan_json(p : PagePlan, spec : PageSpec) -> String {
  let verdict = if p.conflicts == 0 { "PASS" } else { "FAIL" }
  let y_axis = if spec.y_up { "up" } else { "down" }
  let buf : Array[String] = []
  buf.push(
    "{\"rev\":\"A\",\"kind\":\"place-page\",\"page\":\"\{p.page}\",\"y_axis\":\"\{y_axis}\",\"wire_net\":false,\"parts\":\{p.parts_total},\"suggest_elsewhere\":\{p.suggest_elsewhere},",
  )
  buf.push(
    "\"anchor\":{\"d\":\"\{p.anchor}\",\"at\":[\{p.anchor_x},\{p.anchor_y}],\"center\":[\{p.anchor_cx},\{p.anchor_cy}]},",
  )
  buf.push("\"zones\":{")
  let z_strs : Array[String] = []
  for pair in p.zone_parts {
    let (zn, members) = pair
    let ds : Array[String] = []
    for d in members {
      ds.push("\"\{d}\"")
    }
    z_strs.push("\"\{zn}\":{\"parts\":[\{ds.join(",")}]}")
  }
  buf.push(z_strs.join(","))
  buf.push("},\"moves\":[")
  let mv_strs : Array[String] = []
  for m in p.moves {
    let fl : Array[String] = []
    for f in m.flags {
      let pts : Array[String] = []
      for pt in f.line {
        let (px, py) = pt
        pts.push("[\{px},\{py}]")
      }
      fl.push(
        "{\"n\":\"\{f.number}\",\"net\":\"\{f.net}\",\"type\":\"\{f.flag_type}\",\"rot\":\{f.rot},\"spot\":[\{f.spot_x},\{f.spot_y}],\"line\":[\{pts.join(",")}]}",
      )
    }
    mv_strs.push(
      "{\"d\":\"\{m.designator}\",\"zone\":\"\{m.zone}\",\"from\":[\"\{m.from_page}\",\{m.from_x},\{m.from_y}],\"to\":[\{m.to_x},\{m.to_y}],\"w\":\{m.w},\"h\":\{m.h},\"flags\":[\{fl.join(",")}],\"attrs\":{\"designator\":[\{m.attr_des.0},\{m.attr_des.1}],\"value\":[\{m.attr_val.0},\{m.attr_val.1}]}}",
    )
  }
  buf.push(mv_strs.join(","))
  buf.push("],\"batches\":[")
  let b_strs : Array[String] = []
  for b in p.batches {
    let ds : Array[String] = []
    for d in b {
      ds.push("\"\{d}\"")
    }
    b_strs.push("[\{ds.join(",")}]")
  }
  buf.push(b_strs.join(","))
  buf.push("],\"conflicts\":\{p.conflicts},\"verdict\":\"\{verdict}\"}")
  buf.join("")
}

///|
/// 页计划判词锚(stderr)。
pub fn emit_page_anchor(p : PagePlan) -> String {
  let verdict = if p.conflicts == 0 { "PASS" } else { "FAIL" }
  "SCHPLACE-PAGE: \{verdict} page=\{p.page} parts=\{p.parts_total} moves=\{p.moves.length()} zones=\{p.zone_parts.length()} conflicts=\{p.conflicts} elsewhere=\{p.suggest_elsewhere} batches=\{p.batches.length()} anchor=\{p.anchor}"
}
