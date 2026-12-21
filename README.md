<img width="1049" height="776" alt="하드웨어 설계" src="https://github.com/user-attachments/assets/633502b8-6cdc-4c45-8338-1dd85ddfadd1" />
<h1 align="center">🩸 Edge AI 기반 피부톤 맞춤형 스마트 산소포화도 측정 시스템</h1>

<p align="center">
  <b>Smart SpO2 Monitoring System with Edge AI Skin Tone Calibration</b><br>
  컬러 센서로 피부톤을 판별하고, 피부톤에 따른 산소포화도 측정 편향을 기기 안에서 보정하는 웰니스 디바이스
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Arduino%20UNO%20R4%20WiFi-00979D?style=flat-square&logo=arduino&logoColor=white">
  <img src="https://img.shields.io/badge/C++-00599C?style=flat-square&logo=cplusplus&logoColor=white">
  <img src="https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white">
  <img src="https://img.shields.io/badge/scikit--learn-F7931E?style=flat-square&logo=scikitlearn&logoColor=white">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white">
  <img src="https://img.shields.io/badge/Spring%20Boot-6DB33F?style=flat-square&logo=springboot&logoColor=white">
  <img src="https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white">
  <img src="https://img.shields.io/badge/AWS%20EC2-FF9900?style=flat-square&logo=amazonec2&logoColor=white">
</p>

<table align="center">
  <tr><td><b>개발 형태</b></td><td>1인 개발 (기획 · 하드웨어 · AI 모델 · 모바일 앱 · 백엔드 · 배포)</td></tr>
  <tr><td><b>개발 기간</b></td><td>2026.03 ~ 2026.06 (약 14주), 졸업작품</td></tr>
  <tr><td><b>성격</b></td><td>웰니스 목적의 프로토타입 (의료기기 아님, 진단 용도로 사용 불가)</td></tr>
</table>

<br>

