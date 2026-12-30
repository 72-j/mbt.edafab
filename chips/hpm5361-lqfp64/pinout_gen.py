#!/usr/bin/env python3
"""HPM5300 数据手册引脚表抽取器（§2.4 复用表 → 机读 CSV）。

edafab 归位件（2026-12-30）：自 xiaozu-hpm/hpm5361-core/tools/
pinout_from_datasheet.py 捞回归位 chips/hpm5361-lqfp64/——LQFP64
立层（板 A 现役封装，chips/ 原只有 LQFP100 示例）。数据手册原册
不入仓——再生须册源在手。

把 HPM5300 数据手册 §2.4 的表 1（SOC PINMUX：每个引脚的封装脚号、数字
复用功能、模拟功能、IO 电源域）和表 2（SOC IOMUX：PY 组在常电域的第二
套复用）抽成 CSV，供建符号、引脚规划、评审用。

对照门（两处独立读数必须相等，否则红）：
  1. GPIO 脚号：表 1 的 LQFP64 列 == LQFP64_DRAWING（人工目读 §2.2 封装图
     逐脚转录，2026-12-24 渲染成图读过两遍）；
  2. 电源脚号：表 1 里脚号单值的电源行 == LQFP64_DRAWING（多值格的
     VSS/VDD_SOC/VIO_B00/两颗电容脚只有封装图一个源）。
手册改版后重跑，脚号漂移即红。

依赖：pypdf（BSD-3，依赖不入仓；本机 pypdf 住 user site——裸 python3
跑，-I 隔离模式掐 user site=假「没装」）。

用法：
  python3 chips/hpm5361-lqfp64/pinout_gen.py <HPM5300_DS.pdf> --out <csv>
  python3 chips/hpm5361-lqfp64/pinout_gen.py <HPM5300_DS.pdf> --check <csv>
"""

import argparse
import csv
import io
import logging
import re
import sys

from pypdf import PdfReader

# 先楫手册的公式字体缺 ToUnicode 映射，pypdf 每页刷一条 fontTools 提示——
# 与抽取结果无关，压掉，输出面只留判词行。
logging.getLogger("pypdf").setLevel(logging.ERROR)

# HPM5361ICF1 = LQFP64 10x10 P0.5。DS Rev0.7 §2.2 图 3（顶部视图）逐脚转录。
LQFP64_DRAWING = [
    (1, "PA08", "gpio"), (2, "PA09", "gpio"), (3, "PA10", "gpio"),
    (4, "PA11", "gpio"), (5, "VDD_SOC", "power"), (6, "VSS", "ground"),
    (7, "VIO_B00", "io_power"), (8, "PA12", "gpio"), (9, "PA13", "gpio"),
    (10, "PA03", "gpio"), (11, "PA02", "gpio"), (12, "VDD_SOC", "power"),
    (13, "VSS", "ground"), (14, "VDD_OTPCAP", "cap"), (15, "PA01", "gpio"),
    (16, "PA00", "gpio"), (17, "RESETN", "reset_n"), (18, "WAKEUP", "wakeup"),
    (19, "DCDC_GND", "dcdc"), (20, "DCDC_LP", "dcdc"), (21, "DCDC_IN", "dcdc"),
    (22, "VPMC", "pmc_power"), (23, "VSS", "ground"),
    (24, "VDD_PMCCAP", "cap"), (25, "PY03", "gpio"), (26, "PY02", "gpio"),
    (27, "PY01", "gpio"), (28, "PY00", "gpio"), (29, "PB15", "gpio"),
    (30, "PB14", "gpio"), (31, "PB13", "gpio"), (32, "PB12", "gpio"),
    (33, "PB11", "gpio"), (34, "PB10", "gpio"), (35, "PB09", "gpio"),
    (36, "PB08", "gpio"), (37, "VIO_B01", "io_power"), (38, "VSS", "ground"),
    (39, "VDD_SOC", "power"), (40, "PB01", "gpio"), (41, "PB00", "gpio"),
    (42, "VREFL", "vref_n"), (43, "VREFH", "vref_p"), (44, "VANA", "analog_power"),
    (45, "VDD_SOC", "power"), (46, "VSS", "ground"), (47, "VIO_B00", "io_power"),
    (48, "XTALI", "xtal"), (49, "XTALO", "xtal"), (50, "PA31", "gpio"),
    (51, "PA30", "gpio"), (52, "PA29", "gpio"), (53, "PA28", "gpio"),
    (54, "PA27", "gpio"), (55, "PA26", "gpio"), (56, "PA25", "gpio"),
    (57, "PA24", "gpio"), (58, "VDD_SOC", "power"), (59, "VSS", "ground"),
    (60, "VIO_B00", "io_power"), (61, "PA07", "gpio"), (62, "PA06", "gpio"),
    (63, "PA05", "gpio"), (64, "PA04", "gpio"),
]

