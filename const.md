# edafab 常卷(宪法级常量与定谳)

版本:v0.1(立卷起,2026-12-25)
血统:建仓役+役 2(audit/netdiff/scaffold)→M0 勘定→seam 三幕评审
     (15/16/17);评审卷=.mingspace/ming_edacli.md(本地卷,2026-12-25
     自 xiaozu-hpm 迁居,幕 1~17 全卷 edafab 谱系);
     坑账卷=AGENTS.md(随役回灌);本卷=宪法级定谳,改动=改卷明记。

---

## 1. 身份四条(定谳)

1. **工具本体=门(verifier)**:plan/audit/netdiff/scaffold 四命令+
   判词链三门(EDAFAB-PLAN/AUDIT/NETDIFF)+seam 面——纯确定性纯函数,
   零 AI 零循环;同输入必同产物(REGEN≡DISK 的存在前提)。
2. **wasm=分发面非后端**:preferred_target=wasm,moonx 拉取即跑;
   native=派发缝(子进程/cmd://)。双目标产物字节恒等=e2e 判据。
3. **参赛**:嘉立创EDA AI生态热身赛(工具生态赛道)——一项目一仓,
   仓=github.com/72-j/mbt.edafab,README 话题 #嘉立创EDA AI生态热身赛。
4. **真源链单向**:数据手册 PDF→pinout CSV(机器抽取,双读数对照,
   住 chips/)→pinplan CSV(人编真源,住 boards/<板键>/)→workflow/
   (REGEN 产物,**勿手编**)。改版流向=改真源→过门→gate 全绿→
   commit。(2026-12-30 位次修正:板族收敛后真源住 boards/<板键>/,
   xiaozu-hpm=谱系前身;examples/ 发行拷贝步=空盘死链随本刀摘除,
   候拍可复立。)

## 2. 判词链宪法(役 1/2 定谳)

- **判词走 stderr**(EDAFAB-*: PASS/FAIL 单行锚,grep 形;错误清单
  EDAFAB-*-ERR 逐行),**产物走 stdout**(重定向即 REGEN 件)——两账
  不混。
- **REGEN≡DISK**:workflow/*.json 门内逐字节 cmp,漂移即红;生成物
  勿手编——手编补丁被下次再生静默吞。
- **红脸律**:每命令至少一红(人为漂移件);红脸未红=门 FAIL。
- **exit 码**:判词红=1(数据红脸);用法违章=2(缺参/未知命令)。
- **版本钉罐**:EDAFAB_VERSION(planlib/version.mbt)与 moon.mod
  version 同笔升(air 发版链坑账 6)。

## 2b. 第一性原理与对拍黄金门(2026-12-30 用户拍,m 系+chips 役定谳)

- **第一性原理**:每件真源文件问三问——①**从哪里来**(产生链倒推到
  物理事实或人的意图:netlist=EDA 网推导机对原理图几何+赋名规则的
  推导终账,无人手写,「渲染看着连了不算数,唯对账定谳」由此出;
  pinout=数据手册的机器事实;pinplan=事实之上人的引脚设计决策唯一
  编码);②**谁改它**(意图面=人过门改,事实面=机器推导只读拷贝,
  手改=破门);③**它对账谁**(意图面 vs 事实面对账闭环=本工具的
  第一性身份)。真源链每环的产生/消费/不可改三面成文——文件按
  主语归位(芯片事实姓芯片住 chips/,板决策姓板住 boards/<板键>/),
  不按役生长随机沉积。
- **对拍黄金门**:凡产线必有对照真值,凡对照必有键选与分歧账——
  ①**三读数对照**(目读路渲染视读×文本路表解析×独立第三方 SDK/
  金样本佐证,按名合流);②**金样本对拍**(跨独立链产物互锁:PDF
  直出配对 vs 家族金样本逐脚对拍;分歧先定性=语义面两表各自为真
  非错配,如实记账不静默不修饰);③**REGEN≡DISK**(生成物漂移=再生
  cmp 盘面,可再生物不入 goldens 之外);④**非回归地板**(对照率入
  锚,floor 只升不降);⑤**对账键选唯一面**(重名互覆=假红,键选错
  =假红账,唯一键=脚号→名);⑥**两账分立**(气密面=fixture 全等可
  门,真册面=勘定仪 human-run 参照,门内零外链依赖)。

## 3. 纯度边界三条(AI 缝定谳,幕 15)

1. **缝位律**:缝在门外(候选生成段),判词链内零 AI;AI 只做提案者,
   门永远是复核者——AI 候选过同一套不变量(完备查/词表查/语义三查),
   判词锚一字不改。
2. **默认零依赖律**:默认 build 零 LLM SDK 零联网(工具生态赛道
   「不强制接入大模型」原文对齐);增强面另立判词锚,产物带
   provenance(ai-assisted+逐行出处)——**隐性 AI=违章**。
3. **协议缝律**:edafab 不内置 AI,只定义缝协议(adapter 走 cmd://
   外部命令/MCP 端点型面,stdin 原文+候选→stdout 候选 JSON);
   外发确认律=真身 adapter 配置即数据出机闸,默认关兼做此闸。

## 4. seam 落位定谳(幕 16 改判+用户拍 2026-12-25)

- **seam 的家=本仓 seamgate/ 文件夹**;独立仓案作废(工具生态第 3 件
  改判=edafab 项目的 seam 面,一项目两表面对齐参赛一项目一赛道);
  拆仓候拍账挂 moonmat 律(长大才拆,拆仓日=行为对齐日)。
- **四护栏**(缺一即回独立仓):①零 import 边——主树(main/command/
  planlib/auditlib)禁 import seamgate,seamgate 亦不 import 主树,
  seam 消费门只走子进程+判词行锚;②无嵌套 moon.mod(嵌套=根构建
  静默跳过,xiaoge M1-2 坑账);③moonx 面不变——moonx 跑主件四命令,
  seam 入口=moon run seamgate(envgen_cmd 独立 executable 先例);
  ④门分家——根 driver/gate.sh 快门不动,SEAM-GATE 住 seamgate/driver/。
- **RLCR 方言纪律**:循环控制=rtgen 方言机(效应即消息 Outbox/
  DeadlineBoard 结算槽在表侧/PendingBoard 无在途即弃——迟回旧响应
  不得结算本轮/Ensemble 到场序=派发序);六态=propose→gate→review→
  human→accept/abandon;链序=提案→门(免费先筛)→独立审查→人类终审。
- **机器永不自批**:human gate 是效应目标,approve/reject 只能人侧
  回注(R-1/停手判据的机制化)。
- **回放输入全量落盘律**:AI 原文回话/审查文本/注入时间戳全进
  Trace——只录判词不录输入=复算断粮。
- **特化族先行**:数据-only 方言消费者实锤前不解释族(rtgen 消费形
  两族判据)。

## 4b. pdfx 落位定谳(2026-12-25 用户拍)

- **PDF 解析落位本仓 pdfx/ 文件夹**(独立仓案不作;seamgate 四护栏
  原样移植):①零 import 边——主树(main/command/planlib/auditlib)↔
  pdfx 双向零 import,pdfx 产物走文件拷贝律入 examples,不走包依赖;
  ②无嵌套 moon.mod(同 module 子包树);③moonx 面不变(moonx 跑主件,
  pdfx 入口=moon run pdfx);④门分家(PDFX-GATE 住 pdfx/driver/,
  根 gate.sh 快门不动)。
- **定名 pdfx**(三候选拍定):域直读全覆盖(词表/保真/MD 真源/表格
  带皆 PDF 域投影)+家族形(moonx/edafab 同款短名小写)+无撞名;
  dspeek 退役——"peek"动词已被七件套 pdf_peek.py(查看器)占用且
  语义相反(翻阅≠真源生成),其 ds 真义收编为 crosscheck 对照子命令;
  tablite 退役——覆盖面窄(词表/保真两役与 table 无涉)。
- **moon.mod 依赖面**:bobzhang/mbtpdf(同步子集——io 层 async 面绕
  行,M0 勘定卷在案)+m5 日加 moonbit-community/NyaCSV(出面)。
- **render 目读面不入仓依赖(AGPL)**:pymupdf 是 AGPL-3.0(MuPDF
  商业双授权),与本仓 Apache-2.0 单向传染(AGPL 码入 Apache 项目=
  整体转 AGPL);且 render=人工目读仪非机器链——m 系六役纯文本层
  零渲染依赖。本机用时自装(pip install pymupdf),仓内依赖清单
  不收;若将来要渲染,进程外调系统 poppler-utils 候拍(系统依赖≠
  仓依赖,严格边界归法务)。
- m 系役序六格(m0 已讫+m1~m6)住 todo.md(本地卷)。

## 5. 叶子纪律与依赖面

- **planlib/auditlib 纯件零外部 import**(测试主战场);跨包交数据走
  pub 方法面(ExpectNets::pairs 形)。
- **sem/ 叶例外**(r3 定谳,2026-12-25 用户拍):语义数据面叶——生态
  上游钉 thy1016/moonrdfs@0.0.5(store/core 主面)+thy1016/moonttl@
  0.5.0(罐面回环验);仓内上游钉 auditlib(单一解析真源,parse_protel2
  不二版);主面零 IO。planlib/auditlib 零 import 纪律不变。
- **rules/ 叶例外**(r4/r6 定谳,2026-12-25 用户拍):规则政策面叶(suggest
  CLI,moon run rules)——上游钉 moonowl-shacl@0.0.2+moonowl-core@
  0.0.8(验证面)+moonttl@0.5.0 主面(pack TTL 装载)+moonbit-community/
  toml@0.5.0(板级直算)+thy1016/sparql@0.1.3(证据查询引擎,r6 四层
  链落点)+仓内 sem/auditlib(数据面单一真源);建议与
  执行分账(advisory 报告面,违例不抬 exit;读红=1;用法违章=2)。
- **runner 唯一机制上游=thy1016/rtgen**(黄金不 fork——机制手写一次
  被引用不被发射);rtsim 回放砧台消费候拍。
- **pub struct 字段跨包不可见**——跨包读字段须 pub(all)(AuditReport/
  NetDiff 案),不改结构走 pub 方法交数据。
- **Map 迭代序不稳定**——输出序敏感面用首见序数组留列
  (uniq_names 形),REGEN 判词不吃 Map 序。

## 5b. 工具与测试纪律(自 AGENTS.md 抽离,2026-12-25 用户令)

- **moon info && moon fmt 最后一步**;核 .mbti diff 是否本轮接口变更;
  pkg.generated.mbti 不入仓(沿役 1 形,registry 打包面自动带)。
- **双目标**:moon check --no-mbti --target native + --target wasm;
  supported_targets="native+wasm" 双钉在 command 包。
- **wasm 主件路径钉死** `_build/wasm/debug/build/edafab.wasm`+缺席
  显形报错——find 通配咬 test 件(edafab.internal_test.wasm,空 main
  stdout 零字节 exit 0)=静默假上膛(e2e 首航案,AGENTS 坑账原案)。
- **moonrun 传参**:moonrun <wasm> -- args,exit 码直通——e2e 对拍
  成立的前提。
- **async 分发面**:moonrun 宿主 async 栈与 native 同 API
  (moonbitlang/async import 保留在 moon.mod);文件读走
  moonbitlang/x/fs 同步 read_file_to_string(全链去 async 是役 1
  resolve 定案,勿回改)。
- **测试纪律**:wbtest 白盒同包可见私件(auditlib 罐全白盒形);
  assert_eq/assert_true 非 Rust 宏形;assert_eq 数组形可用(Array
  Eq/Show 内建);罐不跨包共享 helper,本地重定义(has_sub/has_prefix
  形)。

## 6. 工作流纪律

- **commit 家法**:【范围】行+判词行锚;**每役毕 commit(不攒批),
  推送候令**——不随役自动 push,用户明示「推送」才推(攒批形:多役
  一推);PAT 脱敏三验=输出零 token/.git/config 无残留/远端 ref 对账。
- **每役毕**:todo 回灌+**语法坑账回灌 AGENTS.md**(语义语法面专卷
  ——语言/编译器/域解析坑; 2026-12-25 用户拍:每役结束即灌,不攒到
  大收官)+工作记/域勘定住 ctx.md(本地卷)。
- **抽卡律**（2026-12-25 用户拍；同日修正——抽卡=只看不回灌）：
  .workspace/CL-INDEX.md=卡架总览（触发表：拍板词→卡）；用户喊拍板
  词（动工/验收…）或抽卡=**Read 对应卡**——只看不回灌（不生成文件/
  不落卡面/不回灌 todo），应答必须**引证据行**（判词锚行/REGEN cmp
  行/罐计数行），禁「done」；卡是律文与门的衍生视图（丢失可重生），
  **只留类型卡**（CL-SOW 开工卡/CL-ACC 验收卡，无模板无实例卡）；
  签署三角色=立卡 agent/复核 gate（判词行即签）/终拍用户（收）。
- **在途件不代改**:git status 未跟踪/mtime 落会话窗口内/内容半截
  ——不代改不提交,只报告现象指认坐标。
  本地卷不入仓。
- **役序编排纪律**(2026-12-30 用户令,a 系编排定谳;实证背书=m/p/s/r/
  e/a 六族):
  1. **代号律**:一役族一代号=单字母系名+助记首字母(m=pdfx[md]/p=
     schplace[placement]/s=seamgate/r=rules/e=iexgate[e2e]/a=adapter
     [api 封装]);登记处=本条+todo 役序节,新系先查册,启用不复用,冲突
     取第二义。
  2. **步序律**:步号从 0 起(勘定/前置步=m0/p0/a0 先例——零勘定不开
     工);步号连续不跳(跳号=插入勘定步的信号);每步=【内容+罐面/判
     据+前置】三件套,无判据步=空转步禁。
  3. **前置显形律**:步间依赖写「前置=」(a5 前置=p5e 步 1 先例);跨
     系前置=明账,不改序不抢跑。
  4. **收官步律**:每系末步=门+藏(GATE 节并门面/AGENTS 坑账回灌/todo
     藏四面/茗篇回灌候明示令——p7 藏四面先例)。
  5. **编排落点律**:役序住 todo.md 役序节(本地卷,步是账不是宪法);
     本条只记纪律不记具体步;编排改动=todo 同笔。
  6. **成熟度门**(可选):步可标成熟度(proven/半熟/不熟——a 系时机表
     先例);不熟步=候定注显形,不黑盒预写(M30 读源律)。

## 7. 茗篇收录纪律(对齐 moonanthos §6b,2026-12-25 用户拍)

- **口头卷/役默认零落盘**——「说明役」「输出文字」「口头卷」及同族
  令词(评审/盘点/小憩/说明/勘定汇报…)=纯对话输出文字,**不落卷
  不落盘**(2026-12-30 用户拍:令词枚举入律——口头令=看/说,落盘令
  =写,两族令词分立防误读);只有用户明示落盘触发词(「回灌茗篇」
  「落茗篇」「落卷+目标」「回灌+目标」或同义令词)才升茗篇
  (本仓 .mingspace/,本地卷)。
- 评审役产出的口头态也零落盘,回灌令才入——两律合读:
  评审产出**默认口头**,落盘=明示触发。
- 本仓宪法=本文件(const.md)+坑账(AGENTS.md);茗篇=跨役方法论卷,
  非本仓资产。

## 8. 发版面(候令孵化,2026-12-24 用户拍)

- **moonx 发版不着急再孵化**——moon publish --dry-run 需 registry
  登录;moon package --list 预检 36 件干净+repository 字段已补;
  真发候用户明令。
- **升版走抽卡**——moon.mod bump+发版链不自主升版;改动版本语义
  走 git commit(判词链转移)。
