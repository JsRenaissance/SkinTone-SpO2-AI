<h1 align="center">🩸 Edge AI 기반 피부톤 맞춤형 스마트 산소포화도 측정 시스템</h1>

<p align="center">
  <b>Smart SpO2 Monitoring System with Edge AI Skin Tone Calibration</b><br>
  컬러 센서로 피부톤을 판별하고, 피부톤에 따른 산소포화도 측정 편향을 기기 안에서 보정하는 웰니스 디바이스 프로토타입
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
  <tr><td><b>개발 기간</b></td><td>2026.03 ~ 2026.06 (약 14주, 졸업작품) · 2026.12 피부톤 모델 재분석(v2)</td></tr>
  <tr><td><b>성격</b></td><td>웰니스 목적의 프로토타입 (의료기기 아님, 진단 용도로 사용 불가)</td></tr>
</table>

<br>

<p align="center">
  <img src="docs/demo.gif" width="720" alt="시연 영상">
  <br><sub>시연 영상: 앱 연결 → 피부톤 측정 → SpO2 측정 → 결과 저장 → 기록 조회 (<a href="docs/demo.mp4">고화질 영상</a>)<br>
  시연은 v1.1 펌웨어(이전 피부톤 모델)로 촬영했습니다.</sub>
</p>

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
광학식 산소포화도계(펄스옥시미터, 스마트워치의 PPG 센서)는 손가락에 빛을 비추고 흡수되는 빛의 양으로 산소포화도(SpO2)를 계산합니다. 피부의 멜라닌 색소도 빛을 흡수하기 때문에, **피부톤이 어두운 사람에게서 SpO2가 실제보다 높게 표시되는 편향**이 보고되어 왔습니다. 2020년 NEJM 연구에서는 흑인 환자에게서 측정기가 놓친 저산소증(occult hypoxemia)이 백인 환자의 약 3배로 나타났고, 미국 FDA도 2021년 안전성 안내에서 피부색을 정확도에 영향을 주는 요인으로 명시했습니다. [1][2]

### 해결 방법
| 단계 | 내용 |
| :--- | :--- |
| ① 피부톤 측정 | 산소포화도 센서 옆에 RGB 컬러 센서(TCS34725)를 추가해 측정 전에 피부색을 수치화 |
| ② 피부톤 판별 | 손 이미지 데이터로 학습한 의사결정나무로 피부톤을 3단계(Fair / Medium / Dark)로 분류 |
| ③ 편향 보정 | 선행 연구에서 보고된 편향 크기를 근거로, 판별된 단계에 따라 SpO2를 보정 |
| ④ 엣지 처리 | 판별과 보정을 모두 아두이노 안에서 처리하고, 결과만 앱과 서버로 전송 |

<br>

## 📌 2. 핵심 요약

