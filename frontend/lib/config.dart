// 서버 주소. 기본값은 안드로이드 에뮬레이터용입니다.
// 실제 폰: flutter run --dart-define=API_BASE_URL=http://<PC의 IP>:8080/api
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080/api',
);
