///|
/// ToUnicode CMap 自解析层(pdftext 在当前 moonc 下编不过/pdfcmap 字段
/// 跨包不可见——M0 坑账 4 同族, 绕行自实现; 上游修复候拍收回)。
/// 面窄够用: bfchar 对+bfrange 基值/数组两形, 1/2 字节码。
/// CMap 语形: "n beginbfchar <src> <dst>...endbfchar / n beginbfrange
/// <lo> <hi> <dstbase>|[<d1> <d2>...] endbfrange"。

///|
/// 流对象取字节(PdfObject::bigarray_of_stream)。
fn stream_bytes(obj : @pdf.PdfObject) -> Array[Byte] raise {
  obj.bigarray_of_stream()
}

///|
fn byte_str(bs : Array[Byte]) -> String {
  let mut s = ""
  for b in bs {
    s = s + char_str(Int32::unsafe_to_char(b.to_int()))
  }
  s
}

///|
fn char_str(c : Char) -> String {
  "\{c}"
}

///|
fn hexval(c : Char) -> Int32 {
  let ci = c.to_int()
  if ci >= 0x30 && ci <= 0x39 {
    ci - 0x30
  } else if ci >= 0x41 && ci <= 0x46 {
    ci - 0x41 + 10
  } else if ci >= 0x61 && ci <= 0x66 {
    ci - 0x61 + 10
  } else {
    -1
  }
}

///|
/// 十六进制组提取: 扫 <...> 壳(壳外内容全忽略——[ ] 空白皆过墙),
/// 每组字节表(奇数 nibble 补前导 0)。
fn hex_groups(s : String) -> Array[Array[Int32]] {
  let out : Array[Array[Int32]] = []
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  let n = chars.length()
  let mut i = 0
  while i < n {
    if chars[i] == '<' {
      let nibbles : Array[Int32] = []
      i = i + 1
      while i < n && chars[i] != '>' {
        let c = chars[i]
        if c != ' ' && c != '\n' && c != '\r' {
          let hv = hexval(c)
          if hv >= 0 {
            nibbles.push(hv)
          }
        }
        i = i + 1
      }
      if nibbles.length() % 2 == 1 {
        nibbles.insert(0, 0)
      }
      let by : Array[Int32] = []
      let mut k = 0
      while k + 1 < nibbles.length() {
        by.push(nibbles[k] * 16 + nibbles[k + 1])
        k = k + 2
      }
      out.push(by)
      i = i + 1
    } else {
      i = i + 1
    }
  }
  out
}

///|
/// 字节组→码值(1 字节=直取, 2 字节=BE 合成)。
fn code_of(group : Array[Int32]) -> Int32 {
  if group.length() >= 2 {
    group[0] * 256 + group[1]
  } else if group.length() == 1 {
    group[0]
  } else {
    0
  }
}

///|
/// UTF-16BE 字节→串(0 码元弃——填充面)。
fn utf16be_str(bs : Array[Int32]) -> String {
  let mut out = ""
  let n = bs.length()
  let mut i = 0
  while i + 1 < n {
    let cp = bs[i] * 256 + bs[i + 1]
    if cp != 0 {
      out = out + char_str(Int32::unsafe_to_char(cp))
    }
    i = i + 2
  }
  out
}

///|
fn tokenize(text : String) -> Array[String] {
  let toks : Array[String] = []
  let mut cur = ""
  for ch in text {
    if ch == ' ' || ch == '\n' || ch == '\r' || ch == '\t' {
      if cur != "" {
        toks.push(cur)
        cur = ""
      }
    } else {
      cur = cur + char_str(ch)
    }
  }
  if cur != "" {
    toks.push(cur)
  }
  toks
}

