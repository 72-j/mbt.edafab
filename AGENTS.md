# edafab AGENTS.md

MoonBit 工程：EDA 计划编译器与审计器（plan/audit/netdiff/scaffold 四命令
+ EDAFAB 判词链三门）。参赛：嘉立创EDA AI生态热身赛（工具生态赛道）。
**本文=语义语法坑账专卷**——专落 MoonBit 语言/编译器/域解析语义面
的坑账，随役回灌。卷面分工：**纪律面住 `const.md`**（工具/测试/
工作流/发版）；特性/契约面住 `spec.md`；茗篇方法论住 `.mingspace/`
（本地卷）。动工前三卷先读。

## Pitfalls（语义语法面，编译器逐处自供）

1. **`pub` struct 字段跨包不可见**——跨包要读字段须 `pub(all)`（役 2
   AuditReport/NetDiff 案）；不改结构就走 pub 方法交数据（pairs 形）。
2. **moonc 新版 fmt 规范化**——`Int`→`Int32` 类型名自动归一（v1.0.0-rc3
   起，行为零变化）；提交前核 diff 知其来源即可，不必抗拒。
3. **Protel2 块界=唯独占 `( / )` 行**——DESCRIPTION 文本内嵌括号
   （`60dB@(120Hz)` 形）不咬；`( 网名` 同行形也收；成员令牌=成员行首
   空格前令牌，尾随列（器件型号/电气类型）不收。
4. **针位网排针端剥零**——网名 `J2-04` ↔ 网表成员 `J2-4`（裸针号）；
   `header_token` 形（连线役实测）。
5. **单成员网白名单**——WAKEUP/DCDC_LP/VREFL/VREFH/DCDC_GND/DCDC_IN/
   VDD_OTPCAP/VDD_PMCCAP（CSV 单端是设计形，外围件在原理图侧承载）；
   白名单外单成员=audit 红。
6. **Map 迭代序不稳定**——输出序敏感面（REGEN 判词/JSON）用首见序
   数组留列（`uniq_names` 形），不吃 Map 迭代序。
7. **JSON 产物发射**——手拼保守形；错误消息内嵌外来网名走
   `json_escape`（audit_emit 形）；plan 面词表自控故未设刀。
8. **MoonBit 语言面**（本仓首航实录，xiaoge 宪法同款）：`!` 非 `not`；
   `assert` 保留字；`String[i]` 产 UInt16；切片 `str[a:b]` 是
   StringView 须 `.to_owned()`；`try?` 已移除；Map 写 `m[k]=v`；
   `#derive(Debug)` 紧贴 struct；`assert_eq`/`assert_true` 非 Rust 宏形。
9. **moonrun argv 形**——`@env.args()` 返回 `[wasm路径, 参数…]`，
   argv[0]=产物路径非用户参：入口剥首参交分派（主树薄启动器同款，
   schplace main 案）。
10. **跨包 struct 字面量推断不达**——`pub(all)` struct 跨包用字面量
    构造，推断不达即 [4033] "no record definition"：显式注型
    `let ops : Array[@machine.MoveOp] = [...]` 正形（stub 罐案）。
11. **mut 字段律**——重绑字段须 `mut`（[4087] record field is
    immutable）；只 push 不重绑的 Array 字段**勿 mut**（[0015]
    unused_mut 反向咬——RunState `mut state/idx`+`lines` 无 mut 形）。
12. **方法 vs fn 字段调用形**——方法（`pub fn T::m`）直调
    `port.run_move(...)`；fn 字段才括号形 `(port.f)(...)`——括号形
    咬方法=「has no field run_move」（runner 首航案）。
13. **跨包枚举构造子须限定**——`@typed.StateLoaded(0)` 形；裸名
    unbound（replay 罐案）；regex 全局加前缀会**误伤字符串面**
    （断言 needle 被加前缀=假红）——改面用扫描式断言。
14. **Result 无 unwrap_error**——Err 面拆用 match 形
    `match r { Err(msg) => ..., Ok(_) => ... }`；黑盒罐依赖走
    moon.pkg `for "test"` 块+包名限定（test_unqualified_package
    警告=漏限定）。
15. **`member` 也是保留字**——形参/变量避用（[0035] reserved_keyword，
    sem 役 component_of_member 案，改 `pin`）；保留字族再扩员：
    is/impl/derive/priv/method/type/local/module/guard + member。
16. **String::compare 长度优先非纯字典序**——`compare("ab","b")=1`、
    `compare("U1-6","U1-13")=-1`（cwdprobe 六探，2026-12-25）：等长
    才逐位比。Array::sort() 随之——输出序敏感面（判词/REGEN）不吃
    工具链比较器，自持 lex_cmp（码位逐位+短串先尽）定形（sem 出口）。
