// data/calculators_service.dart
// Background utility calculators (BMI + Water) — not gamified

class CalculatorsService {
  /// BMI using standard formula (weight in kg, height in meters)
  static double calculateBMI(double weightKg, double heightM) {
    if (heightM <= 0) return 0.0;
    return weightKg / (heightM * heightM);
  }

  /// Recommended daily water intake in ml (approx 33ml per kg)
  static int recommendedWaterMl(double weightKg, {bool highActivity = false}) {
    final base = (weightKg * 33).round();
    return highActivity ? (base * 1.2).round() : base;
  }

  static String bmiCategory(double bmi) {
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25.0) return "Normal weight";
    if (bmi < 30.0) return "Overweight";
    return "Obese";
  }
}
