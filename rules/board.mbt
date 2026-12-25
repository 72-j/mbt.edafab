// 板级规则件装载+直算(建议与执行分账: advisory 直算, 零门语义)。
// TOML 面=moonbit-community/toml@0.5.0(moonrdfs store 同款上游钉)。

///|
/// 板级规则面(装载产物)。
pub(all) struct BoardRules {
  board : String
  revision : String
  required_nets : Array[String]
  required_severity : String
  singles_allow : Array[String]
  singles_severity : String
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
  Ok({
    board,
    revision,
    required_nets: nets,
    required_severity: req_sev,
    singles_allow: allow,
    singles_severity: sm_sev,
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
