// data/hive_storage_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/enums.dart';
import '../models/task.dart';
import '../models/mission.dart';
import 'strength_exercise_bank.dart';
import 'knowledge_bank.dart';
import 'spirit_bank.dart';
import 'reflection_bank.dart';

/// Persists tier progress and mission progress locally via Hive.
///
/// IMPORTANT ARCHITECTURE NOTE: Strength missions are generated
/// dynamically (MissionGenerator.generateStrengthMission), with a
/// fresh timestamp-based ID every time — there is no static
/// strengthMissions list to look them up in later, unlike Knowledge/
/// Spirit/Reflection which use fixed Mission templates. Because of
/// this, Strength progress is reconstructed from its component task
/// IDs (looked up against strengthExerciseBank) plus the mission's
/// own metadata, all stored directly — NOT by re-looking-up a
/// "canonical" Strength mission that doesn't persistently exist.
class HiveStorageService {
  static const String _boxName = 'app_progress_v1';
  static const String _tiersKey = 'path_tiers';
  static const String _progressKey = 'mission_progress';

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  // === Tier Progress ===
  Map<PathType, TierLevel> getPathTiers() {
    final raw = _box.get(_tiersKey, defaultValue: <String, String>{});
    return Map<String, dynamic>.from(raw).map(
      (key, value) => MapEntry(PathType.values.byName(key), TierLevel.values.byName(value)),
    );
  }

  Future<void> savePathTier(PathType path, TierLevel tier) async {
    final current = Map<String, String>.from(_box.get(_tiersKey, defaultValue: {}));
    current[path.name] = tier.name;
    await _box.put(_tiersKey, current);
  }

  // === Mission Progress ===
  List<MissionProgress> getAllProgress() {
    final rawList = _box.get(_progressKey, defaultValue: <Map>[]) as List;
    final results = <MissionProgress>[];
    for (final map in rawList) {
      try {
        results.add(_fromMap(Map<String, dynamic>.from(map)));
      } catch (e) {
        // A saved mission a user no longer has access to (e.g. a
        // Strength task that's since been removed from the bank)
        // shouldn't crash the whole load — skip it, don't throw.
        // ignore: avoid_print
        print('Skipping unrecoverable mission progress record: $e');
      }
    }
    return results;
  }

  Future<void> saveProgress(MissionProgress progress) async {
    final all = getAllProgress();
    final idx = all.indexWhere((p) => p.mission.id == progress.mission.id);
    if (idx >= 0) {
      all[idx] = progress;
    } else {
      all.add(progress);
    }
    final raw = all.map((p) => _toMap(p)).toList();
    await _box.put(_progressKey, raw);
  }

  Map<String, dynamic> _toMap(MissionProgress p) {
    final isStrength = p.mission.path == PathType.strength;
    return {
      'path': p.mission.path.name,
      'missionId': p.mission.id,
      'startedOn': p.startedOn.toIso8601String(),
      'completionLog': p.completionLog.map(
        (taskId, dates) => MapEntry(taskId, dates.map((d) => d.toIso8601String()).toList()),
      ),
      // Only needed for Strength, since there's no static template to
      // look the mission back up in — everything required to rebuild
      // it is stored directly here instead.
      if (isStrength) ...{
        'title': p.mission.title,
        'description': p.mission.description,
        'goalTags': p.mission.goalTags.map((g) => g.name).toList(),
        'durationDays': p.mission.durationDays,
        'completionThreshold': p.mission.completionThreshold,
        'minTier': p.mission.minTier.name,
        'taskIds': p.mission.tasks.map((t) => t.id).toList(),
      },
    };
  }

  MissionProgress _fromMap(Map<String, dynamic> map) {
    final path = PathType.values.byName(map['path'] as String);
    final startedOn = DateTime.parse(map['startedOn'] as String);
    final completionLog = (map['completionLog'] as Map).map(
      (taskId, dates) => MapEntry(
        taskId as String,
        (dates as List).map((d) => DateTime.parse(d as String)).toList(),
      ),
    );

    if (path == PathType.strength) {
      final taskIds = List<String>.from(map['taskIds'] as List);
      final tasks = taskIds
          .map((id) => strengthExerciseBank.firstWhere((t) => t.id == id))
          .toList();

      final mission = Mission(
        id: map['missionId'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        path: path,
        goalTags: (map['goalTags'] as List).map((g) => GoalTag.values.byName(g as String)).toList(),
        tasks: tasks,
        durationDays: map['durationDays'] as int,
        completionThreshold: (map['completionThreshold'] as num).toDouble(),
        minTier: TierLevel.values.byName(map['minTier'] as String),
      );

      return MissionProgress(mission: mission, startedOn: startedOn, completionLog: completionLog);
    }

    // Knowledge / Spirit / Reflection — look up the static template
    // by ID, since these paths use fixed, pre-designed Mission arcs.
    final missionId = map['missionId'] as String;
    final allTemplates = [...knowledgeMissions, ...spiritMissions, ...reflectionMissions];
    final mission = allTemplates.firstWhere(
      (m) => m.id == missionId,
      orElse: () => throw StateError('No template mission found for id: $missionId'),
    );

    return MissionProgress(mission: mission, startedOn: startedOn, completionLog: completionLog);
  }
}
