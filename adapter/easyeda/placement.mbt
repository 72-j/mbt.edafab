///|
/// a2 摆位熟面——placement 探导出 ADT(proven 54/54; 字段四列=
/// designator,page,x,y——value/footprint/pinNets 未捕获=d1 勘定缺口,
/// 勿杜撰)。x/y=EDA 画布原值(单位未勘定, 不冒充 Mil10——如实分账)。
/// live 罩件自含律: 罐料=实迹内联摘录; 解析面 pub 供消费面。

///|
pub(all) struct PlacementRow {
  designator : String
  page : String
  x : Int32
  y : Int32
}

///|
pub(all) struct PlacementScan {
  rows : Array[PlacementRow]
  skipped : Int32
}

///|
/// 全数字串。
fn p_all_digits(s : String) -> Bool {
  let n = s.length()
  if n == 0 {
    return false
  }
  for i in 0..<n {
    let c = s[i].to_int()
    if c < 48 || c > 57 {
      return false
    }
  }
  true
}

///|
/// 摆位 CSV 解析: 表头行跳过; 数据行四列且 x/y 全数字入账; 畸形非空
/// 行 skip 计数显形(不许静默吞)。
pub fn parse_placement_csv(text : String) -> PlacementScan {
  let rows : Array[PlacementRow] = []
  let mut skipped = 0
  let mut seen_header = false
  for line0 in g_split_lines(text) {
    let line = g_trim(g_trim_cr(line0))
    if line.length() == 0 {
      continue
    }
    let cells : Array[String] = []
    for seg in line.split(",").collect() {
      cells.push(g_trim(seg.to_owned()))
    }
    if !seen_header && cells.length() == 4 && cells[0] == "designator" {
      seen_header = true
      continue
    }
    if cells.length() == 4 && p_all_digits(cells[2]) && p_all_digits(cells[3]) {
      rows.push({
        designator: cells[0],
        page: cells[1],
        x: g_int_or(cells[2], 0),
        y: g_int_or(cells[3], 0),
      })
      continue
    }
    skipped = skipped + 1
  }
  { rows, skipped, }
}
