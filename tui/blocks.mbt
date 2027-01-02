// blocks: 宿主切节+长@N 追加发射器+写讫对账刀。
// 块切分归宿主=w5 纪律钦定(t1 勘定卷); 发射器=只增(追加勿改史——
// W-xx 全局递增不复用; 编辑面板禁——宪法 UI 化非旁路)。

///|
/// 宿主切节: ## 相节为界, 节头剥 ## 前缀(w5 文法行首匹配相位标)。
/// t1 探针 split_blocks 正形升格。
pub fn split_blocks(text : String) -> Array[String] {
  let blocks : Array[String] = []
  let cur : Array[String] = []
  for line0 in text.split("\n") {
    let line = line0.to_owned()
    let t = trim_cr_space(line)
    if t.has_prefix("## ") {
      if cur.length() > 0 {
        blocks.push(cur.join("\n"))
      }
      cur.clear()
      cur.push(t[3:t.length()].to_owned())
    } else if cur.length() > 0 {
      cur.push(line)
    }
  }
  if cur.length() > 0 {
    blocks.push(cur.join("\n"))
  }
  blocks
}

///|
/// 双侧空白小刀(空格/CR——探针同款; String 无 trim_ascii)。
fn trim_cr_space(s : String) -> String {
  let n = s.length()
  let mut a = 0
  let mut b = n
  while a < b && (s[a].to_int() == 32 || s[a].to_int() == 13) {
    a = a + 1
  }
  while b > a && (s[b - 1].to_int() == 32 || s[b - 1].to_int() == 13) {
    b = b - 1
  }
  s[a:b].to_owned()
}

///|
/// 下一愿望 id: 末 id W-N → W-(N+1)——解析层 Err 已验全卷词形,
/// 零行=W-01 起册。
pub fn next_wish_id(doc : @wishlib.WishDoc) -> String {
  let mut max_n = 0
  for r in doc.rows {
    // W-N 词形尾数
    let id = r.id
    let n = id.length()
    if n > 2 && id[0].to_int() == 87 && id[1].to_int() == 45 {
      let mut v = 0
      let mut ok = true
      for i in 2..<n {
        let c = id[i].to_int()
        if c < 48 || c > 57 {
          ok = false
          break
        }
        v = v * 10 + (c - 48)
      }
      if ok && v > max_n {
        max_n = v
      }
    }
  }
  "W-\{max_n + 1}"
}

///|
/// 长@N 追加发射器(只增): 五列[类目,属性,值,形,出处]+id 自动递增。
/// 末有 长@N 节=行插该节尾(末表行后); 无=新建「## 长@1 —— 功能
/// 追加」节(六列头+行)。返回新全文; parse 红面透传。
pub fn append_wish_row(
  text : String,
  doc : @wishlib.WishDoc,
  cells : Array[String],
) -> Result[String, String] {
  if cells.length() != 5 {
    return Err(
      "追加行须五列(类目/属性/值/形/出处), 得 \{cells.length()}",
    )
  }
  let id = next_wish_id(doc)
  let row = "| \{id} | \{cells[0]} | \{cells[1]} | \{cells[2]} | \{cells[3]} | \{cells[4]} |"
  let header = "| id | 类目（EDA 术语） | 属性 | 值 | 形 | 出处 |"
  let sep = "|---|---|---|---|---|---|"
  let lines_in = text.split("\n")
  let lines : Array[String] = []
  for l in lines_in {
    lines.push(l.to_owned())
  }
  // 末个 长@N 节定位(倒扫)
  let mut last_long = -1
  for i, l in lines {
    let t = trim_cr_space(l)
    if t.has_prefix("## 长@") {
      last_long = i
    }
  }
  if last_long < 0 {
    // 新建 长@1 节(文末追加——空气行+节头+表头+分隔+行)
    lines.push("")
    lines.push("## 长@1 —— 功能追加")
    lines.push("")
    lines.push(header)
    lines.push(sep)
    lines.push(row)
    return Ok(lines.join("\n") + "\n")
  }
  // 行插该节尾: 末表行(| 开头且 W- 词形)之后——倒扫该节找落点
  let mut insert_at = last_long + 1
  for i in (last_long + 1)..<lines.length() {
    let t = trim_cr_space(lines[i])
    if t.has_prefix("## ") && i > last_long {
      // 下一节头=本节结束——落点在上一表行后
      break
    }
    if t.has_prefix("|") {
      insert_at = i + 1
    }
  }
  lines.insert(insert_at, row)
  Ok(lines.join("\n") + "\n")
}

///|
/// 写讫对账刀(REGEN≡DISK 反向自校验): 新全文过 parse_wish——
/// 写=发射器+对账两半的另一半。红=写盘拒绝面。
pub fn verify_roundtrip(new_text : String) -> Result[@wishlib.WishDoc, String] {
  @wishlib.parse_wish(new_text)
}

