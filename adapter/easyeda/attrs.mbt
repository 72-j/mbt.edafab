///|
/// a3 属性骨架——保留键雷编译期分流(ADT 最值钱一刀)。d1 勘定卷钉面:
/// properties 禁传 Symbol/Device/Footprint/Unique ID(违者运行时
/// PARAM_INVALID)——四键升一等变体 ReservedAttr, 路由函数使 properties
/// 面在抽取层就吃不到它们; Custom 防呆构造器再拒一次(双保险)。
/// Tier-2 候定(让位留痕): Designator/Value 的路由面未证(暂走 Custom),
/// 属性键名/形状随活档勘定结晶(ADT 随勘定长)。

///|
/// 保留键四变体(skill 钉面逐字; 值面=字符串)。
pub(all) enum ReservedAttr {
  Sym(String)
  Dev(String)
  Foot(String)
  Uid(String)
}

///|
pub(all) enum ComponentAttr {
  Reserved(ReservedAttr)
  Custom(String, String)
}

///|
/// 保留键真名(skill 钉面逐字: "Unique ID" 带空格)。
pub fn ReservedAttr::key(self : ReservedAttr) -> String {
  match self {
    Sym(_) => "Symbol"
    Dev(_) => "Device"
    Foot(_) => "Footprint"
    Uid(_) => "Unique ID"
  }
}

///|
pub fn ReservedAttr::value(self : ReservedAttr) -> String {
  match self {
    Sym(v) => v
    Dev(v) => v
    Foot(v) => v
    Uid(v) => v
  }
}

///|
/// 保留键名判别(properties 边界双保险用)。
fn is_reserved_key(k : String) -> Bool {
  k == "Symbol" || k == "Device" || k == "Footprint" || k == "Unique ID"
}

///|
pub(all) enum AttrRoute {
  ViaUpdateAttribute
  ViaProperties
}

///|
/// 路由: 保留键=updateAttribute 专面; Custom=properties 面。
pub fn attr_route(a : ComponentAttr) -> AttrRoute {
  match a {
    Reserved(_) => ViaUpdateAttribute
    Custom(_, _) => ViaProperties
  }
}

///|
/// 防呆构造: Custom 键撞保留键真名=拒(构造层拦, 运行时 PARAM_INVALID
/// 雷不再可达)。
pub fn custom_attr(
  key : String,
  value : String,
) -> Result[ComponentAttr, String] {
  if is_reserved_key(key) {
    return Err("保留键 \{key} 须走 Reserved 变体(updateAttribute 面)")
  }
  Ok(Custom(key, value))
}

///|
/// properties 面抽取: Custom 键值对; Reserved 变体=类型安全跳过(路由
/// 归 reserved_of——ADT 构造已使其不可贡献 properties); 边界双保险=
/// **Custom 键撞保留名**=Err 显形不静默(ADT 防不到的口子, 抽取层拦)。
pub fn properties_of(
  list : Array[ComponentAttr],
) -> Result[Array[(String, String)], String] {
  let out : Array[(String, String)] = []
  for a in list {
    match a {
      Custom(k, v) => {
        if is_reserved_key(k) {
          return Err(
            "Custom 键 \{k} 撞保留名(须走 Reserved 变体/updateAttribute 面)",
          )
        }
        out.push((k, v))
      }
      Reserved(_) => ()
    }
  }
  Ok(out)
}

///|
/// updateAttribute 面抽取: 保留键(键名, 值)对。
pub fn reserved_of(list : Array[ComponentAttr]) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  for a in list {
    match a {
      Reserved(r) => out.push((r.key(), r.value()))
      Custom(_, _) => ()
    }
  }
  out
}
