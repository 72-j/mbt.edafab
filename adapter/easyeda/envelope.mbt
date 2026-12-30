///|
/// CLI 应答信封 ADT(a1 熟面)——skill 钉面(d1 勘定卷 ctx.md): 每命令
/// 同一 JSON 信封, **先验顶层 ok**; 失败读 error(形状=Tier-2 候定——
/// Json 叶留位, 勿杜撰载荷键名)。Ok/Fail 各携整信封, 取用面走 Json
/// 变体直配(AGENTS 错误面三律③: as_object 族已弃用)。
pub(all) enum Envelope {
  OkEnv(Json)
  FailEnv(Json)
}

///|
/// 信封解析: 坏 JSON/非对象/缺 ok 键/ok 非布尔=Err(证据面, 不静默)。
/// ParseError→Err 转接(@json.parse raise 面, 错误面三律①: 跨型直传播
/// 禁, 本面 Result 自持无跨型)。
pub fn parse_envelope(raw : String) -> Result[Envelope, String] {
  let parsed : Json = @json.parse(raw) catch {
    e => return Err("非 JSON 信封: \{e.to_string()}")
  }
  match parsed {
    Object(m) =>
      match m.get("ok") {
        Some(True) => Ok(OkEnv(parsed))
        Some(False) => Ok(FailEnv(parsed))
        Some(_) => Err("信封 ok 键非布尔")
        None => Err("信封缺 ok 键")
      }
    _ => Err("信封非 JSON 对象")
  }
}