///|
/// composer 输入行分派判词(纯函数)——前缀咬四读数: `长@N 内容`=w5
/// 块标(亲笔口语追加)/`: 内容`=口语行(对末节)/`::`=agents 冒充拒收
/// (治理律)/else=提示。块标咬=w5.parse_mark 现成(t1 勘定卷——
/// protocol-first, 零新解析器)。
pub(all) enum InputVerdict {
  OralBlock(String, Int32, String)
  OralPlain(String)
  AgentReject
  Empty
  Hint(String)
}

///|
/// 分派: 输入行→判词。
pub fn dispatch_input(line : String) -> InputVerdict {
  let t = trim_cr_space(line)
  if t.length() == 0 {
    return Empty
  }
  if t.has_prefix("::") {
    return AgentReject
  }
  match @w5.parse_mark(t) {
    Some(m) =>
      match m.phase {
        Some(p) => {
          let cjk = p.cjk()
          if cjk == "长" {
            match m.tick {
              Some(tk) =>
                if m.content.length() == 0 {
                  Hint("块标缺内容(长@N 内容 形)")
                } else {
                  OralBlock(cjk, tk, m.content)
                }
              None => Hint("块标缺刻度(长@N 内容 形)")
            }
          } else {
            Hint("TUI v1 只开 长相 追加(\{cjk} 相走 wish 门/CLI 面)")
          }
        }
        None => Hint("词表外相标")
      }
    None =>
      if t.has_prefix(": ") {
        OralPlain(t[2:t.length()].to_owned())
      } else if t.has_prefix("：") {
        OralPlain(t[2:t.length()].to_owned())
      } else {
        Hint(
          "以 长@N 内容 或 : 内容 起句 · e=向导 q=退出 Tab=切视图",
        )
      }
  }
}

///|
/// 节头刻度解析(## 长@N —— 标签 形): @ 后数字到空白。
fn parse_section_tick(header : String) -> Int32 {
  let n = header.length()
  let mut at = -1
  for i in 0..<n {
    if header[i].to_int() == 64 {
      at = i
      break
    }
  }
  if at < 0 {
    return -1
  }
  let mut v = 0
  let mut j = at + 1
  while j < n && header[j].to_int() >= 48 && header[j].to_int() <= 57 {
    v = v * 10 + (header[j].to_int() - 48)
    j = j + 1
  }
  v
}

///|
/// 口语行追加发射器(只增): `: content` 亲笔行进 长@N 节。
/// tick 对账: 末节刻度=tick→行插节尾; =tick-1→文末新节(最新在底
/// ——源文面板末窗正形); else=Err(刻度乱序, Backward 违例同源)。
/// 无长节时 tick 必须=1(新卷代首节)。
pub fn append_oral_line(
  text : String,
  _phase : String,
  tick : Int32,
  content : String,
) -> Result[String, String] {
  let lines : Array[String] = []
  for l in text.split("\n") {
    lines.push(l.to_owned())
  }
  let oral = ": \{content}"
  let header = "## 长@\{tick} —— 功能追加"
  let mut last_idx = -1
  let mut last_tick = 0
  for i, l in lines {
    let t = trim_cr_space(l)
    if t.has_prefix("## 长@") {
      last_idx = i
      last_tick = parse_section_tick(t)
    }
  }
  if last_idx < 0 {
    if tick != 1 {
      return Err("长相无节——首节须 长@1(得 长@\{tick})")
    }
    lines.push("")
    lines.push(header)
    lines.push("")
    lines.push(oral)
    return Ok(lines.join("\n") + "\n")
  }
  if tick == last_tick {
    // 续节——行插该节尾(末表行/末非空行后, 下一节头前)
    let mut insert_at = last_idx + 1
    for i in (last_idx + 1)..<lines.length() {
      let t = trim_cr_space(lines[i])
      if t.has_prefix("## ") {
        break
      }
      if t.length() > 0 {
        insert_at = i + 1
      }
    }
    lines.insert(insert_at, oral)
    Ok(lines.join("\n") + "\n")
  } else if tick == last_tick + 1 {
    lines.push("")
    lines.push(header)
    lines.push("")
    lines.push(oral)
    Ok(lines.join("\n") + "\n")
  } else {
    Err(
      "刻度乱序: 末节 长@\{last_tick}, 输入 长@\{tick}(Backward 违例面)",
    )
  }
}

///|
/// 口语行对末节追加(OralPlain 面——`: content` 无块标): 末相节尾插。
/// 末节=doc.sections 末; 零节=Err(先缘起@0/生@1 建卷)。
pub fn append_plain_last(
  text : String,
  doc : @wishlib.WishDoc,
  content : String,
) -> Result[String, String] {
  if doc.sections.length() == 0 {
    return Err("零节卷——先以 长@1 建节")
  }
  let last = doc.sections[doc.sections.length() - 1]
  let tag = "\{last.phase}@\{last.num}"
  let lines : Array[String] = []
  for l in text.split("\n") {
    lines.push(l.to_owned())
  }
  // 末节头定位(## tag 前缀——phase@num 前缀咬)
  let head = "## \{tag}"
  let mut last_idx = -1
  for i, l in lines {
    if trim_cr_space(l).has_prefix(head) {
      last_idx = i
    }
  }
  if last_idx < 0 {
    return Err("节头未中: \{tag}")
  }
  let oral = ": \{content}"
  let mut insert_at = last_idx + 1
  for i in (last_idx + 1)..<lines.length() {
    let t = trim_cr_space(lines[i])
    if t.has_prefix("## ") {
      break
    }
    if t.length() > 0 {
      insert_at = i + 1
    }
  }
  lines.insert(insert_at, oral)
  Ok(lines.join("\n") + "\n")
}