PACKAGE_COLUMN = {"LQFP100": 0, "LQFP64": 1, "QFN48": 2}
PIN_NAME = re.compile(r"^P[ABCY]\d{2}$")
# 表 1 里脚号单值、能当第二个源的电源脚（LQFP100 列是多值格的不在此列）
POWER_NAME = re.compile(
    r"^(XTALI|XTALO|RESETN|WAKEUP|DCDC_IN|DCDC_GND|DCDC_LP|VPMC|VANA|VREFH|VREFL)$")
# 表 1 的行 = GPIO 行 + 上面的电源行
ROW_NAME = re.compile(r"^(?:P[ABCY]\d{2}|XTALI|XTALO|RESETN|WAKEUP|DCDC_IN|DCDC_GND|DCDC_LP|VPMC|VANA|VREFH|VREFL)$")
CELL = re.compile(r"^(\d{1,3}|-)$")
DIGITAL = re.compile(r"^[A-Z0-9_]+\(ALT\d+\)$")
IO_POWER = re.compile(r"^(B\d{2}|V[A-Z_]+)$")
PAGE_JUNK = re.compile(r"HPM5300|Rev\d+\.\d+|ShanghaiHPMICRO|^\s*\d+/\d+\s*$")
HEADER_WORDS = {"LQFP", "_100", "_64", "QFN_", "48", "PIN", "IO"}


def datasheet_revision(pdf_path):
    """页眉里的手册版本号（Rev0.7 一类），剔页眉之前先读走。"""
    for page in PdfReader(pdf_path).pages[:4]:
        m = re.search(r"Rev(\d+\.\d+)", page.extract_text() or "")
        if m:
            return "Rev" + m.group(1)
    return "Rev?"


def table_tokens(pdf_path):
    """全册扫描，只留含复用表的页，拼成一条剔过页眉表头的词流。"""
    tokens = []
    for page in PdfReader(pdf_path).pages:
        lines = [ln.strip() for ln in (page.extract_text() or "").split("\n")]
        if not any("(ALT" in ln for ln in lines):
            continue
        for ln in lines:
            if not ln or PAGE_JUNK.search(ln):
                continue
            words = ln.split()
            # 表内有效格（脚名/复用功能/模拟功能/IO 电源/脚号）全是 ASCII；
            # 每页重复表头的中文列名行（ASCII 部分只剩 PIN/IO）也在这里滤掉
            ascii_words = [w for w in words if w.isascii()]
            if len(ascii_words) < len(words) and set(ascii_words) <= HEADER_WORDS:
                continue
            tokens.extend(ascii_words)
    out = []
    i = 0
    while i < len(tokens):
        # 每页重复表头的封装列名（"48" 是封装名，不是脚号）
        if tokens[i:i + 6] == ["LQFP", "_100", "LQFP", "_64", "QFN_", "48"]:
            i += 6
        # "(ALT" 与 "24)" 被折行拆开的两半合回去
        elif tokens[i].endswith("(ALT") and i + 1 < len(tokens):
            out.append(tokens[i] + tokens[i + 1])
            i += 2
        else:
            out.append(tokens[i].replace("(ALT ", "(ALT"))
            i += 1
    return out