17. **moon test CWD=module root**——@fs 相对径按模块根解析非包目录
    （/tmp/cwdprobe 实勘 root-read=ROOTFILE 决证）；罐读 boards/A/
    直写 `"boards/A/…"` 形。
18. **registry 包布局两形，import 照抄已证形勿推演**——moonttl/
    moonowl 系缓存树带 src/（thy1016/moonttl/src/gen_trig）而
    import 写 `"thy1016/moonttl/gen_trig"`（probe 全绿实证）；
    moonrdfs 系又是平铺（store/core 顶层）。struct 字面量跟 probe
    形一律 `@Type::` 限定（`@core.Bgp::{ patterns: … }`——单字段
    [0022] 歧义预防）。
19. **[0024] executable 包黑盒罐弃用**——main package 目录取
    `_test.mbt` 即 [0024] 警告（未来版停生成）；正形=罐白盒化——
    **主面 import 白盒直用**（fs 无需 for-test 授亲；与坑账
    「wbtest 无 for test 授亲」分账：那条管仅 test 授亲面）。
20. **unused_error_type**——就地转 Result 的 fn 签名残留 `raise`
    →「The error type of this function is never used」警告；去
    raise 即净。
21. **x/fs IOError 无 to_string**——catch 绑定 `e : IOError` 直接
    `e.to_string()` 即 [4015] no method；正形=command 同款弃绑定
    （`_err => 自带上下文消息`）；IOError 变体自带 payload
    （`IOError(String)`）可 match 拆。
22. **TOML root 恒为表**——moonbit-community/toml parse 出根必是
    table，「root 非表」分支不可达；装载红脸用坏语法（parse 红）。
23. **TOML 裸键数字开头咬**——toml@0.5.0 拒 `01-power = …`（parse
    红 "Expected '='"——裸键数字起头不吞）；正形=键加引号
    `"01-power" = …`。
24. **浮点小数组装 off-by-one**——手拼 double 的 frac 权重起点是
    0.1 非 1.0（"0.1uF" 曾算成 1.0uF，罐咬实钉）；int/frac 单循环
    组装正形：遇 `.` 置 div=0.1，每 digit `acc+=d*div; div*=0.1`。
25. **typealias 不存在**——MoonBit 无类型别名关键字（`type` 是
    newtype 包装非别名，[3002] "unexpected token"）；fn 型内联形
    正解：`((Map[String, String]) -> Bool)?`。
26. **SELECT 未 DISTINCT 对称绑定双计**——自连接+FILTER != 的
    SPARQL，投影行数=绑定数（n1/n2 交换两行，投影同 pin 不去重）
    ——对账面（BGP 折叠 a<b）必差一倍；查询形与折叠语义对齐=
    `SELECT DISTINCT`。

## EDA Source API 语义面坑账（p5b 真打+事故实录，2026-12-25）

27. **dmt_/sch_/canvas 三族解包分账**——`dmt_*` 返裸值（`.uuid` 直取）；
    `sch_Source*` 返信封 `{ok,value}`；canvas 面返**活把手**（带
    `getState_*/setState_*` 原型）。混用即 `reading 'ok' of undefined`。
28. **invoke 代码=异步函数体**——定义壳不执行（1ms 空转 value:null 案）；
    大码走 `--code-file`（Windows 盘径 `D:/…` 形）；WSL 调 exe 先
    `cd /mnt/d` 免 UNC cwd 咬。
29. **Source 字面写实**——update 不带线不联动（move 后四脚全脱网实锤）；
    wire 段横平竖直（斜线=WIRE_GEOMETRY_INVALID）；跨页 update=
    PRIMITIVE_NOT_FOUND（identity pageName=现页语义）。
30. **addNetFlag type=camelCase**——'Ground'/'Power'/'AnalogGround'/
    'ProtectGround'；枚举名 'GROUND' 全拒（"不支持的网络符号类型"）。
    removeNetFlag 按 primitiveId；**拔旗标前必查共锚引用面**（一旗
    多线共锚时拔锚塌全网——p5b 短接事故主根因）。
31. **canvas 写面弃用**——modify 返把手须 setState_*/done 两拍，done
    改动拒+剥 net 字段；canvas 读亦须 Source/netlist 对账后才可信
    （页视图切换瞬间 part/netflag 计数假象）。
32. **netlist 门读数**——`getNetlist('Protel2')` 裸串直出；双 barrier
    （persist+docsConsistent）+1.5s 稳窗后读；**写面操作一律先副本
    预演再上真身**（本次事故最大流程缺口）。

