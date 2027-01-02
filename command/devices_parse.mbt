// devices_parse: devices.toml TOML 解析适配面(command 组装层——toml
// 库只进适配层, auditlib 叶子纪律不破; wuxing R-5 六边形同构: 核立
// 类型, adapter 住解析)。d2 发射面(手拼 TOML)的解析回环——
// bom 门吃 devices.toml=链位(d1 §四: BOM=派生件门锁)。

///|
/// devices.toml → DeviceRecord——[[device]] 表数组七字段回填。
/// 字段面=d2 发射形(designator/value/footprint/description/symbol/
/// kind/bom——page=联接键不回填, 缺席=空串如实)。
pub fn parse_devices_toml(
  text : String,
) -> Result[Array[@auditlib.DeviceRecord], String] {
  let root = @toml.parse(text) catch {
    err => return Err("devices.toml 解析红: \{err.to_string()}")
  }
  match root {
    @toml.TomlTable(map) => {
      let dev : @toml.TomlValue? = map.get("device")
      match dev {
        Some(@toml.TomlArray(arr)) => {
          let records : Array[@auditlib.DeviceRecord] = []
          for item in arr {
            match item {
              @toml.TomlTable(t) =>
                records.push({
                  designator: toml_str(t, "designator"),
                  value: toml_str(t, "value"),
                  footprint: toml_str(t, "footprint"),
                  description: toml_str(t, "description"),
                  symbol: toml_str(t, "symbol"),
                  kind: toml_str(t, "kind"),
                  bom: toml_str(t, "bom"),
                })
              _ => return Err("devices.toml: [[device]] 项应表面")
            }
          }
          Ok(records)
        }
        _ => Err("devices.toml: 缺 [[device]] 表数组面")
      }
    }
    _ => Err("devices.toml: 应表面")
  }
}

///|
/// 表字段取串(缺席/非串=空串——如实缺省, d2 空值键缺省对偶)。
fn toml_str(
  t : Map[String, @toml.TomlValue],
  key : String,
) -> String {
  let v : @toml.TomlValue? = t.get(key)
  match v {
    Some(@toml.TomlString(s)) => s
    _ => ""
  }
}