///|
/// 字体对象的 ToUnicode 映射(缺 ToUnicode=空映射→ASCII 直通行)。
fn tounicode_of(
  pdf : @pdf.Pdf,
  font_obj : @pdf.PdfObject,
) -> Map[Int32, String] raise {
  let table : Map[Int32, String] = Map([])
  let tu_ref = match font_obj.lookup_immediate("/ToUnicode") {
    Some(r) => r
    None => return table
  }
  let text = byte_str(stream_bytes(pdf.direct(tu_ref)))
  let toks = tokenize(text)
  let n = toks.length()
  let mut i = 0
  while i < n {
    if toks[i] == "beginbfchar" {
      i = i + 1
      while i + 1 < n && toks[i] != "endbfchar" {
        let srcs = hex_groups(toks[i])
        let dsts = hex_groups(toks[i + 1])
        if srcs.length() == 1 && dsts.length() == 1 {
          table.set(code_of(srcs[0]), utf16be_str(dsts[0]))
        }
        i = i + 2
      }
    } else if toks[i] == "beginbfrange" {
      i = i + 1
      while i + 2 < n && toks[i] != "endbfrange" {
        let los = hex_groups(toks[i])
        let his = hex_groups(toks[i + 1])
        if los.length() == 1 && his.length() == 1 {
          let lov = code_of(los[0])
          let hiv = code_of(his[0])
          let dst_tok = toks[i + 2]
          if dst_tok.has_prefix("[") {
            // 数组形: 吞到 ']' 结尾的 token 为止(hex_groups 壳外全忽略)
            let mut acc = dst_tok
            let mut closed = dst_tok.has_suffix("]") && dst_tok.length() > 1
            i = i + 1
            while i < n && !closed {
              acc = acc + " " + toks[i]
              if toks[i].has_suffix("]") {
                closed = true
              }
              i = i + 1
            }
            let groups = hex_groups(acc)
            let mut k = 0
            while k < groups.length() && lov + k <= hiv {
              table.set(lov + k, utf16be_str(groups[k]))
              k = k + 1
            }
          } else {
            // 基值形: dst+i
            let bases = hex_groups(dst_tok)
            if bases.length() == 1 {
              let base = bases[0]
              let mut code = lov
              while code <= hiv {
                let off = code - lov
                if base.length() >= 2 {
                  table.set(
                    code,
                    utf16be_str([base[0] + off / 256, base[1] + off % 256]),
                  )
                } else if base.length() == 1 {
                  table.set(
                    code,
                    char_str(Int32::unsafe_to_char(base[0] + off)),
                  )
                }
                code = code + 1
              }
            }
            i = i + 1
          }
        } else {
          i = i + 1
        }
        i = i + 1
      }
    } else {
      i = i + 1
    }
  }
  table
}

///|
/// 字体面: 解码宽度+映射(Type0=2 字节 CID, 余 1 字节)。
pub(all) struct FontFace {
  wide : Bool
  table : Map[Int32, String]
}

///|
fn u16_at(bs : Array[Byte], pos : Int32) -> Int32 {
  bs[pos].to_int() * 256 + bs[pos + 1].to_int()
}

///|
fn u32_at(bs : Array[Byte], pos : Int32) -> Int32 {
  bs[pos].to_int() * 16777216 +
  bs[pos + 1].to_int() * 65536 +
  bs[pos + 2].to_int() * 256 +
  bs[pos + 3].to_int()
}