## EDA 放置执行面坑账（gen v0+p5d power 页实弹，2026-12-25/26）

33. **页坐标 y 向上+说明栏右下**——EasyEDA Pro 页原点左下、y 向上
    （API 入/出参同向，Source 内部自换算，调用方不翻）；图框
    1160×820（10mil），说明栏在**右下** x∈[460,1160] y∈[5,185]（真
    渲染 PNG+盘面 TABLE 双证；「右上」猜测形作废）；栅格行序自上而
    下=y 递减。
34. **渲染模型三律**（PNG 像素量测实证，.workspace/tools/png_map.py）
    ——①线 NET 标签画在**首段中点**向右延展 6/字（竖线旋 90°）
    ②电源旗 Name **居中**于锚、在符号外侧 12..19 带、半宽 3/字；地
    族旗不显名（符号半宽 10、深 19）③属性文字（Designator/Value）
    自锚**左对齐**向右延展。外延/碰撞模型建错任一条=重叠红假绿
    （v3.1「自锚向右 6/字」把线标签当旗名案）；目读坐标必须量测不
    眼估（眼估 15px 偏差险误判居中/左对齐）。
35. **引线不写 net**——旗引脚落导线端点即赋名 WIRE 组（Source 文档
    明文），`sch_SourcePrimitiveWire.add` 不传 net=无线标签且网表
    不变（NETDIFF changed=0，32 件实证）；带 net 的短引线在旗旁=双
    标+压脚名/脚号/邻标。`sch_SourcePrimitiveAttribute.updateNetLabel`
    只管独立 NETLABEL 图元，挪不动线的 NET 属性（无可见性开关）。
36. **API 真源=d.ts**——`Object.keys(eda.sch_*)` 返空（代理对象不可
    枚举）；方法面 grep `resources/app/assets/pro-api/<ver>/api-types.d.ts`，
    禁凭名推演（`sch_SourcePin.getPinWire` 不存在案）；canvas
    `sch_PrimitiveAttribute.getAll()` 不含线的 NET 属性（线标签坐标读
    盘面 .esch2 ATTR 或 PNG）。
37. **PNG 导出与帧哈**——`sch_ManufactureData.getPngFile` 多页回 ZIP
    （base64 过 JSON；无 unzip 用 zipfile），resolution 参数对多页不
    生效（实 1255×866；px≈u+10、py=835−v，1px=1 单位）；解码
    `ffmpeg -f rawvideo -pix_fmt rgb24 -` 入 Python 扫像素；「只动了
    本页」判据=余页 `ffmpeg -f hash -hash md5` 前后 SAME。
38. **执行安全形制**（place-page 泵）——页锁验环（`@Page Name`+canvas
    件数）→位号对账（from 位不符即跳）→脚数==旗数→失败即停；旧行/
    新行错开（新脚点不落未挪件旧脚点）；旧旗按 ID 拔且先
    removePinWires；同位重排安全（from==to）；每批 netdiff 门+双
    barrier 稳窗；文件级快照 create/verify/restore（SHA-256 manifest，
    **空清单即红**——排除集按相对径判，绝对径含 `snapshots` 子串曾
    致 files=0 真空通过）。
39. **幻网病根件**——网表解析器 `(` 不开块→幻网「PROTEL NETLIST
    2.0」吞 GND 全员 24 脚、net 全写错（v23-batches.json）；旗网真源
    =金样本**脚级**对账（布点报告 pin_nets ↔ 盘面旗网逐脚），件级
    nets 表挡不住脚级错写。
40. **shell 小坑**——zsh 裸 `======` 触发等号展开（加引号）；
    `rm dir/*` 空目录 glob 无匹配=zsh 报错中止（`rm -rf dir &&
    mkdir` 或 find）；grep .esch2 用紧凑形 `"type":"WIRE"`（拿自己
    打印的带空格形当模式=读零）；否定性读数先 `grep -a`+模式自证。
41. **共位引脚律**（SW1-1/SW2-2 同坐 (630,140) 案回灌，gen v0 役
    实录 2026-12-25）——两件引脚同坐一点=同点异网物理不可达，实为
    短接面（7 网短接并 3V3，netdiff 门抓到）。防复发双刀：①放置面
    邻接件**拉距解耦**（SW1/SW2 拉距 120 案；计划面=视觉 bbox 相交
    红+旗自撞红挡）②邻接件旗标偏置方向必须**背离共位点**——改旗/
    挪旗前先审计 flag 偏置方向共位面。渲染上「看着连了」不算数，
    唯网表对账定谳。
