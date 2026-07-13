import '../models/enums.dart';
import '../models/task.dart';
import '../models/mission.dart';
import '../data/strength_exercise_bank.dart';

/// User-declared constraints from onboarding. Kept minimal for MVP —
/// expand only when a real task needs to check against something new.
class UserProfile {
  final List<GoalTag> goals;
  final TierLevel currentTier;
  final List<String> declaredLimitations; // free-text, matched against contraindications

  const UserProfile({
    required this.goals,
    required this.currentTier,
    this.declaredLimitations = const [],
  });
}

/// The core generator: rules-based, deterministic, no AI.
/// Given a user profile, produces a Mission by filtering the exercise
/// bank against tier, goal tags, and declared limitations, then
/// compiling a fixed-length task set.
class MissionGenerator {
  static const int _defaultMissionDurationDays = 30;
  static const int _tasksPerMission = 4;

  /// Filters out any task whose contraindications overlap with the
  /// user's declared limitations. This check happens BEFORE tier
  /// filtering — safety first, difficulty second.
  static List<Task> _safeTasks(List<Task> candidates, UserProfile profile) {
    return candidates.where((task) {
      final hasConflict = task.contraindications.any(
        (c) => profile.declaredLimitations.any(
          (limit) => limit.toLowerCase().contains(c.toLowerCase()) ||
              c.toLowerCase().contains(limit.toLowerCase()),
        ),
      );
      return !hasConflict;
    }).toList();
  }

  static List<Task> _tierEligible(List<Task> candidates, TierLevel tier) {
    // A task is eligible if its minTier is at or below the user's current tier.
    return candidates.where((t) => t.minTier.index <= tier.index).toList();
  }

  /// Generates a Strength-path mission for the given profile.
  /// Other paths (Knowledge/Spirit/Reflection) will get their own
  /// generator methods once their content banks exist — this one
  /// is deliberately Strength-only for now.
  static Mission generateStrengthMission(UserProfile profile) {
    var pool = _safeTasks(strengthExerciseBank, profile);
    pool = _tierEligible(pool, profile.currentTier);

    if (pool.isEmpty) {
      throw StateError(
        'No eligible Strength tasks for this profile — check declared '
        'limitations aren\'t over-filtering the bank.',
      );
    }

    // Simple, transparent selection: take up to _tasksPerMission tasks,
    // prioritizing variety across movement patterns (push/pull/legs/core)
    // over random selection. This is a rules-based heuristic, not ML.
    final selected = _selectVariedTasks(pool, _tasksPerMission);

    final goalLabel = profile.goals.contains(GoalTag.buildStrength)
        ? 'Build Strength'
        : profile.goals.contains(GoalTag.buildEndurance)
            ? 'Build Endurance'
            : 'General Fitness';

    return Mission(
      id: 'strength_${profile.currentTier.name}_${DateTime.now().millisecondsSinceEpoch}',
      title: '${profile.currentTier.name[0].toUpperCase()}${profile.currentTier.name.substring(1)} Forging: $goalLabel',
      description:
          'A ${_defaultMissionDurationDays}-day arc of consistent, '
          'foundational work. Progress here is what moves you toward the next tier.',
      path: PathType.strength,
      goalTags: profile.goals,
      tasks: selected,
      durationDays: _defaultMissionDurationDays,
      minTier: profile.currentTier,
    );
  }

  /// Picks tasks favoring movement-pattern variety (push, pull, legs, core)
  /// rather than e.g. four push variants in one mission.
  static List<Task> _selectVariedTasks(List<Task> pool, int count) {
    const patternKeywords = {
      'push': ['pushup', 'push-up'],
      'pull': ['row', 'pullup', 'pull-up'],
      'legs': ['squat'],
      'core': ['plank'],
    };

    final selected = <Task>[];
    final usedPatterns = <String>{};

    for (final entry in patternKeywords.entries) {
      final match = pool.firstWhere(
        (t) => entry.value.any((kw) => t.id.contains(kw)),
        orElse: () => pool.first,
      );
      if (!selected.contains(match)) {
        selected.add(match);
        usedPatterns.add(entry.key);
      }
      if (selected.length >= count) break;
    }

    // Fill any remaining slots with whatever's left in the pool.
    for (final task in pool) {
      if (selected.length >= count) break;
      if (!selected.contains(task)) selected.add(task);
    }

    return selected.take(count).toList();
  }

  /// Selects a mission from a set of pre-designed templates (used by
  /// Knowledge, Spirit, and Reflection — unlike Strength, these paths
  /// use curated mission arcs rather than dynamically compiled ones,
  /// since "variety" for cognitive/behavioral tasks doesn't map onto
  /// movement-pattern slots the way exercises do).
  ///
  /// Applies the same safety-first, tier-second filtering as Strength:
  /// 1. Drop any task within a template whose contraindications conflict
  ///    with the user's declared limitations.
  /// 2. Drop any template mission the user's tier isn't high enough for.
  /// 3. Drop any template that's left with zero tasks after step 1.
  /// 4. Return the highest-tier eligible template (most challenging
  ///    appropriate option), or null if nothing qualifies.
  static Mission? selectTemplateMission(
    List<Mission> templates,
    UserProfile profile,
  ) {
    final eligible = templates.where((m) => m.minTier.index <= profile.currentTier.index);

    Mission? best;
    for (final template in eligible) {
      final safeTasks = _safeTasks(template.tasks, profile);
      if (safeTasks.isEmpty) continue; // every task in this template got filtered out

      final candidate = Mission(
        // Deliberately NOT appending a timestamp here (unlike Strength's
        // dynamic generation) — these are fixed templates, and storage
        // needs to look this mission back up by its stable ID later.
        // A timestamp suffix would break that lookup every time.
        id: template.id,
        title: template.title,
        description: template.description,
        path: template.path,
        goalTags: template.goalTags,
        tasks: safeTasks,
        durationDays: template.durationDays,
        completionThreshold: template.completionThreshold,
        minTier: template.minTier,
      );

      if (best == null || candidate.minTier.index > best!.minTier.index) {
        best = candidate;
      }
    }
    return best;
  }
}
