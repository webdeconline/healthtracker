class AiTips {
  final String heart;
  final String weight;
  final String water;
  final String sleep;

  final String bmi;
  final String calorie;

  const AiTips({
    required this.heart,
    required this.weight,
    required this.water,
    required this.sleep,
    required this.bmi,
    required this.calorie,
  });

  // Handige getters (zodat je in UI meer duidelijke namen kan gebruiken)
  String get heartRateTip => heart;
  String get weightTip => weight;
  String get waterTip => water;
  String get sleepTip => sleep;
}