42. **死端旗级联判**（gen v0 役判据升级回灌）——旗锚有线≠活（只证
    「线到旗」，不证「线到脚」）：旗存活=锚线另一端触**全件脚位集**
    （级联判）；死端**线+旗同拔**（只拔旗留死线=残网假绿）——
    01-power 一次拔 19 死端旗、netdiff PASS 守住。p5d 形制化：计划面
    flag-per-pin 构造性消除（每脚恰一线，线两端=脚端/旗锚全由计划
    面算，执行面零几何推断）；终验面查孤儿旗/孤儿线/每脚恰一线
    （pp_verify.py）。

20. **mbtpdf 面 pdfx m1 役坑账七笔**(2026-12-30, 编译器/运行时逐处自供):
    ① **mbtpdf TransformMatrix decompose/recompose=语义元组**(sx,sy,rot,
    skew,e,f)非原始 (a,b,c,d,e,f)——recompose(1,0,0,1,tx,ty) 把 sy=0
    喂成退化矩阵(全零 a..d), 咬出坐标怪数; 原始六元用命名构造器
    `TransformMatrix(a=..,b=..,..)`(调用点标签形= `=` 非 `:`)。
    ② **mbtpdf compose(a,b)=a∘b**(b 先 a 后)——恰好配 PDF **行向量
    约定**(cm: 点先过 cm 再过旧 CTM)。写反=页级单 cm 不可见、cm 嵌
    cm(Do-cm 嵌页框 cm)才咬出——**罐用平移链测不出序错, 必须有缩放
    +平移复合罐**(fixture 已钉)。Tm 直置/Tm 发射原点/Do 入口
    ctm.compose(mat) 三处序各按语义单点核。
    ③ **text/pdftext 当前 moonc 编不过**([4139] StringBuilder 裸值,
    write.mbt——发射器路径, 抽取面不沾)——pdfx 自实现 ToUnicode 解析
    (bfchar/bfrange 两形)+内嵌 TTF cmap format4 反查(/FontFile2,
    子集字体常剥 cmap=空映射走乱码不炸档); CFF(FontFile3)=显形候拍。
    ④ **PdfObject::Stream 上 lookup_immediate 可用**(Form /Resources+
    /Matrix 直查)——Form XObject 下钻=walk 递归(自带资源+Matrix,
    字体面缓存键=深度:名防页面/表单同名异体); **不下钻=标签全漏**
    (pypdf 会下钻——对照面差池先查这个)。
    ⑤ **@fs.read_file_to_bytes 返 Bytes 非 Array[Byte]**——逐 Byte push
    转换(字节=字符 Latin-1 前提下); PdfString 串片 1 char/byte 直用。
    ⑥ **Char 比较单引号 + Char→串=插值 "\{c}"**(String::from_chars
    本版不存在); Map.size 弃用用 length; Array.remove 返被删值不可
    裸置(let _ =); match 臂 let+语句裹 {}(家法第 1 形再现)。
    ⑦ **无 ToUnicode 的 Identity-H=双方各自乱码**(pypdf/pymupdf 亦
    乱——不对照乱码段); CID=Unicode 直书不是通则, 别赌。

21. **m2 保真门役坑账五笔**(2026-12-30, 编译器逐处自供):
    ① **`ref` 也是保留字**(参数名咬 [0035] reserved_keyword)——保留字
    族再扩员: ...ref。改 refidx 类名避。
    ② **moon.pkg 别名语法=`"path" @alias` 非 `as @alias`**(rules 包
    `@owlcore` 同款照抄即活, 凭 Rust/ES 习惯写 as 即 [3002])。
    ③ **String::split 返 Iter[StringView] 非 Array**——链上 `.collect()`
    后才能 `[i]` 索引(paramgen 三小坑「split 产 StringView」的 Iter 面
    扩形); `String::char_at`/`char_code` 本版不存在——首字符取法=
    for-in 首项+break。
    ④ **单字段元组字面量歧义再现**——`[{ x, y }]` 被读 struct 形咬
    [4014]「tuple type not a struct」, 正形=`[(x, y)]`(同 [0022] 族:
    值形态全形消歧)。
    ⑤ **计数器漏写=unused_mut 咬**——重构时 hits 只声明不累计,
    [0015] 当场咬; 计数器写入点与声明点同笔自查。
    m2 判词: 门=fixture 气密面(词文本集全等, wbtest 100% 绿)+真册
    勘定仪(ref-pymupdf-chars.csv 字符 origin 参照+--ref/--floor 非回
    归地板)——原 todo「match=100%」隐含解码齐平(DS 的 CFF/CJK 面
    双方各自乱码不可比), 100% 改锚在**可解码面**随解码役上调地板
    (让位留痕, 依据 AGENTS 坑账 ⑦)。

