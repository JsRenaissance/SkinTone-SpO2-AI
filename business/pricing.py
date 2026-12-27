"""판매가를 낮추는 방법과, 파는 방식을 바꿨을 때 필요한 규모를 계산한다.

    python business/pricing.py   # results_pricing.csv 갱신
"""
import csv
import math

from feasibility import FDA_COSTS, HERE, KRW_PARTS, USD_PARTS, evaluate, load_assumptions, payback

YEARS = 3


def parts(a, units):
    """(1대당 투자비, 1대당 원가·배송비, 판매가 중 남는 비율). 투자비에는 YEARS년 치 시설 등록비를 넣는다."""
    r = evaluate(a)
    keep = 1 - a["referral_fee"] - a["return_rate"] - a["ads_rate"]
    fixed = r["fixed"] + (YEARS - 1) * a["fda_registration"]
    return fixed / units, a["price"] * keep - r["margin"], keep


def min_price(a, units):
    """units대를 팔아 투자비를 회수할 수 있는 가장 낮은 판매가."""
    fixed, variable, keep = parts(a, units)
    return (fixed + variable) / keep


def main():
    a = load_assumptions()
    units = payback(a, YEARS)[0]
    fixed, variable, keep = parts(a, units)
    price = min_price(a, units)
    fda = (sum(a[k] for k in FDA_COSTS) + (YEARS - 1) * a["fda_registration"]) / units
    delivery = a["fulfillment"] + a["freight"]
    print(f"판매가 {price:.0f}달러의 구성 ({YEARS}년간 {units:,}대)")
    for name, v in [("FDA 심사·시험·등록", fda), ("판매 수수료·광고·반품", price * (1 - keep)),
                    ("제품 원가·관세", variable - delivery), ("배송", delivery), ("개발비·전파 인증", fixed - fda)]:
        print(f"  {name}: {v:.1f}달러 ({v / price:.0%})")

    direct = {"referral_fee": 0, "ads_rate": 0}
    cases = [
        ("기준", {}, units),
        ("부품·조립비를 절반으로", {k: a[k] / 2 for k in USD_PARTS + KRW_PARTS}, units),
        ("광고비를 절반으로", {"ads_rate": a["ads_rate"] / 2}, units),
        ("임상시험비 10만 달러", {"fda_clinical": 100000}, units),
        ("아마존 대신 직접 공급 (수수료·광고비 없음)", direct, units),
        ("직접 공급 + 임상시험비 10만 달러", {**direct, "fda_clinical": 100000}, units),
        ("3년간 2만 대 판매", {}, 20000),
        ("FDA 심사 없이 웰니스 제품으로 판매", {k: 0 for k in FDA_COSTS}, units),
    ]
    with open(HERE / "results_pricing.csv", "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(["방법", "3년간 판매 수량", "가능한 판매가(달러)"])
        for name, change, n in cases:
            p = min_price({**a, **change}, n)
            w.writerow([name, n, round(p)])
            print(f"  {name}: {p:.0f}달러")
        w.writerow([])
        w.writerow(["한 달 이용료(달러)", "평균 이용 기간(개월)", "필요한 환자 수"])
        for fee in (10, 20):
            for months in (12, 24, 36):
                need = math.ceil(fixed * units / (fee * months - variable))
                w.writerow([fee, months, need])
                print(f"  이용료 {fee}달러 × {months}개월: 환자 {need:,}명")


if __name__ == "__main__":
    main()
