///|
/// 合成 fixture: 程序化造最小 PDF(自含律——罐不吃仓外真册)。两页:
/// 页 1 考 Td 链(BT Td(10,100) Tj Td(5,0) Tj→两运行 (10,100)/(15,100));
/// 页 2 考缩放 Tm(Tm(2,0,0,2,40,50) Tj→原点 (40,50) 不随缩放移)。
/// xref 偏移程序化计算(全 ASCII, 字节数=字符数)。
fn obj_block(num : Int32, body : String) -> String {
  "\{num} 0 obj\n\{body}\nendobj\n"
}

///|
fn stream_obj(num : Int32, content : String) -> String {
  "\{num} 0 obj\n<< /Length \{content.length()} >>\nstream\n\{content}\nendstream\nendobj\n"
}

///|
fn pad10(n : Int32) -> String {
  let mut s = n.to_string()
  while s.length() < 10 {
    s = "0" + s
  }
  s
}

///|
fn build_fixture() -> Array[Byte] {
  let s1 = "BT /F1 10 Tf 10 100 Td (PA05) Tj 5 0 Td (PIN1) Tj ET"
  let s2 = "BT /F1 10 Tf 2 0 0 2 40 50 Tm (SC) Tj ET"
  let header = "%PDF-1.4\n"
  let objs = [
    obj_block(1, "<< /Type /Catalog /Pages 2 0 R >>"),
    obj_block(2, "<< /Type /Pages /Kids [3 0 R 6 0 R] /Count 2 >>"),
    obj_block(
      3, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
    ),
    obj_block(4, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"),
    stream_obj(5, s1),
    obj_block(
      6, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 7 0 R >>",
    ),
    stream_obj(7, s2),
  ]
  let mut doc = header
  let offs : Array[Int32] = []
  for o in objs {
    offs.push(doc.length())
    doc = doc + o
  }
  let xref_off = doc.length()
  doc = doc + "xref\n0 8\n0000000000 65535 f \n"
  for off in offs {
    doc = doc + "\{pad10(off)} 00000 n \n"
  }
  doc = doc +
    "trailer\n<< /Size 8 /Root 1 0 R >>\nstartxref\n\{xref_off}\n%%EOF\n"
  let arr : Array[Byte] = []
  for ch in doc {
    arr.push(ch.to_int().to_byte())
  }
  arr
}

///|
test "m1 词表器: fixture 双页四断言(Td 链/缩放 Tm/字体名/锚面)" {
  let pdf = open_pdf(build_fixture()) catch {
    err => fail("fixture 解析红: \{err.to_string()}")
  }
  assert_false(encrypted_of(pdf))
  let runs = extract_all(pdf) catch {
    err => fail("抽取红: \{err.to_string()}")
  }
  assert_eq(runs.length(), 3)
  assert_eq(runs[0].text, "PA05")
  assert_eq(runs[0].page, 1)
  assert_eq(runs[0].x, 10.0)
  assert_eq(runs[0].y, 100.0)
  assert_eq(runs[1].text, "PIN1")
  assert_eq(runs[1].x, 15.0)
  assert_eq(runs[1].y, 100.0)
  assert_eq(runs[2].text, "SC")
  assert_eq(runs[2].page, 2)
  assert_eq(runs[2].x, 40.0)
  assert_eq(runs[2].y, 50.0)
  assert_eq(runs[0].font, "/F1")
}

///|
test "m1 红脸: 垃圾字节开档必咬(截断流显形前置)" {
  let bad : Array[Byte] = []
  for ch in "not a pdf at all just garbage bytes" {
    bad.push(ch.to_int().to_byte())
  }
  let mut red = false
  try {
    let _ = open_pdf(bad)
  } catch {
    _ => red = true
  }
  assert_true(red)
}