22. **m3 MD 方言役坑账三笔**(2026-12-30, 编译器逐处自供):
    ① **fn 字面量块体=`=>` 非 `->`**——`(x) -> { 语句 }` 写成箭头
    即 [3002] 下游错位报错(报在后面某 let 行, 不在箭头行); 语句闭包
    正形=`(x) => { }` 或提顶层 fn(本役 keys_of 提顶正解)。
    ② **字符串插值 `{{` 连写**——字面 `{` 紧跟 `\{` 起插值=词法咬
    (unbalanced `{`); 插值后紧跟 `)` 合法(`"\{r.x})"` 无害), 别预转义。
    ③ **fmt 归一 Int→Int32 咬 python 补丁锚**(家法待机屏闸役账再
    证)——补丁 old_string 以 fmt 前实形为准: 动刀前 grep 现形, 不凭
    记忆; 多段补丁=先全断言后一次写盘(半途 abort=段丢失假绿)。

23. **m4 表格带解析役坑账四笔**(2026-12-30, 编译器/实弹逐处自供):
    ① **TJ kern 语义=pen advance 位移**(tx=-kern/1000×size, 行向量
    链顺)——**发射时序=先发旧位再进位**(kern 前的片在旧位; 序反=
    两片同位假合体); 片界阈 |kern|>=250(0.25em; 词内微调 73«250,
    格界 47396»250 实证); 片位=origin+累计位移×TRM x 轴向(旋转链
    天然随轴)。Word 系 producer 以 kern 代 advance(正=右), 与规范
    符号向实测校正。
    ② **range 算术要括号**——`1..<n-1` 解析咬(< 优先级), 正形
    `1..<(n-1)`; Int 无 iter 的报错面在 range 后半。
    ③ **GFM 头行=方言契约面**——m3 初判无真表头(首带=数据行发头
    位), m4 解析须头行照过列语义(跳过=静默丢行 25%); 方言卷明账
    (MD-DIALECT「头行=数据行」)后解析面才可编程。
    ④ **对账字典键选唯一面**——名字→脚号在重名器件(VSS×12)下互
    覆假红; 对账键选唯一面(脚号→名), 键选错=假红账。

24. **m5 CSV 出面役坑账四笔**(2026-12-30, 编译器/实弹逐处自供):
    ① **闭包内 `return` 逃逸到外函数**——MoonBit fn 字面量无自
    return, `return x` 在闭包里=外层函数返回([4014] String?/String
    错位报); 闭包早退用 match/if 表达式形或提顶层 fn。
    ② **fmt 删冗余别名**——`"pkg" @alias` 当 alias=包 basename 时被
    fmt 归一掉(@sys 即 sys), 补丁锚随失效——动刀前 grep 现形律再证。
    ③ **多段补丁原子律再证**——段 1 abort=段 2 未落(假绿编译过旧
    面): 先全断言后统一写盘, 或逐段立验证行。
    ④ **长名旋转标签笔原点距超窗**(VDD_PMCCAP 11 字竖排 origin 距
    号 95)——配对窗按最长名放宽(110); 页定位判据=互异脚数相等
    (嵌套包含面 48⊂64⊂100 下「含参照脚」必三页歧义)。
    m5 判词: PINOUT-MBT: PASS pages=72 pins=212 conflicts=0 +
    PINOUT-CROSS: page=16 rows=64 pinname=62/64 type=62/64——分歧 2
    行=56/57 合并脚名(PA25/USB_DM 图 3 合名 vs PINMUX 表 1 纯名
    PA25——DS 内部两表各自为真, 非错配; 配对位全对)——如实记账,
    归一规则候拍(NyaCSV 出面/parse_string 读参照双面已用)。

25. **m6 PDFX-GATE 役坑账三笔**(2026-12-30, 实弹逐处自供):
    ① **main 错误路径必抬 exit**——eprintln 判词后裸 return=exit 0,
    红脸(截断流)以 rc=0「成功」闯门; 判词链宪法 exit 码账(读红=1/
    用法违章=2)逐出口落实——门红脸用 rc 判, 不用判词串判。
    ② **fixture=程序化合成+仓内文件双形**——wbtest 内联 builder(罐
    面)+driver/make_fixture.py 落盘 workflow/fixture.pdf(REGEN≡DISK
    面), 同一四页语义两处实现; REGEN 三件差分(words.json/ds.md/
    pinout.csv)吃仓内 fixture=气密可门。
    ③ **补丁锚 fmt 漂移连环**——fmt 折行/别名归一/Int32 归一三效应
    叠加, 同一 old_string 三次失配; 定谳动作=动刀前 sed 现形, 不凭
    上一次读的面; 残句插入(eprintln 拼进新行)自查=写后 grep。

