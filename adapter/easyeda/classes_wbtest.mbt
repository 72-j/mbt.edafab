///|
/// 开放集实证类(测试内定义——核心零改动, D-G19)。
struct FutureClass {}

///|
impl SourceClass for FutureClass with fn call_path(_self : FutureClass) -> String {
  "sch_Future"
}

///|
impl SourceClass for FutureClass with fn class_name(_self : FutureClass) -> String {
  "SCH_FutureThing"
}

///|
test "classes: 表查找+trait 分派+开放集(新类不改核心)" {
  assert_eq(
    call_path_of("SCH_SourcePrimitiveComponent"),
    Some("sch_SourcePrimitiveComponent"),
  )
  assert_true(class_known("SCH_SourcePin"))
  assert_true(!class_known("SCH_FutureThing"))
  let comp : SourceComponentClass = SourceComponentClass::{ }
  assert_eq(SourceClass::call_path(comp), "sch_SourcePrimitiveComponent")
  assert_eq(SourceClass::class_name(comp), "SCH_SourcePrimitiveComponent")
  let fc : FutureClass = FutureClass::{ }
  assert_eq(SourceClass::call_path(fc), "sch_Future")
  assert_eq(SourceClass::class_name(fc), "SCH_FutureThing")
  assert_true(call_path_of("SCH_FutureThing") is None)
}