///|
/// 内嵌 TrueType(/FontFile2) cmap format4→GID→unicode 反查表。
/// 面: sfnt 00010000+cmap(3,1)Windows BMP/format4; CFF(FontFile3)
/// 显形红脸候拍(引脚名住 TTF 字体, CFF=中文标题面不受阻)。
fn gid_map_of(
  pdf : @pdf.Pdf,
  font_obj : @pdf.PdfObject,
) -> Map[Int32, String] raise {
  let table : Map[Int32, String] = Map([])
  // DescendantFonts[0] → /FontDescriptor → /FontFile2
  let dref = match font_obj.lookup_immediate("/DescendantFonts") {
    Some(r) => r
    None => return table
  }
  let darr = pdf.direct(dref)
  let d0 = match darr {
    @pdf.PdfObject::PdfArray(items) =>
      if items.length() > 0 {
        pdf.direct(items[0])
      } else {
        return table
      }
    _ => return table
  }
  let fdref = match d0.lookup_immediate("/FontDescriptor") {
    Some(r) => r
    None => return table
  }
  let fd = pdf.direct(fdref)
  let ff2 = match fd.lookup_immediate("/FontFile2") {
    Some(r) => pdf.direct(r)
    None => return table // FontFile3/CFF 面候拍——空映射走乱码, m2 门量化
  }
  let bs = stream_bytes(ff2)
  if bs.length() < 12 || u32_at(bs, 0) != 0x00010000 {
    return table // 非 sfnt TTF 显形账面同上
  }
  let num_tables = u16_at(bs, 4)
  let mut cmap_off = -1
  let mut i = 0
  while i < num_tables && cmap_off < 0 {
    let rec = 12 + i * 16
    if bs[rec].to_int() == 0x63 &&
      bs[rec + 1].to_int() == 0x6D &&
      bs[rec + 2].to_int() == 0x61 &&
      bs[rec + 3].to_int() == 0x70 {
      cmap_off = u32_at(bs, rec + 8)
    }
    i = i + 1
  }
  if cmap_off < 0 {
    return table // 子集字体剥 cmap(DS 全册如此)——空映射走乱码
  }
  // 子表选择: (3,1)Windows BMP 优先, 次 (0,*), 再次首条
  let nsub = u16_at(bs, cmap_off + 2)
  let mut sub = -1
  let mut k = 0
  while k < nsub {
    let rec = cmap_off + 4 + k * 8
    let pid = u16_at(bs, rec)
    let eid = u16_at(bs, rec + 2)
    if pid == 3 && eid == 1 && sub < 0 {
      sub = u32_at(bs, rec + 4)
    } else if pid == 0 && sub < 0 {
      sub = u32_at(bs, rec + 4)
    }
    k = k + 1
  }
  if sub < 0 {
    sub = u32_at(bs, cmap_off + 4 + 4)
  }
  // format4 解析: 段映射→GID→unicode
  let fmt = u16_at(bs, sub)
  if fmt != 4 {
    return table // format 12 等=候拍面, 空映射不炸全档
  }
  let seg_count = u16_at(bs, sub + 6) / 2
  let end_base = sub + 14
  let start_base = end_base + seg_count * 2 + 2
  let delta_base = start_base + seg_count * 2
  let range_base = delta_base + seg_count * 2
  let mut si = 0
  while si < seg_count {
    let endc = u16_at(bs, end_base + si * 2)
    let startc = u16_at(bs, start_base + si * 2)
    let mut delta = u16_at(bs, delta_base + si * 2)
    if delta >= 32768 {
      delta = delta - 65536
    }
    let rangeoff = u16_at(bs, range_base + si * 2)
    if startc != 0xFFFF {
      let mut c = startc
      while c <= endc && c != 0xFFFF {
        let gid = if rangeoff == 0 {
          (c + delta) % 65536
        } else {
          let gpos = range_base + si * 2 + rangeoff + (c - startc) * 2
          if gpos + 1 < bs.length() {
            let g = u16_at(bs, gpos)
            if g != 0 {
              (g + delta) % 65536
            } else {
              0
            }
          } else {
            0
          }
        }
        if gid != 0 {
          table.set(gid, char_str(Int32::unsafe_to_char(c)))
        }
        c = c + 1
      }
    }
    si = si + 1
  }
  table
}

///|
/// 字体面装载: /Subtype Type0 判宽+映射链(ToUnicode 优先, 缺则内嵌
/// TTF cmap 反查——DS 全册 Identity-H 无 ToUnicode, 正解走 FontFile2;
/// CFF=显形红脸; 非嵌入=ASCII 直通行)。
fn font_face_of(pdf : @pdf.Pdf, font_obj : @pdf.PdfObject) -> FontFace raise {
  let mut wide = false
  match font_obj.lookup_immediate("/Subtype") {
    Some(o) =>
      match pdf.direct(o) {
        @pdf.PdfObject::Name(nm) =>
          if nm.equal_string_bytes("Type0") || nm.equal_string_bytes("/Type0") {
            wide = true
          }
        _ => ()
      }
    None => ()
  }
  let table = tounicode_of(pdf, font_obj)
  if table.length() > 0 {
    { wide, table, }
  } else if wide {
    { wide, table: gid_map_of(pdf, font_obj), }
  } else {
    { wide, table, }
  }
}

///|
/// PDF 串解码: 按 1/2 字节码查 ToUnicode; 缺项 ASCII 可打印直通行,
/// 余弃(乱码不进词表)。
fn decode_face(face : FontFace, s : String) -> String {
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  let n = chars.length()
  let mut out = ""
  if face.wide {
    let mut i = 0
    while i + 1 < n {
      let code = chars[i].to_int() * 256 + chars[i + 1].to_int()
      out = out +
        (match face.table.get(code) {
          Some(t) => t
          None => passthrough_char(chars[i])
        })
      i = i + 2
    }
  } else {
    for ch in chars {
      out = out +
        (match face.table.get(ch.to_int()) {
          Some(t) => t
          None => passthrough_char(ch)
        })
    }
  }
  out
}

///|
/// 直通行: ASCII 可打印保字, 其余弃(乱码不进词表)。
fn passthrough_char(ch : Char) -> String {
  let ci = ch.to_int()
  if ci >= 0x20 && ci < 0x7F {
    char_str(ch)
  } else {
    ""
  }
}