26. **a 系封装役坑账八笔**(a1~a4 欠账+a5 新坑, 2026-12-30~2027-01-02,
    编译器逐处自供; a1-a4 随役漏灌本役补):
    ① **裸 "json" import 名不在册**([E4192])——全径
    "moonbitlang/core/json" 正形(asrvosk 同款先例; Json 本体=builtin
    型, `@json.Json` 反而 undefined)。
    ② **enum 标名载荷解析错 [3002]**——`Ok(env : Json)` 报 "expected
    upper case identifier for type name"; 位形载荷 `OkEnv(Json)`/
    `FailEnv(Json)` 正形——顺带修 Result 双 Ok 混名(`Ok(Ok(_))`
    Constr Type Mismatch+级联 Object unbound 全是它)。
    ③ **trait 方法调用无隐式提升 [4015]**——`comp.call_path()`
    unbound; qualified 静态分派 `SourceClass::call_path(comp)` 正形
    (moongard 可见性律同源; a4 classes_wbtest 开放集实证)。
    ④ **method 保留字 [0035]**——API 方法名撞 `method` 即红; 避名
    api_method(M-RS3 惯犯再咬, 保留字族汇总再扩)。
    ⑤ **priv struct 漏标 [0004] missing_priv**——包内协作者 struct
    (SizesAcc 累积器)默认 pub 面暴露; `priv struct` 正形。
    ⑥ **unused self**——常量 impl 方法×6 全 `_self` 避名。
    ⑦ **区间歧义括号**——`(at+1)..<m` 括号消歧; Array[String] 元素
    已是 String(push 后无 to_owned)。
    ⑧ **顶层 fn 无 priv 形 [3005]** "No 'private' visibility for
    function"——不写 pub 即包内私有; priv 仅 struct/field(a5 役
    head_for_evidence 案; 与坑账 10/11 同族的可见性面)。
    附: **fmt Int→Int32 归一**——手写 `Int` 参数 fmt 后显 `Int32`,
    Edit 锚以 fmt 后面为准(动刀前 sed 现形, 坑账 25③ 同族)。

27. **a6 A-GATE 役坑账三笔**(2027-01-02, 编译器/实弹逐处自供):
    ① **String::char_at 杜撰咬**——core String 无此方法([4015]
    has no method, 测试件三手病① 重犯——写前 grep mbti 纪律再
    咬); 空白剥头正形=`s[i] == 32`(String[i] 产 UInt16, 坑账 8
    同族码点比较)。
    ② **moon 包过滤参数咬逻辑 PWD**——sh 经 ".." 出来的逻辑 cwd
    (driver/../.. 形)喂 moon check <包径> 时 canonicalize 失败
    ("Failed to canonicalize input filter directory", exit 255
    静默); 根门免咬=全仓跑无 filter 参数。正形=门脚本
    `ROOT=$(cd "$(dirname "$0")/../../.." && pwd -P)` 物理化再
    cd——PWD 逻辑形不归一, filter 相对径解析面只认物理径。
    ③ **门 cd 层数照抄邻行手滑**——子系门照根门一层 ".." 形手
    滑少一层(三层深住 driver/ 要 "../../.."), pwd -P 忠实回显
    假根(/adapter)把嫌疑引向 PWD 面绕了一圈; 正形=cd 逐层数不
    照抄, bash -x trace 里 `ROOT=` 赋值行就是真相坐标。
    附: 版本段抽取三罐咬出两病(截段丢第三段/无空格行绕过 token
    截取)——正形=连续 [0-9.] 段扫描, 罐=截段行为的判据仪非装饰。

28. **d2 devices-ingest 役坑账三笔**(2027-01-02, 编译器/实弹逐处自供):
    ① **page 吞坐标列刀**——live CSV 四列形 designator,page,x,y 单逗
    号切把 x,y 带进 page(page="01-power,440,440" 首航显形); 正形=
    page 取第二列(第二逗号截)。**罐盲区实录**: pagemap 罐只断
    missing=0 守恒没断 page 值形=罐咬不出——罐=截段行为的判据仪
    非装饰, 断言面要覆盖值形非只覆盖守恒(坑账 25② fixture 面
    同族的「罐绿≠形对」)。
    ② **split 产 Iter[StringView] 无 op_get**——`s.split("\n")[i]`
    索引即 [4015](paramgen 坑③扩形: 黑盒罐内 split 迭代器不支持
    索引); 正形=for-in 逐段+first 旗跳 header(同包幸存者刀=
    protel2_parse 的 split_lines 是包内私有, 黑盒罐不可见)。
    ③ **黑盒罐被测包调用须 @包名. 前缀**——[0025]
    test_unqualified_package(deny-warn 面红); sem_test/plan_test
    先例 @plan. 前缀同款——被测包在黑盒罐=外部包形, 非同包裸名。

