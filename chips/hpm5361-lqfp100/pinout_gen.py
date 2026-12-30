# pinout_gen.py —— HPM5361 LQFP100 引脚表生成器(chips/hpm5361-lqfp100 家族件)
# 2026-12-30 chips 立件役一次性探针, 同日捞回入仓(用户令「tmp 有价值脚本捞回」)。
# 产物: 同目录 pinout-hpm5361-lqfp100.csv(113 行=13 头注+100 数据; 组装=头注+本脚本输出)。
# 双读数对照(已验讫, 见 CSV 头注): 目读路=图 2 渲染视读——下方 PINS 字典=人工转录
#   真值, **不可再生**(手册改版日须重渲染重视读); 文本路=本脚本表解析
#   (表 1 PINMUX/表 2 IOMUX, pypdf dump); 51 共享脚 vs 64 脚件逐字对拍 0 分歧
#   + SDK hpm_iomux.h PY 组宏佐证。
# 两段管线: ①dump=本脚本内置(pypdf 提 5361.pdf page 18-37 表文本落 /tmp 缓存)
#   ②解析=读 dump+PINS 转录合流出 CSV 数据段。
# 依赖: pypdf(本机自装——const §4b 边界: 脚本入仓依赖不入仓); 真源
#   /mnt/u/xianji/Data sheet/5361.pdf(仓外, 72 页 Rev0.7)。
# 分歧一笔: 图 2 印 42=VIO_01, 表 1 列 VIO_B01 LQFP100=42,55——采表 1, 分歧如实注。


# ---------- dump 前置(原版为 /tmp 手工步, 捞回时内置自包含) ----------
import os

DS_PATH = "/mnt/u/xianji/Data sheet/5361.pdf"
DUMP = "/tmp/5361-p18-37.txt"
if not os.path.exists(DUMP):
    import pypdf as _pypdf
    _r = _pypdf.PdfReader(DS_PATH)
    _out = []
    for _i in range(17, 37):
        _out.append("@@PAGE %d" % (_i + 1))
        _out.append(_r.pages[_i].extract_text() or "")
    open(DUMP, "w").write("\n".join(_out))

import pypdf, re, sys

# ---------- 视读路: 图 2 (page 15) 全 100 脚 pin->name (人工目读转录, 2026-12-30) ----------
PINS = {
1:"PA05",2:"PA04",3:"PA08",4:"PA09",5:"PA10",6:"PA11",7:"VDD_SOC",8:"VSS",9:"VIO_B00",10:"VSS",
11:"PA12",12:"PA13",13:"PA14",14:"PA15",15:"VIO_B00",16:"VSS",17:"VDD_SOC",18:"PA03",19:"PA02",20:"VDD_SOC",
21:"DCDC_SNS",22:"VSS",23:"VDD_OTPCAP",24:"PA01",25:"PA00",26:"RESETN",27:"WAKEUP",28:"DCDC_GND",29:"DCDC_LP",
30:"DCDC_IN",31:"VPMC",32:"VSS",33:"VDD_PMCCAP",34:"PY07",35:"PY06",36:"PY05",37:"PY04",38:"PY03",39:"PY02",
40:"PY01",41:"PY00",42:"VIO_B01",43:"VSS",44:"VDD_SOC",45:"PB15",46:"PB14",47:"PB13",48:"PB12",49:"PB11",
50:"PB10",51:"PB09",52:"PB08",53:"PB07",54:"PB06",55:"VIO_B01",56:"VSS",57:"VDD_SOC",58:"PB05",59:"PB04",
60:"PB03",61:"PB02",62:"PB01",63:"PB00",64:"VREFL",65:"VREFH",66:"VSS",67:"VANA",68:"USBVBUS",69:"VDD_SOC",
70:"VSS",71:"VPLL",72:"USB_DP",73:"USB_DM",74:"XTALI",75:"XTALO",76:"VSS",77:"PA31",78:"PA30",79:"PA29",
80:"PA28",81:"PA27",82:"PA26",83:"VDD_SOC",84:"VSS",85:"VIO_B00",86:"PA25",87:"PA24",88:"PA23",89:"PA22",
90:"PA21",91:"PA20",92:"PA19",93:"PA18",94:"VDD_SOC",95:"VSS",96:"VIO_B00",97:"PA17",98:"PA16",99:"PA07",100:"PA06",
}
assert len(PINS)==100 and sorted(PINS)==list(range(1,101)), "图 2 转录必须 1..100 双射"

# ---------- 文本路: 表 1 (PINMUX) + 表 2 (IOMUX) 解析 ----------
raw = open("/tmp/5361-p18-37.txt").read()
# ALT 换行缝合: "...(ALT\n24)" -> "...(ALT24)"
lines = []
for ln in raw.splitlines():
    if lines and lines[-1].endswith("(ALT") and re.fullmatch(r"\d+\)", ln.strip()):
        lines[-1] = lines[-1] + ln.strip()
    else:
        lines.append(ln)

