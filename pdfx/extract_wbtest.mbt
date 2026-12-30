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
  let s3 = "BT /F1 10 Tf 0 1 -1 0 60 50 Tm (RV) Tj ET BT /F1 10 Tf 0 1 -1 0 80 50 Tm (PA04) Tj ET BT /F1 10 Tf 0 1 -1 0 80 20 Tm (64) Tj ET BT /F1 10 Tf 0 1 -1 0 120 50 Tm (VSS) Tj ET BT /F1 10 Tf 0 1 -1 0 120 20 Tm (59) Tj ET"
  let s4 = "BT /F1 10 Tf 10 100 Td (PA05) Tj 50 0 Td (1) Tj 50 0 Td (75) Tj 50 0 Td (XTALO) Tj -150 -10 Td (PA04) Tj 50 0 Td (2) Tj 50 0 Td (74) Tj 50 0 Td (XTALI) Tj ET"
  let header = "%PDF-1.4\n"
  let objs = [
    obj_block(1, "<< /Type /Catalog /Pages 2 0 R >>"),
    obj_block(2, "<< /Type /Pages /Kids [3 0 R 6 0 R 8 0 R 10 0 R] /Count 4 >>"),
    obj_block(
      3, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
    ),
    obj_block(4, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"),
    stream_obj(5, s1),
    obj_block(
      6, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 7 0 R >>",
    ),
    stream_obj(7, s2),
    obj_block(
      8, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 9 0 R >>",
    ),
    stream_obj(9, s3),
    obj_block(
      10, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 4 0 R >> >> /Contents 11 0 R >>",
    ),
    stream_obj(11, s4),
  ]
  let mut doc = header
  let offs : Array[Int32] = []
  for o in objs {
    offs.push(doc.length())
    doc = doc + o
  }
  let xref_off = doc.length()
  doc = doc + "xref\n0 12\n0000000000 65535 f \n"
  for off in offs {
    doc = doc + "\{pad10(off)} 00000 n \n"
  }
  doc = doc +
    "trailer\n<< /Size 12 /Root 1 0 R >>\nstartxref\n\{xref_off}\n%%EOF\n"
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
  assert_eq(runs.length(), 16)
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
  assert_eq(runs[3].text, "RV")
  assert_eq(runs[3].page, 3)
  assert_true(runs[3].rot)
  assert_false(runs[0].rot)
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

///|
test "m3 MD 方言 v1: 页头/同带行/旋转节/确定性双跑" {
  let pdf = open_pdf(build_fixture()) catch {
    err => fail("fixture 解析红: \{err.to_string()}")
  }
  let runs = extract_all(pdf) catch {
    err => fail("抽取红: \{err.to_string()}")
  }
  let m = build_md(runs, 4)
  assert_true(m.text.contains("## Page 1"))
  assert_true(m.text.contains("## Page 2"))
  assert_true(m.text.contains("## Page 3"))
  assert_true(m.text.contains("## Page 4"))
  // PA05+PIN1 同 y=100 → 同带一行, x 排序 PA05 在前
  assert_true(m.text.contains("PA05 PIN1"))
  // 旋转节: 页 3 RV 独立 [R] 行
  assert_true(m.text.contains("### Rotated"))
  assert_true(m.text.contains("[R] (60, 50) RV"))
  // 旋转节只挂页 3: 页 1-2 段内无 Rotated
  let parts = m.text.split("## Page 3").collect()
  let head = parts[0].to_owned()
  assert_false(head.contains("### Rotated"))
  assert_true(parts[1].to_owned().contains("[R] (60, 50) RV"))
  // 确定性: 双跑同输出
  // p4 表格带: 双带共享列锚→GFM 表(4 脚配对)
  assert_eq(m.tables, 1)
  // 计数: 普通带 4(p1 1+p2 1+p3 0+p4 2 入表)+旋转行 5=9
  assert_eq(m.lines, 9)
  let m2 = build_md(runs, 4)
  assert_eq(m.text, m2.text)
}

///|
test "m4 列语义认领: 配对律+序守恒+拒显形" {
  let sep = "| --- | --- | --- | --- | --- | --- | --- | --- |"
  let md = "## Page 15\n\n|  |  |  | PA05 |  | 1 |  | 75 | XTALO |\n\{sep}\n|  |  |  | PA04 |  | 2 |  | 74 | XTALI |\n|  |  |  | ??XX |  | zz |  | 74 | XTALI |\n"
  let sc = scan_tables(md)
  assert_eq(sc.tables, 1)
  assert_eq(sc.rows, 3)
  assert_eq(sc.accepted, 2)
  assert_eq(sc.pairs.length(), 2)
  assert_eq(sc.pairs[0].left_name, "PA05")
  assert_eq(sc.pairs[0].left_num, 1)
  assert_eq(sc.pairs[0].right_num, 75)
  assert_eq(sc.pairs[0].right_name, "XTALO")
  assert_eq(sc.pairs[1].left_num, 2)
  // 拒面: 乱码行不计 accepted(显形候 AI 缝)
  assert_true(sc.rows > sc.accepted)
}

///|
fn mk_run(
  page : Int32,
  x : Double,
  y : Double,
  text : String,
  rot : Bool,
) -> TextRun {
  { page, x, y, text, font: "/R7", rot, }
}

///|
test "m5 pinout: 旋转配对/类型词表/复合名" {
  let rot = [
    mk_run(16, 180.6, 656.7, "PA04", true),
    mk_run(16, 180.6, 620.9, "64", true),
    mk_run(16, 274.7, 661.9, "VSS", true),
    mk_run(16, 274.9, 620.9, "59", true),
    mk_run(16, 295.7, 655.2, "PA24/USB_DP", true),
    mk_run(16, 296.0, 631.2, "44", true),
  ]
  let (pairs, conflicts) = rotated_pairs(rot)
  assert_eq(conflicts, 0)
  assert_eq(pairs.length(), 3)
  assert_true(pairs.iter().any(fn(p) { p.1 == 64 && p.2 == "PA04" }))
  assert_true(pairs.iter().any(fn(p) { p.1 == 59 && p.2 == "VSS" }))
  assert_true(pairs.iter().any(fn(p) { p.1 == 44 && p.2 == "PA24/USB_DP" }))
  assert_eq(name_type("PA05"), "gpio")
  assert_eq(name_type("VDD_SOC"), "power")
  assert_eq(name_type("VSS"), "ground")
  assert_eq(name_type("VDD_PMCCAP"), "cap")
  assert_eq(name_type("PA24/USB_DP"), "gpio")
  assert_eq(name_type("XTALO"), "xtal")
}

///|
test "m6 pinout 合账: 双面配对+类型词表+冲突零" {
  let pdf = open_pdf(build_fixture()) catch {
    err => fail("fixture 解析红: \{err.to_string()}")
  }
  let runs = extract_all(pdf) catch {
    err => fail("抽取红: \{err.to_string()}")
  }
  let m = build_md(runs, 4)
  let sc = scan_tables(m.text)
  let (rows, _rowpages, pins, conflicts) = build_pinout(sc.pairs, runs, 4)
  assert_eq(conflicts, 0)
  assert_eq(pins, 6)
  let has64 = rows
    .iter()
    .any(fn(r) { r[0] == "64" && r[1] == "PA04" && r[2] == "gpio" })
  assert_true(has64)
  let has75 = rows
    .iter()
    .any(fn(r) { r[0] == "75" && r[1] == "XTALO" && r[2] == "xtal" })
  assert_true(has75)
  let has59 = rows
    .iter()
    .any(fn(r) { r[0] == "59" && r[1] == "VSS" && r[2] == "ground" })
  assert_true(has59)
}
