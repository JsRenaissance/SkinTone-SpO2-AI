#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <ArduinoBLE.h> // 블루투스 라이브러리 추가
#include "Adafruit_TCS34725.h"
#include "MAX30105.h"
#include "spo2_algorithm.h"
#include "predictSkinTier.h" // ai/train_skin_tone.py가 생성한 피부톤 분류 함수 (직접 수정하지 말 것)

// [OLED 및 센서 설정]
#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 64
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, -1);
Adafruit_TCS34725 tcs = Adafruit_TCS34725(TCS34725_INTEGRATIONTIME_50MS, TCS34725_GAIN_4X);
MAX30105 particleSensor;

// [핀 설정]
const int BUTTON_PIN = 2;
const int BUZZER_PIN = 8;
const int LED_R = 9;
const int LED_G = 10;
const int LED_B = 11;

// [BLE 설정]
BLEService oximeterService("1822"); // 산소포화도 서비스 UUID
BLEIntCharacteristic spo2Char("2A5F", BLERead | BLENotify); // SpO2 특성
BLEIntCharacteristic bpmChar("2A37", BLERead | BLENotify); // BPM 특성
BLEIntCharacteristic tierChar("2A19", BLERead | BLENotify); // 피부톤 특성

// ⭐ [새로 추가됨] 앱에서 측정 시작 명령을 받을 쓰기 전용 특성 (UUID: FFF1)
BLEByteCharacteristic commandChar("FFF1", BLEWrite);

// [전역 데이터]
uint32_t irBuffer[100], redBuffer[100];
int32_t spo2, heartRate;
int8_t validSPO2, validHeartRate;
int savedSkinTier = 0;

// [피부톤 보정값] 단위: %p (근거: docs/DEVICE.md)
// 주의: Maxim 알고리즘의 SpO2 출력과 표시값이 모두 정수라서 0.5%p 보정은 반올림 후 표시값을 바꾸지 못한다.
//       (예: 97 - 0.5 = 96.5 → roundf → 97) 현재 표시값에 실제로 반영되는 보정은 Dark의 1.0%p뿐이다.
const float SKIN_OFFSET_MEDIUM = 0.5;
const float SKIN_OFFSET_DARK   = 1.0;

void setup() {
  Serial.begin(115200);
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(LED_R, OUTPUT); pinMode(LED_G, OUTPUT); pinMode(LED_B, OUTPUT);
  
  display.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  tcs.begin();
  particleSensor.begin(Wire, I2C_SPEED_FAST);
  particleSensor.setup(60, 4, 2, 100, 411, 4096); // 100Hz ÷ 평균 4 = 25Hz (Maxim 알고리즘 기준 샘플링 속도)

  // [블루투스 초기화]
  if (!BLE.begin()) {
    Serial.println("BLE 시작 실패!");
  } else {
    BLE.setLocalName("Smart_Oximeter_AI"); // 앱에서 보일 이름
    BLE.setAdvertisedService(oximeterService);
    oximeterService.addCharacteristic(spo2Char);
    oximeterService.addCharacteristic(bpmChar);
    oximeterService.addCharacteristic(tierChar);
    
    // ⭐ [새로 추가됨] 서비스에 명령 수신용 특성 추가
    oximeterService.addCharacteristic(commandChar);
    
    BLE.addService(oximeterService);
    BLE.advertise();
    Serial.println("Bluetooth 서비스 시작됨.");
  }

  showReadyScreen();
}

void loop() {
  BLE.poll(); // 블루투스 연결 이벤트 확인

  // 1. 기존 기기 자체의 물리 버튼 로직
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(300);
    startAdvancedMeasure();
  }

  // ⭐ 2. [새로 추가됨] 스마트폰 앱(Flutter)에서 블루투스로 보낸 측정 시작 명령 수신
  if (commandChar.written()) {
    if (commandChar.value() == 1) { // 앱에서 숫자 1을 보냈다면
      Serial.println("앱에서 측정 시작 명령 수신 완료!");
      
      // 혹시 모를 중복 실행을 막기 위해 값을 즉시 0으로 초기화
      commandChar.writeValue(0); 
      
      startAdvancedMeasure(); // 즉시 측정 시작
    }
  }
}

