///|
test "wish-draft: DS 腿 v1(六行聚合+双跑同草案)" {
  let pin = "# pinout\npin,name,type,io_power,alt,alt_iomux,analog\n1,PA08,gpio,VIO_B00,,,\n5,VDD_SOC,power,,,\n7,VIO_B00,io_power,,,\n17,RESETN,reset_n,,,\n18,WAKEUP,wakeup,,,\n42,VREFL,vref_n,,,\n48,XTALI,xtal,,,\n49,XTALO,xtal,,,\n"
  let rows = draft_from_pinout(pin)
  assert_eq(rows.length(), 6)
  assert_true(rows[0].category == "Power Tree" && rows[0].attr == "Rails")
  assert_true(rows[0].value.contains("VDD_SOC"))
  assert_true(rows[1].attr == "IO Domains")
  assert_true(rows[2].category == "Crystal")
  assert_true(rows[3].attr == "RESET" && rows[3].kind == "结构化")
  assert_true(rows[4].attr == "WAKEUP")
  assert_true(rows[5].category == "Reference")
  let rows2 = draft_from_pinout(pin)
  assert_eq(emit_draft_markdown(rows), emit_draft_markdown(rows2))
  assert_eq(draft_seed(pin), draft_seed(pin))
}

///|
test "wish-draft: gpio 不抽+空垃圾腿零行不炸" {
  let pin = "pin,name,type,io_power,alt,alt_iomux,analog\n1,PA08,gpio,VIO_B00,,,\n6,VSS,ground,,,\n"
  assert_eq(draft_from_pinout(pin).length(), 0)
  assert_eq(draft_from_pinout("not a csv at all\n").length(), 0)
  assert_true(emit_draft_markdown([]).contains("wish-draft 草案"))
}
