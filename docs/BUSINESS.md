# 사업성 검토: 소형 제품으로 만들어 미국에 판다면

[← README](../README.md)

졸업작품을 소형 제품으로 만들어 미국에 판다고 **가정한 대략적인 검토**입니다. 실제 견적이나 판매 실적이 아닙니다. 정확한 수량을 맞히는 것보다 **어떤 근거로 기준을 세웠고, 그 기준으로 무엇을 판단했는지**를 보이는 것이 목적입니다.

## 결론: 양산은 보류하고 검증부터

- 기준 조건에서 **약 5,700대**를 팔아야 초기 투자비를 회수합니다. 조건을 유리하게 바꾸면 약 2,600대, 불리하게 바꾸면 약 8,300대입니다.
- 시장을 확인하니 **많이 팔리는 8\~40달러대에서는 남는 돈이 없고, 남는 가격대는 시장이 작았습니다.** 필요한 판매량(한 달 171대)은 가장 가까운 경쟁 제품의 판매량과 비슷한 수준입니다.
- **그만큼 계속 팔린다는 근거와, 149달러를 받을 근거(보정 효과)가 없어** 보류로 판단했습니다.
- 초기 투자비의 **93%가 FDA 심사·시험·등록 비용**입니다. 부품값을 줄여도 가격은 크게 내려가지 않습니다.
- 다시 검토하려면 **보정 효과를 먼저 검증하고, 아마존에서 기기를 파는 대신 병원의 원격 환자 관리에 공급하는 방향**이 낫다고 봤습니다.

## 1. 계산 기준과 근거

기준은 세 가지 원칙으로 정했습니다.

1. **공개 자료가 있으면 그 값을 씁니다.** 범위로 나오면 어느 값을 왜 골랐는지 적습니다.
2. **하루의 값이 아니라 판매할 시기의 값을 씁니다.** 만들어 파는 시기를 2027년으로 보고 환율과 FDA 요금을 맞췄습니다.
3. **자료를 찾지 못한 값은 가정이라고 밝히고, 2배로 바꿔도 결론이 같은지 확인합니다.**

### 환율: 1달러 1,320원

