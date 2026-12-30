# rules —— 规则政策面(suggest)

```
moon run rules -- <netlist.protel2> [--board boards/A/board.toml] [--packs rules/packs] [--shapes rules/net_shapes-A.ttl]
```

## 面

- **装载序**: `packs/*.ttl`(moonttl→SHACL shapes, 文件名 lex 序——
  packs/README 治理卷) → 板级 TOML 直算 → 板级 shapes(--shapes 给定
  即装载, targetNode 缺席网红) → BGP 对照面(sem) → 放置建议面(r5) →
  SPARQL 证据面(r6: sparql 引擎四查询)。
- **产物 stdout** = rules_report JSON(合规报告形); **判词 stderr** =
  `RULES-REPORT: PASS|FAIL pack_hits=N board_hits=N violations=N info=N bgp_reconnect=N`。
- **exit**: 0=报告讫(advisory 违例**不抬** exit) / 1=读红 / 2=用法违章。
- **severity**: pack=Violation 门级(默认); 板级 TOML 逐规则声明
  (violation/info)。verdict 只吃 violation 级。

## 分账律

**建议(suggest)与执行分立**——本面只出报告: 零写入、零 move/persist、
零门语义; 门面仍归 audit/netdiff(EDAFAB-* 锚)。对照面=BGP(sem)↔
SHACL(owl) 两刀同判(重连漂移双面必同咬——r3 对拍律延展)。

## 罐面判词锚

```
RULES-REPORT: PASS pack_hits=0 board_hits=2 violations=0 info=2 bgp_reconnect=0
```
