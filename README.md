# SkinTone-SpO2: 피부톤을 고려한 산소포화도 측정과 사업성 검토

**[김규민]** · 헬스케어 데이터 분석 지원 (상경계열에서 컴퓨터공학으로 전과) · [kyumin1018@naver.com]

컬러 센서로 피부톤 단계를 판별해 산소포화도(SpO2) 측정값을 보정하는 졸업작품입니다.
작품을 마친 뒤 **모델의 점수를 믿을 수 있는지, 제품으로 만들 만한지**를 데이터로 다시 따졌습니다.

| 질문 | 확인한 것 | 판단 |
| :--- | :--- | :--- |
| [모델 점수를 믿을 수 있는가](#1-모델-분석-점수를-믿을-수-있는가) | 처음 만든 모델(v1)의 정확도 57.4%는 모두 'Medium'으로 답하는 기준선(57.6%)과 같은 수준. 사람 단위로 나누면 46.6%로 하락 | 평가 방법부터 다시 설계. 같은 손등 데이터에서 balanced accuracy 52.4% → **63.3%** |
| [보정을 적용해도 되는가](#2-보정-적용해도-되는가) | Dark로 판별한 사진 중 실제 Dark는 31.7% | 보정이 오차를 줄인다고 아직 말할 수 없음 |
| [제품으로 만들 만한가](#3-사업성-검토-만들-만한가) | 투자비 회수에 약 5,700대 필요. 그만큼 팔린다는 근거를 찾지 못함 | **양산 보류**, 보정 효과 검증이 먼저 |

| | |
| :--- | :--- |
| 개발 | 1인 개발 (데이터 분석, 펌웨어, 모바일 앱, 서버) |
| 기간 | 2025.12 \~ 2026.06 개발 · 2026.12 모델 재분석, 앱·서버 코드 정리, 사업성 검토 |
| 기술 | Python, pandas, scikit-learn · Arduino C++ · Flutter · Spring Boot, MySQL |
| 성격 | 웰니스 목적의 프로토타입 (의료기기 아님, 진단에 사용할 수 없음) |

## 1. 모델 분석: 점수를 믿을 수 있는가

**문제.** 광학식 산소포화도계는 피부톤이 어두울수록 실제보다 높게 표시되는 편향이 보고되었습니다 [1][2]. 이를 보정하려고 손 사진(11K Hands [6], 189명 11,076장)으로 피부톤 3단계 분류 모델을 만들었습니다.

**발견.** v1의 정확도 57.4%는 기준선 57.6%와 같은 수준이었습니다. 같은 사람의 사진이 학습과 테스트에 섞여 있었고, 사람 단위로 나누자 정확도는 56.9% → **46.6%**, balanced accuracy(단계별 재현율의 평균)는 60.4% → **45.0%로** 떨어졌습니다(각 30회 평균).

<p align="center"><img src="docs/split_comparison.png" width="640" alt="분할 방식별 성능 비교"></p>

**개선.** 사람 단위 교차검증으로 바꾸고, 트리를 얕게 줄이고, 손등 이미지와 밝기 영향이 적은 비율 특성만 사용했습니다. 같은 데이터에서 트리 깊이만 바꾼 비교입니다(사람 단위, balanced accuracy).

| 같은 조건의 비교 | 깊이 10 (v1 설정) | 얕은 트리 | 차이 |
| :--- | ---: | ---: | ---: |
| 손등 이미지 · 비율 특성 (최종 조합) | 52.4% | **63.3%** (깊이 2) | +10.9%p |
| 전체 이미지 · v1 특성 | 45.0% | 52.6% (깊이 2) | +7.6%p |

### 최종 모델 성능

사람 단위 층화 5겹 교차검증 × 6회(총 30회 평가)의 평균 ± 표준편차입니다. 깊이는 매번 학습 데이터 안에서만 골랐습니다.

| 지표 | 결과 | 비교 기준 |
| :--- | ---: | ---: |
| balanced accuracy | 63.7 ± 7.0% | 무작위 33.3% |
| 정확도 | 61.6 ± 6.4% | 다수 클래스 57.6% |
| Fair / Medium / Dark 재현율 | 48.0 / 68.7 / 74.4% | |
| Dark 정밀도 | 31.7% | |

- 정확도는 기준선보다 4%p 높은 정도입니다. 색 구성비 두 개만으로는 Fair와 Medium이 많이 겹칩니다.
- 이미지 종류와 특성 조합은 이 교차검증 결과를 비교해 선택했습니다. 따라서 63.7%는 새로운 데이터에서의 성능보다 **약간 낙관적일 수 있습니다.**

데이터 구성, 특성 선택, 혼동행렬은 [모델 분석 문서](docs/MODEL.md)에, 원본 실행 결과는 [`ai/results.txt`](ai/results.txt)에 있습니다.

## 2. 보정: 적용해도 되는가

Dark로 판별되면 표시값을 1%p 낮춥니다. 입원 환자 24,504명을 분석한 연구에서 흑인 환자의 평균 과대추정이 0.93%p였던 것을 근거로 삼았습니다 [3].

| 실제 단계 | 표시값이 1%p 낮아지는 비율 | 의미 |
| :--- | ---: | :--- |
| Dark | 74.0% | 의도한 보정. 나머지 26.0%는 보정이 빠짐 |
| Medium | 15.6% | 설계한 0.5%p보다 크게 낮아짐 |
| Fair | 3.5% | 필요 없는 보정이 적용됨 |

Medium이 Dark보다 훨씬 많아, 비율은 작아도 건수는 많습니다. **값이 낮아진 세 건 중 두 건은 실제 Dark가 아닙니다**(사진 데이터 기준). 보정하지 않는 것보다 나은지는 기준 장비와 비교해야 알 수 있어, 아래 사업성 검토의 첫 번째 통과 기준으로 두었습니다.

## 3. 사업성 검토: 만들 만한가

소형 제품으로 만들어 미국에 판다고 가정하고, **통과 기준 네 가지**를 공개 자료로 확인했습니다. 하나라도 통과하지 못하면 양산을 보류합니다.

| 조건 | 통과 기준 | 확인 결과 | 판단 |
| :--- | :--- | :--- | :---: |
| 보정 효과 | 오차 3% 미만, 피부톤 집단 간 편향 차이 1.5\~3.5% 미만 (FDA 지침 초안, 2025) | 기준 장비와 비교하지 않음 | 미통과 |
| 피부톤 판별 | 실제 컬러 센서로도 세 단계를 구분 | 사진으로만 학습하고 평가함 | 미통과 |
| 수요 | 한 달 171대 (투자비를 3년 안에 회수하는 수량) | 가장 가까운 경쟁 제품이 한 달 50\~200대 이상 | 근거 부족 |
| 시험비 | 시험 기관의 견적으로 다시 계산 | 공개 자료의 추정치만 있음 | 미통과 |

<p align="center"><img src="docs/demand.png" width="640" alt="경쟁 제품의 가격과 월 판매량"></p>

- **손익분기:** 149달러에 팔면 약 5,700대입니다. 보정 효과를 증명하지 못해 99달러에 팔면 약 1만 600대로 늘어납니다.
- **시장:** 많이 팔리는 8\~40달러대에서는 남는 돈이 없고, 남는 가격대는 시장이 작습니다.
- **비용 구조:** 가격의 44%가 FDA 비용, 36%가 판매 비용이라 부품을 줄여도 효과가 작습니다.
- **다시 계산한 이유:** 처음 계산한 손익분기는 1,818대였습니다. 근거를 확인하다가 시험비 총액에 임상시험비가 빠진 것을 발견했고, 근거 없이 정했던 값도 자료로 바꿔 약 5,700대로 고쳤습니다.
- **가장 약한 근거:** 투자비의 88%인 임상시험비와 시험비는 견적이 아니라 초안 보고서 한 건의 추정치입니다. 그래서 견적을 통과 기준에 넣었습니다.

**결론은 양산 보류입니다.** 보정 효과를 먼저 검증하고, 기기를 한 번 파는 대신 병원의 원격 환자 관리에 공급하는 방향을 제안했습니다. 항목별 근거와 계산은 [사업성 검토 문서](docs/BUSINESS.md)에 있습니다.

## 4. 시연과 시스템 구성

<p align="center">
  <img src="docs/demo.gif" width="640" alt="시연 영상"><br>
  <sub>앱 연결 → 피부톤 측정 → SpO2 측정 → 결과 저장 → 기록 조회 (<a href="docs/demo.mp4">고화질 영상</a>)<br>
  v1.1 펌웨어(이전 피부톤 모델)로 촬영했습니다.</sub>
</p>

```mermaid
graph LR
    S[측정 시작<br>기기 버튼 · 앱 명령] --> A[컬러 센서]
    S --> C[SpO2 센서]
    A --> B[피부톤 단계 판별]
    C --> D[SpO2 · 심박수 계산]
    B --> E[SpO2 보정]
    D --> E
    E -->|BLE| F[Flutter 앱]
    F -->|REST API + JWT| G[Spring Boot]
    G --> H[(MySQL)]
```

| 구성 | 구현 내용 |
| :--- | :--- |
| 기기 | 학습한 트리를 C++ 헤더로 자동 변환해 아두이노에서 실행 |
| 앱 | BLE 기기 연결과 측정 명령, 가족 프로필, 최근 기록 차트, PDF 리포트, 보호자 알림 설정 |
| 서버 | JWT 인증, 측정값 범위 검사와 저장, 90% 미만일 때 보호자 메일 발송, 탈퇴 시 관련 데이터 삭제 |

기기 회로, 측정 과정, 보정 근거는 [기기 문서](docs/DEVICE.md)에 있습니다.

<details>
<summary><b>API와 데이터 구조</b></summary>

| 메서드 | 경로 | 설명 |
| :--- | :--- | :--- |
| POST | `/api/user/signup`, `/api/user/login` | 회원가입, 로그인 (토큰 불필요) |
| POST | `/api/health/record` | SpO2, 심박수, 피부톤 단계 저장 |
| GET | `/api/health/recent`, `/api/health/history` | 최근 10개 / 전체 기록 |
| DELETE | `/api/health/oldest` | 가장 오래된 기록 1개 삭제 |
| POST | `/api/profile/guardian` | 보호자 정보 등록 |
| POST | `/api/user/onboarding` | 나이, 성별, 피부톤 저장 (현재 앱에서는 사용하지 않음) |
| DELETE | `/api/user/withdraw` | 회원 탈퇴 |

`User` 1 : N `HealthData`, `User` 1 : N `ProfileSetting`. 가족 프로필은 별도 테이블 없이 이름으로 구분합니다.

</details>

## 한계

- **측정 위치 불일치:** 손바닥 쪽은 피부톤과 관계없이 밝아 학습에서 뺐는데, 기기는 손가락 끝을 잽니다. 같은 문제가 생길 수 있어, 다시 만든다면 컬러 센서는 손가락 등쪽에서 재야 합니다.
- **센서 입력 미검증:** 모델은 카메라로 찍은 사진으로 학습했고, 컬러 센서 값으로는 평가하지 않았습니다.
- **보정 효과 미검증:** 기준 장비와 비교하지 않았습니다. 보정값은 피부톤이 아니라 자기 보고 인종으로 나눈 연구의 평균값입니다.
- **작은 표본:** Dark 단계는 14명이어서 재현율의 표준편차가 12.3%p입니다.
- **실기기 재확인 필요:** 하드웨어를 해체한 뒤 v2 모델과 앱·서버 코드를 정리해, 현재 버전은 실제 기기에서 다시 확인하지 못했습니다.

## 실행 방법

<details>
<summary><b>모델 학습 (Google Colab)</b></summary>

```python
!git clone https://github.com/JsRenaissance/SkinTone-SpO2-AI.git
%cd SkinTone-SpO2-AI/ai
!gdown 1RC86-rVOR8c93XAfM9b9R45L7C2B0FdA -O HandInfo.csv
!gdown 1KcMYcNJgtK1zZvfl_9sTqnyBUTri2aP2 -O Hands.zip   # 632MB
!unzip -q Hands.zip -d Hands
!python train_skin_tone.py
```

`ai` 폴더 안에 `results.txt`, `docs/*.png`, `predictSkinTier.h`가 생성됩니다. 펌웨어에 반영하려면 `predictSkinTier.h`를 `arduino` 폴더로 옮깁니다.

</details>

<details>
<summary><b>서버 (Java 17)</b></summary>

`backend/src/main/resources/application-example.yml`을 `application.yml`로 복사해 값을 채운 뒤 실행합니다.

```bash
cd backend
./gradlew test      # 메모리 DB를 사용하므로 MySQL이 필요 없음
./gradlew bootRun
```

Docker를 쓸 때는 `.env.example`을 `.env`로 복사해 값을 채우고 `./gradlew bootJar && docker compose up --build`를 실행합니다.

</details>

<details>
<summary><b>앱 (Flutter, Android)</b></summary>

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<서버 IP>:8080/api
```

주소를 지정하지 않으면 에뮬레이터용 주소(`10.0.2.2`)를 사용합니다.

</details>

<details>
<summary><b>펌웨어 (Arduino UNO R4 WiFi)</b></summary>

Arduino IDE에서 `SparkFun MAX3010x`, `Adafruit TCS34725`, `Adafruit SSD1306`, `Adafruit GFX`, `ArduinoBLE`를 설치하고 `arduino/SkinTone_SpO2.ino`를 업로드합니다. Arduino IDE가 요구하면 두 파일을 `SkinTone_SpO2` 폴더로 옮깁니다.

</details>

## 참고 문헌

1. Sjoding MW, Dickson RP, Iwashyna TJ, et al. *Racial Bias in Pulse Oximetry Measurement.* N Engl J Med. 2020;383(25):2477–2478. doi:10.1056/NEJMc2029240
2. U.S. Food and Drug Administration. *Pulse Oximeter Accuracy and Limitations: FDA Safety Communication.* 2021.
3. Fawzy A, Wu TD, Wang K, et al. *Clinical Outcomes Associated With Overestimation of Oxygen Saturation by Pulse Oximetry in Patients Hospitalized With COVID-19.* JAMA Netw Open. 2023;6(8):e2330856. doi:10.1001/jamanetworkopen.2023.30856
4. Fawzy A, Wu TD, Wang K, et al. *Racial and Ethnic Discrepancy in Pulse Oximetry and Delayed Identification of Treatment Eligibility Among Patients With COVID-19.* JAMA Intern Med. 2022;182(7):730–738. doi:10.1001/jamainternmed.2022.1906
5. Bickler PE, Feiner JR, Severinghaus JW. *Effects of skin pigmentation on pulse oximeter accuracy at low saturation.* Anesthesiology. 2005;102(4):715–719. doi:10.1097/00000542-200504000-00004
6. Afifi M. *11K Hands: Gender recognition and biometric identification using a large dataset of hand images.* Multimedia Tools and Applications. 2019. doi:10.1007/s11042-019-7424-8
