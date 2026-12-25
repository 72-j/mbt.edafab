// 数据面三元组装配(probe shacl_probe 正形): Component/Net 类型形+
// pin inNet net+comp hasPin pin——validate 面直供不走 MemoryDataset
// (probe 同形); BGP 对照面另走 sem.build_dataset。词表 ex: 与 packs
// 同源(sem.BASE_IRI)。

///|
fn osiri(name : String) -> @owlcore.Term {
  @owlcore.Term::Iri(@sem.BASE_IRI + name)
}

///|
fn ordftype() -> @owlcore.Term {
  @owlcore.Term::Iri("http://www.w3.org/1999/02/22-rdf-syntax-ns#type")
}

///|
/// IRI 词面 → 本地名: BASE_IRI 剥底, 其余取 '#'/'/' 后段(shacl 词面)。
fn iri_local(v : String) -> String {
  if v.has_prefix(@sem.BASE_IRI) {
    return v[@sem.BASE_IRI.length():v.length()].to_owned()
  }
  let mut cut = -1
  for k in 0..<v.length() {
    let c = v[k].to_int()
    if c == 35 || c == 47 {
      cut = k
    }
  }
  if cut >= 0 {
    v[cut + 1:v.length()].to_owned()
  } else {
    v
  }
}

///|
fn local_of_term(t : @owlcore.Term) -> String {
  match t {
    @owlcore.Term::Iri(v) => iri_local(v)
    _ => ""
  }
}

///|
fn local_of(t : @owlcore.Term?) -> String {
  match t {
    Some(term) => local_of_term(term)
    None => ""
  }
}

///|
/// 网块序列 → SHACL 数据三元组流。
pub fn shacl_data_of(
  blocks : Array[@auditlib.NetBlock],
) -> Array[@shacl.Triple] {
  let data : Array[@shacl.Triple] = []
  for c in @sem.components_of(blocks) {
    data.push({ sub: osiri(c), pred: ordftype(), obj: osiri("Component"), })
  }
  for b in blocks {
    data.push({ sub: osiri(b.name), pred: ordftype(), obj: osiri("Net"), })
    for m in b.members {
      data.push({ sub: osiri(m), pred: osiri("inNet"), obj: osiri(b.name), })
      match @sem.component_of_member(m) {
        Some(c) =>
          data.push({ sub: osiri(c), pred: osiri("hasPin"), obj: osiri(m), })
        None => ()
      }
    }
  }
  data
}
