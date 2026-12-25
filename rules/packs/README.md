# rules/packs —— 共性规则扩展包(治理卷)

## 包清单

| 包 | 版本 | 规则数 | 出处 | 验证 |
|---|---|---|---|---|
| common-net-1.0.ttl | 1.0 | 3(重连/未声明网/悬空脚) | 连线役+审计面议定 | .playground/probe: golden 0 违例+重连漂移 1 咬 |

## 装载序(suggest)

1. packs/*.ttl 图合并(moonttl 解析→SHACL shapes)
2. 板级规则 TOML(placement-A.toml——直算面)
3. severity 模型: pack=Violation(门级)/板级=Violation;厂商建议包=Info(候拍)

## 收录纪律

- **换任何一块板这条规则还成立吗?**(防单板过拟合渗入共性包)
- 厂商规则=公开 DS 摘编(**转述不抄文**——IPC 条文有版权)
- 规则行带出处注释(moonbit 对位/来源卷)
- 改语义=升版本号(文件名尾)+commit 判词行明记

## 能力面勘定(2026-12-25,r6 更)

- moonowl-shacl@0.0.2: SHACL Core **28 约束件全谱**(in/maxCount/minCount/
  closed/qualifiedValueShape/class/pattern/not/and/or/xone…);SHACL-SPARQL
  自定义组件=落 false(如实账——advanced 面由 sparql 引擎独立供给,见下)
- **thy1016/sparql@0.1.3 引擎入链(r6)**:bridge store_from_trig(sem.emit_
  turtle→Store)+eval_query——**四层链全落点**(moonttl→moonrdfs→moonowl-
  shacl→sparql);证据四查询引擎实吃(前缀/FILTER !=/NOT EXISTS/聚合 COUNT
  GROUP BY);golden 读数 nets=60/reconnect=0/dangling=0/singles=2 与
  BGP+audit **三引擎对账全等**;重连漂移三刀同判(罐在案)
- **SPARQL 证据查询形(r6 落地)**:nets/reconnect(SELECT DISTINCT——对称
  绑定折叠对齐 BGP a<b)/dangling(NOT EXISTS)/singles(COUNT+GROUP BY,
  c=="1" 行过滤)——板级自定义查询=候拍
- shaclfeed=装载刀本体(load_pack_text,ttlfeed 舞步)——**双 pack 同刀
  genericity 实证**(common-net-1.0.ttl 共性包+net_shapes-A.ttl 板级包
  同刀装载);registry 化(mooncakes 独立包)=候拍(现消费面单一 rules/ 一家,
  上游 moonowl 桥装线候令)
- **targetNode 缺席节点能力实测**:缺席网焦点仍命中→minCount 红(必需网
  SHACL 形成立——net_shapes-A.ttl 五形+GHOST 红脸罐在案)
- 双词项核辨析: moonrdfs/core(BGP/存储面)≠moonowl-core/core(推理面)——
  别名须显式(@owlcore),跨核转换=adapter 唯一牵线
