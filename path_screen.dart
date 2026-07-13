import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/tier_gauge.dart';

/// A single path's screen — gauge up top, mission log below, styled
/// like a terminal readout rather than a normal card-based list.
class PathScreen extends StatelessWidget {
  final PathType path;
  final TierLevel currentTier;
  final double progressToNextTier;
  final String? activeMissionTitle;
  final List<Task> todaysTasks;

  const PathScreen({
    super.key,
    required this.path,
    required this.currentTier,
    required this.progressToNextTier,
    this.activeMissionTitle,
    this.todaysTasks = const [],
  });

  @override
  Widget build(BuildContext context) {
    final accent = path.accentColor;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(path.icon, color: accent, size: 20),
                const SizedBox(width: 8),
                Text(path.label, style: AppTheme.terminalHeader.copyWith(color: accent)),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: TierGauge(
                currentTier: currentTier,
                progressToNextTier: progressToNextTier,
                accentColor: accent,
              ),
            ),
            const SizedBox(height: 28),
            _SectionDivider(label: 'ACTIVE MISSION', accent: accent),
            const SizedBox(height: 8),
            if (activeMissionTitle != null)
              Text(
                activeMissionTitle!,
                style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
              )
            else
              Text(
                'No active mission — generate one to begin.',
                style: TextStyle(fontSize: 14, color: AppColors.textDim),
              ),
            const SizedBox(height: 24),
            _SectionDivider(label: "TODAY'S TASKS", accent: accent),
            const SizedBox(height: 8),
            if (todaysTasks.isEmpty)
              Text('Nothing logged yet.', style: TextStyle(fontSize: 14, color: AppColors.textDim))
            else
              ...todaysTasks.map((t) => _TaskRow(task: t, tier: currentTier, accent: accent)),
          ],
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  final String label;
  final Color accent;
  const _SectionDivider({required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTheme.terminalLabel.copyWith(color: accent)),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: AppColors.panelBorder)),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  final Task task;
  final TierLevel tier;
  final Color accent;
  const _TaskRow({required this.task, required this.tier, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.panelBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(Icons.radio_button_unchecked, size: 16, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(task.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
          ),
          Text(
            '${task.quantityForTier(tier)} ${task.unit}',
            style: AppTheme.terminalLabel,
          ),
        ],
      ),
    );
  }
}
