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
DEV_COSTS = ("dev_pcb", "dev_firmware", "dev_case", "dev_mold", "dev_prototype", "dev_misc")
FDA_COSTS = ("fda_review", "fda_registration", "fda_testing", "fda_clinical")
NO_SOURCE = KRW_PARTS + ("freight", "dev_prototype", "dev_misc")  # 공개 자료를 찾지 못한 비용


def load_assumptions():
    with open(HERE / "assumptions.csv", encoding="utf-8-sig", newline="") as f:
        return {r["key"]: float(r["value"]) for r in csv.DictReader(f)}


def evaluate(a):
    """가정 a로 1대 원가(원), 1대당 남는 돈(달러), 초기 투자비(달러), 손익분기 수량을 계산한다."""
    rate = a["exchange_rate"]
    unit_krw = sum(a[k] for k in USD_PARTS) * rate + sum(a[k] for k in KRW_PARTS)
    landed = unit_krw * (1 + a["spare_rate"]) / rate * (1 + a["tariff"])
    margin = (a["price"] * (1 - a["referral_fee"] - a["return_rate"] - a["ads_rate"])
              - a["fulfillment"] - a["freight"] - landed)
    fda = sum(a[k] for k in FDA_COSTS)
    fixed = sum(a[k] for k in DEV_COSTS) / rate + a["fcc"] + fda
    breakeven = math.ceil(fixed / margin) if margin > 0 else None
    return dict(unit_krw=unit_krw, margin=margin, fixed=fixed, fda_share=fda / fixed, breakeven=breakeven)


def scenarios(a):
    """한 가지 조건만 바꾼다. 바꾸는 폭은 출처에 나온 범위를 쓴다 (근거: docs/BUSINESS.md)."""
    return [
        ("판매가 99달러 (앱 연동 제품 수준)", {"price": 99}),
        ("임상시험비 10만 달러 (간단한 시험)", {"fda_clinical": 100000}),
        ("시험비 16만 달러 (범위의 최댓값)", {"fda_testing": 160000}),
        ("시험비 6.3만 달러 (범위의 최솟값)", {"fda_testing": 63000}),
        ("반품률 15%", {"return_rate": 0.15}),
        ("반품률 5%", {"return_rate": 0.05}),
        ("관세 37.5% (인상안 최대)", {"tariff": 0.375}),
        ("광고비 12.8% (상위 25%)", {"ads_rate": 0.128}),
        ("광고비 8.1% (하위 25%)", {"ads_rate": 0.081}),
        ("환율 1,280원 (가장 낮은 전망)", {"exchange_rate": 1280}),
        ("환율 1,431원 (2026년 평균)", {"exchange_rate": 1431.3}),
        ("근거 없는 비용을 모두 2배로", {k: a[k] * 2 for k in NO_SOURCE}),
        ("기준", {}),
    ]


def combined_scenarios():
    """여러 조건이 함께 바뀌는 경우. 표에만 쓰고 그래프에는 넣지 않는다."""
    return [
        ("유리할 때", {"fda_clinical": 100000, "fda_testing": 63000, "return_rate": 0.05, "ads_rate": 0.081}),
        ("불리할 때", {"fda_testing": 160000, "return_rate": 0.15, "ads_rate": 0.128, "tariff": 0.375}),
        ("임상시험비가 최댓값일 때 (250만 달러)", {"fda_clinical": 2500000}),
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
    fig, ax = plt.subplots(figsize=(9.6, 6), dpi=160)
    ax.barh([r[0] for r in rows], [r[1] for r in rows], height=0.55,
            color=["#257de0" if r[0] == "기준" else "#c3c2b7" for r in rows])
    for i, (name, value) in enumerate(rows):
        diff = "" if name == "기준" else f"  ({value - base:+,})"
        ax.text(value + 60, i, f"{value:,}대{diff}", va="center", fontsize=10, color="#191919")
    ax.set_xlim(0, max(r[1] for r in rows) * 1.2)
    ax.set_title("환율보다 판매가와 임상시험비가 손익분기를 좌우한다",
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
