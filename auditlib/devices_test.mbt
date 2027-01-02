// devices 黑盒罐: 金样本守恒罐——boards/A/netlist.protel2 头节 54 件
// 记录+boards/A/live/placement_state-live.csv 联接腿(真实现态, fixture
// 件勿混)+发射面 REGEN 前置。@fs=moonbitlang/x/fs(sync 面, for "test"
// 授权); moon test CWD=module root——径相对仓根写。

///|
test "devices: 金样本 54 件守恒+字段面抽读" {
  let text = @fs.read_file_to_string("boards/A/netlist.protel2")
  let records = match @auditlib.parse_devices_records(text) {
    Ok(r) => r
    Err(m) => fail("金样本解析红: \{m}")
  }
  assert_eq(records.length(), 54)
  // U2 抽读(现勘 head 30 行实钉字段面)
  let mut u2_seen = false
  for r in records {
    if r.designator == "U2" {
      u2_seen = true
      assert_eq(r.value, "AMS1117-3.3")
      assert_eq(r.footprint, "SOT-223-3_L6.5-W3.4-P2.30-LS7.0-BR")
      assert_eq(r.symbol, "AMS1117-3.3_C2891839")
      assert_eq(r.bom, "yes")
    }
  }
  assert_true(u2_seen)
}

///|
test "devices: live 联接腿——位号集守恒+pagemap 造" {
  let text = @fs.read_file_to_string("boards/A/netlist.protel2")
  let records = match @auditlib.parse_devices_records(text) {
    Ok(r) => r
    Err(m) => fail("金样本解析红: \{m}")
  }
  let live = @fs.read_file_to_string("boards/A/live/placement_state-live.csv")
  // 联接腿小刀: designator,page 双列 CSV(designator 从第 2 行起)
  let pages : Map[String, String] = Map([])
  // split 产 Iter[StringView](paramgen 坑③同族)——迭代器逐段, 首
  // 行=header 跳
  let mut first = true
  for line in live.split("\n") {
    if first {
      first = false
      continue
    }
    let t = line.to_owned()
    if t.length() == 0 {
      continue
    }
    match t.find(",") {
      Some(at) => {
        let d = t[:at].to_owned()
        // page=第二列(live CSV 四列形, x,y 坐标列不吞)
        let rest = t[at + 1:].to_owned()
        let p = match rest.find(",") {
          Some(c2) => rest[:c2].to_owned()
          None => rest
        }
        pages[d] = p
      }
      None => ()
    }
  }
  // 位号集守恒门(p6 四不变量先例): netlist 54 件 ⊆ live 映射
  let mut missing = 0
  for r in records {
    match pages.get(r.designator) {
      Some(_) => ()
      None => missing = missing + 1
    }
  }
  assert_eq(missing, 0)
  assert_eq(pages.length(), 54)
  // page 值形判据(罐盲区回灌: 单逗号切曾吞 x,y 坐标列——首航显形)
  assert_eq(pages.get("U2"), Some("01-power"))
  assert_eq(pages.get("U1"), Some("02-mcu"))
}
