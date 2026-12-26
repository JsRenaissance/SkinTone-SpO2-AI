# 사업성 검토: 소형 제품으로 만들어 미국에 판다면

[← README](../README.md)

졸업작품을 소형 제품으로 만들어 판매한다고 **가정하고** 손익분기 수량을 계산했습니다. 실제 견적이나 판매 실적이 아니며, 절반가량의 입력값은 가정입니다.

## 결론: 양산은 보류하고 검증부터

**아직 사업성이 있다고 볼 수 없습니다.** 많이 팔리면 남는 구조이지만, 149달러를 받을 근거(보정 효과)와 그만큼 팔린다는 근거(수요)가 없습니다.

- 149달러에 팔면 **약 1,800대**를 팔아야 초기 투자비를 회수합니다. 2년 안에 회수하려면 2년 차 FDA 시설 등록비까지 더해 1,984대, 매달 83대씩 팔아야 합니다.
- 보정 효과를 증명하지 못해 앱 연동 제품 수준인 99달러에 팔면 손익분기는 **약 3,500대**로 늘어납니다.
- 투자비의 **87%가 FDA 심사·시험 비용**입니다. 부품을 바꿔 원가를 9% 낮춰도 손익분기는 40대만 줄었습니다(1,858 → 1,818대). 아래 그래프의 '원가 9% 추가 절감'은 여기서 더 낮췄을 때의 결과입니다.

<p align="center"><img src="breakeven.png" width="720" alt="조건별 손익분기 수량"></p>

각 막대는 기준에서 한 가지 조건만 바꾼 결과입니다. 관세 37.5%는 현재 12.5%에 제안된 최대 인상폭 25%p를 더한 값입니다.

### 상황별 손익분기

| 상황 | 바뀐 조건 | 손익분기 |
| :--- | :--- | ---: |
| 잘 풀릴 때 | 시험비 6.3만 달러, 광고비 8달러 | 1,179대 |
| 기준 | 시험비 11.15만 달러, 광고비 12달러 | 1,818대 |
| 비용이 늘 때 | 시험비 16만 달러, 광고비 30달러 | 3,062대 |
| 싸게 팔 때 | 판매가 99달러 | 3,498대 |

### 다시 검토할 조건

네 가지가 확인되면 양산을 다시 검토합니다.

| 조건 | 지금 상태 | 통과 기준 |
| :--- | :--- | :--- |
| 보정 효과 | 기준 장비와 비교하지 않음 | 어두운 피부톤에서 보정 후 오차가 줄어드는 것을 확인 |
| 피부톤 판별 | 사진으로만 시험함 | 실제 컬러 센서로도 판별되는 것을 확인 |
| 수요 | 조사하지 않음 | 한 달 83대를 팔 수 있다는 근거 확보 |
| 시험비 | 공개 자료의 예상치 | 시험 기관 견적으로 손익분기를 다시 계산 |

## 시장과 가격

피부톤에 따른 측정 오차가 문제가 되는 고객이 많고 구매력이 있는 시장으로 미국을 골랐습니다.

| 국가 | 흑인 인구 | 출처 |
| :--- | ---: | :--- |
| 미국 | 4,920만 명 (2024) | [Pew Research](https://www.pewresearch.org/short-read/2024/01/18/key-facts-about-black-americans/) |
| 영국 | 249만 명 (2021/22) | [Wikipedia](https://www.Wikipedia.org/wiki/Black_Briton) |
| 캐나다 | 150만 명 (2021) | [캐나다 법무부](https://justice.gc.ca/eng/rp-pr/jr/obpccjsce-spnsjpcce/populations.html) |

판매가는 FDA 허가 제품보다 조금 낮은 149달러로 정했습니다.

| 제품 | 가격 | 구분 |
| :--- | ---: | :--- |
| [Zacurate 500BL](https://www.amazon.com/Pulse-Oximeter/s?k=Pulse+Oximeter) | 13.99달러 | 기본형 |
| [Wellue 손가락형](https://wellnaturalhealth.com/the-8-best-home-pulse-oximeters-of-2026/) | 70~110달러 | 앱 연동 |
| [Nonin TruO2](https://homechroma.com/best-pulse-oximeter-for-home-use/) | 150~180달러 | FDA 허가 |
| [Masimo MightySat Medical](https://copdnewstoday.com/news/fda-clears-1st-otc-pulse-oximeter-home-use-medical-device/) | 299.99달러 | FDA 허가 |

## 원가 절감의 효과

| | 1대 원가 | 손익분기 |
| :--- | ---: | ---: |
| 처음 구성 | 24,371원 | 1,858대 |
| 센서 변경 후 (기준) | 22,180원 | 1,818대 |

컬러 센서를 TCS34725에서 VEML3328로 바꾸고, MAX30102는 품절 상품의 참고 단가 대신 제조사 공시 가격을 적용했습니다. 센서를 바꾸면 펌웨어를 수정하고 피부톤 판별을 다시 시험해야 합니다.

## 한계

- **시험비가 더 커질 수 있습니다.** FDA의 2025년 지침 초안은 피부색이 다양한 [참가자 150명 규모의 시험](https://www.tctmd.com/news/fda-issues-draft-guidance-improving-skin-tone-disparities-pulse-oximeters)을 권고합니다. 여기서 쓴 시험비는 이 기준을 반영했다고 보기 어렵습니다.
- **보정 효과를 검증하지 않았습니다.** 이미 여러 피부톤에서 시험했다고 알리는 경쟁 제품도 있습니다.
- 펌웨어·앱·서버를 직접 개발한다고 보고 인건비를 뺐습니다. 세금, 재고 보관료, 이듬해 이후의 FDA 등록비도 뺐습니다.
- 부품 단가는 1,000개 기준 값을 모든 판매 수량에 똑같이 적용했습니다.

## 재현 방법

입력값과 출처는 [`business/assumptions.csv`](../business/assumptions.csv)에 있고, `type` 열에 조사한 값과 가정한 값을 구분했습니다.

```bash
pip install matplotlib
python business/feasibility.py   # results.csv와 docs/breakeven.png 갱신
```

수식이 들어 있는 [엑셀 파일](../business/feasibility.xlsx)에서는 국내 판매와 미국 판매를 함께 비교할 수 있습니다.