- **피부톤 분류 모델 (v2)**: 11K Hands 데이터셋(189명, 11,076장)의 손등 이미지에서 비율 특성(R_Ratio, G_Ratio)을 추출해 깊이 2의 의사결정나무로 학습했습니다. 같은 사람이 학습·테스트에 섞이지 않는 **사람 단위 층화 5겹 교차검증을 6회 반복(30회 평가)**한 결과, **balanced accuracy 63.7 ± 7.0%** (3단계 무작위 수준 33.3%), 정확도 61.6 ± 6.4% (항상 다수 클래스를 고르는 기준선 57.6%), Dark 단계 재현율 74.4 ± 12.3%입니다.
- **재분석으로 찾은 문제**: v1의 테스트 정확도 57.40%는 같은 테스트 세트에서 항상 'Medium'만 답하는 기준선(57.58%)과 같았고, 사람 단위로 다시 평가하면 46.6%로 기준선보다 낮았습니다. 이미지 단위 분할의 데이터 누수가 원인이었고, 평가 방식과 특성을 다시 설계했습니다. ([5장](#-5-ai-모델-피부톤-분류))
- **근거 기반 보정**: 대규모 입원 환자 코호트 연구에서 보고된 흑인 환자의 평균 과대추정(0.93%p)을 근거로 Dark 단계에 −1.0%p 보정을 적용합니다. [3]
- **엣지 컴퓨팅**: 학습된 트리를 C++ 조건문(노드 7개)으로 자동 변환해 ML 라이브러리 없이 아두이노에서 실행합니다.
- **풀스택 IoT**: 기기 ↔ 앱 BLE 양방향 통신(측정값 수신 + 측정 시작 원격 명령), JWT 인증 REST API, AWS EC2 배포.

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

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/hardware_photo.jpg" alt="실제 하드웨어"><br><sub>실제 하드웨어 구성</sub></td>
    <td align="center" width="50%"><img src="docs/wiring_diagram.png" alt="회로 설계도"><br><sub>회로 설계도 (Tinkercad에는 UNO R4 WiFi가 없어 UNO 보드로 표시)</sub></td>
  </tr>
</table>

| 부품 | 수량 | 역할 |
| :--- | :---: | :--- |
| Arduino UNO R4 WiFi | 1 | 메인 보드, 내장 BLE로 앱과 통신 |
| MAX30102 | 1 | 적색광·적외선으로 맥박과 산소포화도 원시 신호 측정 |
| TCS34725 | 1 | 피부의 RGB 값 측정 (피부톤 판별 입력) |
| 0.96" OLED (SSD1306) | 1 | 측정 안내와 결과 표시 |
| 푸시버튼 / 피에조 부저 / LED (노랑·초록·빨강) | 1 / 1 / 3 | 측정 시작, 단계 안내음, 상태 표시 |

- 세 모듈(MAX30102, TCS34725, OLED)은 모두 I2C 통신이라 SDA·SCL 버스에 병렬로 연결했습니다.

**측정 흐름**
1. 기기 버튼을 누르거나 앱에서 측정 시작 명령을 보냅니다.
2. **STEP 1** (4초 카운트다운): 손가락을 컬러 센서에 대고 피부톤을 측정합니다.
3. **STEP 2** (4초 카운트다운): 손가락을 SpO2 센서로 옮겨 100개 샘플을 수집합니다.
4. 보정된 SpO2, 심박수, 피부톤 단계를 OLED와 앱에 표시하고 서버에 저장합니다.

<br>

## 🧠 5. AI 모델: 피부톤 분류

> 모든 수치는 [`ai/results.txt`](ai/results.txt)에 기록된 실행 결과이며, [`ai/train_skin_tone.py`](ai/train_skin_tone.py)로 재현할 수 있습니다.

### 데이터
- **11K Hands** (Afifi, 2019): 189명이 찍은 손 이미지 **11,076장**. 이미지마다 피험자 ID, 피부색, 손등·손바닥 구분이 기록되어 있습니다. [6]
- 원본 라벨 4개를 3단계로 묶었습니다: very fair·fair → **1 Fair**, medium → **2 Medium**, dark → **3 Dark**

| 단계 | 이미지 (전체) | 이미지 (손등) | 사람 수 |
| :--- | ---: | ---: | ---: |
| Fair | 3,823 | 2,045 | 65 |
| Medium | 6,495 | 3,271 | 110 |
| Dark | 758 | 364 | **14** |

Dark 단계는 14명뿐이라, 테스트 세트를 한 번만 나누면 결과가 분할에 따라 크게 흔들립니다. 그래서 아래의 모든 성능은 여러 번 평가한 평균 ± 표준편차로 보고합니다.

### 특성 추출
| 기법 | 내용 | 이유 |
| :--- | :--- | :--- |
| 중앙 영역 크롭 | 가로·세로 중앙 50% 영역만 사용 | 손 중심부만 남기고 가장자리 배경 제거 |
| 밝기 범위 마스킹 | 매우 밝은 픽셀(≥235)과 매우 어두운 픽셀 제외 | 흰 배경과 그림자 제거 |
| 중앙값 | 남은 피부 픽셀의 R, G, B 중앙값 | 반사광·노이즈 같은 이상값의 영향 감소 |
| 비율 특성 | R_Ratio = R/(R+G+B), G_Ratio = G/(R+G+B) | 밝기(조명 세기, 센서 정규화 배율)가 달라도 유지되는 색 구성비 |

### 평가 설계
- **사람 단위 분할**: 한 사람의 손 사진은 평균 59장입니다. 이미지 단위로 무작위로 나누면 같은 사람의 사진이 학습과 테스트에 함께 들어가, 모델이 피부톤이 아니라 그 사람을 기억해도 점수가 오릅니다. 그래서 사람 ID 기준으로 나눕니다.
- **층화 5겹 교차검증 × 6회 반복**: `StratifiedGroupKFold`로 매 테스트 세트에 세 단계가 모두 들어가게 하고(Dark 2\~3명), 사람 배정을 바꿔 6회 반복해 총 30회 평가합니다.
- **중첩 검증으로 깊이 선택**: 트리 깊이는 매번 학습 데이터 안의 교차검증으로만 고릅니다(테스트 데이터 미사용). 최고 점수에서 1 표준오차 안에 드는 깊이 중 가장 얕은 것을 택해(1-SE 규칙) 선택이 흔들리지 않게 하고 트리를 작게 유지합니다.
- **기준선과 함께 보고**: 항상 가장 많은 단계를 답하는 다수 클래스 기준선, 그리고 단계별 재현율의 평균인 balanced accuracy(3단계 무작위 수준 33.3%)를 함께 봅니다. Medium이 절반 이상이라 정확도만 보면 아무것도 구분하지 못하는 모델도 높은 점수를 받기 때문입니다.

### 결과 1: v1 모델의 점수는 데이터 누수와 기준선 수준이었다

<p align="center"><img src="docs/split_comparison.png" width="640" alt="분할 방식별 성능 비교"></p>

| 설정 (전체 이미지, R·G·B·R_Ratio, depth 10) | 테스트 정확도 | balanced accuracy | 다수 클래스 기준선 |
| :--- | ---: | ---: | ---: |
| v1 README 조건 재현 (이미지 단위, seed 42, 1회) | 57.4% | – | 57.6% |
| 이미지 단위 분할 (30회) | 56.9 ± 1.8% | 60.4 ± 1.4% | 58.6 ± 1.0% |
| 사람 단위 분할 (30회) | 46.6 ± 2.9% | 45.0 ± 2.9% | 58.6 ± 0.2% |

- v1에서 보고한 57.40%는 같은 테스트 세트에서 항상 'Medium'만 답하는 기준선(57.58%)과 같았습니다.
- 사람 단위로 평가하면 정확도가 46.6%로 떨어져 30회 중 한 번도 기준선을 넘지 못했습니다. 학습 정확도(65.7%)와의 차이는 모델이 피부톤보다 개인을 외웠다는 뜻입니다.

### 결과 2: 손등 이미지 + 비율 특성 + 얕은 트리

| 데이터 | 특성 | 정확도 | balanced accuracy | 기준선 | 기준선보다 높았던 평가 |
| :--- | :--- | ---: | ---: | ---: | ---: |
| 전체 | R·G·B·R_Ratio | 54.3 ± 4.7% | 52.6 ± 6.6% | 58.6% | 10% |
| 전체 | R_Ratio·G_Ratio | 51.9 ± 6.4% | 51.6 ± 4.4% | 58.6% | 3% |
| 손등 | R·G·B·R_Ratio | 60.8 ± 6.3% | 63.3 ± 9.3% | 57.6% | 70% |
| **손등** | **R_Ratio·G_Ratio** | **61.6 ± 6.4%** | **63.7 ± 7.0%** | **57.6%** | **80%** |

- **손등만 사용**: 손바닥은 피부톤과 관계없이 밝아 단계 간 차이를 흐립니다. 손등만 쓰면 balanced accuracy가 약 11%p 올랐습니다.
- **비율 특성 선택**: 원본 특성과 성능이 비슷하면서 밝기 배율에 영향을 받지 않아, 사진과 다른 방식으로 정규화되는 컬러 센서 입력에 더 적합합니다(6장).
- **깊이**: 중첩 검증에서 30회 중 28회가 깊이 2를 골랐습니다. 깊이가 깊어질수록 성능이 계속 떨어졌습니다(depth 2: 63.3%, depth 10: 52.4%, 제한 없음: 46.8%).

**최종 모델의 단계별 결과** (30회 테스트 결과 합산, 행 = 실제 단계, 행 기준 %)

| 실제 \ 예측 | Fair | Medium | Dark | 재현율 (30회 평균 ± 표준편차) |
| :--- | ---: | ---: | ---: | ---: |
| Fair | **47.9** | 48.6 | 3.5 | 48.0 ± 12.1% |
| Medium | 15.7 | **68.7** | 15.6 | 68.7 ± 10.3% |
| Dark | 1.5 | 24.5 | **74.0** | 74.4 ± 12.3% |

- 오분류는 대부분 이웃한 단계 사이에서 일어나고, Fair ↔ Dark 혼동은 드뭅니다(3.5%, 1.5%).
- Dark로 예측한 이미지 중 실제 Dark는 31.7%(정밀도)입니다. Medium이 Dark보다 훨씬 많아서, Medium의 15.6%만 Dark로 잘못 분류돼도 그 수가 실제 Dark 수를 넘기 때문입니다.

<p align="center"><img src="docs/feature_distribution.png" width="560" alt="사람별 피부톤 특성 분포"></p>

사람별 특성 분포를 보면 Dark는 R_Ratio가 높고 G_Ratio가 낮은 쪽에 모이지만, Fair와 Medium은 넓게 겹칩니다. 색 구성비 두 개만으로 구분할 수 있는 정보에 한계가 있다는 뜻이며, 정확도가 60%대에 머무는 이유이기도 합니다.

<br>

## ⚙️ 6. 엣지 이식: Python → C++

```
Python 학습 (scikit-learn) → 트리 구조 순회 → predictSkinTier.h 자동 생성 → 펌웨어에서 #include
```

- `ai/train_skin_tone.py`가 학습 후 `predictSkinTier()` 함수를 헤더 파일로 생성하고, 펌웨어는 이 파일을 `#include`합니다. 모델을 다시 학습해도 코드를 손으로 옮겨 붙이지 않으므로 학습 결과와 펌웨어가 어긋나지 않습니다.
- 임계값은 소수점 6자리 float 리터럴로 출력합니다. 비율 특성은 값의 범위가 좁아(손등 R_Ratio 중앙값 0.43\~0.47) 둘째 자리로 반올림하면 판별 결과가 달라집니다.
- 모든 리프가 같은 단계를 가리키는 하위 트리는 `return` 한 줄로 합칩니다.
- 최종 모델은 깊이 2, 노드 7개로, v1 함수(약 1,600줄)보다 훨씬 작습니다.

```cpp
// arduino/predictSkinTier.h (ai/train_skin_tone.py가 생성)
int predictSkinTier(float R, float G, float B, float R_Ratio) {
  float G_Ratio = G / (R + G + B + 0.0001f);
  if (R_Ratio <= 0.458930f) {
    if (R_Ratio <= 0.425438f) {
      return 1;
    } else {
      return 2;
    }
  } else {
    if (G_Ratio <= 0.316100f) {
      return 3;
    } else {
      return 1;
    }
  }
}
```

- 마지막 분기(R_Ratio가 높고 G_Ratio도 높으면 Fair)는 학습 데이터의 작은 군집을 반영한 규칙으로, 생리학적 의미를 부여하기는 어렵습니다.
- 함수 시그니처는 펌웨어와 같게 유지하고, 필요한 G_Ratio는 함수 안에서 계산합니다. 비율 특성만 쓰기 때문에 펌웨어가 센서 값을 `/c*255`로 정규화하는 배율은 판별 결과에 영향을 주지 않습니다.

<br>

## 🧮 7. SpO2 측정과 피부톤 보정

### Step 1. 원시 신호 수집
MAX30102에서 적색광(Red)과 적외선(IR) 신호를 **25Hz로 100샘플(4초)** 수집합니다. IR 값이 20,000 미만이면 손가락이 감지되지 않은 것으로 보고 다시 측정합니다.

### Step 2. 1차 SpO2 계산
Maxim의 레퍼런스 알고리즘(`spo2_algorithm`)으로 1차 SpO2와 심박수를 계산합니다. 이 알고리즘은 맥박에 따라 변하는 성분(AC)과 일정한 성분(DC)의 비율을 이용합니다.

> R = (AC<sub>Red</sub> / DC<sub>Red</sub>) / (AC<sub>IR</sub> / DC<sub>IR</sub>)

결과가 유효하지 않거나 70% 이하·100% 초과이면 신호 불량으로 처리하고 재측정합니다.

### Step 3. 피부톤 판별
컬러 센서의 RGB 원시값을 전체 광량(Clear) 기준으로 정규화하고 비율 특성을 계산해 분류 모델에 입력합니다.

```cpp
float R = (float)r / c * 255, G = (float)g / c * 255, B = (float)b / c * 255;
float R_Ratio = R / (R + G + B + 0.0001);
savedSkinTier = predictSkinTier(R, G, B, R_Ratio);   // 1: Fair, 2: Medium, 3: Dark
```

### Step 4. 피부톤 단계별 보정
광학식 산소포화도계는 어두운 피부톤에서 SpO2를 **실제보다 높게** 표시하는 경향이 있으므로, 판별된 단계에 따라 1차 SpO2에서 보정값을 뺍니다.

| 피부톤 단계 | 보정값 | 근거 |
| :--- | :---: | :--- |
| Tier 1 · Fair | 0.0%p | 기준 집단 |
| Tier 2 · Medium | −0.5%p | Fair와 Dark의 중간값 (설계 가정, 현재 표시값에는 반영되지 않음 · 아래 참고) |
| Tier 3 · Dark | **−1.0%p** | 입원 환자 코호트 연구에서 흑인 환자의 보정 평균 과대추정 **0.93%p**를 반올림 [3] |

**보정값 선정 근거**
- **Dark 단계**: Fawzy et al. (2023)는 미국 186개 병원의 COVID-19 입원 환자 중 동맥혈 산소포화도(SaO2)와 펄스옥시미터 값(SpO2)이 10분 안에 함께 측정된 24,504명을 분석했습니다. 공변량을 보정한 뒤 백인 환자 대비 SpO2 과대추정은 흑인 환자 0.93%p, 히스패닉 환자 0.49%p였습니다. [3] 같은 연구진의 2022년 연구(1,216명)에서는 흑인 환자 1.2%p로 보고되어, 편향 크기가 대체로 1%p 안팎임을 뒷받침합니다. [4]
- **인종을 피부톤의 대리 지표로 사용**: 위 연구들은 피부색을 측정하지 않고 의무기록의 자기 보고 인종·민족으로 집단을 나눴습니다. 이 프로젝트는 '흑인 집단의 평균 편향'을 'Dark 단계의 편향'으로 대신 사용했으며, 이는 설계 가정입니다.
- **Medium 단계**: 중간 피부톤을 직접 측정해 편향을 보고한 연구를 찾지 못해 Fair(0)와 Dark(1.0)의 중간값 0.5%p를 설계 가정으로 두었습니다. 같은 연구의 히스패닉 집단 수치(0.49%p)와 비슷한 크기입니다.
- **고정값을 쓴 이유**: Bickler et al. (2005)에 따르면 피부색에 따른 편향은 산소포화도가 낮을수록 커지며, SaO2 60\~70%에서 어두운 피부와 밝은 피부의 차이가 측정기별로 2.35\~4.30%p였습니다. [5] 일상적인 웰니스 측정은 대부분 정상 범위(95\~100%)에서 이루어지므로, 정상 범위에 가까운 입원 환자 코호트의 평균 편향을 고정값으로 적용했습니다. 저산소 구간에서는 보정이 부족할 수 있습니다.

**표시 단위와 보정의 관계**
- Maxim 알고리즘의 SpO2 출력과 OLED·BLE 표시값은 모두 정수입니다. 그래서 Medium의 −0.5%p는 반올림 후 표시값을 바꾸지 못합니다(97 − 0.5 = 96.5 → 97). 현재 표시값에 실제로 반영되는 보정은 Dark의 −1%p뿐입니다.
- 따라서 표시값이 바뀌는지는 "Dark로 판별되는가"로만 정해집니다. 5장의 결과를 이 기준으로 다시 보면 다음과 같습니다(사진 데이터 기준, 실제 센서 입력에서는 검증하지 않음).

| 실제 단계 | 표시값이 1%p 낮아지는 비율 (Dark로 판별) | 해석 |
| :--- | ---: | :--- |
| Fair | 3.5% | 보정이 필요 없는데 적용됨 |
| Medium | 15.6% | 설계상 0.5%p 대상인데 1%p 적용됨 |
| Dark | 74.0% | 의도한 보정이 적용됨 (26.0%는 보정 누락) |

최종 값은 100%를 넘지 않도록 제한합니다.

<br>

## 📱 8. 모바일 앱 (Flutter)

기기 데이터를 보여주는 것을 넘어, 앱에서 기기 측정을 직접 시작할 수 있는 **양방향 제어 앱**입니다.

**주요 라이브러리**: `flutter_blue_plus` (BLE) · `fl_chart` (시각화) · `flutter_secure_storage` (보안 저장소) · `http` (서버 통신)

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
| SpO2 | 2A5F | Read / Notify | 보정된 산소포화도 (정수) |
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

### v2: 피부톤 모델 재분석 (2026.12)
| 문제 | 원인 | 해결 |
| :--- | :--- | :--- |
| v1 정확도(57.40%)가 의미 있는 수치인지 불명확 | 다수 클래스 기준선을 함께 보고하지 않음 | 기준선과 balanced accuracy를 함께 계산. v1 정확도가 기준선(57.58%)과 같다는 것을 확인 |
| 성능 과대평가 | 이미지 단위 분할로 같은 사람의 사진이 학습·테스트에 섞임 | 피험자 ID 기준 분할로 재평가 (46.6%로 하락 확인) |
| 분할에 따라 결과가 크게 흔들림 | Dark 단계가 14명뿐이라 테스트 세트의 Dark 인원이 분할마다 0\~8명으로 달라짐 | 층화 그룹 5겹 교차검증 × 6회 반복, 평균 ± 표준편차로 보고 |
| 깊이 선택이 실행 환경마다 달라짐 | 점수가 거의 같은 깊이(3과 4) 중 하나를 테스트 1회 결과로 고름 | 중첩 검증 + 1-SE 규칙으로 가장 얕은 깊이를 선택 |
| 손바닥 사진이 단계 간 차이를 흐림 | 손바닥은 피부톤과 관계없이 밝음 | 손등 이미지만 사용 (balanced accuracy 약 +11%p) |
| 사진과 센서 입력의 밝기 배율 차이 | 절댓값 특성(`G <= 163.5` 등)은 정규화 방식이 다른 센서 값에 맞지 않음 | 비율 특성(R_Ratio, G_Ratio)만 사용 |
| v1 펌웨어의 판별 함수가 둘째 자리 임계값 버전이었음 | 생성된 함수를 손으로 붙여 넣으면서 변환기 수정 전 버전이 들어감. `if (R_Ratio <= 0.42) … else if (R_Ratio <= 0.42)`처럼 도달할 수 없는 분기 존재 | 생성 함수를 `predictSkinTier.h`로 저장하고 펌웨어에서 `#include`. 6자리 출력, 동일 결과 분기 병합 |
| 보정 근거 인용 오류 | 0.93%p·0.49%p 수치를 2022년 논문(1,216명)의 결과로 표기 | 실제 출처인 2023년 논문(24,504명)으로 정정, 2022년 논문은 보조 근거로 분리 |

v2 모델은 하드웨어 시연 이후 재분석으로 만든 것으로, 실기기에서는 아직 실행해 보지 않았습니다.

### v1.1: 펌웨어 개선
| 문제 | 원인 | 해결 |
| :--- | :--- | :--- |
| 피부톤 보정 방향 오류 | 초기 버전은 어두운 피부톤일수록 SpO2에 값을 **더했음**. 선행 연구는 과대추정을 보고하므로 오차를 키우는 방향 | 보정 방향을 **빼는 방향**으로 바꾸고, 보정값을 선행 연구 수치 기반으로 재설정 |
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
| 센서 입력에서의 검증 부재 | 모델은 카메라 사진으로 학습했고, 실제 입력은 컬러 센서 값. 비율 특성으로 밝기 배율 차이는 없앴지만, 카메라와 센서의 분광 감도·조명(센서 내장 LED, 접촉 측정) 차이는 남아 있음. 손등 사진으로 학습했지만 기기는 손가락 끝(손바닥 쪽)을 측정 | 여러 피부톤 참여자의 센서 값을 수집해 분포를 비교하고, 센서 데이터로 재학습 · 흰색 기준판으로 센서 보정 |
| 분류 성능 | balanced accuracy 63.7%, Fair 재현율 48%. 색 구성비 두 개만으로는 Fair와 Medium이 크게 겹침 | 색공간 특성(ITA°, CIELab 등) 검토, 피부색 측정 장비로 라벨링된 데이터 확보 |
| Dark 단계 데이터 부족 | 14명. 단계별 수치의 불확실성이 큼 (Dark 재현율 표준편차 12.3%p) | 어두운 피부톤 참여자가 많은 데이터셋 추가 |
| 라벨의 성격 | 11K Hands의 피부색 라벨은 사진을 보고 붙인 범주로, 피부색 측정값이 아님 | 측정 기반 피부색 지표 사용 |
| 보정 근거의 대리 변수 | 보정값은 자기 보고 인종 집단의 평균 편향이며, 피부톤 단계의 편향을 직접 측정한 값이 아님 | 피부색을 측정한 연구의 수치로 교체 |
| 고정 보정값 | 편향은 산소포화도가 낮을수록 커지지만 [5], 현재는 단계별 고정값만 적용 | 1차 SpO2 구간별로 보정값을 달리하는 방식 |
| 정수 표시 | Medium 보정(0.5%p)이 표시값에 반영되지 않음 | 소수점 한 자리 표시·전송 (앱 프로토콜 변경 필요) |
| 보정 효과 검증 부재 | 1%p 보정은 저가 센서와 레퍼런스 알고리즘의 측정 변동보다 작을 수 있음. 상용 측정기·기준 장비와 비교한 검증은 수행하지 않음 | 다양한 피부톤 참여자를 대상으로 기준 장비와 동시 측정 |
| BLE UUID | 표준 규격 UUID(2A19 Battery Level 등)를 다른 의미의 값에 사용해, 범용 BLE 앱에서는 잘못 해석될 수 있음 | 서비스·특성에 자체 128비트 UUID 사용 |

<br>

## 📂 12. 저장소 구조와 실행 방법

```
SkinTone-SpO2-AI/
├── ai/
│   ├── train_skin_tone.py     # 특성 추출, 평가, 그림·C++ 코드 생성
│   ├── requirements.txt
│   └── results.txt            # README 5장 수치의 원본 실행 결과
├── arduino/
│   ├── SkinTone_SpO2.ino      # 펌웨어 (센서 제어, 피부톤 판별, 보정, BLE)
│   └── predictSkinTier.h      # train_skin_tone.py가 생성한 판별 함수
├── frontend/                  # Flutter 앱
├── backend/                   # Spring Boot 서버
├── docs/                      # 시연 영상, 하드웨어 사진, 회로도, 분석 그림
└── README.md
```

<details>
<summary><b>실행 방법 (펼쳐보기)</b></summary>

**1. AI 모델 학습 (Google Colab 기준)**

11K Hands 원본 데이터를 내려받아 실행합니다. 특성 추출에 약 6분이 걸리고, 이후 실행은 저장된 `features.csv`를 재사용합니다.

```python
!gdown 1RC86-rVOR8c93XAfM9b9R45L7C2B0FdA -O HandInfo.csv   # 메타데이터
!gdown 1KcMYcNJgtK1zZvfl_9sTqnyBUTri2aP2 -O Hands.zip      # 이미지 (632MB)
!unzip -q Hands.zip -d Hands
!python train_skin_tone.py
```

실행하면 `results.txt`, `features.csv`, `docs/*.png`, `predictSkinTier.h`가 생성됩니다. `predictSkinTier.h`를 `arduino/` 폴더로 복사합니다.

**2. 펌웨어**
- Arduino IDE에서 `arduino/SkinTone_SpO2.ino`를 엽니다. (`predictSkinTier.h`가 같은 폴더에 있어야 합니다.)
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
3. Fawzy A, Wu TD, Wang K, et al. *Clinical Outcomes Associated With Overestimation of Oxygen Saturation by Pulse Oximetry in Patients Hospitalized With COVID-19.* JAMA Netw Open. 2023;6(8):e2330856. doi:10.1001/jamanetworkopen.2023.30856
4. Fawzy A, Wu TD, Wang K, et al. *Racial and Ethnic Discrepancy in Pulse Oximetry and Delayed Identification of Treatment Eligibility Among Patients With COVID-19.* JAMA Intern Med. 2022;182(7):730–738. doi:10.1001/jamainternmed.2022.1906
5. Bickler PE, Feiner JR, Severinghaus JW. *Effects of skin pigmentation on pulse oximeter accuracy at low saturation.* Anesthesiology. 2005;102(4):715–719. doi:10.1097/00000542-200504000-00004
6. Afifi M. *11K Hands: Gender recognition and biometric identification using a large dataset of hand images.* Multimedia Tools and Applications. 2019. doi:10.1007/s11042-019-7424-8
