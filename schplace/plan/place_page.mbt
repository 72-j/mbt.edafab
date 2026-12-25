// place_page: 页内布局引擎 v3(拍板 2026-12-25: 方案甲四层确定性+
// 三区 power 试点+sizes 冻结 TOML+美学层不做——对标卷 ming_duibiao
// 收编 P0 计划面)。链: pagespec/sizes TOML 装载(@toml)→zone 投票
// (锚网多数票+例外表>前缀 fallback>二义红——r5 机器同源)→栅格槽+
// 红计(槽溢出/出框/说明栏/重叠/布点缺席未解/居中守卫)→批=页组≤20。
// 四层: L1 锚件居中(锚区盒中心)/L2 zone 投票/L3 槽+红计/L4 批组。
// 执行面契约: flag-per-pin 舞步与旗点属执行侧活几何(v23 泵), 本面
// 只发槽位+属性偏移+批组; sizes 真源=EDA probe 冻结(候弹), 缺席件
// 走 pagespec [size.default] 类默认。TOML 兼容演化: 新键可选, 未知
// 键忽略; 红形=必需键缺/型不符。

///|
/// 矩形(10mil 单位, x0<x1, y0<y1)。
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
pub(all) struct ZoneSpec {
  name : String
  box : Rect
  nets : Array[String] // zone 锚网表(投票真源; 轨网 GND/3V3 不入表=不投票)
}

///|
/// 页规格(pagespec TOML 手工面)。
pub(all) struct PageSpec {
  page : String
  frame_w : Int32
  frame_h : Int32
  margin : Int32
  title : Rect // 说明栏矩形(避让红判据; 目读可调)
  zones : Array[ZoneSpec] // 装载序=zone 名 lex 序(确定性)
  anchor_zone : String // 锚件区名(拍板: 中间芯片区)
  anchor_prefix : String // 锚件位号前缀("U")
  grid_dx : Int32
  grid_dy : Int32
  attrs_value_dx : Int32
  attrs_value_dy : Int32
  attrs_des_dx : Int32
  attrs_des_dy : Int32
  size_defaults : Array[(String, Int32, Int32)] // 位号前缀→(w,h) 类默认
  exceptions : Map[String, String] // 件→zone 名(拍板面最优先)
}

///|
/// 件 bbox 冻结行(sizes TOML; 缺席走 pagespec 类默认)。
pub(all) struct SizeRow {
  designator : String
  w : Int32
  h : Int32
}

///|
pub(all) struct PageMove {
  designator : String
  zone : String
  from_page : String
  from_x : Int32
  from_y : Int32
  to_x : Int32
  to_y : Int32
}

///|
pub(all) struct PagePlan {
  page : String
  parts_total : Int32
  anchor : String // 锚件位号(页上无锚件="")
  anchor_x : Int32
  anchor_y : Int32
  anchor_cx : Int32
  anchor_cy : Int32
  moves : Array[PageMove]
  zone_parts : Array[(String, Array[String])] // zone→parts(lex 序)
  batches : Array[Array[String]]
  conflicts : Int32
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
  let frame = match spec_table(t, "frame") {
    Some(f) => f
    None => return Err("pagespec: frame 缺")
  }
  let frame_w = match frame.get("w") {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => return Err("pagespec: frame.w 型不符")
      }
    None => return Err("pagespec: frame.w 缺")
  }
  let frame_h = match frame.get("h") {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => return Err("pagespec: frame.h 型不符")
      }
    None => return Err("pagespec: frame.h 缺")
  }
  let margin = match frame.get("margin") {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => return Err("pagespec: frame.margin 型不符")
      }
    None => 40 // 可选键: 缺省 40
  }
  let title = match spec_rect4(frame, "title") {
    Some(r) => r
    None => return Err("pagespec: frame.title 缺或形非 [x0,y0,x1,y1]")
  }
  let grid = match spec_table(t, "grid") {
    Some(g) => g
    None => return Err("pagespec: grid 缺")
  }
  let grid_dx = match grid.get("dx") {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => return Err("pagespec: grid.dx 型不符")
      }
    None => return Err("pagespec: grid.dx 缺")
  }
  let grid_dy = match grid.get("dy") {
    Some(v) =>
      match spec_int(v) {
        Some(n) => n
        None => return Err("pagespec: grid.dy 型不符")
      }
    None => return Err("pagespec: grid.dy 缺")
  }
  // attrs 可选键(缺省 value=[0,30]/designator=[0,-30])
  let mut avx = 0
  let mut avy = 30
  let mut adx = 0
  let mut ady = -30
  match spec_table(t, "attrs") {
    Some(a) => {
      match a.get("value") {
        Some(v) =>
          match spec_ints(v) {
            Some(p) =>
              if p.length() == 2 {
                avx = p[0]
                avy = p[1]
              }
            None => ()
          }
        None => ()
      }
      match a.get("designator") {
        Some(v) =>
          match spec_ints(v) {
            Some(p) =>
              if p.length() == 2 {
                adx = p[0]
                ady = p[1]
              }
            None => ()
          }
        None => ()
      }
    }
    None => ()
  }
  // size.default 类默认(可选; 缺省保守 80x60 走运行面)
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
  // zone.* 三区(装载序=zone 名 lex 序——确定性)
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
    zones.push({ name, box, nets, })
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
    frame_w,
    frame_h,
    margin,
    title,
    zones,
    anchor_zone,
    anchor_prefix,
    grid_dx,
    grid_dy,
    attrs_value_dx: avx,
    attrs_value_dy: avy,
    attrs_des_dx: adx,
    attrs_des_dy: ady,
    size_defaults: defaults,
    exceptions,
  })
}

