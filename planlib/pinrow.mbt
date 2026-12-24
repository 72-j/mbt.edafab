///|
/// pinplan 一行: 脚号/脚名/复用功能/net/note(pinplan CSV 真源形)。
#derive(Debug)
pub struct PinRow {
  pin : Int
  name : String
  function : String
  net : String
  note : String
}

///|
/// 期望网络表: net 名 -> 成员脚号列表(CSV 侧推导)。
pub struct ExpectNets {
  names : Array[String]
  members : Map[String, Array[Int]]
}

///|
pub fn ExpectNets::count(self : ExpectNets) -> Int {
  self.names.length()
}

///|
/// 字节转数字值('0'..'9' -> 0..9, 其外 None)。
fn digit_val(b : UInt16) -> Option[Int] {
  let v = b.to_int()
  if v >= 48 && v <= 57 {
    Some(v - 48)
  } else {
    None
  }
}

///|
/// 脚型语义: 非 GPIO 脚的 net 允许集由脚名唯一决定(芯片 profile
/// 表驱动——HPM5361 LQFP64 内置 profile; 通用化日抽 profiles/)。
/// None = GPIO 脚(net 走 J[12]-NN 针位词表)。
pub fn pin_kind(name : String) -> Option[Array[String]] {
  match name {
    "VDD_SOC" => Some(["VDD_SOC"])
    "VSS" => Some(["GND"])
    "VIO_B00" | "VIO_B01" | "VPMC" => Some(["3V3"])
    "VANA" => Some(["3V3A"])
    "VREFH" => Some(["VREFH"])
    "VREFL" => Some(["VREFL"])
    "VDD_OTPCAP" => Some(["VDD_OTPCAP"])
    "VDD_PMCCAP" => Some(["VDD_PMCCAP"])
    "DCDC_IN" => Some(["DCDC_IN"])
    "DCDC_GND" => Some(["DCDC_GND"])
    "DCDC_LP" => Some(["DCDC_LP"])
    "XTALI" => Some(["XTALI"])
    "XTALO" => Some(["XTALO"])
    "RESETN" => Some(["RESET"])
    "WAKEUP" => Some(["WAKEUP"])
    _ => None
  }
}

///|
/// GPIO 针位词表: J1-01..J1-22 / J2-01..J2-22(pinplan net 列 GPIO
/// 行=排针针位, 针序卷三面对账门的词表律)。
pub fn valid_pin_net(net : String) -> Bool {
  if net.length() != 5 {
    return false
  }
  let head = net[0:3].to_owned()
  if head != "J1-" && head != "J2-" {
    return false
  }
  match (digit_val(net[3]), digit_val(net[4])) {
    (Some(a), Some(b)) => {
      let n = a * 10 + b
      n >= 1 && n <= 22
    }
    _ => false
  }
}
