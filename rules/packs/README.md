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

## 能力面勘定(2026-12-25)

- moonowl-shacl@0.0.2: SHACL Core **28 约束件全谱**(in/maxCount/minCount/
  closed/qualifiedValueShape/class/pattern/not/and/or/xone…);SHACL-SPARQL
  自定义组件=落 false(如实账——advanced 面降级 SPARQL 证据查询形)
- shaclfeed=装配 adapter(moonttl ttlfeed 同径→@shacl.Triple;RL 蕴含闭包
  供给面)——moonowl 工作空间件,registry 化候拍
- 双词项核辨析: moonrdfs/core(BGP/存储面)≠moonowl-core/core(推理面)——
  别名须显式(@owlcore),跨核转换=adapter 唯一牵线
