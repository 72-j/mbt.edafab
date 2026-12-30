///|
/// 金样本内联(实迹摘录——live/自含律; sizes 实迹 C1/C10 段 verbatim)。
fn g_sizes_sample() -> String {
  "# boards/A/sizes.toml —— 件几何冻结表(摘录)\n# 单位 10mil, 原点=符号原点\n\n[[part]]\ndesignator = \"C1\"\nw = 21\nh = 17\n\n[[part.pin]]\nn = \"1\"\ndx = -20\ndy = 0\nside = \"left\"\n\n[[part.pin]]\nn = \"2\"\ndx = 20\ndy = 0\nside = \"right\"\n\n[[part]]\ndesignator = \"C10\"\nw = 21\nh = 17\n\n[[part.pin]]\nn = \"1\"\ndx = -20\ndy = 0\nside = \"left\"\n"
}

///|
test "geom: sizes 冻结形解析(32 件面 prover——摘录两件)" {
  let parts = parse_sizes(g_sizes_sample())
  assert_eq(parts.length(), 2)
  assert_eq(parts[0].designator, "C1")
  assert_eq(parts[0].w.v, 21)
  assert_eq(parts[0].h.v, 17)
  assert_eq(parts[0].pins.length(), 2)
  assert_eq(parts[0].pins[0].n, "1")
  assert_eq(parts[0].pins[0].dx.v, -20)
  assert_eq(parts[0].pins[0].dy.v, 0)
  assert_eq(parts[0].pins[0].side, "left")
  assert_eq(parts[0].pins[1].dx.v, 20)
  assert_eq(parts[0].pins[1].side, "right")
  assert_eq(parts[1].designator, "C10")
  assert_eq(parts[1].pins.length(), 1)
  let parts2 = parse_sizes(g_sizes_sample())
  assert_eq(parts2.length(), 2)
  assert_eq(parts2[0].pins.length(), 2)
}

///|
test "geom: 未知键忽略+他节收束+缺键零值(兼容演化)" {
  let t = "[rule.other]\nnets = [\"GND\"]\n\n[[part]]\ndesignator = \"R1\"\nunknown_key = \"x\"\nw = 10\nh = 8\n\n[[part.pin]]\nn = \"1\"\n"
  let parts = parse_sizes(t)
  assert_eq(parts.length(), 1)
  assert_eq(parts[0].designator, "R1")
  assert_eq(parts[0].w.v, 10)
  assert_eq(parts[0].pins.length(), 1)
  assert_eq(parts[0].pins[0].dx.v, 0)
}