## 📌 목차
1. [프로젝트 개요](#-1-프로젝트-개요)
2. [핵심 요약](#-2-핵심-요약)
3. [시스템 아키텍처](#-3-시스템-아키텍처)
4. [하드웨어](#-4-하드웨어)
5. [AI 모델: 피부톤 분류](#-5-ai-모델-피부톤-분류)
6. [엣지 이식](#%EF%B8%8F-6-엣지-이식-python--c)
7. [SpO2 측정과 피부톤 보정](#-7-spo2-측정과-피부톤-보정)
8. [모바일 앱](#-8-모바일-앱-flutter)
9. [백엔드](#-9-백엔드-spring-boot)
10. [개선 이력과 트러블슈팅](#-10-개선-이력과-트러블슈팅)
11. [한계와 향후 과제](#-11-한계와-향후-과제)
12. [저장소 구조와 실행 방법](#-12-저장소-구조와-실행-방법)
13. [참고 문헌](#-13-참고-문헌)

<br>

## 📢 1. 프로젝트 개요

### 문제
광학식 산소포화도계(펄스옥시미터, 스마트워치의 PPG 센서)는 손가락에 빛을 비추고 흡수되는 빛의 양으로 산소포화도(SpO2)를 계산합니다. 피부의 멜라닌 색소도 빛을 흡수하기 때문에, **피부톤이 어두운 사람에게서 SpO2가 실제보다 높게 표시되는 편향**이 30년 넘게 보고되어 왔습니다. 2020년 NEJM 연구에서는 흑인 환자에게서 측정기가 놓친 저산소증(occult hypoxemia)이 백인 환자의 약 3배로 나타났고, 미국 FDA도 2021년 안전성 안내를 통해 이 문제를 공식적으로 경고했습니다. [1][2]

### 해결 방법
| 단계 | 내용 |
| :--- | :--- |
| ① 피부톤 측정 | 산소포화도 센서 옆에 RGB 컬러 센서(TCS34725)를 추가해 측정 전에 피부색을 수치화 |
| ② 피부톤 판별 | 손 이미지 데이터로 학습한 의사결정나무로 피부톤을 3단계(Fair / Medium / Dark)로 분류 |
| ③ 편향 보정 | 선행 연구에서 보고된 편향 크기를 근거로, 판별된 단계에 따라 SpO2를 보정 |
| ④ 엣지 처리 | 판별과 보정을 모두 아두이노 안에서 처리하고, 결과만 앱과 서버로 전송 |

<br>

## 📌 2. 핵심 요약

- **피부톤 분류 모델**: 11K Hands 데이터셋 11,076장에서 피부색 특성(R·G·B 중앙값, R_Ratio)을 추출해 의사결정나무로 학습. 깊이별 비교를 통해 과적합과 기기 메모리를 고려한 **Depth 10 모델(테스트 정확도 57.40%)** 채택
- **근거 기반 보정**: 대규모 임상 코호트 연구의 평균 편향(0.93%p)을 근거로 Dark 단계에 −1.0%p 보정 적용 [3]
- **엣지 컴퓨팅**: 학습된 트리를 C++ 조건문으로 자동 변환해 ML 라이브러리 없이 아두이노에서 실행
- **풀스택 IoT**: 기기 ↔ 앱 BLE 양방향 통신(측정값 수신 + 측정 시작 원격 명령), JWT 인증 REST API, AWS EC2 배포

<br>

## 🏛 3. 시스템 아키텍처

```mermaid
graph LR
    subgraph Device ["Edge Device · Arduino UNO R4 WiFi"]
        TCS[TCS34725<br/>컬러 센서] -->|R, G, B, Clear| Tier{피부톤 분류<br/>Decision Tree}
        MAX[MAX30102<br/>SpO2 센서] -->|Red / IR 100샘플| Raw[1차 SpO2 · BPM<br/>Maxim 알고리즘]
        Tier -->|Tier 1~3| Cal[피부톤 보정]
        Raw --> Cal
        Cal --> OLED[OLED 표시]
        Cal --> BLE[BLE GATT]
    end
    subgraph App ["Mobile App · Flutter"]
        BLE -->|Notify: SpO2, BPM, Tier| UI[측정 화면]
        UI -->|Write: 측정 시작| BLE
    end
    subgraph Server ["Backend · Spring Boot on AWS EC2"]
        UI -->|POST /api/health/record<br/>+ JWT| API[REST API]
        API --> DB[(MySQL)]
    end
```

<br>

## 🔌 4. 하드웨어

<p align="center">
  <img src="<img width="1049" height="776" alt="하드웨어 설계" src="https://github.com/user-attachments/assets/91549334-ed2f-441b-83a7-8223bf1fafe5" />" width="760" alt="회로 설계도">
  <br><sub>회로 설계도 (Tinkercad에는 UNO R4 WiFi가 없어 UNO 보드로 표시)</sub>
</p>
</p>

| 부품 | 수량 | 역할 |
| :--- | :---: | :--- |
| Arduino UNO R4 WiFi | 1 | 메인 보드, 내장 BLE로 앱과 통신 |
| MAX30102 | 1 | 적색광·적외선으로 맥박과 산소포화도 원시 신호 측정 |
| TCS34725 | 1 | 피부의 RGB 값 측정 (피부톤 판별 입력) |
| 0.96" OLED (SSD1306) | 1 | 측정 안내와 결과 표시 |
| 푸시버튼 / 피에조 부저 / LED | 1 / 1 / 3 | 측정 시작, 단계 안내음, 상태 표시 |

- 세 모듈(MAX30102, TCS34725, OLED)은 모두 I2C 통신이라 SDA·SCL 버스에 병렬로 연결했습니다.

**측정 흐름**
1. 기기 버튼을 누르거나 앱에서 측정 시작 명령을 보냅니다.
2. **STEP 1** (4초 카운트다운): 손가락을 컬러 센서에 대고 피부톤을 측정합니다.
3. **STEP 2** (4초 카운트다운): 손가락을 SpO2 센서로 옮겨 100개 샘플을 수집합니다.
4. 보정된 SpO2, 심박수, 피부톤 단계를 OLED와 앱에 표시하고 서버에 저장합니다.

<br>

## 🧠 5. AI 모델: 피부톤 분류

### 데이터
- **11K Hands** (Activeloop Hub): 피부톤 라벨이 있는 손 이미지 **11,076장**
- 원본 라벨 4개를 3단계로 묶음: very fair·fair → **1 Fair**, medium → **2 Medium**, dark → **3 Dark**
- 학습 : 테스트 = 8 : 2

### 특성 추출
| 기법 | 내용 | 이유 |
| :--- | :--- | :--- |
| 중앙 영역 크롭 | 가로·세로 중앙 50% 영역만 사용 | 손등 중심부만 남기고 가장자리 배경 제거 |
| 밝기 범위 마스킹 | 매우 밝은 픽셀(≥235)과 매우 어두운 픽셀 제외 | 흰 배경과 그림자 제거 |
| 중앙값 | 남은 피부 픽셀의 R, G, B 중앙값 | 반사광·노이즈 같은 이상값의 영향 감소 |
| R_Ratio | R / (R + G + B) | 밝기가 달라도 유지되는 색 구성비 |

### 모델 선택과 깊이 비교
- **의사결정나무**: 학습된 규칙을 C++ 조건문으로 그대로 옮길 수 있어 아두이노에서 라이브러리 없이 실행 가능
- `class_weight='balanced'`: 피부톤 단계별 데이터 수 차이를 보정

| max_depth | 학습 정확도 | 테스트 정확도 | 학습-테스트 차이 |
| :---: | :---: | :---: | :---: |
| 5 | 46.58% | 45.76% | 0.8%p |
| 7 | 53.93% | 51.13% | 2.8%p |
| **10 (채택)** | **64.68%** | **57.40%** | **7.3%p** |
| 15 | 81.90% | 61.73% | 20.2%p |
| 20 | 92.03% | 63.40% | 28.6%p |
| 제한 없음 | 93.93% | 63.58% | 30.4%p |

깊이를 15 이상으로 늘리면 테스트 정확도는 4~6%p 오르지만 학습 정확도와의 차이가 20%p 이상으로 벌어집니다. 즉 새로운 데이터에 대한 일반화보다 학습 데이터 암기가 커집니다. 또 트리가 깊어질수록 C++로 변환한 조건문이 크게 늘어나 메모리 부담이 커지므로, **과적합이 비교적 작고 기기에 올릴 수 있는 Depth 10**을 선택했습니다.

<br>

## ⚙️ 6. 엣지 이식: Python → C++

```
Python 학습 (scikit-learn) → 트리 구조 순회 → C++ if-else 함수 자동 생성 → 아두이노 펌웨어에 포함
```

- `ai/train_skin_tone.py`가 학습 후 `predictSkinTier()` 함수를 자동으로 생성합니다.
- 머신러닝 라이브러리 없이 조건문만으로 동작해 메모리 사용이 적고, 스마트폰이나 서버 연산 없이 기기 안에서 즉시 판별합니다.
- 임계값은 소수점 6자리로 출력합니다. R_Ratio는 값의 범위가 0.40~0.53으로 좁아서, 소수점 둘째 자리로 자르면 Python 모델과 판별 결과가 달라지기 때문입니다. ([10장](#-10-개선-이력과-트러블슈팅) 참고)

```cpp
// ai/train_skin_tone.py가 생성한 함수의 앞부분
int predictSkinTier(float R, float G, float B, float R_Ratio) {
  if (R_Ratio <= 0.46) {
    if (R_Ratio <= 0.43) {
      if (G <= 163.50) {
        // ... 깊이 10까지 이어지는 분기 (실제 파일에는 소수점 6자리로 출력)
```

<br>

## 🧮 7. SpO2 측정과 피부톤 보정

### Step 1. 원시 신호 수집
MAX30102에서 적색광(Red)과 적외선(IR) 신호를 **25Hz로 100샘플(4초)** 수집합니다. IR 값이 20,000 미만이면 손가락이 감지되지 않은 것으로 보고 다시 측정합니다.

### Step 2. 1차 SpO2 계산
Maxim의 레퍼런스 알고리즘(`spo2_algorithm`)으로 1차 SpO2와 심박수를 계산합니다. 이 알고리즘은 맥박에 따라 변하는 성분(AC)과 일정한 성분(DC)의 비율을 이용합니다.

> R = (AC<sub>Red</sub> / DC<sub>Red</sub>) / (AC<sub>IR</sub> / DC<sub>IR</sub>)

결과가 유효하지 않거나 70% 이하·100% 초과이면 신호 불량으로 처리하고 재측정합니다.

### Step 3. 피부톤 판별
컬러 센서의 RGB 원시값을 전체 광량(Clear) 기준으로 정규화하고 R_Ratio를 계산해 분류 모델에 입력합니다.

```cpp
float R = (float)r / c * 255, G = (float)g / c * 255, B = (float)b / c * 255;
float R_Ratio = R / (R + G + B + 0.0001);
savedSkinTier = predictSkinTier(R, G, B, R_Ratio);   // 1: Fair, 2: Medium, 3: Dark
```

### Step 4. 피부톤 단계별 보정
광학식 산소포화도계는 어두운 피부톤에서 SpO2를 **실제보다 높게** 표시하므로, 판별된 단계에 따라 1차 SpO2에서 보정값을 뺍니다.

| 피부톤 단계 | 보정값 | 근거 |
| :--- | :---: | :--- |
| Tier 1 · Fair | 0.0%p | 기준 집단 |
| Tier 2 · Medium | −0.5%p | Fair와 Dark의 중간값 (설계 가정) |
| Tier 3 · Dark | **−1.0%p** | 동맥혈 검사와 비교한 임상 코호트 연구에서 보고된 흑인 환자의 평균 과대추정 **0.93%p**를 반올림 [3] |

**보정값 선정 과정**
- **기준 연구**: Fawzy et al. (2022)는 동맥혈 가스 검사(SaO2)와 펄스옥시미터(SpO2)를 동시에 측정한 입원 환자 1,200여 명의 데이터를 분석해, 공변량을 보정한 뒤에도 흑인 환자에게서 SpO2가 **평균 0.93%p**, 히스패닉 환자에게서 0.49%p 과대추정됨을 보고했습니다. [3] 대규모 임상 데이터에서 피부톤 집단별 평균 편향을 수치로 제시한 연구라 Dark 단계의 보정값 근거로 채택했습니다.
- **Medium 단계**: 중간 피부톤만 따로 떼어 낸 수치를 제시한 연구를 찾지 못해, Fair(0)와 Dark(1.0)의 중간값인 0.5%p를 설계 가정으로 사용했습니다.
- **고정값을 쓴 이유**: Bickler et al. (2005)에 따르면 피부톤에 따른 편향은 SaO2 80% 이상에서는 작고, 산소포화도가 낮아질수록 커집니다(SaO2 60~70%에서 기기별 2.35~4.30%p). [4] 일상적인 웰니스 측정은 대부분 정상 범위(95~100%)에서 이루어지므로, 정상 범위의 평균 편향에 해당하는 고정값을 적용했습니다. 저산소 구간에서는 보정이 부족할 수 있으며, 이는 [11장](#-11-한계와-향후-과제)에 향후 과제로 정리했습니다.

최종 값은 반올림해 정수로 표시하고, 100%를 넘지 않도록 제한합니다.

<br>

## 📱 8. 모바일 앱 (Flutter)

기기 데이터를 보여주는 것을 넘어, 앱에서 기기 측정을 직접 시작할 수 있는 **양방향 제어 앱**입니다.

**주요 라이브러리**: `flutter_blue_plus` (BLE) · `fl_chart` (시각화) · `flutter_secure_storage` (보안 저장소) · `http` (서버 통신)

<!-- 앱 화면 캡처나 시연 GIF를 docs/ 폴더에 넣고 아래 주석을 풀어 주세요.
<p align="center"><img src="docs/app_demo.gif" width="300"></p>
-->

| 기능 | 내용 |
| :--- | :--- |
| 로그인 · 가족 프로필 | JWT 로그인, 한 계정에서 여러 가족 구성원의 기록을 분리 관리, 인증 토큰은 기기 내부에 암호화 저장 |
| BLE 양방향 통신 | 측정값 수신(Notify) + 측정 시작 명령 전송(Write). 기기 검색 타임아웃, 미연결 시 연결 안내 |
| 실시간 측정 화면 | 블루투스 꺼짐 → 기기 검색 → 대기 → 수신 → 결과의 5단계 상태 전환. 결과에 **피부톤 단계를 함께 표시**해 보정 여부를 사용자에게 공개 |
| 기록 · 대시보드 | 프로필별 최근 측정 요약, 측정 완료 시 서버 저장 |
| 개인정보 처리 | 회원 탈퇴 시 서버의 해당 사용자 측정 데이터를 함께 삭제 |

**BLE 구성**

| 특성 | UUID | 방향 | 내용 |
| :--- | :---: | :---: | :--- |
| SpO2 | 2A5F | Read / Notify | 보정된 산소포화도 |
| BPM | 2A37 | Read / Notify | 심박수 |
| Tier | 2A19 | Read / Notify | 피부톤 단계 |
| Command | FFF1 | Write | 앱의 측정 시작 명령 (1 = 시작) |

<br>

## 🌐 9. 백엔드 (Spring Boot)

| 항목 | 내용 |
| :--- | :--- |
| API | `POST /api/health/record` — SpO2, BPM, 피부톤 단계를 JSON으로 받아 검증 후 저장 |
| 인증 | Spring Security + JWT. 토큰이 유효한 사용자의 데이터만 저장 |
| 데이터 모델 | `User` 1 : N `Profile` 1 : N `Measurement` (JPA 연관관계 매핑) |
| 배포 | AWS EC2에 배포해 시연 기간 동안 상시 운영 |

<br>

## 🔥 10. 개선 이력과 트러블슈팅

### 펌웨어 · 모델 개선 (v1.1)
| 문제 | 원인 | 해결 |
| :--- | :--- | :--- |
| 피부톤 보정 방향 오류 | 초기 버전은 어두운 피부톤일수록 SpO2에 값을 **더했음**. 선행 연구는 과대추정을 보고하므로 오차를 키우는 방향 | 보정 방향을 **빼는 방향**으로 바꾸고, 보정값을 선행 연구 수치 기반으로 재설정 [3] |
| C++ 변환 후 판별 결과 불일치 | 임계값을 소수점 둘째 자리(`.2f`)로 출력해, 좁은 범위의 R_Ratio에서 `if (R_Ratio <= 0.42) … else if (R_Ratio <= 0.42)`처럼 도달할 수 없는 분기가 생김 | 소수점 6자리로 출력하도록 변환 함수 수정 |
| 심박수 계산 오차 위험 | 센서를 50Hz·4회 평균(실제 12.5Hz)으로 설정했지만, Maxim 알고리즘은 25Hz를 전제로 심박수를 계산 | 100Hz·4회 평균(25Hz)으로 변경 |
| 측정 중 BLE 연결 끊김 | 측정·결과 표시 루프에서 `BLE.poll()`이 호출되지 않음 | 모든 대기 루프에서 `BLE.poll()` 호출 |
| 결과 화면 상태 문구 | 수치와 관계없이 항상 "NORMAL" 표시 | 95% 미만이면 "CHECK" 표시 |
| 소수점 버림 | `(int)` 변환으로 96.9가 96으로 표시 | 반올림(`roundf`)으로 변경 |

### 앱 트러블슈팅
**측정 화면에 다시 들어가면 이전 측정값이 바로 표시되는 문제**
- 원인: BLE 라이브러리의 `lastValueStream`은 재구독 시 마지막 캐시 값을 즉시 내보냄
- 해결: 새로 수신한 값만 받는 `onValueReceived`로 변경

**실시간 차트 렌더링 시 화면 끊김**
- 원인: 센서 데이터가 들어올 때마다 차트 위젯 전체가 다시 그려짐
- 해결: 갱신 주기를 조정하고, 화면 이탈 시 `dispose()`에서 BLE 구독과 타이머를 해제해 메모리 누수 방지

<br>

## 🚧 11. 한계와 향후 과제

| 한계 | 설명 | 개선 방향 |
| :--- | :--- | :--- |
| 학습 데이터와 센서 입력의 차이 | 모델은 카메라로 찍은 손 사진의 RGB(대략 120~220)로 학습했지만, 기기는 컬러 센서 값을 정규화해 입력. 절댓값 기준 분기(`G <= 163.5` 등)가 센서 값에 그대로 맞지 않을 수 있음 | 비율 특성(R_Ratio, G_Ratio)만으로 재학습하거나, 흰색 기준판으로 센서 보정 후 입력 / 컬러 센서로 직접 수집한 데이터로 재학습 |
| 분류 정확도 | 테스트 정확도 57.40%. 잘못 분류되면 보정이 오히려 오차를 만들 수 있음 | 클래스별 성능(혼동행렬) 분석, 데이터 보강, 경량 앙상블 검토 |
| 사람 단위 분할 | 현재 결과는 이미지 단위 무작위 분할이라, 같은 사람의 손 사진이 학습·테스트에 함께 들어가 정확도가 실제보다 높게 나왔을 수 있음 | 학습 스크립트의 `PERSON_LEVEL_SPLIT = True`로 피험자 ID 기준 분할(GroupShuffleSplit) 후 재평가 |
| 고정 보정값 | 편향은 산소포화도가 낮을수록 커지지만 [4], 현재는 단계별 고정값만 적용 | 1차 SpO2 구간별로 보정값을 달리하는 방식 |
| Medium 보정값 | 중간 피부톤 수치는 설계 가정 | 중간 피부톤 집단의 편향을 보고한 연구 반영 |
| 정량 검증 | 피부톤별 참여자를 대상으로 상용 측정기와 비교하는 검증은 수행하지 않음 | 다양한 피부톤 참여자의 동시 측정으로 보정 효과 검증 |

<br>

## 📂 12. 저장소 구조와 실행 방법

```
SkinTone-SpO2-AI/
├── ai/
│   ├── train_skin_tone.py   # 특성 추출, 학습, 평가, C++ 코드 생성
│   └── requirements.txt
├── arduino/
│   └── SkinTone_SpO2.ino    # 펌웨어 (센서 제어, 피부톤 판별, 보정, BLE)
├── frontend/                # Flutter 앱
├── backend/                 # Spring Boot 서버
├── docs/
│   └── wiring_diagram.png
└── README.md
```

<details>
<summary><b>실행 방법 (펼쳐보기)</b></summary>

**1. AI 모델 학습**
```bash
cd ai
pip install -r requirements.txt
python train_skin_tone.py      # 결과로 predictSkinTier.h 생성
```
생성된 `predictSkinTier()` 함수로 `arduino/SkinTone_SpO2.ino`의 같은 함수를 교체합니다.

**2. 펌웨어**
- Arduino IDE에서 `arduino/SkinTone_SpO2.ino`를 엽니다.
- 라이브러리 설치: `SparkFun MAX3010x`, `Adafruit TCS34725`, `Adafruit SSD1306`, `Adafruit GFX`, `ArduinoBLE`
- 보드를 Arduino UNO R4 WiFi로 선택하고 업로드합니다.

**3. 백엔드**
- `backend` 폴더를 IDE로 열고 `application.yml`에 MySQL 접속 정보를 입력한 뒤 실행합니다.

**4. 모바일 앱**
- `frontend` 폴더에서 `flutter pub get` 후 스마트폰으로 빌드합니다. (블루투스 권한 필요)
- 앱에서 `Smart_Oximeter_AI` 기기를 검색해 연결합니다.

</details>

<br>

## 📚 13. 참고 문헌

1. Sjoding MW, Dickson RP, Iwashyna TJ, et al. *Racial Bias in Pulse Oximetry Measurement.* N Engl J Med. 2020;383(25):2477–2478. doi:10.1056/NEJMc2029240
2. U.S. Food and Drug Administration. *Pulse Oximeter Accuracy and Limitations: FDA Safety Communication.* 2021.
3. Fawzy A, Wu TD, Wang K, et al. *Racial and Ethnic Discrepancy in Pulse Oximetry and Delayed Identification of Treatment Eligibility Among Patients With COVID-19.* JAMA Intern Med. 2022;182(7):730–738.
4. Bickler PE, Feiner JR, Severinghaus JW. *Effects of skin pigmentation on pulse oximeter accuracy at low saturation.* Anesthesiology. 2005;102(4):715–719. doi:10.1097/00000542-200504000-00004
5. 11K Hands Dataset — Afifi M. *11K Hands: Gender recognition and biometric identification using a large dataset of hand images.* Multimedia Tools and Applications, 2019.
