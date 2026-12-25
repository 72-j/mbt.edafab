// sparql 证据查询面(r6 phase-2): thy1016/sparql@0.1.3 引擎——
// bridge store_from_trig(sem.emit_turtle 词面→Store)+eval_query。
// 三引擎对账面: moonrdfs BGP / moonowl SHACL / sparql——重连漂移
// 三刀同判(r3 对拍律再延展)。证据查询集=固定命名形(板级自定义
// 查询=候拍); EvalFail 显形不炸(advisory 证据面)。

///|
/// 证据查询行(报告面)。rows=结果行数(singles=过滤后行数)。
pub(all) struct SparqlEvidence {
  query : String
  rows : Int32
  ok : Bool // false=EvalFail(引擎红, message 显形)
  message : String
}

///|
/// 命名证据查询集(标准 SPARQL 1.1 形——前缀+FILTER+NOT EXISTS+聚合)。
fn q_nets() -> String {
  "PREFIX ex: <\{@sem.BASE_IRI}>\nPREFIX rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#>\nSELECT ?net WHERE { ?net rdf:type ex:Net }"
}

///|
fn q_reconnect() -> String {
  "PREFIX ex: <\{@sem.BASE_IRI}>\nSELECT DISTINCT ?pin WHERE { ?pin ex:inNet ?n1 . ?pin ex:inNet ?n2 . FILTER(?n1 != ?n2) }"
}

///|
fn q_dangling() -> String {
  "PREFIX ex: <\{@sem.BASE_IRI}>\nSELECT ?comp ?pin WHERE { ?comp ex:hasPin ?pin . FILTER NOT EXISTS { ?pin ex:inNet ?any } }"
}

///|
/// 单成员网(聚合面: (COUNT(?pin) AS ?c) GROUP BY——c=="1" 行过滤,
/// HAVING 不依赖)。
fn q_singles() -> String {
  "PREFIX ex: <\{@sem.BASE_IRI}>\nSELECT ?net (COUNT(?pin) AS ?c) WHERE { ?pin ex:inNet ?net } GROUP BY ?net"
}

///|
/// 单查询执行(EvalFail→ok=false 显形; SELECT 期待 EvalOk;
/// row_filter=读数投影——None=全行计数)。
fn run_one(
  store : @sparql.Store,
  name : String,
  q : String,
  row_filter : ((Map[String, String]) -> Bool)?,
) -> SparqlEvidence {
  let out = @sparql.eval_query(str_bytes(q), store)
  match out {
    @sparql.EvalOk(rows) => {
      let n = match row_filter {
        Some(f) => {
          let mut c = 0
          for r in rows {
            if f(r) {
              c = c + 1
            }
          }
          c
        }
        None => rows.length()
      }
      { query: name, rows: n, ok: true, message: "", }
    }
    @sparql.EvalFail(_, msg) =>
      { query: name, rows: 0, ok: false, message: msg, }
    _ =>
      {
        query: name,
        rows: 0,
        ok: false,
        message: "unexpected eval out (非 SELECT 形)",
      }
  }
}

///|
/// 证据全链: emit_turtle 词面→Store→四查询。bridge 红=Err 显形
/// (喂食面断粮), 引擎红=逐条 ok=false 显形。
pub fn sparql_evidence(ttl : String) -> Array[SparqlEvidence] raise {
  let (store, errs) = @sparql_bridge.store_from_trig(str_bytes(ttl))
  if errs.length() > 0 {
    fail("sparql bridge: \{errs[0]}")
  }
  let singles_filter : (Map[String, String]) -> Bool = fn(r) {
    match r.get("c") {
      Some(v) => v == "1"
      None => false
    }
  }
  [
    run_one(store, "nets", q_nets(), None),
    run_one(store, "reconnect", q_reconnect(), None),
    run_one(store, "dangling", q_dangling(), None),
    run_one(store, "singles", q_singles(), Some(singles_filter)),
  ]
}
