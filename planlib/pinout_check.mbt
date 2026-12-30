///|
/// plan 第四查(意图×芯片事实闭环): pinplan 逐脚对拍 chips/ pinout
/// CSV(七列 schema)。真源=chips CSV——完备查 total=其数据行数, plan
/// 不自带封装脚数(64 硬编码退役为无旗遗留默认; 不立 board 侧第二
/// 抄本——封装面以 chips 层为唯一事实源)。键=脚号→名(对拍黄金门⑤:
/// 重名互覆=假红, 故键选脚号); 名面分歧=ERR 逐行显形不静默。

///|
/// pinout CSV 文本→(脚号→脚名, 数据行数)。'#' 注释行/表头/非脚号行
/// 跳过; 空名行计入行数不入名表(半转录真值面留白)。保守行扫描
/// (csv_parse 同款手拼形, planlib 叶子零 import 边)。
pub fn parse_pinout(text : String) -> (Map[Int32, String], Int32) {
  let map : Map[Int32, String] = Map([])
  let mut total = 0
  for line0 in split_lines(text) {
    let line = trim_cr(line0)
    if line.length() == 0 || line[0].to_int() == 35 {
      continue
    }
    let cells = line.split(",").collect()
    if cells.length() < 2 {
      continue
    }
    let pin = match parse_int_small(cells[0].to_owned()) {
      Ok(n) => n
      Err(_) => continue
    }
    total = total + 1
    let name = cells[1].to_owned()
    if name.length() != 0 {
      map.set(pin, name)
    }
  }
  (map, total)
}

///|
/// 逐脚对账: pinplan 每行脚号必在 pinout(封装面内)且名面相等。
/// 返回 ERR 清单(空=绿)。
pub fn check_pinout(
  rows : Array[PinRow],
  pinout : Map[Int32, String],
) -> Array[String] {
  let errs : Array[String] = []
  for row in rows {
    match pinout.get(row.pin) {
      Some(name) =>
        if name != row.name {
          errs.push(
            "脚 \{row.pin} 名面漂移: pinplan=\{row.name} pinout=\{name}",
          )
        }
      None => errs.push("脚 \{row.pin} 不在 pinout(封装面外)")
    }
  }
  errs
}
