///|
/// 词表行: 一次文本运行的坐标与串。坐标=PDF 用户空间(y 向上, 原点
/// 左下), 取运行起点(TRM 原点)。字体=资源名(Tf 操作数, 带斜杠原形)。
pub(all) struct TextRun {
  page : Int32
  x : Double
  y : Double
  text : String
  font : String
  rot : Bool
}

///|
/// 全同步链开档(M0 探针同款): 字节→Input→Pdf。零 async, wasm 可走。
pub fn open_pdf(bytes : Array[Byte]) -> @pdf.Pdf raise {
  let input = @pdfio.Input::of_bytes(bytes)
  @pdfread.PdfRead::new().pdf_of_input(None, None, input)
}

///|
/// 加密显形(m6 红脸前置读数): is_encrypted 判定。
pub fn encrypted_of(pdf : @pdf.Pdf) -> Bool {
  @pdfcrypt.PdfCrypt::new().is_encrypted(pdf)
}

///|
/// 单页展开: /Resources+/Contents(数组形多流页展开为流表)。
/// M0 坑账 2/3: lookup 不追 Indirect(Pdf::direct 解引用)+数组形须展开。
fn page_faces(
  pdf : @pdf.Pdf,
  page_obj : @pdf.PdfObject,
) -> (@pdf.PdfObject, Array[@pdf.PdfObject]) raise {
  let res_ref = pdf.lookup_fail("no /Resources", "/Resources", page_obj)
  let resources = pdf.direct(res_ref)
  let con_ref = pdf.lookup_fail("no /Contents", "/Contents", page_obj)
  let con = pdf.direct(con_ref)
  let streams = match con {
    @pdf.PdfObject::PdfArray(items) => items
    _ => [con]
  }
  (resources, streams)
}

///|
/// 字体面缓存(Tf 名→FontFace)。键=深度:名——页面与 Form XObject 各
/// 自资源族同名不同字(页面 F1 vs 表单 R7), 同名异体按资源域分键。
fn face_of(
  pdf : @pdf.Pdf,
  resources : @pdf.PdfObject,
  name : String,
  depth : Int32,
  cache : Map[String, FontFace],
) -> FontFace raise {
  let key = "\{depth}:\{name}"
  match cache.get(key) {
    Some(f) => f
    None => {
      let fonts_ref = pdf.lookup_fail(
        "no /Font in resources", "/Font", resources,
      )
      let fonts = pdf.direct(fonts_ref)
      let f = match fonts.lookup_immediate(name) {
        Some(o) => font_face_of(pdf, pdf.direct(o))
        None => { wide: false, table: Map([]), } // 字体缺席→直通行面, 不炸档
      }
      cache.set(key, f)
      f
    }
  }
}