def split_tables(tokens):
    """表 1=SOC PINMUX（"SOC IOMUX" 标题前），表 2=SOC IOMUX（"PMIC IOMUX" 标题前）。"""
    def heading_at(word):
        for i in range(2, len(tokens)):
            if tokens[i] == "IOMUX" and tokens[i - 1] == word:
                return i - 2
        return None

    soc, pmic = heading_at("SOC"), heading_at("PMIC")
    if soc is None:
        return tokens, []
    return tokens[:soc], tokens[soc + 3:(pmic if pmic is not None else len(tokens))]


def parse_rows(tokens, name_re):
    """行文法：[LQFP100 LQFP64 QFN48] PIN 名称 数字功能… 模拟功能… IO 电源。"""
    rows = []
    starts = [i for i in range(3, len(tokens))
              if name_re.match(tokens[i])
              and all(CELL.match(c) for c in tokens[i - 3:i])]
    for n, start in enumerate(starts):
        end = starts[n + 1] - 3 if n + 1 < len(starts) else len(tokens)
        body = tokens[start + 1:end]
        digital = [t for t in body if "(ALT" in t]
        rest = [t for t in body if "(ALT" not in t and t != "-"]
        rows.append({
            "name": tokens[start],
            "cells": tokens[start - 3:start],
            "digital": digital,
            "analog": [t for t in rest if not IO_POWER.match(t)],
            "io_power": next((t for t in rest if IO_POWER.match(t)), ""),
        })
    return rows


def build_lqfp64(table1, table2):
    """按封装图 64 脚立表；GPIO/电源脚号与表 1 对照，不等即记漂移。

    返回 (表, 漂移清单, 对账计数)。对账计数只数"两处读数都拿到了"的脚。
    """
    gpio1 = {r["name"]: r for r in table1 if PIN_NAME.match(r["name"])}
    gpio2 = {r["name"]: r for r in table2 if PIN_NAME.match(r["name"])}
    drawing = {}
    for pin, name, _ in LQFP64_DRAWING:
        drawing.setdefault(name, []).append(pin)

    table, drift = [], []
    stats = {"gpio": [0, 0], "power": [0, 0]}   # [对上的, 应对的]
    for pin, name, kind in LQFP64_DRAWING:
        if kind != "gpio":
            table.append((pin, name, kind, "", "", "", ""))
            continue
        row = gpio1.get(name)
        if row is None:
            drift.append(f"{name}: 表 1 无此脚")
            table.append((pin, name, kind, "", "", "", ""))
            continue
        stats["gpio"][1] += 1
        if row["cells"][PACKAGE_COLUMN["LQFP64"]] == str(pin):
            stats["gpio"][0] += 1
        else:
            drift.append(f"{name}: 封装图={pin} 表1={row['cells'][PACKAGE_COLUMN['LQFP64']]}")
        bad = [t for t in row["digital"] if not DIGITAL.match(t)]
        if bad:
            drift.append(f"{name}: 复用功能词形异常 {bad}")
        io_power = {"B00": "VIO_B00", "B01": "VIO_B01"}.get(row["io_power"], row["io_power"])
        row2 = gpio2.get(name)
        table.append((pin, name, kind, io_power, " ".join(row["digital"]),
                      " ".join(row2["digital"]) if row2 else "",
                      " ".join(row["analog"])))
    for name in sorted(set(gpio1) - set(drawing)):
        if gpio1[name]["cells"][PACKAGE_COLUMN["LQFP64"]] != "-":
            drift.append(f"{name}: 表 1 有 LQFP64 脚号，封装图无此脚")

    for row in table1:
        cell = row["cells"][PACKAGE_COLUMN["LQFP64"]]
        if not POWER_NAME.match(row["name"]) or cell == "-":
            continue
        stats["power"][1] += 1
        if drawing.get(row["name"]) == [int(cell)]:
            stats["power"][0] += 1
        else:
            drift.append(f"{row['name']}: 封装图={drawing.get(row['name'])} 表1={cell}")

    if [t[0] for t in table] != list(range(1, 65)):
        drift.append("封装图转录表不是 1..64 连续 64 脚")
    return table, drift, stats


