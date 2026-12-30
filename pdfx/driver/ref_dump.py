# ref_dump.py —— m2 保真门参照生成器(pdfx/driver, 2026-12-30)
# 真册(仓外)逐页字符 origin 参照: pymupdf rawdict(y 翻转为 PDF y-up)。
# 依赖: pip install pymupdf (const §4b: render/解析依赖不入仓, 本机自装)
# 用法: python3 pdfx/driver/ref_dump.py <pdf> > pdfx/workflow/ref-pymupdf-chars.csv
# 产物: CSV 注释头 + "page,char,x,y" 行(char 取首字符; 旋转文本 origin
# =字符书写原点——与 pdfx 词表笔原点同语义, 门内可比)。
# 同卷 ref-pypdf-text.txt(pypdf 逐页全文, 目读面信息件, 门不消费)。
import sys

pdf_path = sys.argv[1]
import pymupdf

doc = pymupdf.open(pdf_path)
print("# ref-pymupdf-chars —— m2 保真门参照(生成器 pdfx/driver/ref_dump.py)")
print("# 真源: %s (页数 %d); 工具 pymupdf rawdict; y 已翻转为 PDF y-up" % (pdf_path, len(doc)))
print("# 再生日=手册改版日(人跑); 门内气密面=fixture 罐非本件")
print("page,char,x,y")
for pi in range(len(doc)):
    H = doc[pi].rect.height
    rd = doc[pi].get_text("rawdict")
    for b in rd["blocks"]:
        for l in b.get("lines", []):
            for s in l.get("spans", []):
                for c in s["chars"]:
                    ch = c["c"]
                    if not ch or ch.isspace():
                        continue
                    x = c["origin"][0]
                    y = H - c["origin"][1]
                    print("%d,%s,%.2f,%.2f" % (pi + 1, ch, x, y))
