// 板级规则件装载+直算(建议与执行分账: advisory 直算, 零门语义)。
// TOML 面=moonbit-community/toml@0.5.0(moonrdfs store 同款上游钉)。

///|
/// 板级规则面(装载产物)。r5 放置面新键可选(契约律: 旧件缺节=默认空)。
pub(all) struct BoardRules {
  board : String
  revision : String
  required_nets : Array[String]
  required_severity : String
  singles_allow : Array[String]
  singles_severity : String
  anchor_pages : Map[String, String] // 网名→页(锚表分簇真值)
  rail_nets : Array[String] // 全局轨(不投票)
  prefix_rules : Array[(String, String)] // 网名前缀→页(自前缀宿主票)
  value_threshold : Double? // 法拉阈值(None=无值信号)
  value_power_page : String
  value_mcu_page : String
  exceptions : Map[String, String] // designator→页(最优先)
}

///|
/// 单条建议(建议与执行分账: advisory 记录, 零执行面)。
pub(all) struct RuleHit {
  rule : String
  severity : String
  focus : String
  message : String
}

///|
/// TOML 词面取器(保守形: 型不符=None)。
fn toml_string(v : @toml.TomlValue) -> String? {
  match v {
    TomlString(s) => Some(s)
    _ => None
  }
}