환율은 하루 단위로 크게 움직여 특정 날짜의 값을 쓰지 않았습니다. 2026년에도 [7월 2일 1,555.8원에서 연말 1,330원대](https://www.theconnectmoney.com/ko-kr/articles/4841)까지 바뀌었습니다. 제품을 만들어 파는 시기가 2027년이므로, **2027년 연평균 전망을 낸 4개 기관의 평균**을 썼습니다.

| 기관 | 2027년 연평균 전망 |
| :--- | ---: |
| iM증권 | 1,280원 |
| 한국투자증권 | 1,320원 |
| [KB국민은행](https://kbthink.com/investment/fx/monthly/261126-1.html) | 1,320원 |
| [하나증권](https://file.hanaw.com/download/research/FileServer/WEB/economy/economy/2026/11/24/FX_2027outlook_20261125.pdf) | 1,358원 |
| **평균** | **1,319.5원 → 1,320원 적용** |

전망이 틀릴 수 있어 가장 낮은 전망(1,280원)과 [2026년 평균(1,431.3원)](https://biz.heraldcorp.com/article/10980213)으로도 계산했습니다. 손익분기는 5,674\~5,766대로 거의 같았습니다. 판매 수입과 투자비의 대부분이 달러라, 환율은 원화로 내는 개발비와 부품 일부에만 영향을 주기 때문입니다.

### 판매 시장과 가격: 미국, 149달러

| 기준 | 정한 이유 | 근거 |
| :--- | :--- | :--- |
| 미국 | 피부톤에 따른 오차가 문제가 되는 고객이 많음. 흑인 인구가 미국 4,920만, 영국 249만, 캐나다 150만 명 | [Pew Research](https://www.pewresearch.org/short-read/2024/01/18/key-facts-about-black-americans/), [Wikipedia](https://www.Wikipedia.org/wiki/Black_Briton), [캐나다 법무부](https://justice.gc.ca/eng/rp-pr/jr/obpccjsce-spnsjpcce/populations.html) |
| 149달러 | 보정 효과를 내세우려면 FDA 심사를 받은 제품과 경쟁해야 함. 그중 낮은 가격대인 Nonin TruO2(자료에 따라 150\~240달러)보다 조금 낮게 정함 | [Home Chroma](https://homechroma.com/best-pulse-oximeter-for-home-use/), [BestRatedDocs](https://bestrateddocs.com/best-pulse-oximeters/) |
| 99달러 (비교용) | 보정 효과를 증명하지 못하면 앱 연동 제품(70\~110달러)과 경쟁한다고 봄 | [Well Natural Health](https://wellnaturalhealth.com/the-8-best-home-pulse-oximeters-of-2026/) |

### 비용을 나눈 기준

손익분기는 "몇 대를 팔아야 처음 쓴 돈을 되찾는가"이므로, 판매량과 관계없이 **처음 한 번 드는 돈**(초기 투자비)과 **한 대를 팔 때마다 드는 돈**(1대당 비용)으로 나눴습니다.

> 손익분기 수량 = 초기 투자비 ÷ 한 대를 팔 때 남는 돈

**초기 투자비: 397,943달러**

| 항목 | 정한 값 | 그렇게 정한 이유 | 근거 |
| :--- | ---: | :--- | :--- |
| 임상시험 | 250,000달러 | 정확도는 사람을 대상으로 한 시험으로 보여야 함. 공개된 범위(25만\~250만 달러)의 최솟값 | [Cove 보고서](https://pathway.coveqms.com/example.pdf), [FDA 지침 초안](https://www.fda.gov/media/184896/download) |
| 전기 안전·생체적합성 등 시험 | 100,000달러 | 같은 자료에 나온 평균. 범위는 6.3만\~16만 달러 | [Cove 보고서](https://pathway.coveqms.com/example.pdf) |
| FDA 심사 수수료 | 7,163달러 | 2027 회계연도 소기업 요금 | [FDA](https://www.fda.gov/industry/fda-user-fee-programs/medical-device-user-fee-amendments-mdufa-fees) |
| FDA 시설 등록비 | 13,785달러 | 2027 회계연도 요금. 소기업 할인이 없음 | [Registrar Corp](https://www.registrarcorp.com/blog/medical-devices/medical-device-registration/fda-medical-device-user-fees-fy-2027/) |
| 미국 전파 인증 | 9,950달러 | 인증받은 모듈이 아니라 칩을 직접 쓰는 구성이라, 블루투스 송신기 인증(7,900\~12,000달러)의 중간 | [Compliance Testing](https://compliancetesting.com/fcc-certification-faqs/fcc-certification-cost/) |
| 기판 설계 | 450만 원 | 무선 기기 4층 기판 300만\~600만 원의 중간 | [한국전자기술](https://k-rnd.com/pcb-design-cost/) |
| 케이스 설계 | 500만 원 | 소형 기기 300만\~1,000만 원 중 단순한 형태로 봄 | [한국전자기술](https://k-rnd.com/mechanical-design-cost/) |
| 금형 | 1,000만 원 | 600만\~5,000만 원 중 단순한 구조로 봄 | [글룩랩](https://glucklab.com/notes/geo200-111-tooling-amortization-cashflow-working-capital-hardware/) |
| 시제품, 포장 디자인 등 | 300만 원 | 자료를 찾지 못한 가정 | |

> **시험비 근거의 한계:** Cove 보고서는 FDA 공개 기록을 바탕으로 소프트웨어가 만든 초안이고, 비용은 견적이 아닌 대략적인 계획 수치라고 스스로 밝히고 있습니다. 임상시험비와 시험비를 합친 35만 달러가 투자비의 88%이므로, 이 값이 바뀌면 손익분기도 크게 바뀝니다(2장). 그래서 시험 기관의 견적을 양산 판단 기준에 넣었습니다(4장).

**1대당 비용: 149달러에 팔면 69.34달러가 남음**

| 항목 | 정한 값 | 그렇게 정한 이유 | 근거 |
| :--- | ---: | :--- | :--- |
| 판매 수수료 | 판매가의 15% | 아마존에서 판다고 봄. 건강용품 요율 | [Marketplace Officer](https://www.marketplaceofficer.com/blog/amazon-seller-fees) |
| 광고비 | 판매가의 11.4% | 아마존 미국 건강용품 판매 계정의 총매출 대비 광고비 | [Eva Research](https://eva.guru/research/state-of-amazon-ads-1m-20m-brands-2026/) |
| 반품 | 판매가의 10% | 소비자 전자제품의 온라인 반품률. 반품된 제품은 다시 팔지 못한다고 봄 | [BigCommerce](https://www.bigcommerce.com/articles/ecommerce/returns) |
| 출고·배송 | 3.84달러 | 소형 제품 요금에 유류할증 포함 | [Atomix](https://www.atomixlogistics.com/blog/fba-fees-calculator-guide) |
| 전자부품 | 9.92달러 | 1,000개를 살 때의 단가. 첫 발주를 1,000대로 봄 | [Analog Devices](https://www.analog.com/en/products/max30102.html), [LCSC](https://www.lcsc.com/product-detail/C509073.html), [ElectroPeak](https://electropeak.com/0-96-inch-i2c-oled-display-module-ssd1306) |
| 불량·예비분 | 원가의 10% | 양산 초기 불량률은 10% 이상일 수 있고, 안정되면 1\~3% | [Make](https://makezine.com/article/digital-fabrication/3d-printing-workshop/cost-manufacture-new-electronic-hardware-product/) |
| 관세 | 원가의 12.5% | 한국산 제품에 적용되는 총 관세율 | [Import Tariff Calculator](https://importtariffcalculator.com/country/south-korea/) |
| 기판·조립·포장·국제 운송 | 7,800원 + 2달러 | 자료를 찾지 못한 가정 | |

자료를 찾지 못한 비용을 **모두 2배로** 올리면 손익분기는 약 6,700대로 늘지만, 보류라는 결론은 같습니다.

## 2. 조건을 바꾼 결과

바꾸는 폭도 임의로 정하지 않고 자료에 나온 범위를 썼습니다. 광고비는 [150개 계정의 하위 25%와 상위 25% 경계(8.1%, 12.8%)](https://eva.guru/research/state-of-amazon-ads-1m-20m-brands-2026/), 반품률은 [아마존의 일반적인 범위(5\~15%)](https://redstagfulfillment.com/how-many-amazon-orders-get-returned/), 관세는 [추가로 제안된 최대 25%p](https://importtariffcalculator.com/country/south-korea/)입니다.

<p align="center"><img src="breakeven.png" width="720" alt="조건별 손익분기 수량"></p>

| 상황 | 바뀐 조건 | 손익분기 |
| :--- | :--- | ---: |
| 유리할 때 | 임상시험비 10만 달러, 시험비 6.3만 달러, 반품률 5%, 광고비 8.1% | 2,582대 |
| **기준** | | **5,740대** |
| 불리할 때 | 시험비 16만 달러, 반품률 15%, 광고비 12.8%, 관세 37.5% | 8,259대 |
| 보정 효과를 증명하지 못할 때 | 판매가 99달러 | 10,601대 |
| 임상시험비가 최댓값일 때 | 임상시험비 250만 달러 | 38,189대 |

## 3. 수요: 필요한 만큼, 계속 팔릴 수 있는가

손익분기는 "얼마나 팔아야 하는가"일 뿐이라, 실제 시장에서 **얼마나 팔리고 있는지**와 **앞으로도 팔릴지**를 따로 확인했습니다. 투자비를 3년 안에 회수하려면 한 달 171대를 팔아야 합니다.

### 지금 얼마나 팔리는가

전체 시장 규모보다 **같은 곳(아마존 미국)에서 파는 제품의 월 판매량**을 기준으로 삼았습니다. 시장 규모에는 병원용 장비가 섞여 있고, 조사 기관에 따라 2025년 미국 시장이 [7억 달러](https://www.openpr.com/news/4320882/united-states-pulse-oximeter-market-size-growth-latest-trends)에서 [15억 달러](https://www.marketsandmarkets.com/Market-Reports/geography/pulse-oximeter-market/us)까지 두 배 넘게 차이 나기 때문입니다.

<p align="center"><img src="demand.png" width="720" alt="경쟁 제품의 가격과 월 판매량"></p>

| 구분 | 가격 | 월 판매량 | 이 제품에 주는 의미 |
| :--- | ---: | ---: | :--- |
| 보급형 상위 10개 ([ASINSIGHT, 2026년 7월 추정](https://www.asinsight.com/report/US/pulse-oximeter-medical-grade)) | 8\~40달러 | 합계 약 72,000대 | 수요는 크지만, 이 제품은 **약 40달러 이하에서는 팔아도 남는 돈이 없음** |
| Nonin TruO2 (FDA 심사, [모든 피부톤에서 정확하다고 광고](https://www.amazon.com/masimo-mightysat/s?k=masimo+mightysat)) | 150\~240달러 | [50대](https://www.amazon.com/masimo-pulse-oximeter/s?k=masimo+pulse+oximeter)\~[200대](https://www.amazon.com/masimo-mightysat-fingertip-pulse-oximeter/s?k=masimo+mightysat+fingertip+pulse+oximeter) 이상 | 가장 가까운 경쟁 제품. 필요한 171대가 이 제품의 판매량과 비슷함 |
| Masimo MightySat (블루투스) | 240\~315달러 | [600대](https://www.amazon.com/wearable-pulse-oximeter/s?k=wearable+pulse+oximeter&page=2)\~[700대](https://www.amazon.com/best-pulse-oximeter/s?k=best+pulse+oximeter&page=3) 이상 | 병원용으로 알려진 브랜드의 판매량 |

- **많이 팔리는 가격대에서는 남지 않고, 남는 가격대는 시장이 작습니다.**
- 한 달 171대는 고가형 두 제품을 합친 판매량(650\~900대)의 약 19\~26%입니다. 알려지지 않은 새 브랜드가 바로 얻기 어려운 비율입니다.
- "피부톤에 상관없이 정확하다"는 점은 이미 Nonin이 내세우고 있어, 보정 기능만으로는 차별점이 되기 어렵습니다.

### 계속 팔릴 수 있는가

| 질문 | 확인한 내용 | 판단 |
| :--- | :--- | :--- |
| 시장이 유지되는가 | 코로나19 때 급증한 뒤 [2022\~2023년에 줄었다가](https://www.fortunebusinessinsights.com/industry-reports/pulse-oximeters-market-100528), 북미 시장은 2023년 9.1억에서 2024년 9.6억 달러로 회복. 미국 시장은 [2031년까지 해마다 약 5% 성장 전망](https://www.giiresearch.com/report/moi2097416-us-pulse-oximeters-market-share-analysis-industry.html) | 시장은 유지됨 |
| 필요한 사람이 충분한가 | 미국 흑인 [4,920만 명 중 성인 약 73%](https://www.pewresearch.org/short-read/2024/01/18/key-facts-about-black-americans/) × [COPD 유병률 3.5%](https://www.cdc.gov/nchs/data/databriefs/db529.pdf) = 약 126만 명. 3년간 6,137대는 이 중 약 0.5% | 대상은 충분함 |
| 다시 사는가 | 한 번 사면 오래 쓰고 소모품이 없음. 매달 새 고객을 171명씩 찾아야 함 | **약점** |
| 대신할 제품이 있는가 | [Apple Watch의 혈중 산소 기능이 2025년 8월 미국에서 재개](https://www.apple.com/newsroom/2025/08/an-update-on-blood-oxygen-for-apple-watch-in-the-us/)됨. 다만 [의료용으로 FDA 승인을 받은 기능은 아님](https://www.theregister.com/2025/08/14/apple_watch_revives_blood_oxygen/) | **약점** |

**결론: 시장은 계속 있지만, 이 제품이 한 달 171대씩 계속 팔린다는 근거는 찾지 못했습니다.** 통과하려면 COPD 환자와 보호자를 대상으로 한 설문이나 예약 판매로 구매 의사를 직접 확인해야 합니다.

## 4. 양산을 판단한 기준과 근거

**네 가지를 모두 통과하면 양산을 다시 검토하고, 하나라도 통과하지 못하면 보류**합니다. 하나라도 빠지면 149달러에 필요한 수량을 판다는 전제가 성립하지 않기 때문입니다.

| 조건 | 통과 기준 | 그렇게 정한 이유와 근거 | 지금 상태 |
| :--- | :--- | :--- | :--- |
| 보정 효과 | 전체 오차(Arms) 3% 미만. 피부톤 집단 간 편향 차이가 산소포화도 85% 초과에서 1.5% 미만, 70\~85%에서 3.5% 미만 | 149달러를 받을 유일한 이유임. 수치는 [FDA 지침 초안(2025.1.7)](https://www.fda.gov/media/184896/download)의 기준 | 기준 장비와 비교하지 않음 |
| 피부톤 판별 | 사진이 아니라 실제 컬러 센서로도 세 단계를 구분 | 판별이 틀리면 보정도 틀림. 모델은 사진으로만 학습함 ([모델 분석](MODEL.md)) | 센서로 시험하지 않음 |
| 수요 | 한 달 171대를 팔 수 있다는 근거 | 3년 안에 투자비를 회수하는 수량 (3년간 6,137대). 회수 기간 기준이 있는 미국 제조업체는 [2\~3년으로 정한 곳이 가장 많음](https://www.eia.gov/consumption/manufacturing/data/2022/pdf/Table8_7.pdf) | 공개 자료로 조사했지만 근거를 찾지 못함 (3장) |
| 시험비 | 시험 기관의 견적으로 다시 계산 | 투자비에서 가장 큰 항목인데 공개된 범위가 10배까지 벌어짐 | 공개 자료의 값 |

지금은 통과한 항목이 없어 **보류**로 판단했습니다.

## 5. 사업성을 높이려면

보류로 끝내지 않고, 무엇을 바꿔야 다시 검토할 수 있는지 정리했습니다. **가격을 낮추는 것 → 경쟁력을 갖추는 것 → 파는 방식을 바꾸는 것** 순서로 따져 보았습니다.

### 가격을 가장 많이 차지하는 것

3년간 6,137대를 판다고 볼 때 149달러의 구성입니다.

| 항목 | 금액 | 비중 |
| :--- | ---: | ---: |
| **FDA 심사·시험·등록** | 65달러 | **44%** |
| **판매 수수료·광고·반품** | 54달러 | **36%** |
| 제품 원가·관세 | 20달러 | 13% |
| 배송 | 6달러 | 4% |
| 개발비·전파 인증 | 4달러 | 3% |

부품이 아니라 **인증 비용과 파는 데 드는 비용이 80%입니다.** 그래서 싼 부품을 찾는 것으로는 가격을 크게 낮출 수 없습니다.

### 가격을 낮추는 방법

3년 안에 투자비를 회수할 수 있는 가장 낮은 판매가입니다.

| 방법 | 가능한 판매가 | 걸리는 점 |
| :--- | ---: | :--- |
| 부품·조립비를 절반으로 | 134달러 | 효과가 작음 |
| 광고비를 절반으로 | 137달러 | 새 브랜드를 알리기 더 어려움 |
| 임상시험비 10만 달러 | 111달러 | 간단한 시험으로 충분한지 FDA에 확인해야 함 |
| 아마존 대신 직접 공급 | 105달러 | 영업 비용이 새로 들지만 자료가 없어 넣지 못함 |
| 직접 공급 + 임상시험비 10만 달러 | 78달러 | 위의 두 가지를 모두 해결해야 함 |
| 3년간 2만 대 판매 | 73달러 | 한 달 556대. 지금 수요 근거로는 어려움 |
| FDA 심사 없이 웰니스 제품으로 판매 | 47달러 | [의료기기 수준의 정확도를 내세우면 규제 대상이 될 수 있어](https://fdaatty.com/fda-general-wellness-guidance-2026-what-wearable-and-digital-health-companies-can-and-cant-do-now/), 피부톤 보정이라는 장점을 제대로 말하기 어려움. 가격도 보급형(8\~40달러)보다 비쌈 |

정확도라는 장점을 지키면서 해 볼 수 있는 방법 중에는 **임상시험비를 줄이는 것과 파는 곳을 바꾸는 것**이 가장 효과가 큽니다.

### 경쟁 제품을 이기려면

| 비교 | 경쟁 제품 | 이 제품 | 필요한 것 |
| :--- | :--- | :--- | :--- |
| 정확도 근거 | Nonin은 [FDA 심사를 받고 모든 피부톤에서 정확하다고 설명](https://www.nonin.com/products/truo2-otc/) | 보정 효과를 검증하지 않음 | **기준 장비와 비교한 임상 근거** |
| 가족 공유 | [Masimo](https://www.mymasimo.com/products/home-health-kit/support/)와 [Wellue 계열 앱](https://findingdulcinea.com/best-wi-fi-connected-pulse-oximeters-with-alerts)도 제공 | 가족별 기록, 90% 미만일 때 보호자 메일 | 이미 있는 기능이라 차별점이 되기 어려움 |
| 가격 | FDA 심사를 받은 고가형은 150달러 이상 | 직접 공급하면 78\~105달러 가능 | **검증된 제품 중 낮은 가격** |

이길 수 있는 자리는 **피부톤별 정확도를 검증받은 제품 중 저렴한 것**입니다. 임상 근거가 없으면 이 자리에 들어갈 수 없으므로 검증이 가장 먼저입니다.

### 파는 방식: 병원의 원격 환자 관리

기기는 한 번 팔면 수입이 끝나 인증 비용을 회수하기 어렵습니다. 미국 공공 의료보험(메디케어)은 병원이 환자를 원격으로 관리하면 [기기 제공 명목으로 환자 한 명당 한 달 약 52달러](https://ccnhealth.com/articles/billing/cpt/99454)를 지급하므로, 매달 이용료를 받는 방식을 검토했습니다.

이용료는 원격 관리 플랫폼 요금([환자 한 명당 한 달 10\~50달러](https://ccnhealth.com/articles/blog/best-remote-patient-monitoring-companies-2026)) 중 낮은 쪽인 10달러와 20달러로 가정했습니다. 투자비와 기기값을 회수하는 데 필요한 환자 수입니다.

| 한 달 이용료 | 평균 12개월 이용 | 평균 24개월 이용 | 평균 36개월 이용 |
| ---: | ---: | ---: | ---: |
| 10달러 | 4,500명 | 1,984명 | 1,272명 |
| 20달러 | 1,984명 | 937명 | 613명 |

기기를 6,137대 파는 것보다 필요한 규모가 작습니다. 다만 서버 운영비, 병원 영업비, 의료 정보 보안 비용은 자료가 없어 넣지 못했으므로 실제로는 더 많은 환자가 필요합니다.

- **맞는 점:** 측정값을 앱과 서버로 보내고 알리는 구조를 이미 만들었습니다.
- **어려운 점:** [FDA 심사를 받은 기기여야 하고 측정값이 자동으로 전송되어야 합니다](https://reimburserpm.com/faq/). 이 시장에도 [Nonin 기기가 이미 공급되고 있어](https://www.tenovi.com/device/nonin-pulse-ox/) 경쟁이 없는 시장은 아닙니다.

### 다음 순서

1. **보정 효과 확인:** 기준 장비와 비교해 보정이 오차를 실제로 줄이는지 봅니다. 줄이지 못하면 여기서 멈춥니다.
2. **구매 의사 확인:** 원격 관리 업체와 병원에 가격과 필요한 기능을 묻습니다.
3. **임상 범위 확인:** 필요한 시험의 규모를 FDA에 문의하고 시험 기관의 견적을 받습니다.
4. **공급 방식 결정:** 직접 병원에 파는 대신, 이미 병원과 거래하는 원격 관리 업체에 기기를 공급하는 방식부터 검토합니다.

앞 단계를 통과하지 못하면 돈이 많이 드는 임상시험으로 넘어가지 않도록 순서를 정했습니다.

## 6. 한계

- **임상시험비가 가장 불확실합니다.** 시험비와 함께 초안 보고서 한 건에 기대고 있습니다. 기준값은 범위의 최솟값입니다. FDA 지침 초안은 참가자 150명 이상을 권고하므로 실제로는 더 들 수 있습니다. 이 초안은 아직 확정되지 않았습니다.
- **업체 블로그 자료가 섞여 있습니다.** 광고비, 반품률, 전파 인증비는 공식 통계가 아니라 업계 자료입니다.
- **수요는 공개 자료로만 확인했습니다.** 보급형 판매량은 분석 업체의 추정치이고, 고가형은 2026년 12월 검색 결과에 나온 아마존의 "지난달 구매" 표시(예: 200+)입니다. 표시가 검색할 때마다 달라 범위로 적었고, 아마존 밖의 판매(약국, 자사 사이트)는 빠져 있습니다.
- 목표 고객 수는 비히스패닉 흑인의 유병률을 흑인 전체에 적용한 어림값입니다. 실제로 살 사람의 수가 아니라 대상의 최대 규모에 가깝습니다.
- 회수 기간 자료는 미국 제조업체의 투자 기준이며, 소형 의료기기 신제품에 맞춘 기준은 아닙니다.
- 펌웨어·앱·서버는 직접 개발한다고 보고 인건비를 뺐습니다. 세금과 재고 보관료도 뺐습니다.
- 컬러 센서는 졸업작품의 TCS34725 대신 VEML3328 가격을 썼습니다. 센서를 바꾸면 피부톤 판별을 다시 시험해야 합니다.

## 7. 수정 기록

처음 계산한 손익분기는 1,818대였습니다. 근거를 다시 확인하면서 시험비 자료의 총액에 **임상시험비가 빠져 있다는 것**을 발견했고, 근거 없이 정했던 환율·광고비·반품률·불량률도 자료의 값으로 바꿨습니다. 그 결과 약 5,700대로 늘었습니다. 이후 필요한 판매량만 있고 실제 수요가 빠져 있다는 피드백을 받아, 경쟁 제품의 판매량과 시장 추세를 추가했고, 가격을 낮추는 방법과 다른 판매 방식도 비교했습니다.

## 재현 방법

입력값, 선택한 이유, 출처는 [`business/assumptions.csv`](../business/assumptions.csv)에 있습니다. `type` 열에서 자료의 값과 가정을 구분했습니다. 경쟁 제품의 판매량은 [`business/demand.csv`](../business/demand.csv)에 있습니다.

```bash
pip install matplotlib
python business/feasibility.py   # results.csv와 docs/breakeven.png 갱신
python business/demand.py        # docs/demand.png 갱신
python business/pricing.py       # results_pricing.csv 갱신
```

수식이 들어 있는 [엑셀 파일](../business/feasibility.xlsx)에서는 국내 판매와 미국 판매를 함께 비교할 수 있습니다.
