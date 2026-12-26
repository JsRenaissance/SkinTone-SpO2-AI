# SkinTone-SpO2: 피부톤을 고려한 산소포화도 측정 시스템

컬러 센서로 피부톤 단계를 판별해 산소포화도(SpO2) 측정값을 기기 안에서 보정하고, 앱과 서버에 기록하는 졸업작품입니다.
졸업 후 피부톤 분류 모델을 다시 분석해 **기존 점수가 데이터 누수의 영향을 받았고 기준선 수준이었다는 것을 확인하고, 평가 방법부터 다시 설계**했습니다.

| | |
| :--- | :--- |
| 개발 | 1인 개발 (데이터 분석, 펌웨어, 모바일 앱, 서버) |
| 기간 | 2026.03 ~ 2026.06 개발 · 2026.12 모델 재분석, 앱·서버 코드 정리, 사업성 검토 |
| 기술 | Python, pandas, scikit-learn · Arduino C++ · Flutter · Spring Boot, MySQL |
| 성격 | 웰니스 목적의 프로토타입 (의료기기 아님, 진단에 사용할 수 없음) |

## 분석 요약

| 단계 | 내용 |
| :--- | :--- |
| **문제** | 광학식 산소포화도계는 피부톤이 어두울수록 실제보다 높게 표시되는 편향이 보고됨 [1][2] |
| **발견** | 처음 만든 모델(v1)의 정확도 57.4%는 모두 'Medium'으로 답하는 기준선(57.6%)과 같은 수준. 같은 사람의 사진이 학습·테스트에 섞여 있었고, 사람 단위로 나누자 정확도는 56.9% → **46.6%**, balanced accuracy(단계별 재현율의 평균)는 60.4% → **45.0%**로 하락 (각 30회 평균) |
| **개선** | 사람 단위 교차검증으로 바꾼 뒤 트리를 얕게 줄이고(45.0% → 52.6%) 손등 이미지만 사용해(→ 63.3%) 개선. 최종 모델은 밝기 영향이 적은 비율 특성을 써서 balanced accuracy **63.7 ± 7.0%** (무작위 수준 33.3%) |
| **한계** | Dark 단계가 14명뿐이고, 사진으로 학습한 모델이라 실제 센서 입력에서는 검증하지 않음 |

<p align="center"><img src="docs/split_comparison.png" width="640" alt="분할 방식별 성능 비교"></p>

### 최종 모델 성능

11K Hands 데이터셋 [6]의 손등 이미지, 사람 단위 층화 5겹 교차검증 × 6회(총 30회 평가)의 평균 ± 표준편차입니다.

| 지표 | 결과 | 비교 기준 |
| :--- | ---: | ---: |
| balanced accuracy | 63.7 ± 7.0% | 무작위 33.3% |
| 정확도 | 61.6 ± 6.4% | 다수 클래스 57.6% |
| Fair / Medium / Dark 재현율 | 48.0 / 68.7 / 74.4% | |
| Dark 정밀도 | 31.7% | |

- 정확도는 기준선보다 4%p 높은 정도입니다. 색 구성비 두 개만으로는 Fair와 Medium이 많이 겹칩니다.
- 45.0%는 전체 이미지, 63.7%는 손등 이미지로 평가한 값입니다. 모델뿐 아니라 평가 대상도 바뀌었으므로, 차이가 모두 모델 개선의 효과는 아닙니다.
- 트리 깊이는 학습 데이터 안에서만 골랐지만, 이미지 종류와 특성 조합은 이 교차검증 결과를 비교해 선택했습니다. 따라서 63.7%는 새로운 데이터에서의 성능보다 **약간 낙관적일 수 있습니다.**

데이터 구성, 특성 선택, 혼동행렬은 [모델 분석 문서](docs/MODEL.md)에, 원본 실행 결과는 [`ai/results.txt`](ai/results.txt)에 있습니다.

## 시연

<p align="center"><img src="docs/demo.gif" width="640" alt="시연 영상"></p>

[고화질 영상](docs/demo.mp4)

## 시스템 구성

```mermaid
graph LR
    A[컬러 센서] --> B[피부톤 단계 판별]
    C[SpO2 센서] --> D[SpO2 · 심박수 계산]
    B --> E[SpO2 보정]
    D --> E
    E -->|BLE| F[Flutter 앱]
    F -->|측정 시작 명령| E
    F -->|REST API + JWT| G[Spring Boot]
    G --> H[(MySQL)]
```

| 구성 | 구현 내용 |
| :--- | :--- |
| 기기 | 학습한 트리를 C++ 헤더로 자동 변환해 아두이노에서 실행. Dark 단계에 −1%p 보정 (선행 연구의 평균 편향 0.93%p 근거 [3]) |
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
| DELETE | `/api/user/withdraw` | 회원 탈퇴 |

`User` 1 : N `HealthData`, `User` 1 : N `ProfileSetting`. 가족 프로필은 별도 테이블 없이 이름으로 구분합니다.

</details>

## 사업성 검토

소형 제품으로 만들어 미국에 판다고 가정하고 계산한 결과, **아직 사업성이 있다고 볼 수 없어 양산보다 검증이 먼저**라고 판단했습니다.

- 149달러에 팔면 **약 1,800대**부터 투자비를 회수하며, 투자비의 87%는 FDA 심사·시험 비용입니다.
- 부품을 바꿔 원가를 9% 낮춰도 손익분기는 40대만 줄었습니다(1,858 → 1,818대). 아래 그래프의 '원가 9% 추가 절감'은 여기서 더 낮췄을 때의 결과입니다.
- 보정 효과를 증명하지 못해 99달러에 팔면 손익분기는 약 3,500대로 늘어납니다. 보정 효과와 수요를 확인한 뒤 다시 검토해야 합니다.

<p align="center"><img src="docs/breakeven.png" width="640" alt="조건별 손익분기 수량"></p>

광고비 등 일부 입력값은 가정입니다. 근거와 한계는 [사업성 검토 문서](docs/BUSINESS.md)에 있습니다.

## 한계

- **센서 입력 미검증:** 모델은 카메라로 찍은 손등 사진으로 학습했지만, 기기는 컬러 센서로 손가락 끝을 측정합니다.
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