29. **wish --status 役坑账两笔**(2027-01-02, 编译器/罐实弹自供):
    ① **包内小刀幸存者先 grep 名册**——自造 w_trim_both 报 [4021]
    unbound(wishlib 真名=w_trim); W-N 词形判据(w_is_wid)/拆列
    (w_split_row)包内现成——重扫判据与解析层同词表=一致性由同
    刀保证(先找幸存者律的包内版: 写前 `grep -n "^fn " <包>`)。
    ② **白盒罐内联样本须过解析 Err 面**——两列表行喂 parse_wish
    必红(「愿望行非六列, 得 2」——罐验的是被测面不是喂料形);
    跨层罐(解析层+发射层)的样本=解析层合同全形(六列)。

30. **t2 生命卷编辑器役坑账五笔**(2027-01-02, 编译器/罐/门逐处自供):
    ① **native 包在 wasm 根仓的 plan 面**——包钉 supported_targets=
    "native" 后 `moon check <包>`(默认 wasm)硬报 "does not support
    target backend"; 全仓 moon test=静默 skip(M1-2 特性——此处=
    期望行为)——**native 包日常 check/test 全走 --target native
    显式**(T-GATE 门面正形); moonx wasm 主件零撕裂实钉。
    ② **黑盒 exe driver 对 rabbita cell 链 PanicError**——键击罐
    走黑盒 _test.mbt=exe 静默 exit 1(Active test at executable
    exit); 库方键击罐先例全白盒形(init_cli_wbtest/探针 wbtest)——
    **cell 链罐正形=白盒**(黑盒 exe driver 无此链先例); 纯函数链
    (precheck/写盘)黑盒照绿。
    ③ **覆盖写日志骗读**——罐插桩 /tmp 日志每 write 覆盖(x/fs
    write_string_to_file 无 append 参——[4038] 实钉)——逐段日志
    只留最后成功写, 崩点判断被"日志缺"骗; 正形=每段换文件名或
    read-改-写; 惯用=分段文件名 probe-T1.log/probe-T2.log。
    ④ **exe 静默 exit 1=数组越界族**——field_labels[n+1] 在分支
    构造前求值(n=4 时越界——构造移进分支); text("") 空串渲染
    崩(rabbita render 面——空格占位正形); 两凶皆"Active test at
    executable exit"静默形——**罐 exe 崩=无 traceback, 逐段二分
    是唯一刀**(段段写盘留痕)。
    ⑤ **executable 包黑盒罐面将废**——官方告警 "Main packages
    will stop generating blackbox tests"(moon test 实报)——黑盒
    罐迁白盒(同包 wbtest); 白盒罐吃主面 import(AGENTS 钉面——
    for "test" 授亲只黑盒)。
    附: **T-GATE cd 层数镜像坑**——A-GATE 少一层/T-GATE 多一层
    (dirname=tui/driver 上两层即仓根)——pwd -P 忠实回显假根
    (/home/thy), cd 逐层数不照抄邻行(坑账 27③ 再证)。

31. **t3 实时共编辑终端役坑账六笔**(2027-01-02, 编译器/罐/门逐处自供):
    ① **enum 变体标名载荷惯犯三咬**——OralBlock(phase_cjk : String,
    …) 标名形 [3002] "Expected upper case identifier"——位形
    OralBlock(String, Int32, String) 正形(坑账 26② 三咬同族——
    enum 载荷**永远位形**)。
    ② **python 锚对 fmt 后文件失配连环**——折行/单行 using 块/
    Int→Int32 归一三效应叠加, 五次 replace 不中(Browse 臂重排
    空转三罐红)——**定谳动作升级: python 前必 `sed -n` 现形锚**,
    双 Define 叠加(ViewMode 双块)=重复插入病——replace 后 grep
    计数自验。
    ③ **cell×深链罐崩 vs 纯 update 链罐绿**——cell+step×11 崩/
    update 直调×11 绿(键击罐)——**Elm 罐正形=状态机直调**
    (tui_update 直调循环), 渲染面归烟测(T-GATE 快照)——cell 全链
    罐=run_headless 候勘(rabbita 面 Tier-2)。
    ④ **match 臂内联多臂逗号咬**——`match x { A => true, _ => false }`
    [3002]/[4108]——臂分隔=换行(非逗号)——内联多臂=拆局部
    let。
    ⑤ **x/fs write_string_to_file 无 append 参**——[4038] 实钉
    (append~ label 不存在)——覆盖写=日志插桩骗读根源(坑账 30③
    根因 API 面)。
    ⑥ **cat > 覆盖罐文件事故**——重落罐文件时 `cat >` 把 t2 四罐
    覆盖(幸 git HEAD 保全, checkout 恢复)——**罐文件操作纪律=
    追加用 >> 或先 cat 现形; 覆盖写=先 git diff 对账**。
    附: **Browse 帧超高底截**——vstack 内容行数>Frame 高=底行静默
    截(无警告)——烟测锚=底部行(composer/status_line)——帧高预算
    =固定头行+表域+底行逐项数。

