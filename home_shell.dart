import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/mission.dart';
import '../logic/mission_generator.dart';
import '../data/knowledge_bank.dart';
import '../data/spirit_bank.dart';
import '../data/reflection_bank.dart';
import '../theme/app_theme.dart';
import 'path_screen.dart';

/// The app's root shell — holds the four-path terminal-style tab strip
/// and swaps the active PathScreen. Deliberately not Flutter's default
/// Material BottomNavigationBar look — built to read like a physical
/// panel of segmented buttons instead.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  PathType _active = PathType.strength;

  // Placeholder mock state until storage (Hive/sqflite) is wired in.
  // Structure matches what PathScreen expects so swapping in real
  // persisted data later is a drop-in, not a rewrite.
  final Map<PathType, TierLevel> _tiers = {
    PathType.strength: TierLevel.iron,
    PathType.knowledge: TierLevel.iron,
    PathType.spirit: TierLevel.iron,
    PathType.reflection: TierLevel.iron,
  };

  final Map<PathType, double> _progress = {
    PathType.strength: 0.35,
    PathType.knowledge: 0.1,
    PathType.spirit: 0.6,
    PathType.reflection: 0.0,
  };

  // Mock user profile until onboarding + persistence exist. No
  // declared limitations here, so nothing gets safety-filtered out
  // in this demo state.
  static const _mockProfile = UserProfile(
    goals: [GoalTag.generalFitness],
    currentTier: TierLevel.iron,
  );

  Mission? _missionForActivePath() {
    switch (_active) {
      case PathType.strength:
        return MissionGenerator.generateStrengthMission(_mockProfile);
      case PathType.knowledge:
        return MissionGenerator.selectTemplateMission(knowledgeMissions, _mockProfile);
      case PathType.spirit:
        return MissionGenerator.selectTemplateMission(spiritMissions, _mockProfile);
      case PathType.reflection:
        return MissionGenerator.selectTemplateMission(reflectionMissions, _mockProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mission = _missionForActivePath();

    return Scaffold(
      body: PathScreen(
        path: _active,
        currentTier: _tiers[_active]!,
        progressToNextTier: _progress[_active]!,
        activeMissionTitle: mission?.title,
        todaysTasks: mission?.tasks ?? const [],
      ),
      bottomNavigationBar: _TerminalTabBar(
        active: _active,
        onSelect: (p) => setState(() => _active = p),
      ),
    );
  }
}

class _TerminalTabBar extends StatelessWidget {
  final PathType active;
  final ValueChanged<PathType> onSelect;

  const _TerminalTabBar({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: const Border(top: BorderSide(color: AppColors.panelBorder, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: PathType.values.map((p) {
            final isActive = p == active;
            final color = isActive ? p.accentColor : AppColors.textDim;
            return GestureDetector(
              onTap: () => onSelect(p),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isActive ? p.accentColor : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(p.icon, color: color, size: 20),
                    const SizedBox(height: 3),
                    Text(
                      p.label,
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        letterSpacing: 1.0,
                        fontFamily: 'IBM Plex Mono',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
