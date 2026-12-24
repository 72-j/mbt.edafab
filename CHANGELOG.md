# Changelog

## 0.0.1 (2026-12-24)

- 首版: plan 命令 + EDAFAB-PLAN 门(pinplan CSV 解析/完备查/
  语义三查/期望网络推导/JSON 发射), 8 罐全绿, REGEN 零漂移,
  红脸三错全咬; HPM5361 RevA 真源首航 PASS(rows=64 sem=64/64)。
- 役 2: audit 命令落码——Protel2 逐行解析(器件块括号噪声免疫)+
  网表四查(期望网对表含 U1 脚重连查/针位网合并/自动散网残留/
  单成员网白名单); netdiff 两版对拍; scaffold 四页命名形骨架;
  金样本首航 PASS(nets=60 exp=51 extra=9 single=2 errors=0),
  27 罐全绿, 红脸五连全咬, e2e 双运行时(native+moonrun wasm)
  产物字节恒等。
