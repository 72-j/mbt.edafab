// sem: 语义数据面(r3 正卷化)——auditlib 网块 → RDF 三元组图 →
// moonrdfs MemoryDataset + BGP 查询帮手。试点格 .playground/probe
// (本地卷)双面全绿判词在案(r1: BGP 60/0/54 + SHACL golden 0 违例),
// 本包=probe 数据面收编; SHACL 喂食面归 r4(suggest 装载 packs)。
// 图形: ex:{Comp} rdf:type ex:Component / ex:{Net} rdf:type ex:Net /
//       ex:{pin} ex:inNet ex:{Net} / ex:{Comp} ex:hasPin ex:{pin}。
// 词表命名空间与 rules/packs/common-net-1.0.ttl 的 ex: 前缀同源
// (pack 三规则 targetSubjectsOf/ObjectsOf ex:inNet·ex:hasPin 吃本面)。

///|
/// edafab 词表命名空间(IRI 底)——packs TTL ex: 前缀同源。
pub const BASE_IRI : String = "http://edafab.example/#"

///|
/// 脚内词表构造器(moonrdfs/core Term 面)。
fn iri(name : String) -> @core.Term {
  @core.Term::Iri(BASE_IRI + name)
}

///|
fn rdf_type() -> @core.Term {
  @core.Term::Iri("http://www.w3.org/1999/02/22-rdf-syntax-ns#type")
}

///|
/// IRI 词面 → 本地名(BASE_IRI 剥底; 非 IRI/外域=None)。
fn local_name(t : @core.Term) -> String? {
  match t {
    @core.Term::Iri(v) =>
      if v.has_prefix(BASE_IRI) {
        Some(v[BASE_IRI.length():v.length()].to_owned())
      } else {
        None
      }
    _ => None
  }
}

///|
/// 成员令牌 → 组件 designator(末 '-' 位前缀切割; designator 无 '-'
/// 约定形——坑账: 排针端成员 J2-4/J3-A1B12 形末 '-' 前皆 designator)。
/// 无 '-' 令牌=畸形 None(金样本面成员全带 '-')。
pub fn component_of_member(pin : String) -> String? {
  let n = pin.length()
  let mut cut = -1
  for k in 0..<n {
    if pin[k].to_int() == 45 {
      cut = k
    }
  }
  if cut > 0 {
    Some(pin[0:cut].to_owned())
  } else {
    None
  }
}

///|
/// 组件表推导: 全成员前缀首见序去重(blocks 文件序——REGEN 输出序
/// 稳定律, 不吃 Map 迭代序)。如实账: 零网组件不入连通图(金样本
/// LED1/LED2 未接线——摆位役「LED1/2 接 GPIO 候定」设计事实的网表
/// 回声; BGP 面=推导面=52, DESIGNATOR 面=54, 两账分立)。
pub fn components_of(blocks : Array[@auditlib.NetBlock]) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  let out : Array[String] = []
  for b in blocks {
    for m in b.members {
      match component_of_member(m) {
        Some(c) =>
          match seen.get(c) {
            None => {
              seen[c] = true
              out.push(c)
            }
            Some(_) => ()
          }
        None => ()
      }
    }
  }
  out
}

///|
/// Turtle 发射刀(首见序确定性): 前缀行 → 组件(type+hasPin 按脚首见
/// 序)→ 网(type+inNet 按成员文件序)。纯字符串面零 IO; 罐面走
/// gen_trig 回环再解析验数。
pub fn emit_turtle(blocks : Array[@auditlib.NetBlock]) -> String {
  let comps = components_of(blocks)
  let comp_pins : Map[String, Array[String]] = Map([])
  for c in comps {
    comp_pins[c] = []
  }
  for b in blocks {
    for m in b.members {
      match component_of_member(m) {
        Some(c) =>
          match comp_pins.get(c) {
            Some(pins) => pins.push(m)
            None => ()
          }
        None => ()
      }
    }
  }
  let buf : Array[String] = []
  buf.push("@prefix ex: <\{BASE_IRI}> .")
  buf.push("@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .")
  for c in comps {
    buf.push("ex:\{c} rdf:type ex:Component .")
    match comp_pins.get(c) {
      Some(pins) =>
        for p in pins {
          buf.push("ex:\{c} ex:hasPin ex:\{p} .")
        }
      None => ()
    }
  }
  for b in blocks {
    buf.push("ex:\{b.name} rdf:type ex:Net .")
    for m in b.members {
      buf.push("ex:\{m} ex:inNet ex:\{b.name} .")
    }
  }
  buf.join("\n")
}

///|
/// MemoryDataset 装配: 类型三形+inNet+hasPin 全图写入(单事务
/// insert→commit)。RDF 集合语义: 同三元组重复折叠。
pub fn build_dataset(
  blocks : Array[@auditlib.NetBlock],
) -> @store.MemoryDataset raise {
  let ds = @store.MemoryDataset::new()
  let tx = ds.begin_write()
  for c in components_of(blocks) {
    tx.insert({ s: iri(c), p: rdf_type(), o: iri("Component"), })
  }
  for b in blocks {
    tx.insert({ s: iri(b.name), p: rdf_type(), o: iri("Net"), })
    for m in b.members {
      tx.insert({ s: iri(m), p: iri("inNet"), o: iri(b.name), })
      match component_of_member(m) {
        Some(c) => tx.insert({ s: iri(c), p: iri("hasPin"), o: iri(m), })
        None => ()
      }
    }
  }
  tx.commit()
  ds
}