///|
/// sizes 冻结表装载([[part]] designator/w/h; 空表=全走类默认)。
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
    Some(TomlArray(rows)) =>
      for r in rows {
        match r {
          TomlTable(rt) => {
            let d = match rt.get("designator") {
              Some(v) =>
                match spec_string(v) {
                  Some(s) => s
                  None => return Err("sizes: part.designator 型不符")
                }
              None => return Err("sizes: part.designator 缺")
            }
            let w = match rt.get("w") {
              Some(v) =>
                match spec_int(v) {
                  Some(n) => n
                  None => return Err("sizes: part.w 型不符")
                }
              None => return Err("sizes: part.w 缺")
            }
            let h = match rt.get("h") {
              Some(v) =>
                match spec_int(v) {
                  Some(n) => n
                  None => return Err("sizes: part.h 型不符")
                }
              None => return Err("sizes: part.h 缺")
            }
            out.push({ designator: d, w, h, })
          }
          _ => return Err("sizes: [[part]] 行型不符")
        }
      }
    Some(_) => return Err("sizes: part 型不符(期待 [[part]] 表数组)")
    None => ()
  }
  Ok(out)
}

///|
/// 件 bbox 解析: sizes 冻结表 > pagespec 类默认(前缀首中) > 保守缺省。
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
/// 四层引擎 v3 主刀。红形(全计 conflicts→verdict FAIL): 布点缺席/
/// 布点未解/zone 二义(平票或零票无前缀)/槽溢出/出框/说明栏/重叠/
/// 居中守卫。锚件=锚前缀件中 bbox 面积最大者(平票 lex 小者)。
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
  // 名册装配: suggest(page==目标且 resolved)×CSV 现态(缺席红)
  let roster : Array[String] = []
  for s in suggest {
    if s.page == spec.page && s.resolved {
      match from_map.get(s.designator) {
        Some(_) => roster.push(s.designator)
        None => {
          errs.push("布点缺席红: \{s.designator} 现态 CSV 无此件")
          conflicts = conflicts + 1
        }
      }
    }
  }
  roster.sort_by(lex_cmp2)
  let sizes_map : Map[String, SizeRow] = Map([])
  for r in sizes {
    sizes_map[r.designator] = r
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
  // L1 锚件: 锚前缀件中面积最大(平票 lex 小)——居锚区盒中心
  let mut anchor = ""
  let mut anchor_w = 0
  let mut anchor_h = 0
  for d in roster {
    if d.has_prefix(spec.anchor_prefix) {
      let (w, h) = size_of(d, sizes_map, spec)
      if anchor == "" {
        anchor = d
        anchor_w = w
        anchor_h = h
      } else {
        let (cw, ch) = size_of(anchor, sizes_map, spec)
        if w * h > cw * ch || (w * h == cw * ch && lex_cmp2(d, anchor) < 0) {
          anchor = d
          anchor_w = w
          anchor_h = h
        }
      }
    }
  }
  let cx = (abox.x0 + abox.x1) / 2
  let cy = (abox.y0 + abox.y1) / 2
  let anchor_x = cx - anchor_w / 2
  let anchor_y = cy - anchor_h / 2
  // L2 zone 投票(非锚件): 例外表 > 锚网多数票(平票拒绝) > 锚前缀
  // fallback(锚区) > 二义红
  let zone_of : Map[String, String] = Map([])
  for s in suggest {
    if s.page != spec.page || !s.resolved || s.designator == anchor {
      continue
    }
    match from_map.get(s.designator) {
      None => continue
      Some(_) => ()
    }
    match spec.exceptions.get(s.designator) {
      Some(zn) => {
        zone_of[s.designator] = zn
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
      zone_of[s.designator] = best
      continue
    }
    if s.designator.has_prefix(spec.anchor_prefix) {
      zone_of[s.designator] = spec.anchor_zone
      continue
    }
    errs.push(
      "zone 二义红: \{s.designator} 平票或零票无前缀(nets=\{s.nets.join(",")})",
    )
    conflicts = conflicts + 1
  }
  // 未解布点红(suggest resolved=false 落在本页语义面——上游 advisory
  // 已 FAIL, 执行面更严同 v2)
  for s in suggest {
    if !s.resolved {
      match from_map.get(s.designator) {
        Some(_) => {
          errs.push("布点未解红: \{s.designator} 二义红未拍板")
          conflicts = conflicts + 1
        }
        None => ()
      }
    }
  }
  // L3 槽位: zone lex 序×件 lex 序; 锚区槽跳锚 bbox; 三红全检
  let anchor_bbox : Rect = {
    x0: anchor_x,
    y0: anchor_y,
    x1: anchor_x + anchor_w,
    y1: anchor_y + anchor_h,
  }
  let targets : Array[PageMove] = []
  let zone_parts : Array[(String, Array[String])] = []
  let slot_occupied : Map[String, String] = Map([])
  for z in spec.zones {
    let members : Array[String] = []
    for d in roster {
      if d == anchor {
        continue
      }
      match zone_of.get(d) {
        Some(zn) => if zn == z.name { members.push(d) }
        None => ()
      }
    }
    members.sort_by(lex_cmp2)
    // 槽几何(锚区槽跳锚 bbox)
    let pad = 20
    let box_w = z.box.x1 - z.box.x0 - pad * 2
    let cols = if box_w / spec.grid_dx >= 1 {
      box_w / spec.grid_dx + 1
    } else {
      1
    }
    let mut idx = 0
    for d in members {
      let (w, h) = size_of(d, sizes_map, spec)
      let mut placed = false
      let mut tx = 0
      let mut ty = 0
      // 槽推进: 锚区跳锚 bbox; 越区盒=槽溢出红
      while !placed {
        let col = idx % cols
        let row = idx / cols
        let x = z.box.x0 + pad + col * spec.grid_dx
        let y = z.box.y0 + pad + row * spec.grid_dy
        let bbox : Rect = { x0: x, y0: y, x1: x + w, y1: y + h, }
        if bbox.y1 > z.box.y1 || bbox.x1 > z.box.x1 {
          errs.push("槽溢出红: \{d} 槽越 zone.\{z.name} 盒")
          conflicts = conflicts + 1
          break
        }
        if z.name == spec.anchor_zone && rects_intersect(bbox, anchor_bbox) {
          idx = idx + 1
          continue
        }
        tx = x
        ty = y
        placed = true
      }
      if !placed {
        continue
      }
      idx = idx + 1
      // 三红: 出框/说明栏/重叠
      let bbox : Rect = { x0: tx, y0: ty, x1: tx + w, y1: ty + h, }
      if bbox.x0 < spec.margin ||
        bbox.y0 < spec.margin ||
        bbox.x1 > spec.frame_w - spec.margin ||
        bbox.y1 > spec.frame_h - spec.margin {
        errs.push("出框红: \{d} (\{tx},\{ty}) 越框内缩界")
        conflicts = conflicts + 1
      }
      if rects_intersect(bbox, spec.title) {
        errs.push("说明栏红: \{d} bbox 压说明栏")
        conflicts = conflicts + 1
      }
      let slot_key = "\{tx},\{ty}"
      match slot_occupied.get(slot_key) {
        Some(prev) => {
          errs.push("重叠红: \{d} 与 \{prev} 同槽 \{slot_key}")
          conflicts = conflicts + 1
        }
        None => slot_occupied[slot_key] = d
      }
      let from = from_map[d]
      targets.push({
        designator: d,
        zone: z.name,
        from_page: from.page,
        from_x: from.x,
        from_y: from.y,
        to_x: tx,
        to_y: ty,
      })
    }
    zone_parts.push((z.name, members))
  }
  // 重叠细检(跨槽 bbox 相交——同槽已捕, 大 bbox 跨咬在此补)
  let n = targets.length()
  for i in 0..<n {
    for j in (i + 1)..<n {
      let a = targets[i]
      let b = targets[j]
      let (aw, ah) = size_of(a.designator, sizes_map, spec)
      let (bw, bh) = size_of(b.designator, sizes_map, spec)
      let ra : Rect = {
        x0: a.to_x,
        y0: a.to_y,
        x1: a.to_x + aw,
        y1: a.to_y + ah,
      }
      let rb : Rect = {
        x0: b.to_x,
        y0: b.to_y,
        x1: b.to_x + bw,
        y1: b.to_y + bh,
      }
      if rects_intersect(ra, rb) {
        errs.push("重叠红: \{a.designator}×\{b.designator} bbox 相交")
        conflicts = conflicts + 1
      }
    }
  }
  // 居中守卫(锚件在页上时)
  if anchor != "" {
    if anchor_x + anchor_w / 2 != cx || anchor_y + anchor_h / 2 != cy {
      errs.push("居中红: \{anchor} 偏离锚区中心")
      conflicts = conflicts + 1
    }
  }
  // 锚件目标=槽位(居锚区中心)——首位移
  if anchor != "" {
    match from_map.get(anchor) {
      Some(from) =>
        targets.push({
          designator: anchor,
          zone: spec.anchor_zone,
          from_page: from.page,
          from_x: from.x,
          from_y: from.y,
          to_x: anchor_x,
          to_y: anchor_y,
        })
      None => ()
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
  for m in targets {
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
    anchor,
    anchor_x,
    anchor_y,
    anchor_cx: cx,
    anchor_cy: cy,
    moves: targets,
    zone_parts,
    batches,
    conflicts,
  })
}

///|
/// 页计划 JSON 发射(产物面; 手拼保守形)。
pub fn emit_page_plan_json(p : PagePlan, spec : PageSpec) -> String {
  let verdict = if p.conflicts == 0 { "PASS" } else { "FAIL" }
  let buf : Array[String] = []
  buf.push(
    "{\"rev\":\"A\",\"kind\":\"place-page\",\"page\":\"\{p.page}\",\"parts\":\{p.parts_total},",
  )
  buf.push(
    "\"anchor\":{\"d\":\"\{p.anchor}\",\"at\":[\{p.anchor_x},\{p.anchor_y}],\"center\":[\{p.anchor_cx},\{p.anchor_cy}]},",
  )
  buf.push(
    "\"attrs\":{\"value\":[\{spec.attrs_value_dx},\{spec.attrs_value_dy}],\"designator\":[\{spec.attrs_des_dx},\{spec.attrs_des_dy}]},",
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
    mv_strs.push(
      "{\"d\":\"\{m.designator}\",\"zone\":\"\{m.zone}\",\"from\":\"\{m.from_page},\{m.from_x},\{m.from_y}\",\"to\":\"\{p.page},\{m.to_x},\{m.to_y}\"}",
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
  "SCHPLACE-PAGE: \{verdict} page=\{p.page} parts=\{p.parts_total} zones=\{p.zone_parts.length()} conflicts=\{p.conflicts} batches=\{p.batches.length()} anchor=\{p.anchor}"
}
