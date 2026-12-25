// 기기가 판별한 피부톤 단계의 표시 이름
String skinTierLabel(int tier) {
  switch (tier) {
    case 1:
      return '1 (Fair)';
    case 2:
      return '2 (Medium)';
    case 3:
      return '3 (Dark)';
    default:
      return '-';
  }
}