///|
/// BGP 帮手底刀: ?x rdf:type ex:{kind} → 本地名集(字典序定形——
/// BGP 行序不承诺, 帮手出口一律排序)。
fn typed_locals(
  ds : @store.MemoryDataset,
  kind : String,
) -> Array[String] raise {
  let rows = ds.exec_bgp(@core.Bgp::{
    patterns: [{ s: Var("x"), p: Fixed(rdf_type()), o: Fixed(iri(kind)), }],
  })
  let seen : Map[String, Bool] = Map([])
  let out : Array[String] = []
  for row in rows {
    match local_name(row["x"]) {
      Some(n) =>
        match seen.get(n) {
          None => {
            seen[n] = true
            out.push(n)
          }
          Some(_) => ()
        }
      None => ()
    }
  }
  out.sort_by(lex_cmp)
  out
}

///|
/// BGP 帮手: 互异网名集(字典序)。恒等面: audit nets_total。
pub fn distinct_nets(ds : @store.MemoryDataset) -> Array[String] raise {
  typed_locals(ds, "Net")
}

///|
/// BGP 帮手: 组件集(字典序——lex_cmp 刀)。
pub fn components(ds : @store.MemoryDataset) -> Array[String] raise {
  typed_locals(ds, "Component")
}

///|
/// 自持字典序刀(UTF-16 码位逐位, 短串先尽)。工具链 String::compare
/// 实勘=长度优先非纯字典序(compare("ab","b")=1 / compare("U1-6",
/// "U1-13")=-1, 2026-12-25 cwdprobe 六探)——判词/REGEN 输出序敏感
/// 面不吃工具链比较器, 帮手出口一律本刀定形。
pub fn lex_cmp(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for k in 0..<n {
    let ca = a[k].to_int()
    let cb = b[k].to_int()
    if ca != cb {
      return ca - cb
    }
  }
  a.length() - b.length()
}

///|
/// 三元组字典序比较(排序键 pin,n1,n2——lex_cmp 链)。
fn cmp_t3(a : (String, String, String), b : (String, String, String)) -> Int32 {
  let c1 = lex_cmp(a.0, b.0)
  if c1 != 0 {
    return c1
  }
  let c2 = lex_cmp(a.1, b.1)
  if c2 != 0 {
    return c2
  }
  lex_cmp(a.2, b.2)
}

///|
/// BGP 帮手: 重连对——一脚两网(叠线病)。双 pattern 自连接出对称
/// 两向 (a,b)+(b,a), 规范序折叠 a<b——每无序对一报; (pin, n1, n2)
/// 字典序定形。恒等面: auditlib ①全局 U1 脚重连查语义的全 pin
/// 推广(金样本双面 0)。
pub fn reconnect_pairs(
  ds : @store.MemoryDataset,
) -> Array[(String, String, String)] raise {
  let rows = ds.exec_bgp(@core.Bgp::{
    patterns: [
      { s: Var("pin"), p: Fixed(iri("inNet")), o: Var("n1"), },
      { s: Var("pin"), p: Fixed(iri("inNet")), o: Var("n2"), },
    ],
  })
  let out : Array[(String, String, String)] = []
  for row in rows {
    match
      (local_name(row["pin"]), local_name(row["n1"]), local_name(row["n2"])) {
      (Some(p), Some(a), Some(b)) => if a < b { out.push((p, a, b)) }
      _ => ()
    }
  }
  out.sort_by(cmp_t3)
  out
}

///|
/// BGP 帮手: 网名 → 成员(脚令牌)集(每网字典序)。单 BGP 全量拉取
/// 本地分组——BGP 无聚合(聚合面归 r6 SPARQL); Map 本体迭代序不稳,
/// 调用面按键取(输出序敏感面勿迭代 Map——坑账)。
pub fn members_by_net(
  ds : @store.MemoryDataset,
) -> Map[String, Array[String]] raise {
  let rows = ds.exec_bgp(@core.Bgp::{
    patterns: [{ s: Var("pin"), p: Fixed(iri("inNet")), o: Var("net"), }],
  })
  let out : Map[String, Array[String]] = Map([])
  for row in rows {
    match (local_name(row["net"]), local_name(row["pin"])) {
      (Some(n), Some(p)) =>
        match out.get(n) {
          Some(arr) => arr.push(p)
          None => out[n] = [p]
        }
      _ => ()
    }
  }
  for bucket in out.values() {
    bucket.sort_by(lex_cmp)
  }
  out
}

///|
/// BGP 帮手: 单成员网集(字典序)。白名单判归 auditlib 面——本面只
/// 出事实。
pub fn single_member_nets(ds : @store.MemoryDataset) -> Array[String] raise {
  let mbn = members_by_net(ds)
  let out : Array[String] = []
  for n in mbn.keys() {
    match mbn.get(n) {
      Some(m) => if m.length() == 1 { out.push(n) }
      None => ()
    }
  }
  out.sort_by(lex_cmp)
  out
}
