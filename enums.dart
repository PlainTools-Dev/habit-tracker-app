// models/enums.dart
enum PathType { strength, knowledge, spirit, reflection }

enum TierLevel { iron, steel, titanium }

extension TierLevelX on TierLevel {
  double get difficultyMultiplier {
    switch (this) {
      case TierLevel.iron: return 1.0;
      case TierLevel.steel: return 1.4;
      case TierLevel.titanium: return 1.7;
    }
  }
}

enum GoalTag {
  // Existing fitness
  generalFitness,
  buildStrength,
  buildEndurance,
  mobilityAndFlexibility,
  beginnerFriendly,

  // Knowledge
  improveMemory,
  improveRetention,
  improveFocus,
  buildDiscipline,

  // Spirit
  buildEmpathy,
  prosocialBehavior,

  // Reflection
  reduceRumination,
  valuesAlignment,
}