///|
/// tui argv 决策面(纯函数——argv[0]=exe 径剥): -- wish <origin>
/// [--slug <s>]=立卷 / 无参=目录扫默认。
pub(all) enum TuiArgs {
  Default
  Scaffold(String, String)
}

///|
/// args 决策: -- wish <origin> [--slug <s>]——origin 必给, slug 缺省
/// ="new"(已在=红脸显形换 slug——确定性禁猜, 序号自增候 v2)。
pub fn parse_tui_args(argv : Array[String]) -> Result[TuiArgs, String] {
  let mut i = 1
  let n = argv.length()
  while i < n {
    let a = argv[i]
    if a == "--" {
      i = i + 1
      continue
    }
    if a == "wish" || a == "--wish" {
      if i + 1 >= n {
        return Err("wish 旗缺缘起一句话(-- wish \"一句话\")")
      }
      let origin = argv[i + 1]
      let mut slug = "new"
      let mut j = i + 2
      while j < n {
        if argv[j] == "--slug" {
          if j + 1 >= n {
            return Err("--slug 缺名")
          }
          slug = argv[j + 1]
          j = j + 2
        } else {
          j = j + 1
        }
      }
      return Ok(Scaffold(origin, slug))
    }
    i = i + 1
  }
  Ok(Default)
}

///|
/// 立卷发射器(scaffold): 卷头一行+机器注块+缘起@0 照录——照
/// boards/A/wish-A.md 卷头形(精简版: 门命令/形制/行协议/状态回显)。
/// 零 AI 确定性模板(草案三律同源: 禁随机/确定/出处=缘起@0 口语)。
pub fn scaffold_wish(origin : String, slug : String) -> String {
  let buf : Array[String] = []
  buf.push("# wish-A —— \{slug} 生命卷")
  buf.push("")
  buf.push(
    "一板一真源文档：许愿账本。追加勿改史——追加功能就新增「长@N」一节，愿望行 W-xx 只增不改。",
  )
  buf.push("")
  buf.push("<!--")
  buf.push("  机器读参考（人读到此为止）")
  buf.push(
    "  门：moon run edafab -- wish boards/\{slug}/wish-A.md —— 三门=覆盖/冲突/追溯，锚 EDAFAB-WISH",
  )
  buf.push(
    "  形制：缘起@0+五相@N 轮账（每相从 1 起，缘起=相 0 口语层）——缘起@0 原话照录无 schema 不进三门/生@1 创立后不可改/长@N 功能追加/化@N 评审（记审对象）/收@N 受理/不收（判词词入标题=人唯笔）/藏@N 方法论沉淀",
  )
  buf.push(
    "  行协议：`: `=用户口语行（不进三门/TOML）· `:: `=agent 代采/代笔行 · `| `=结构化表行 · agents 禁写单冒号行",
  )
  buf.push("  状态回显：当前相=末节相 → 缘起@0")
  buf.push("-->")
  buf.push("")
  buf.push("## 缘起@0 —— 口语许愿")
  buf.push("")
  buf.push(origin)
  buf.push("<!--")
  buf.push(
    "缘起=愿望的口语层——原话照录，无 schema 不进三门；生@1 起为结构化细节转写（TUI composer 敲 长@1 ... 或 agent 转写）。",
  )
  buf.push("-->")
  buf.push("")
  buf.push("## 长@N 候立（composer 敲 长@1 内容 即立节）")
  buf.push("")
  buf.push(
    "<!-- 相账：生@1/化@N/收@N/藏@N 候事件不预立——追加流=composer 敲 长@N 内容 -->",
  )
  buf.push("")
  buf.join("\n") + "\n"
}

///|
/// 默认 wish 径决策(目录扫——boards/*/wish-A.md 字母序首=确定性;
/// 零命中=None→main 落现役径显形)。
pub fn default_wish_path() -> String? raise {
  let dirs = @fs.read_dir("boards")
  let hits : Array[String] = []
  for d in dirs {
    let p = "boards/\{d}/wish-A.md"
    // is_file 对缺径 raise——catch 归 false(扫面语义)
    let exists = @fs.is_file(p) catch {
      _ => false
    }
    if exists {
      hits.push(d.to_string())
    }
  }
  hits.sort()
  if hits.length() == 0 {
    return None
  }
  Some("boards/\{hits[0]}/wish-A.md")
}
