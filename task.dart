import 'enums.dart';

/// A Task is a single short, everyday action — e.g. "10 push-ups" or
/// "Read one chapter." Tasks are the atoms; Missions compile them.
class Task {
  final String id;
  final String title;
  final PathType path;
  final int estimatedMinutes;

  /// Base reps/sets/duration BEFORE tier multiplier is applied.
  /// For non-exercise tasks (Knowledge/Spirit/Reflection), this can
  /// represent pages, minutes, or count depending on [unit].
  final int baseQuantity;
  final String unit; // e.g. "reps", "minutes", "pages"

  /// Plain-language how-to. Kept short — this is a task card, not an article.
  final String instructions;

  /// Form cues / safety notes. Non-empty for anything physical.
  final List<String> formCues;

  /// Known contraindications — conditions where this task should be
  /// skipped or swapped. The generator checks these against user-declared
  /// limitations at onboarding.
  final List<String> contraindications;

  /// Where this task's guidance comes from. Every Strength-path task
  /// must have a real source — no invented programming.
  final String source;

  /// Minimum tier required before this task is offered at all.
  final TierLevel minTier;

  const Task({
    required this.id,
    required this.title,
    required this.path,
    required this.estimatedMinutes,
    required this.baseQuantity,
    required this.unit,
    required this.instructions,
    this.formCues = const [],
    this.contraindications = const [],
    required this.source,
    this.minTier = TierLevel.iron,
  });

  /// Scales quantity by tier. Rounds up so progression always feels
  /// like *something* changed, never a flat repeat.
  int quantityForTier(TierLevel tier) {
    return (baseQuantity * tier.difficultyMultiplier).ceil();
  }
}
