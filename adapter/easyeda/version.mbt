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

///|
/// --help header 版本抽取(a6 接线面, skill 207 行钉面: "EasyEDA Pro
/// 4.1.x.abcdef01")——锚前缀词取版本 token 前三段喂 parse_version;
/// 前缀缺席/段形违章=None(如实显形候证面)。国内分布(LCEDA Pro)
/// header 形=Tier-2 候证——不锚死就猜, 缺席显形。
pub fn parse_help_version(header : String) -> Version? {
  let marker = "EasyEDA Pro"
  match header.find(marker) {
    None => None
    Some(at) => {
      let rest = header[at + marker.length():].to_owned()
      // 版本 token=marker 后首个连续 [0-9.] 段——前缀空白剥头, 后随
      // buildid 字母/空白/换行全天然截断(46='.', 48..57='0'..'9';
      // String[i] 产 UInt16 坑账 8)
      let mut i = 0
      while i < rest.length() && rest[i] == 32 {
        i = i + 1
      }
      let mut j = i
      while j < rest.length() &&
            (rest[j] == 46 || (rest[j] >= 48 && rest[j] <= 57)) {
        j = j + 1
      }
      take_first_three(rest[i:j].to_owned())
    }
  }
}

///|
/// 版本 token 前三段截取("4.1.91.abcdef01"→"4.1.91"——截到第三点
/// 前, buildid 摘除; 两点止=全串直喂(parse_version 自验三段);
/// 第三点后空段=违章 None)。
fn take_first_three(token : String) -> Version? {
  match token.find(".") {
    None => None
    Some(d1) => {
      let after1 = token[d1 + 1:].to_owned()
      match after1.find(".") {
        None => None
        Some(d2rel) => {
          let after2 = after1[d2rel + 1:].to_owned()
          match after2.find(".") {
            None => parse_version(token)
            Some(d3rel) => {
              let d3 = d1 + 1 + d2rel + 1 + d3rel
              parse_version(token[:d3].to_owned())
            }
          }
        }
      }
    }
  }
}