32. **t4 立卷面役坑账三笔**(2027-01-02, 门/实弹自供):
    ① **x/fs is_file 对缺径 raise(非 false)**——径不存在=IOError
    raise(语义=查询面异常非查询结果)——**存在性判定一律 catch 归
    false**(立卷前哨/目录扫两处同笔); create_dir 已存在同 raise。
    ② **native argv 面**——@env.args() 返 [exe 径, 用户参…](
    moonrun argv 形坑账 9 同族 native 版)——parse 从 [1] 起;
    moon run -- 后参达 main 实弹讫。
    ③ **缘起原话=裸正文行不计数**——parse_wish 的口语计数=: 前缀
    行(立卷缘起 oral_user=0 正形——罐断言对金样本同形)。

    ④ **commit add 名单漏点名=HEAD 自破**(t3 实证)——t3 commit
    add 名单漏 verdict.mbt(orals 字段)而罐断言已用之=HEAD 编译红
    ——**add 名单对账不光验「无在途笔」还要验「名单闭合」**(
    罐/struct/mbti 跨件依赖同笔闭环——grep HEAD 罐用名对 struct
    名单); 复发防线=commit 前 `git stash && moon check` HEAD 态
    抽验(候定)。

    ⑤ **杜撰 API 在双窗落码再现**——「@wishlib 末节相(model)」伪名
    [4021](status_current_phase 真名在册——写前 grep 名册纪律的
    再证); hstack 经 using 块导入(panes 用/using 住 app——包级
    共享单点)。

    ⑥ **python 写 MoonBit 插值的双反斜杠污染**——heredoc python 串
    "\\{expr}" 写入文件=字面反斜杠+{, MoonBit 插值死(变量全 unused
    +渲染面成字面)——**正形=Edit 工具直改或 python 串 "\{"**(单反
    斜杠); 症状=变量 unused+渲染面字面 \{ ——双证齐查。
    ⑦ **Browse 帧超高底截再现**——双窗(20)+状态区(1)=21>Frame 20
    ——窗高压 1 让位(逐项数纪律的算术版: main_h=term.height-1)。

33. **d3 BOM 门役坑账四笔**(2027-01-02, 罐/门实弹自供):
    ① **方言错配首航**——bom 命令初版吃 netlist 方括号解析器
    (parse_devices_records)读 devices.toml(TOML 形)=[[device]] 段
    长度>1 不入独占 [ 判定=零记录 bom=0 静默——**命令的解析器与
    数据方言对账**(d2 发射面 TOML——回环=parse_devices_toml 适
    配); 罐白盒绿(直构)/命令红(实链)——两面对账咬出。
    ② **toml 库跨包变体全前缀**——TomlArray/TomlString/TomlTable
    裸用 [4021]——@toml.TomlArray(arr) 全前缀正形。
    ③ **Map 读面推断破**——map["device"] 返 _/0? 推断破 [4014]——
    **显式 get+注型**(`let v : TomlValue? = map.get("device")`)
    (坑账 10 同族: 跨包泛型推断不达)。
    ④ **DeviceRecord 只读面**——pub struct 跨包构造 [4036] "read-
    only type"——**pub(all) 升**(跨包构造=InvokePlan 先例; 字段
    可读构造双开)。
    附: **python 锚 fmt 失配再咬**(run_bom_args 换装两次未中——
    sed 现形纪律反复入账); x/fs is_file catch 折行(fmt 随笔)。

    ⑧ **csv_field 只转义必要面**——含逗号/引号值才引号包（单值裸形
    =CSV 正形——罐断言「单件组带引号」错面——REGEN 多件组引号包
    实证对照）; 拆段 fail 消息（分段 contains+fail 带全文）=白盒
    罐勘面正形（零 fs 授亲依赖）。
