// packs 装载刀: TTL 文本 → SHACL shapes 三元组流(ttlfeed 舞步照抄
// ——probe 勘定正形 2026-12-25: TrigEngine→SliceParser(lenient)→
// Materializer→QuadEmit→owlcore Term; 字面量全 N-Quads 形=lit_term
// 三臂, 简化形=ill-formed 账面红——r1 大坑)。

///|
fn str_bytes(s : String) -> Array[Byte] {
  let out : Array[Byte] = []
  for k in 0..<s.length() {
    out.push(s[k].to_int().to_byte())
  }
  out
}

///|
fn decode_bytes(view : ArrayView[Byte]) -> String {
  @utf8.decode_lossy(Bytes::from_array(view))
}

///|
/// 字面量全形转换(ttlfeed literal_of 照抄): 引号内 lexical+
/// @langtag 或 ^^<datatype> 尾。
fn lit_term(view : ArrayView[Byte]) -> @owlcore.Term {
  let v = view
  if v.length() < 2 || v[0].to_int() != 34 {
    return @owlcore.Term::Literal(
      lexical=decode_bytes(v),
      langtag="",
      datatype="",
    )
  }
  let mut close = -1
  let mut i = 1
  while i < v.length() {
    let c = v[i].to_int()
    if c == 92 {
      i = i + 2
    } else if c == 34 {
      close = i
      break
    } else {
      i = i + 1
    }
  }
  if close < 0 {
    return @owlcore.Term::Literal(
      lexical=decode_bytes(v),
      langtag="",
      datatype="",
    )
  }
  let lexical = decode_bytes(v[1:close])
  let tail = v[close + 1:v.length()]
  if tail.length() == 0 {
    return @owlcore.Term::Literal(lexical~, langtag="", datatype="")
  }
  if tail[0].to_int() == 64 {
    return @owlcore.Term::Literal(
      lexical~,
      langtag=decode_bytes(tail[1:tail.length()]),
      datatype="",
    )
  }
  if tail[0].to_int() == 94 && tail.length() >= 3 && tail[1].to_int() == 94 {
    let dt = tail[2:tail.length()]
    if dt.length() >= 2 &&
      dt[0].to_int() == 60 &&
      dt[dt.length() - 1].to_int() == 62 {
      return @owlcore.Term::Literal(
        lexical~,
        langtag="",
        datatype=decode_bytes(dt[1:dt.length() - 1]),
      )
    }
  }
  @owlcore.Term::Literal(lexical~, langtag="", datatype="")
}

///|
/// QuadEmit 词面 → owlcore Term(ttlfeed term_of 正形)。
fn qterm(kind : @gen_nquads.TermKind, view : ArrayView[Byte]) -> @owlcore.Term {
  match kind {
    @gen_nquads.Iri =>
      if view.length() >= 2 &&
        view[0].to_int() == 60 &&
        view[view.length() - 1].to_int() == 62 {
        @owlcore.Term::Iri(decode_bytes(view[1:view.length() - 1]))
      } else {
        @owlcore.Term::Iri(decode_bytes(view))
      }
    @gen_nquads.BNode => @owlcore.Term::BNode(decode_bytes(view))
    @gen_nquads.Literal => lit_term(view)
    _ => @owlcore.Term::Iri(decode_bytes(view))
  }
}

///|
/// pack TTL 文本 → shapes 三元组流(装载红=Err 显形)。
pub fn load_pack_text(text : String) -> Result[Array[@shacl.Triple], String] {
  let data = str_bytes(text)
  let engine = @gen_trig.TrigEngine::from_bytes(data, dialect=@gen_trig.Turtle)
  let slice = @gen_trig.TrigSliceParser::new(engine, data[:], lenient=true)
  let (spans, perrs) = slice.parse_all()
  if perrs.length() > 0 {
    return Err("turtle parse: " + perrs[0].to_string())
  }
  let mat = @gen_trig.TrigMaterializer::new(
    data[:],
    slice.prefixes(),
    bases=slice.bases(),
  )
  let (emits, merrs) = mat.materialize_all(spans)
  if merrs.length() > 0 {
    return Err("turtle materialize: " + merrs[0].to_string())
  }
  let out : Array[@shacl.Triple] = []
  for q in emits {
    out.push({
      sub: qterm(q.s_kind, q.s_view),
      pred: qterm(@gen_nquads.Iri, q.predicate),
      obj: qterm(q.o_kind, q.o_view),
    })
  }
  Ok(out)
}

///|
/// packs 目录装载: *.ttl 文件名 lex 序装载合并(装载序治理面,
/// packs/README)——单文件红即整体红(显形带文件名)。
pub fn load_pack_dir(
  dir : String,
) -> Result[Array[@shacl.Triple], String] raise {
  let names = @fs.read_dir(dir)
  let ttls : Array[String] = []
  for n in names {
    if n.has_suffix(".ttl") {
      ttls.push(n)
    }
  }
  ttls.sort_by(@sem.lex_cmp)
  let shapes : Array[@shacl.Triple] = []
  for n in ttls {
    let text = @fs.read_file_to_string(dir + "/" + n)
    match load_pack_text(text) {
      Ok(ts) =>
        for t in ts {
          shapes.push(t)
        }
      Err(msg) => return Err("\{n}: \{msg}")
    }
  }
  Ok(shapes)
}
