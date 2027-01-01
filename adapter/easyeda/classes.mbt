///|
/// a4 类面——Source 类=开放集(D-G19: 协议 trait 非 enum——vendor 每
/// build 演进, 新类不逼核心改枚举; ming_moongard §四)。callPath=数据
/// 表驱动(词汇=数据非代码)。**候证注**: 表内 callPath=skill 钉面,
/// doc api 验后逐行去注(d1 勘定 Tier-2)。

///|
/// Source 类开放集协议(新类=新 impl, 核心零改动)。
pub(open) trait SourceClass {
  /// 运行时对象名(callPath——skill: 勿凭模式假设, doc api 验)
  fn call_path(self : Self) -> String
  /// 类显示名(canonical 拼写: SCH_SourcePrimitiveComponent…)
  fn class_name(self : Self) -> String
}

///|
/// callPath 数据表 v1(候证注全表: skill 钉面, doc api 验后去注)。
let class_table : Array[(String, String)] = [
  ("SCH_SourceDocument", "sch_SourceDocument"),
  ("SCH_SourcePrimitiveComponent", "sch_SourcePrimitiveComponent"),
  ("SCH_SourcePrimitiveWire", "sch_SourcePrimitiveWire"),
  ("SCH_SourcePrimitiveAttribute", "sch_SourcePrimitiveAttribute"),
  ("SCH_SourcePin", "sch_SourcePin"),
]

///|
/// 类名→callPath 查表(数据面; 未入表=None=开放集外的类, 候证显形)。
pub fn call_path_of(class_name : String) -> String? {
  for kv in class_table {
    if kv.0 == class_name {
      return Some(kv.1)
    }
  }
  None
}

///|
/// 类名在册判别(开放集外的类=候证显形, 不冒充可用)。
pub fn class_known(class_name : String) -> Bool {
  call_path_of(class_name) is Some(_)
}

///|
/// 表内五类的 trait 实现(mount/门面按 trait 对象或静态分派)。
pub(all) struct SourceDocumentClass {}

///|
pub impl SourceClass for SourceDocumentClass with fn call_path(
  _self : SourceDocumentClass,
) -> String {
  "sch_SourceDocument"
}

///|
pub impl SourceClass for SourceDocumentClass with fn class_name(
  _self : SourceDocumentClass,
) -> String {
  "SCH_SourceDocument"
}

///|
pub(all) struct SourceComponentClass {}

///|
pub impl SourceClass for SourceComponentClass with fn call_path(
  _self : SourceComponentClass,
) -> String {
  "sch_SourcePrimitiveComponent"
}

///|
pub impl SourceClass for SourceComponentClass with fn class_name(
  _self : SourceComponentClass,
) -> String {
  "SCH_SourcePrimitiveComponent"
}

///|
pub(all) struct SourcePinClass {}

///|
pub impl SourceClass for SourcePinClass with fn call_path(
  _self : SourcePinClass,
) -> String {
  "sch_SourcePin"
}

///|
pub impl SourceClass for SourcePinClass with fn class_name(
  _self : SourcePinClass,
) -> String {
  "SCH_SourcePin"
}
