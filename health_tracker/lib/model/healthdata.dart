import 'package:flutter/material.dart';

class HealthData extends ChangeNotifier {
  String _weight = '72';
  String _heartRate = '78';
  String _waterIntake = '1.5';
  String _sleepHours = '7.5';

  String _heightCm = '175';
  String _calorieIntake = '2000';

  // getters
  String get weight => _weight;
  String get heartRate => _heartRate;
  String get waterIntake => _waterIntake;
  String get sleepHours => _sleepHours;
  String get heightCm => _heightCm;
  String get calorieIntake => _calorieIntake;

  // helpers (netjes voor parse)
  double get weightValue => double.tryParse(_weight.replaceAll(',', '.')) ?? 0;
  int get heartRateValue => int.tryParse(_heartRate.trim()) ?? 0;
  double get waterValue =>
      double.tryParse(_waterIntake.replaceAll(',', '.')) ?? 0;
  double get sleepValue =>
      double.tryParse(_sleepHours.replaceAll(',', '.')) ?? 0;
  double get heightValue =>
      double.tryParse(_heightCm.replaceAll(',', '.')) ?? 0;
  int get calorieValue => int.tryParse(_calorieIntake.trim()) ?? 0;

  // BMI berekening
  double get bmi {
    final w = weightValue;
    final hCm = heightValue;
    if (w <= 0 || hCm <= 0) return 0;

    final hM = hCm / 100;
    return w / (hM * hM);
  }

  // updates (trim + comma fix)
  void updateWeight(String newWeight) {
    _weight = newWeight.trim();
    notifyListeners();
  }

  void updateHeartRate(String newHeartRate) {
    _heartRate = newHeartRate.trim();
    notifyListeners();
  }

  void updateWaterIntake(String newWater) {
    _waterIntake = newWater.trim().replaceAll(',', '.');
    notifyListeners();
  }

  void updateSleepHours(String newSleep) {
    _sleepHours = newSleep.trim().replaceAll(',', '.');
    notifyListeners();
  }

  void updateHeight(String newHeightCm) {
    _heightCm = newHeightCm.trim().replaceAll(',', '.');
    notifyListeners();
  }

  void updateCalorieIntake(String newCalories) {
    _calorieIntake = newCalories.trim();
    notifyListeners();
  }
}
