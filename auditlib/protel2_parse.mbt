// protel2_parse: Protel2 网表逐行解析(连线役实测形):
// '(' 行开网块 → 网名独占行 → 成员行(首令牌=DESIGNATOR-PIN) → ')' 行收块;
// '[' ']' 器件块与头部行整段跳过。DESCRIPTION 括号噪声免疫——只有
// 独占 '(' / ')' 行才算块界, 文本内嵌括号(60dB@(120Hz) 形)不咬。

///|
/// 网表一网: 网名 + 成员令牌表("U1-6"/"FB3-2"/"J3-A1B12" 形, 成员行
/// 首空格前令牌; 器件型号/电气类型等尾随列不收)。
#derive(Debug)
pub struct NetBlock {
  name : String
  members : Array[String]
}

///|
/// 逐行切(CRLF/LF 兼容: \r 由 trim_cr 收)——auditlib 叶子纪律, 本包
/// 自持小刀, 不 import planlib。
fn split_lines(text : String) -> Array[String] {
  let out : Array[String] = []
  let n = text.length()
  let mut start = 0
  for i in 0..<n {
    if text[i].to_int() == 10 {
      out.push(text[start:i].to_owned())
      start = i + 1
    }
  }
  if start < n {
    out.push(text[start:n].to_owned())
  }
  out
}

///|
/// 去尾 \r。
fn trim_cr(s : String) -> String {
  let n = s.length()
  if n > 0 && s[n - 1].to_int() == 13 {
    return s[0:n - 1].to_owned()
  }
  s
}

///|
/// 去首尾空白(空格/制表)。
fn trim_both(s : String) -> String {
  let n = s.length()
  let mut a = 0
  while a < n {
    let c = s[a].to_int()
    if c != 32 && c != 9 {
      break
    }
    a = a + 1
  }
  let mut b = n
  while b > a {
    let c = s[b - 1].to_int()
    if c != 32 && c != 9 {
      break
    }
    b = b - 1
  }
  s[a:b].to_owned()
}

///|
/// 成员行首令牌(首空格/制表前)。
fn first_token(s : String) -> String {
  let n = s.length()
  let mut i = 0
  while i < n {
    let c = s[i].to_int()
    if c == 32 || c == 9 {
      break
    }
    i = i + 1
  }
  s[0:i].to_owned()
}

///|
/// Protel2 网表解析: 返回网块序列(文件序)。红形=网块嵌套/未闭合
/// (带行号); 器件块与散行一律静默跳(网块界只认独占括号行)。
pub fn parse_protel2(text : String) -> Result[Array[NetBlock], String] {
  let blocks : Array[NetBlock] = []
  let mut in_net = false
  let mut want_name = false
  let mut cur_name = ""
  let mut cur_members : Array[String] = []
  let mut lineno = 0
  for line0 in split_lines(text) {
    lineno = lineno + 1
    let line = trim_cr(line0)
    let t = trim_both(line)
    if t.length() == 0 {
      continue
    }
    let c0 = t[0].to_int()
    if c0 == 91 {
      // '[' 器件块界——网块外噪声, 跳
      continue
    }
    if c0 == 40 {
      // '(' 开网块; "( 网名" 同行形也收
      if in_net {
        return Err(
          "行 \{lineno}: 网块嵌套(上一网 \{cur_name} 未闭合)",
        )
      }
      in_net = true
      cur_members = []
      let rest = trim_both(t[1:t.length()].to_owned())
      if rest.length() == 0 {
        want_name = true
        cur_name = ""
      } else {
        want_name = false
        cur_name = rest
      }
      continue
    }
    if c0 == 41 {
      // ')' 收网块; 网块外的孤立 ')' 跳(容错)
      if in_net {
        blocks.push({ name: cur_name, members: cur_members, })
        in_net = false
      }
      continue
    }
    if in_net {
      if want_name {
        cur_name = t
        want_name = false
      } else {
        cur_members.push(first_token(t))
      }
    }
    // 网块外: 器件块体/头部行——跳
  }
  if in_net {
    return Err("网块未闭合: \{cur_name}")
  }
  Ok(blocks)
}
