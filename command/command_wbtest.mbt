///|
test "devices.toml 金样本 parse——54 件+bom 计数" {
  let text = @fs.read_file_to_string("workflow/examples.devices.toml")
  let rs = match parse_devices_toml(text) {
    Ok(r) => r
    Err(m) => fail("解析红: \{m}")
  }
  assert_eq(rs.length(), 54)
  let mut yes_n = 0
  for r in rs {
    if r.bom == "yes" {
      yes_n = yes_n + 1
    } else {
      println("bom 值=[\{r.bom}] designator=[\{r.designator}]")
    }
  }
  assert_eq(yes_n, 54)
}