void startAdvancedMeasure() {
  savedSkinTier = 0;

  // STEP 1: 피부톤 카운트다운 (4초)
  for(int i = 4; i > 0; i--) {
    displayCountdown("STEP 1: SKIN TONE", "TOUCH COLOR SENSOR", i);
    setColor(0, 0, 255); tone(BUZZER_PIN, 800, 50); delay(500);
    setColor(0, 0, 0); delay(500);
    BLE.poll(); // 측정 중에도 BLE 연결 유지
  }

  displayStatus("MEASURING SKIN...", "WAIT A MOMENT", 1);
  while (!measureSkinTone()) {
    delay(100);
    BLE.poll(); 
    if (digitalRead(BUTTON_PIN) == LOW) { showReadyScreen(); return; }
  }
  
  setColor(255, 255, 0); 
  tone(BUZZER_PIN, 1500, 100); delay(150); tone(BUZZER_PIN, 1500, 100);

  // STEP 2: SpO2 이동 카운트다운 (4초)
  for(int i = 4; i > 0; i--) {
    displayCountdown("STEP 2: SpO2", "MOVE TO RED SENSOR", i);
    setColor(255, 150, 0); tone(BUZZER_PIN, 800, 50); delay(500);
    setColor(0, 0, 0); delay(500);
    BLE.poll(); 
  }

  bool spo2Success = false;
  while (!spo2Success) {
    BLE.poll(); 
    if (measureSpO2()) {
      spo2Success = true;
    } else {
      if(digitalRead(BUTTON_PIN) == LOW) { showReadyScreen(); return; }
    }
  }
}

// 오리지널 실전용 피부톤 측정 로직
bool measureSkinTone() {
  uint16_t r, g, b, c;
  tcs.getRawData(&r, &g, &b, &c);
  if (c < 50) return false; 
  float R = (float)r/c*255, G = (float)g/c*255, B = (float)b/c*255;
  float R_Ratio = R/(R+G+B+0.0001);
  // 현재 모델은 비율 특성(R_Ratio, G_Ratio)만 사용하므로 위의 /c*255 스케일은 판별 결과에 영향을 주지 않는다.

  // 머신러닝 기반 판별 함수 호출
  savedSkinTier = predictSkinTier(R, G, B, R_Ratio);
  return true;
}