///|
/// 内容流遍历(页顶层+Form XObject 递归同型): BT..ET 走线矩阵+Tj/TJ
/// 解码+q/Q 图态栈+Do 下钻(Form 自带 /Resources+/Matrix, 字体面按
/// 深度分键)。TJ 串片拼接(kerning 数字忽略——逐格独立定位, 片内
/// kerning 不移起点); T* 缺位(算子表无变体, 表布局不依赖)。
fn walk(
  pdf : @pdf.Pdf,
  page_no : Int32,
  resources : @pdf.PdfObject,
  streams : Array[@pdf.PdfObject],
  ctm0 : @pdftransform.TransformMatrix,
  depth : Int32,
  cache : Map[String, FontFace],
  runs : Array[TextRun],
) -> Unit raise {
  if depth > 8 {
    return
  }
  let ops = @pdfops.Op::parse_operators(pdf, resources, streams)
  let mut ctm = ctm0
  let ctms : Array[@pdftransform.TransformMatrix] = []
  let mut tlm = @pdftransform.TransformMatrix::identity()
  let mut in_text = false
  let mut font_name = ""
  let mut font_size = 0.0
  let emit_at = (s : String, ox : Double, oy : Double) => {
    if in_text && s != "" {
      let face = face_of(pdf, resources, font_name, depth, cache)
      let decoded = decode_face(face, s)
      if decoded != "" {
        let trm = ctm.compose(tlm)
        let ay = trm.apply((1.0, 0.0)).1
        let dyr = ay - oy
        runs.push({
          page: page_no,
          x: ox,
          y: oy,
          text: decoded,
          font: font_name,
          rot: dyr * dyr > 0.0001,
        })
      }
    }
  }
  let emit_fn = (s : String) => {
    if in_text && s != "" {
      let trm = ctm.compose(tlm)
      let (x, y) = trm.apply((0.0, 0.0))
      emit_at(s, x, y)
    }
  }
  for op in ops {
    match op {
      @pdfops.Opcm(m) => ctm = ctm.compose(m)
      @pdfops.Opq => ctms.push(ctm)
      @pdfops.OpQ =>
        ctm = if ctms.length() > 0 {
          let top = ctms[ctms.length() - 1]
          let _ = ctms.remove(ctms.length() - 1)
          top
        } else {
          @pdftransform.TransformMatrix::identity()
        }
      @pdfops.OpBT => {
        in_text = true
        tlm = @pdftransform.TransformMatrix::identity()
      }
      @pdfops.OpET => in_text = false
      @pdfops.OpTm(m) => tlm = m
      @pdfops.OpTd(tx, ty) =>
        tlm = tlm.compose(
          @pdftransform.TransformMatrix::TransformMatrix(
            a=1.0,
            b=0.0,
            c=0.0,
            d=1.0,
            e=tx,
            f=ty,
          ),
        )
      @pdfops.OpTD(tx, ty) =>
        tlm = tlm.compose(
          @pdftransform.TransformMatrix::TransformMatrix(
            a=1.0,
            b=0.0,
            c=0.0,
            d=1.0,
            e=tx,
            f=ty,
          ),
        )
      @pdfops.OpTf(name, size) => {
        font_name = name
        font_size = size
      }
      @pdfops.OpTj(s) => emit_fn(s)
      @pdfops.OpTJ(arr_obj) =>
        // TJ 串片: |kern|>=250(0.25em)=片界→独立运行, 片位=origin+累计
        // kern 位移×TRM x 轴向; 微调 kern(|k|<250)并片连写(词内)。
        match arr_obj {
          @pdf.PdfObject::PdfArray(items) => {
            let mut pending = ""
            let mut off = 0.0
            let trm = ctm.compose(tlm)
            let (ox0, oy0) = trm.apply((0.0, 0.0))
            let axp = trm.apply((1.0, 0.0)).0 - ox0
            let ayp = trm.apply((1.0, 0.0)).1 - oy0
            for item in items {
              match item {
                @pdf.PdfObject::PdfString(piece) => pending = pending + piece
                @pdf.PdfObject::Integer(n) => {
                  let kern = n.to_double()
                  if kern * kern >= 62500.0 {
                    // 先发旧位(kern 前的片)再进位——序反=两片同位
                    let px = ox0 + off * axp
                    let py = oy0 + off * ayp
                    emit_at(pending, px, py)
                    pending = ""
                  }
                  off = off - kern / 1000.0 * font_size
                }
                @pdf.PdfObject::Real(x) => {
                  if x * x >= 62500.0 {
                    let px = ox0 + off * axp
                    let py = oy0 + off * ayp
                    emit_at(pending, px, py)
                    pending = ""
                  }
                  off = off - x / 1000.0 * font_size
                }
                _ => ()
              }
            }
            let px = ox0 + off * axp
            let py = oy0 + off * ayp
            emit_at(pending, px, py)
          }
          @pdf.PdfObject::PdfString(piece) => emit_fn(piece)
          _ => ()
        }
      @pdfops.OpDo(xname) =>
        // Form XObject 下钻: 自带 /Resources(缺则继承)+/Matrix(缺则
        // 单位), 递归走自身内容流; CTM 入口=ctm∘FormMatrix。
        match resources.lookup_immediate("/XObject") {
          Some(xref) => {
            let xdict = pdf.direct(xref)
            match xdict.lookup_immediate(xname) {
              Some(fref) => {
                let form = pdf.direct(fref)
                let fres = match form.lookup_immediate("/Resources") {
                  Some(r) => pdf.direct(r)
                  None => resources
                }
                let mat = match form.lookup_immediate("/Matrix") {
                  Some(m) =>
                    match pdf.direct(m) {
                      @pdf.PdfObject::PdfArray(vals) => matrix_of_array(vals)
                      _ => @pdftransform.TransformMatrix::identity()
                    }
                  None => @pdftransform.TransformMatrix::identity()
                }
                let entry = ctm.compose(mat)
                walk(pdf, page_no, fres, [form], entry, depth + 1, cache, runs) catch {
                  _ => () // 单表单失败跳过不炸档——运行缺失可见, m2 门量化
                }
              }
              None => ()
            }
          }
          None => ()
        }
      _ => ()
    }
  }
}

///|
/// /Matrix 六值数组→矩阵(PDF 矩阵序 a b c d e f)。
fn matrix_of_array(
  vals : Array[@pdf.PdfObject],
) -> @pdftransform.TransformMatrix {
  let nums : Array[Double] = []
  for v in vals {
    match v {
      @pdf.PdfObject::Integer(n) => nums.push(n.to_double())
      @pdf.PdfObject::Real(x) => nums.push(x)
      _ => nums.push(0.0)
    }
  }
  if nums.length() == 6 {
    @pdftransform.TransformMatrix::TransformMatrix(
      a=nums[0],
      b=nums[1],
      c=nums[2],
      d=nums[3],
      e=nums[4],
      f=nums[5],
    )
  } else {
    @pdftransform.TransformMatrix::identity()
  }
}

///|
/// 全档词表: 逐页展开(M0 链 page_reference_numbers+lookup_obj)。
pub fn extract_all(pdf : @pdf.Pdf) -> Array[TextRun] raise {
  let cache : Map[String, FontFace] = Map([])
  let nums = pdf.page_reference_numbers()
  let runs : Array[TextRun] = []
  for i in 0..<nums.length() {
    let page_obj = pdf.lookup_obj(nums[i])
    let (resources, streams) = page_faces(pdf, page_obj)
    walk(
      pdf,
      i + 1,
      resources,
      streams,
      @pdftransform.TransformMatrix::identity(),
      0,
      cache,
      runs,
    ) catch {
      _ => eprintln("PDFX-WARN: page \{i + 1} 抽取失败跳过")
    }
  }
  runs
}
