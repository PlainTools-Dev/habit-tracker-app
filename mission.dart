import 'enums.dart';
import 'task.dart';

/// A Mission is a compilation of Tasks, framed around a user's stated
/// goal, spanning a duration (e.g. a 30 or 100-day arc). Completing a
/// mission is what actually moves tier progression forward.
class Mission {
  final String id;
  final String title;
  final String description; // the "why" — frames the effort
  final PathType path;
  final List<GoalTag> goalTags; // which onboarding goals this serves
  final List<Task> tasks; // the compiled task set
  final int durationDays;

  /// Fraction of days (0.0-1.0) a user must hit to count the mission
  /// as completed. Deliberately not 1.0 — real life has off days,
  /// and the regression logic elsewhere is already conservative.
  final double completionThreshold;

  final TierLevel minTier;

  const Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.path,
    required this.goalTags,
    required this.tasks,
    required this.durationDays,
    this.completionThreshold = 0.8,
    this.minTier = TierLevel.iron,
  });
}

/// Tracks a user's live progress through an active mission instance.
/// Kept separate from the static Mission definition so one Mission
/// template can be reused across users/cycles.
class MissionProgress {
  final Mission mission;
  final DateTime startedOn;
  final Map<String, List<DateTime>> completionLog; // taskId -> completion timestamps

  MissionProgress({
    required this.mission,
    required this.startedOn,
    Map<String, List<DateTime>>? completionLog,
  }) : completionLog = completionLog ?? {for (final t in mission.tasks) t.id: []};

  void logCompletion(String taskId, DateTime when) {
    completionLog.putIfAbsent(taskId, () => []).add(when);
  }

  /// Rough completion fraction across all tasks vs. expected daily hits.
  double get completionFraction {
    final elapsedDays = DateTime.now().difference(startedOn).inDays.clamp(1, mission.durationDays);
    final expectedTotal = mission.tasks.length * elapsedDays;
    final actualTotal = completionLog.values.fold<int>(0, (sum, list) => sum + list.length);
    if (expectedTotal == 0) return 0.0;
    return (actualTotal / expectedTotal).clamp(0.0, 1.0);
  }

  bool get isSuccessful => completionFraction >= mission.completionThreshold;
}
