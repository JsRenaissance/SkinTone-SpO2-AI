"""미국 판매를 가정한 손익분기 수량과 민감도 계산.

assumptions.csv의 값을 바꾸고 다시 실행하면 results.csv와 docs/breakeven.png가 갱신된다.
    python business/feasibility.py
"""
import csv
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager

HERE = Path(__file__).resolve().parent
KRW_PARTS = ("other_parts", "case_molding", "assembly", "packaging")
USD_PARTS = ("sensor_spo2", "sensor_color", "ble_chip", "display")
DEV_COSTS = ("dev_pcb", "dev_firmware", "dev_case", "dev_mold", "dev_prototype", "dev_misc", "fcc")
FDA_COSTS = ("fda_review", "fda_registration", "fda_testing")


def load_assumptions():
    with open(HERE / "assumptions.csv", encoding="utf-8-sig", newline="") as f:
        return {r["key"]: float(r["value"]) for r in csv.DictReader(f)}


def evaluate(a):
    """가정 a로 1대 원가(원), 1대당 남는 돈(달러), 초기 투자비(달러), 손익분기 수량을 계산한다."""
    rate = a["exchange_rate"]
    unit_krw = sum(a[k] for k in USD_PARTS) * rate + sum(a[k] for k in KRW_PARTS)
    landed = unit_krw * (1 + a["spare_rate"]) / rate * (1 + a["tariff"])
    margin = (a["price"] * (1 - a["referral_fee"] - a["return_rate"])
              - a["fulfillment"] - a["ads"] - a["freight"] - landed)
    fda = sum(a[k] for k in FDA_COSTS)
    fixed = sum(a[k] for k in DEV_COSTS) / rate + fda
    breakeven = math.ceil(fixed / margin) if margin > 0 else None
    return dict(unit_krw=unit_krw, margin=margin, fixed=fixed, fda_share=fda / fixed, breakeven=breakeven)


def scenarios(a):
    parts_down = {k: a[k] * 0.91 for k in USD_PARTS + KRW_PARTS}
    return [
        ("시험비 범위의 최댓값 (16만 달러)", {"fda_testing": 160000}),
        ("광고비 12 → 30달러", {"ads": 30}),
        ("관세 12.5 → 37.5%", {"tariff": 0.375}),
        ("기준", {}),
        ("원가 9% 추가 절감", parts_down),
        ("광고비 12 → 8달러", {"ads": 8}),
        ("판매가 149 → 169달러", {"price": 169}),
        ("판매가 149 → 99달러", {"price": 99}),
        ("시험비 범위의 최솟값 (6.3만 달러)", {"fda_testing": 63000}),
    ]


def combined_scenarios():
    """여러 조건이 함께 바뀌는 경우. 표에만 쓰고 그래프에는 넣지 않는다."""
    return [
        ("잘 풀릴 때 (시험비 6.3만 달러, 광고비 8달러)", {"fda_testing": 63000, "ads": 8}),
        ("비용이 늘 때 (시험비 16만 달러, 광고비 30달러)", {"fda_testing": 160000, "ads": 30}),
    ]


def payback(a, years):
    """해마다 드는 FDA 등록비를 더해 years년 안에 회수할 총 판매량과 월 판매량을 계산한다."""
    r = evaluate(a)
    total = math.ceil((r["fixed"] + (years - 1) * a["fda_registration"]) / r["margin"])
    return total, math.ceil(total / (12 * years))


def draw(rows, path):
    installed = {f.name for f in font_manager.fontManager.ttflist}
    for name in ("Malgun Gothic", "AppleGothic", "NanumGothic", "Noto Sans CJK KR", "Noto Sans CJK JP"):
        if name in installed:
            plt.rcParams["font.family"] = name
            break
    rows = sorted(rows, key=lambda r: r[1])
    base = next(v for n, v in rows if n == "기준")
    fig, ax = plt.subplots(figsize=(9, 5), dpi=160)
    ax.barh([r[0] for r in rows], [r[1] for r in rows], height=0.55,
            color=["#257de0" if r[0] == "기준" else "#c3c2b7" for r in rows])
    for i, (name, value) in enumerate(rows):
        diff = "" if name == "기준" else f"  ({value - base:+,})"
        ax.text(value + 25, i, f"{value:,}대{diff}", va="center", fontsize=10, color="#191919")
    ax.set_xlim(0, max(r[1] for r in rows) * 1.2)
    ax.set_title("손익분기 수량은 부품값보다 판매가·시험비·광고비에 크게 좌우된다",
                 loc="left", fontsize=13, color="#191919", pad=12)
    ax.tick_params(axis="y", length=0, labelsize=10, labelcolor="#191919")
    ax.xaxis.set_visible(False)
    for side in ("top", "right", "bottom", "left"):
        ax.spines[side].set_visible(False)
    fig.tight_layout()
    fig.savefig(path)


def main():
    a = load_assumptions()
    base = evaluate(a)
    print(f"1대 원가 {base['unit_krw']:,.0f}원 · 1대당 남는 돈 {base['margin']:.2f}달러 · "
          f"초기 투자비 {base['fixed']:,.0f}달러 (FDA {base['fda_share']:.0%}) · 손익분기 {base['breakeven']:,}대")
    rows = []
    with open(HERE / "results.csv", "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(["시나리오", "1대당 남는 돈(달러)", "초기 투자비(달러)", "손익분기 수량"])
        for name, change in scenarios(a):
            r = evaluate({**a, **change})
            w.writerow([name, round(r["margin"], 2), round(r["fixed"]), r["breakeven"] or "불가"])
            print(f"  {name}: {r['breakeven']}")
            if r["breakeven"]:
                rows.append((name, r["breakeven"]))
        for name, change in combined_scenarios():
            r = evaluate({**a, **change})
            w.writerow([name, round(r["margin"], 2), round(r["fixed"]), r["breakeven"] or "불가"])
            print(f"  {name}: {r['breakeven']}")
    for years in (1, 2, 3):
        total, monthly = payback(a, years)
        print(f"  {years}년 안에 회수: 총 {total:,}대, 한 달 {monthly}대")
    draw(rows, HERE.parent / "docs" / "breakeven.png")


if __name__ == "__main__":
    main()