def render(table, ds_revision):
    buf = io.StringIO()
    buf.write("# pinout-hpm5361-lqfp64.csv —— HPM5361 LQFP64 引脚表(chips/ 芯片事实件, 2026-12-30 归位)\n")
    buf.write("# 生成物，勿手编；再生=python3 chips/hpm5361-lqfp64/pinout_gen.py <DS.pdf> --check 本文件(REGEN≡DISK 门)\n")
    buf.write(f"# 真源: HPM5300 数据手册 {ds_revision} §2.2 图 3 + §2.4 表 1(SOC PINMUX)/表 2(SOC IOMUX)\n")
    buf.write("# 谱系: 前身=xiaozu-hpm 家族金样本 pinout-hpm5361icf1-lqfp64.csv(md5=797b3eba916ac9634cafb69380e38523,\n")
    buf.write("#   对照门 PASS 锚定=pinplan 时代)=pdfx/workflow/ref-pinout64.csv 拷贝律原件; 内建对照门=封装图 3 目读\n")
    buf.write("#   转录×表 1 抽取逐脚对拍; pdfx m5 crosscheck 62/64 分歧=56/57 合并脚名两表各自为真(合名归一候拍)\n")
    buf.write("# type: gpio/power/ground/io_power/analog_power/vref_p/vref_n/xtal/reset_n/wakeup/dcdc/pmc_power/cap\n")
    buf.write("# io_power=IO 电源域  alt=数字复用功能(括号内 ALT 号)  alt_iomux=PY 组常电域第二套复用  analog=模拟功能\n")
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["pin", "name", "type", "io_power", "alt", "alt_iomux", "analog"])
    writer.writerows(table)
    return buf.getvalue()


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("datasheet")
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--out", metavar="CSV", help="写入 CSV（缺省打印到 stdout）")
    mode.add_argument("--check", metavar="CSV",
                      help="与现有 CSV 逐字比对，漂移则退出 1（REGEN≡DISK 门）")
    args = ap.parse_args()

    tokens = table_tokens(args.datasheet)
    table1, table2 = split_tables(tokens)
    table, drift, stats = build_lqfp64(
        parse_rows(table1, ROW_NAME), parse_rows(table2, PIN_NAME))
    gpio = sum(1 for t in table if t[2] == "gpio")
    revision = datasheet_revision(args.datasheet)
    text = render(table, revision)

    print(f"PINOUT: {'FAIL' if drift else 'PASS'} package=LQFP64 pins=64 gpio={gpio} "
          f"crosscheck=gpio:{stats['gpio'][0]}/{stats['gpio'][1]} "
          f"power:{stats['power'][0]}/{stats['power'][1]} "
          f"iomux_rows={sum(1 for t in table if t[5])} ds={revision}")
    if drift:
        for line in drift:
            print("  drift: " + line)
        return 1

    if args.out:
        with open(args.out, "w", encoding="utf-8") as fh:
            fh.write(text)
        print(f"PINOUT-WRITE: {args.out} rows={len(table)}")
    elif args.check:
        with open(args.check, encoding="utf-8") as fh:
            on_disk = fh.read()
        if on_disk != text:
            print(f"PINOUT-REGEN: FAIL drift={args.check} 与手册抽取结果不一致")
            return 1
        print(f"PINOUT-REGEN: PASS zero-drift file={args.check}")
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
