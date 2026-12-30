# make_fixture.py —— m6 PDFX-GATE fixture 生成器(pdfx/driver)
# 四页形(与 extract_wbtest build_fixture 同语义):
#   p1 Td 链两运行 / p2 缩放 Tm / p3 旋转五运行(2 配对+1 孤名) /
#   p4 双带四列表格(4 脚配对)
# 用法: python3 pdfx/driver/make_fixture.py > pdfx/workflow/fixture.pdf
# 全 ASCII, xref 偏移程序化计算。

s1 = "BT /F1 10 Tf 10 100 Td (PA05) Tj 5 0 Td (PIN1) Tj ET"
s2 = "BT /F1 10 Tf 2 0 0 2 40 50 Tm (SC) Tj ET"
s3 = ("BT /F1 10 Tf 0 1 -1 0 60 50 Tm (RV) Tj ET "
      "BT /F1 10 Tf 0 1 -1 0 80 50 Tm (PA04) Tj ET "
      "BT /F1 10 Tf 0 1 -1 0 80 20 Tm (64) Tj ET "
      "BT /F1 10 Tf 0 1 -1 0 120 50 Tm (VSS) Tj ET "
      "BT /F1 10 Tf 0 1 -1 0 120 20 Tm (59) Tj ET")
s4 = ("BT /F1 10 Tf 10 100 Td (PA05) Tj 50 0 Td (1) Tj 50 0 Td (75) Tj "
      "50 0 Td (XTALO) Tj -150 -10 Td (PA04) Tj 50 0 Td (2) Tj "
      "50 0 Td (74) Tj 50 0 Td (XTALI) Tj ET")


def obj_block(num, body):
    return "%d 0 obj\n%s\nendobj\n" % (num, body)


def stream_obj(num, content):
    return ("%d 0 obj\n<< /Length %d >>\nstream\n%s\nendstream\nendobj\n"
            % (num, len(content), content))


def pad10(n):
    return str(n).zfill(10)


objs = [
    obj_block(1, "<< /Type /Catalog /Pages 2 0 R >>"),
    obj_block(
        2,
        "<< /Type /Pages /Kids [3 0 R 6 0 R 8 0 R 10 0 R] /Count 4 >>",
    ),
    obj_block(
        3,
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] "
        "/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
    ),
    obj_block(4, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"),
    stream_obj(5, s1),
    obj_block(
        6,
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] "
        "/Resources << /Font << /F1 4 0 R >> >> /Contents 7 0 R >>",
    ),
    stream_obj(7, s2),
    obj_block(
        8,
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] "
        "/Resources << /Font << /F1 4 0 R >> >> /Contents 9 0 R >>",
    ),
    stream_obj(9, s3),
    obj_block(
        10,
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] "
        "/Resources << /Font << /F1 4 0 R >> >> /Contents 11 0 R >>",
    ),
    stream_obj(11, s4),
]
doc = "%PDF-1.4\n"
offs = []
for o in objs:
    offs.append(len(doc))
    doc += o
xref_off = len(doc)
doc += "xref\n0 12\n0000000000 65535 f \n"
for off in offs:
    doc += "%s 00000 n \n" % pad10(off)
doc += "trailer\n<< /Size 12 /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % xref_off
sysout = doc.encode("latin-1")
import sys

sys.stdout.buffer.write(sysout)
