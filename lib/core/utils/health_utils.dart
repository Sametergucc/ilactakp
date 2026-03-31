class HealthUtils {
  HealthUtils._();

  static double calculateBMI(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  static String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Zayıf';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Fazla Kilolu';
    return 'Obez';
  }

  static String getBloodPressureStatus(int systolic, int diastolic) {
    if (systolic < 120 && diastolic < 80) return 'Normal';
    if (systolic < 130 && diastolic < 80) return 'Yüksek Normal';
    if (systolic < 140 || diastolic < 90) return 'Evre 1 Yüksek';
    return 'Evre 2 Yüksek';
  }

  static String getHeartRateStatus(int bpm) {
    if (bpm < 60) return 'Düşük';
    if (bpm <= 100) return 'Normal';
    return 'Yüksek';
  }

  static String getBloodSugarStatus(double mmol, {bool fasting = true}) {
    if (fasting) {
      if (mmol < 3.9) return 'Düşük';
      if (mmol <= 5.5) return 'Normal';
      if (mmol <= 7.0) return 'Yüksek Normal';
      return 'Yüksek';
    } else {
      if (mmol < 3.9) return 'Düşük';
      if (mmol <= 7.8) return 'Normal';
      return 'Yüksek';
    }
  }

  static double calculateCaloriesBurned(
      int durationMinutes, double weightKg, String activityType) {
    final met = _getMET(activityType);
    return met * weightKg * (durationMinutes / 60);
  }

  static double _getMET(String activityType) {
    switch (activityType.toLowerCase()) {
      case 'running':
        return 9.8;
      case 'cycling':
        return 7.5;
      case 'swimming':
        return 8.0;
      case 'walking':
        return 3.5;
      case 'weightlifting':
        return 5.0;
      case 'yoga':
        return 2.5;
      default:
        return 5.0;
    }
  }

  static double calculateDailyCalorieNeeds({
    required double weightKg,
    required double heightCm,
    required int age,
    required bool isMale,
    required double activityMultiplier,
  }) {
    double bmr;
    if (isMale) {
      bmr = 88.362 + (13.397 * weightKg) + (4.799 * heightCm) - (5.677 * age);
    } else {
      bmr = 447.593 + (9.247 * weightKg) + (3.098 * heightCm) - (4.330 * age);
    }
    return bmr * activityMultiplier;
  }

  static int calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  static String getMoodEmoji(int rating) {
    switch (rating) {
      case 1:
        return '😢';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  static String getMoodLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Çok Kötü';
      case 2:
        return 'Kötü';
      case 3:
        return 'Orta';
      case 4:
        return 'İyi';
      case 5:
        return 'Harika';
      default:
        return 'Bilinmiyor';
    }
  }
}