BANK = {"B00","B01","VPMC","VPLL","VUSB","VDGO"}
ROW_A = re.compile(r"^(\d+)\s+(\d+|-)\s+(\d+|-)\s+([A-Za-z][A-Za-z_0-9]*)$")
ROW_B = re.compile(r"^(\d+|-)\s+(\d+|-)\s+(\d+|-)\s+([A-Za-z][A-Za-z_0-9]*)\s+(\S.*)$")

# 分节: 表 1 = 头至 "表 2: SOC IOMUX" 界; 表 2 = 其后
sec1, sec2, cur = [], [], None
for ln in lines:
    if ln.startswith("@@PAGE"): continue
    if "表 2: SOC IOMUX" in ln: cur = sec2; continue
    (sec1 if cur is None else cur).append(ln)

def parse_t1(rows_lines):
    rows, i = {}, 0
    while i < len(rows_lines):
        m = ROW_A.match(rows_lines[i].strip())
        m2 = ROW_B.match(rows_lines[i].strip())
        if m and not m2:
            name = m.group(4); i += 1; funcs, analog, bank = [], [], ""
            while i < len(rows_lines):
                s = rows_lines[i].strip()
                if ROW_A.match(s) or ROW_B.match(s) or s.startswith("©"): break
                toks = s.split()
                if toks and toks[-1] in BANK:
                    bank = toks[-1]
                    for t in toks[:-1]:
                        if t != "-": analog.append(t)
                elif re.fullmatch(r"\S+\(ALT\d+\)", s): funcs.append(s)
                elif s and s != "-":
                    for t in toks: analog.append(t)
                i += 1
            if funcs: rows[name] = {"alt": funcs, "analog": analog, "bank": bank}
        else:
            i += 1
    return rows

def parse_t2(rows_lines):
    rows, i = {}, 0
    while i < len(rows_lines):
        m = ROW_A.match(rows_lines[i].strip())
        if m and m.group(4).startswith("PY"):
            name = m.group(4); i += 1; funcs = []
            while i < len(rows_lines):
                s = rows_lines[i].strip()
                if ROW_A.match(s) or ROW_B.match(s) or s.startswith("©") or "封装" in s: break
                if re.fullmatch(r"\S+\(ALT\d+\)", s): funcs.append(s)
                i += 1
            if funcs: rows[name] = funcs
        else:
            i += 1
    return rows

t1 = parse_t1(sec1)
t2 = parse_t2(sec2)

# ---------- 词表与装配 ----------
TYPE = {}
for n in PINS.values():
    if re.fullmatch(r"[PAB][ABY]\d\d", n): TYPE[n] = "gpio"
    elif n == "VDD_SOC": TYPE[n] = "power"
    elif n == "VSS": TYPE[n] = "ground"
    elif n.startswith("VIO_"): TYPE[n] = "io_power"
    elif n == "VANA": TYPE[n] = "analog_power"
    elif n == "VREFH": TYPE[n] = "vref_p"
    elif n == "VREFL": TYPE[n] = "vref_n"
    elif n.startswith("XTAL"): TYPE[n] = "xtal"
    elif n == "RESETN": TYPE[n] = "reset_n"
    elif n == "WAKEUP": TYPE[n] = "wakeup"
    elif n.startswith("DCDC_"): TYPE[n] = "dcdc"
    elif n == "VPMC": TYPE[n] = "pmc_power"
    elif n.endswith("PMCCAP") or n.endswith("OTPCAP"): TYPE[n] = "cap"
    elif n == "VPLL": TYPE[n] = "vpll"
    elif n == "USBVBUS": TYPE[n] = "usb_vbus"
    elif n.startswith("USB_D"): TYPE[n] = "usb"
    else: sys.exit("词表缺口: " + n)

IOPWR = {"B00":"VIO_B00","B01":"VIO_B01","VPMC":"VPMC","VPLL":"VPLL","VUSB":"VUSB","VDGO":"VDGO"}
out, problems = [], []
for pin in range(1, 101):
    name = PINS[pin]; typ = TYPE[name]
    iop = alt = iomux = ana = ""
    if typ == "gpio":
        d = t1.get(name)
        if not d: problems.append(f"pin {pin} {name}: 表 1 无行"); continue
        iop = IOPWR.get(d["bank"], "")
        if not iop: problems.append(f"pin {pin} {name}: bank 缺({d['bank']!r})")
        alt = " ".join(d["alt"]); ana = " ".join(d["analog"])
        if name.startswith("PY"):
            iomux = " ".join(t2.get(name, []))
            if not iomux: problems.append(f"pin {pin} {name}: 表 2 无 P 函数")
    elif typ == "usb":
        d = t1.get(name)
        iop = IOPWR.get(d["bank"], "VUSB") if d else "VUSB"
    out.append(f"{pin},{name},{typ},{iop},{alt},{iomux},{ana}")

if problems:
    print("PARSE-ABORT:"); print("\n".join(problems)); sys.exit(1)
print("T1 gpio rows:", len(t1), "| T2 PY rows:", len(t2))
print("CSV rows:", len(out), "(assert 100)")
open("/tmp/pinout-100.csv", "w").write("\n".join(out) + "\n")