///|
fn toml_strings(v : @toml.TomlValue) -> Array[String]? {
  match v {
    TomlArray(arr) => {
      let out : Array[String] = []
      for x in arr {
        match toml_string(x) {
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
fn need_table(
  t : Map[String, @toml.TomlValue],
  k : String,
) -> Result[Map[String, @toml.TomlValue], String] {
  match t.get(k) {
    Some(TomlTable(m)) => Ok(m)
    Some(_) => Err("[\{k}] not a table")
    None => Err("[\{k}] missing")
  }
}

///|
fn need_string(
  t : Map[String, @toml.TomlValue],
  k : String,
) -> Result[String, String] {
  match t.get(k) {
    Some(TomlString(s)) => Ok(s)
    Some(_) => Err("\{k} not a string")
    None => Err("\{k} missing")
  }
}

///|
fn need_strings(
  t : Map[String, @toml.TomlValue],
  k : String,
) -> Result[Array[String], String] {
  match t.get(k) {
    Some(v) =>
      match toml_strings(v) {
        Some(a) => Ok(a)
        None => Err("\{k} not a string array")
      }
    None => Err("\{k} missing")
  }
}

///|
/// r5 放置面装载: [anchor](页网表+rails+prefix)+[rule.value_signal]+
/// [exception]——全部可选(缺=空/None, 契约律)。返回七元组
/// (anchor_pages, rail_nets, prefix_rules, value_threshold,
/// power_page, mcu_page, exceptions)。
fn load_place_sections(
  t : Map[String, @toml.TomlValue],
) -> (
  Map[String, String],
  Array[String],
  Array[(String, String)],
  Double?,
  String,
  String,
  Map[String, String],
) {
  let anchor_pages : Map[String, String] = Map([])
  let rail_nets : Array[String] = []
  let prefix_rules : Array[(String, String)] = []
  let mut value_threshold : Double? = None
  let mut power_page = ""
  let mut mcu_page = ""
  let exceptions : Map[String, String] = Map([])
  match t.get("anchor") {
    Some(TomlTable(a)) =>
      for key in a.keys() {
        match a.get(key) {
          Some(TomlArray(arr)) =>
            for v in arr {
              match v {
                TomlString(n) => anchor_pages[n] = key
                _ => ()
              }
            }
          Some(TomlTable(sub)) =>
            if key == "rails" {
              match sub.get("nets") {
                Some(TomlArray(arr)) =>
                  for v in arr {
                    match v {
                      TomlString(s) => rail_nets.push(s)
                      _ => ()
                    }
                  }
                _ => ()
              }
            } else if key == "prefix" {
              for pk in sub.keys() {
                match sub.get(pk) {
                  Some(TomlString(pg)) => prefix_rules.push((pk, pg))
                  _ => ()
                }
              }
            } else {
              // 未知子表键忽略(契约律)
            }
          _ => ()
        }
      }
    _ => ()
  }
  match t.get("rule") {
    Some(TomlTable(r)) =>
      match r.get("value_signal") {
        Some(TomlTable(vs)) => {
          match vs.get("threshold_farad") {
            Some(TomlFloat(f)) => value_threshold = Some(f)
            Some(TomlInteger(i)) => value_threshold = Some(i.to_double())
            _ => ()
          }
          match vs.get("power_page") {
            Some(TomlString(s)) => power_page = s
            _ => ()
          }
          match vs.get("mcu_page") {
            Some(TomlString(s)) => mcu_page = s
            _ => ()
          }
        }
        _ => ()
      }
    _ => ()
  }
  match t.get("exception") {
    Some(TomlTable(x)) =>
      for k in x.keys() {
        match x.get(k) {
          Some(TomlString(pg)) => exceptions[k] = pg
          _ => ()
        }
      }
    _ => ()
  }
  (
    anchor_pages, rail_nets, prefix_rules, value_threshold, power_page, mcu_page,
    exceptions,
  )
}

///|
/// 板级 TOML 文本装载(型不符红=Err 显形带键名)。
pub fn load_board_text(text : String) -> Result[BoardRules, String] {
  let root = @toml.parse(text) catch {
    e => return Err("board toml parse: \{e.to_string()}")
  }
  let t = match root {
    TomlTable(t) => t
    _ => return Err("board toml: root not a table")
  }
  let meta = match need_table(t, "meta") {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let board = match need_string(meta, "board") {
    Ok(s) => s
    Err(e) => return Err("meta.\{e}")
  }
  let revision = match need_string(meta, "revision") {
    Ok(s) => s
    Err(e) => return Err("meta.\{e}")
  }
  let rule = match need_table(t, "rule") {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let req = match need_table(rule, "required_nets") {
    Ok(m) => m
    Err(e) => return Err("rule.\{e}")
  }
  let nets = match need_strings(req, "nets") {
    Ok(a) => a
    Err(e) => return Err("rule.required_nets.\{e}")
  }
  let req_sev = match need_string(req, "severity") {
    Ok(s) => s
    Err(e) => return Err("rule.required_nets.\{e}")
  }
  let sm = match need_table(rule, "single_member") {
    Ok(m) => m
    Err(e) => return Err("rule.\{e}")
  }
  let allow = match need_strings(sm, "allow") {
    Ok(a) => a
    Err(e) => return Err("rule.single_member.\{e}")
  }
  let sm_sev = match need_string(sm, "severity") {
    Ok(s) => s
    Err(e) => return Err("rule.single_member.\{e}")
  }
  let (
    anchor_pages,
    rail_nets,
    prefix_rules,
    value_threshold,
    power_page,
    mcu_page,
    exceptions,
  ) = load_place_sections(t)
  Ok({
    board,
    revision,
    required_nets: nets,
    required_severity: req_sev,
    singles_allow: allow,
    singles_severity: sm_sev,
    anchor_pages,
    rail_nets,
    prefix_rules,
    value_threshold,
    value_power_page: power_page,
    value_mcu_page: mcu_page,
    exceptions,
  })
}

///|
/// 板级 TOML 文件装载(fs 红就地转 Err——零 raise 面)。
pub fn load_board_file(path : String) -> Result[BoardRules, String] {
  let text = @fs.read_file_to_string(path) catch {
    _err => return Err("board read failed: \{path}")
  }
  load_board_text(text)
}

///|
/// 板级直算: required_nets(缺网红)+single_member(白名单外 info)。
/// 网名集=同名块合并(audit 同语义)。
pub fn board_hits(
  blocks : Array[@auditlib.NetBlock],
  b : BoardRules,
) -> Array[RuleHit] {
  let merged : Map[String, Array[String]] = Map([])
  let order : Array[String] = []
  for blk in blocks {
    match merged.get(blk.name) {
      Some(m) =>
        for x in blk.members {
          m.push(x)
        }
      None => {
        let m : Array[String] = []
        for x in blk.members {
          m.push(x)
        }
        merged[blk.name] = m
        order.push(blk.name)
      }
    }
  }
  let hits : Array[RuleHit] = []
  for want in b.required_nets {
    match merged.get(want) {
      None =>
        hits.push({
          rule: "board:required_nets",
          severity: b.required_severity,
          focus: want,
          message: "required net absent: \{want}",
        })
      Some(_) => ()
    }
  }
  for name in order {
    match merged.get(name) {
      Some(members) =>
        if members.length() == 1 && !b.singles_allow.contains(name) {
          hits.push({
            rule: "board:single_member",
            severity: b.singles_severity,
            focus: name,
            message: "single-member net outside board allow: \{name} (\{members[0]})",
          })
        }
      None => ()
    }
  }
  hits
}
