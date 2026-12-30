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

///|
test "wish-draft netlist 腿: 网名模式聚合+$ 网跳过" {
  let nl = "PROTEL NETLIST 2.0\n[\nDESIGNATOR\nU2\nFOOTPRINT\nSOT-223\n(\nGND \nU2-1 X Passive \n)\n(\n3V3A \nFB1-1 X Passive \n)\n(\nXTALI \nU1-48 X Passive \n)\n(\nRESET \nU1-17 X Passive \n)\n(\nWAKEUP \nU1-18 X Passive \n)\n(\nUSB_DP \nU1-57 X Passive \n)\n(\nPA05 \nU1-1 X Passive \n)\n(\n$3N1 \nU1-2 X Passive \n)\n"
  let rows = draft_from_netlist(nl)
  assert_eq(rows.length(), 5)
  assert_true(rows[0].attr == "Required Nets")
  assert_true(rows[0].value.contains("GND") && rows[0].value.contains("3V3A"))
  assert_true(rows[0].kind == "结构化")
  assert_true(rows[1].category == "Crystal" && rows[1].value == "XTALI")
  assert_true(rows[2].attr == "USB0" && rows[2].kind == "口头")
  assert_true(rows[3].attr == "RESET")
  assert_true(rows[4].attr == "WAKEUP")
  let rows2 = draft_from_netlist(nl)
  assert_eq(emit_draft_markdown(rows), emit_draft_markdown(rows2))
}

///|
test "wish-draft netlist 腿: gpio 网名不中模式零抽" {
  let nl = "(\nPA05 \nU1-1 X Passive \n)\n(\nJ1-12 \nJ1-12 X Passive \n)\n"
  assert_eq(draft_from_netlist(nl).length(), 0)
}
