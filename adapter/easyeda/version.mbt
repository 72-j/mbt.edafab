///|
/// a4 版本闸——客户端版本解析+方法能力表(数据; d1 勘定卷钉面:
/// 桌面版 v4.1.70+ 支持 CLI; SCH_SourcePin.getGeometry=v4.1.91)。
/// 表缺方法=Err「候证」——不冒充可用(如实显形)。

///|
pub(all) struct Version {
  major : Int32
  minor : Int32
  patch : Int32
}

///|
/// "4.1.91" → Version(形违章=None)。
pub fn parse_version(s : String) -> Version? {
  let segs : Array[Int32] = []
  for seg in s.split(".").collect() {
    let t = g_trim(seg.to_owned())
    let mut ok = t.length() > 0
    let mut v = 0
    for i in 0..<t.length() {
      let c = t[i].to_int()
      if c < 48 || c > 57 {
        ok = false
        break
      }
      v = v * 10 + (c - 48)
    }
    if !ok {
      return None
    }
    segs.push(v)
  }
  if segs.length() != 3 {
    return None
  }
  Some({ major: segs[0], minor: segs[1], patch: segs[2], })
}

///|
/// 逐段不小于(major/minor/patch 全序)。
pub fn Version::at_least(self : Version, floor : Version) -> Bool {
  if self.major != floor.major {
    return self.major > floor.major
  }
  if self.minor != floor.minor {
    return self.minor > floor.minor
  }
  self.patch >= floor.patch
}

///|
/// 方法能力表 v1(数据; 候证注: skill 钉面实测行, doc api 验后扩表)。
let cap_table : Array[(String, String)] = [
  ("SCH_SourcePin.getGeometry", "4.1.91"),
]

///|
/// CLI 支持下限(v4.1.70+——skill Hard facts)。
pub fn cli_supported(client_version : String) -> Bool {
  match parse_version(client_version) {
    Some(v) => v.at_least({ major: 4, minor: 1, patch: 70, })
    None => false
  }
}

///|
/// 方法可用性: 表缺方法=Err「候证」(开放集外的面不冒充); 在表=客户端
/// 版本对地板比较。
pub fn method_available(
  client_version : String,
  api_method : String,
) -> Result[Bool, String] {
  let mut floor : String? = None
  for kv in cap_table {
    if kv.0 == api_method {
      floor = Some(kv.1)
    }
  }
  match floor {
    None => Err("方法 \{api_method} 未入能力表(候证)")
    Some(f) =>
      match parse_version(client_version) {
        Some(v) =>
          match parse_version(f) {
            Some(fv) => Ok(v.at_least(fv))
            None => Err("能力表地板版本形违章: \{f}")
          }
        None => Err("客户端版本形违章: \{client_version}")
      }
  }
}
