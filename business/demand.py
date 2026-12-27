"""경쟁 제품의 가격과 월 판매량을 필요한 판매량과 비교한다.

    python business/demand.py   # docs/demand.png 갱신
"""
import csv

import matplotlib.pyplot as plt
from matplotlib import font_manager

from feasibility import HERE, evaluate, load_assumptions, payback

BLUE, GRAY, INK, INK2, GRID = "#257de0", "#8a897f", "#191919", "#666666", "#e6e6e6"


def zero_margin_price(a):
    """한 대를 팔아 남는 돈이 0이 되는 판매가."""
    keep = 1 - a["referral_fee"] - a["return_rate"] - a["ads_rate"]
    return a["price"] - evaluate(a)["margin"] / keep


def main():
    a = load_assumptions()
    with open(HERE / "demand.csv", encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    for r in rows:
        for k in ("price_low", "price_high", "units_low", "units_high"):
            r[k] = float(r[k])
    low = [r for r in rows if r["group"] == "보급형"]
    high = [r for r in rows if r["group"] == "고가형"]
    zero, need = zero_margin_price(a), payback(a, 3)[1]
    avg = sum(r["price_low"] for r in low) / len(low)
    print(f"남는 돈이 0이 되는 판매가 {zero:.2f}달러 · 필요한 월 판매량 {need}대")
    print(f"보급형 {len(low)}개: 월 {sum(r['units_low'] for r in low):,.0f}대, 평균 {avg:.2f}달러, "
          f"이 가격에 팔면 1대당 {evaluate({**a, 'price': avg})['margin']:.2f}달러")
    print(f"고가형 {len(high)}개: 월 {sum(r['units_low'] for r in high):,.0f}~{sum(r['units_high'] for r in high):,.0f}대")

    installed = {f.name for f in font_manager.fontManager.ttflist}
    for name in ("Malgun Gothic", "AppleGothic", "NanumGothic", "Noto Sans CJK KR", "Noto Sans CJK JP"):
        if name in installed:
            plt.rcParams["font.family"] = name
            break
    fig, ax = plt.subplots(figsize=(9.6, 5.6), dpi=160)
    ax.axvspan(0, zero, color="#f1f0ea", zorder=0)
    ax.text(zero + 5, 32000, f"회색 구간: 약 {zero:.0f}달러 이하에서는\n팔아도 남는 돈이 없음", fontsize=10, color=INK2, va="top")
    ax.scatter([r["price_low"] for r in low], [r["units_low"] for r in low], s=70, color=GRAY,
               edgecolor="white", linewidth=1.5, zorder=3)
    ax.text(zero + 5, 5200, "많이 팔리는 보급형 10개\n(월 3,000~20,000대)", fontsize=10, color=INK, va="center")
    for r in high:
        x, y = (r["price_low"] + r["price_high"]) / 2, (r["units_low"] * r["units_high"]) ** 0.5
        ax.errorbar(x, y, xerr=[[x - r["price_low"]], [r["price_high"] - x]],
                    yerr=[[y - r["units_low"]], [r["units_high"] - y]], fmt="o", ms=9, color=GRAY,
                    mec="white", mew=1.5, elinewidth=1.4, zorder=3)
        ax.text(x + 4, r["units_high"] * 1.12, f"{r['product']}\n월 {r['units_low']:.0f}~{r['units_high']:.0f}대 이상",
                fontsize=10, color=INK, va="bottom", ha="center")
    ax.scatter([a["price"]], [need], s=110, color=BLUE, edgecolor="white", linewidth=1.5, zorder=5)
    ax.text(a["price"] - 6, need, f"필요한 판매량\n149달러, 월 {need}대", fontsize=10.5, color=INK, va="center", ha="right")
    ax.set_yscale("log")
    ax.set_ylim(35, 40000)
    ax.set_xlim(0, 330)
    ax.set_yticks([100, 1000, 10000])
    ax.set_yticklabels(["100대", "1,000대", "10,000대"])
    ax.set_xticks([0, 50, 100, 150, 200, 250, 300])
    ax.set_xticklabels([f"{x}달러" for x in (0, 50, 100, 150, 200, 250, 300)])
    ax.minorticks_off()
    ax.grid(axis="y", color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0, labelsize=10, labelcolor=INK2)
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color(GRID)
    ax.set_xlabel("판매가", color=INK2)
    ax.set_title("많이 팔리는 가격대에서는 남지 않고, 남는 가격대는 시장이 작다", loc="left", fontsize=13, color=INK, pad=22)
    ax.text(0, 1.02, "아마존 미국의 월 판매량 (세로축은 로그 눈금)", transform=ax.transAxes, fontsize=10, color=INK2)
    fig.tight_layout()
    fig.savefig(HERE.parent / "docs" / "demand.png")


if __name__ == "__main__":
    main()