// 오리지널 실전용 산소포화도 알고리즘 로직
bool measureSpO2() {
  particleSensor.check();
  particleSensor.clearFIFO(); 
  
  long irValue = particleSensor.getIR();
  if (irValue < 20000) { 
    displayError("FINGER NOT FOUND");
    return false;
  }

  displayStatus("MEASURING SpO2...", "KEEP STILL!", 1);

  for (byte i = 0 ; i < 100 ; i++) {
    int timeout = 0;
    while (!particleSensor.available()) {
      particleSensor.check();
      BLE.poll(); 
      timeout++;
      if (timeout > 500) { displayError("SENSOR TIMEOUT"); return false; }
      delay(1);
    }
    redBuffer[i] = particleSensor.getRed();
    irBuffer[i] = particleSensor.getIR();
    particleSensor.nextSample();

    if (i % 20 == 0) {
      setColor(255, 150, 0); 
      tone(BUZZER_PIN, 1000, 20);
    } else if (i % 20 == 5) {
      setColor(0, 0, 0);
    }
  }

  // 실제 라이브러리 연산 수행
  maxim_heart_rate_and_oxygen_saturation(irBuffer, 100, redBuffer, &spo2, &validSPO2, &heartRate, &validHeartRate);

  if (validSPO2 == 1 && spo2 > 70 && spo2 <= 100) {
    float finalSpO2 = (float)spo2;
    
    // 피부톤 보정 (근거: docs/DEVICE.md)
    // 광학식 산소포화도계는 어두운 피부톤에서 SpO2를 실제보다 높게 표시하는 경향이 보고되어 있으므로 보정값을 뺀다.
    // Dark: Fawzy et al.(2023)에서 흑인 환자의 보정 평균 과대추정 0.93%p를 반올림한 1.0%p
    //       (연구의 집단 구분은 자기 보고 인종이며, 이를 피부톤 단계의 대리 지표로 사용한 설계 가정)
    // Medium: Fair(0)와 Dark(1.0)의 중간값으로 설정한 설계 가정
    if(savedSkinTier == 2) finalSpO2 -= SKIN_OFFSET_MEDIUM;
    else if(savedSkinTier == 3) finalSpO2 -= SKIN_OFFSET_DARK;
    if(finalSpO2 > 100) finalSpO2 = 100.0;
    int displaySpO2 = (int)roundf(finalSpO2); // 소수점 버림 대신 반올림
    
    // [데이터 전송 로직] 블루투스가 연결되어 있으면 전송
    if (BLE.connected()) {
      spo2Char.writeValue(displaySpO2);
      bpmChar.writeValue((int)heartRate);
      tierChar.writeValue(savedSkinTier);
      Serial.println("Bluetooth를 통해 실측 데이터를 전송했습니다.");
    }

    showResult(savedSkinTier, displaySpO2, heartRate);
    return true;
  } else {
    displayError("LOW SIGNAL");
    return false;
  }
}

// [나머지 헬퍼 함수들]
void showResult(int tier, float s, int h) {
  setColor(0, 255, 0);
  for(int f=1000; f<2000; f+=200) { tone(BUZZER_PIN, f, 50); delay(60); }
  unsigned long startTime = millis();
  while (millis() - startTime < 7000) {
    display.clearDisplay();
    display.setTextSize(1); display.setCursor(0, 0);
    display.print("SKIN TIER: "); display.setTextSize(2); display.println(tier);
    display.drawFastHLine(0, 18, 128, WHITE); 
    display.setCursor(0, 25); display.setTextSize(2);
    display.print("SpO2: "); display.print((int)s); display.println("%");
    display.setTextSize(1); display.setCursor(0, 50);
    display.print("BPM: "); display.print(h);
    display.print((int)s >= 95 ? "  |  NORMAL" : "  |  CHECK"); // 95% 미만이면 CHECK 표시
    display.display();
    if (digitalRead(BUTTON_PIN) == LOW) { delay(200); break; }
    BLE.poll(); 
  }
  showReadyScreen();
}

void showReadyScreen() {
  savedSkinTier = 0;
  setColor(0, 0, 255);
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextColor(SSD1306_WHITE);
  display.setCursor(25, 20);
  display.println("SYSTEM READY");
  display.setCursor(15, 40);
  // 블루투스 연결 여부 표시
  if (BLE.connected()) display.println("APP CONNECTED");
  else display.println("PUSH TO MEASURE");
  display.display();
}

void displayCountdown(String title, String guide, int sec) {
  display.clearDisplay();
  display.setTextSize(1); display.setCursor(0, 5); display.println(title);
  display.setCursor(0, 18); display.println(guide);
  display.setTextSize(3); display.setCursor(55, 35); display.print(sec);
  display.display();
}

void displayStatus(String l1, String l2, int fontSize) {
  display.clearDisplay();
  display.setTextSize(fontSize);
  display.setCursor(0, 15); display.println(l1);
  display.setCursor(0, 35); display.println(l2);
  display.display();
}

void displayError(String msg) {
  setColor(255, 0, 0); tone(BUZZER_PIN, 300, 500);
  display.clearDisplay(); display.setTextSize(1);
  display.setCursor(0, 20); display.println("ERROR:"); display.println(msg);
  display.display(); delay(1500);
}

void setColor(int r, int g, int b) {
  analogWrite(LED_R, r); analogWrite(LED_G, g); analogWrite(LED_B, b);
}
