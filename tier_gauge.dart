import 'dart:math';
import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../theme/app_theme.dart';

/// The signature visual element of the app: a semicircular gauge styled
/// like a furnace-temperature dial, not a generic progress bar. Reads
/// current tier position and progress toward the next tier.
///
/// Deliberately NOT a numeric stat readout — this is qualitative
/// (how close to the next tier), matching the "cultivation, not stats"
/// design decision.
class TierGauge extends StatelessWidget {
  final TierLevel currentTier;
  final double progressToNextTier; // 0.0 - 1.0
  final Color accentColor;
  final double size;

  const TierGauge({
    super.key,
    required this.currentTier,
    required this.progressToNextTier,
    required this.accentColor,
    this.size = 220,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.65,
      child: CustomPaint(
        painter: _GaugePainter(
          currentTier: currentTier,
          progress: progressToNextTier,
          accentColor: accentColor,
        ),
        child: Align(
          alignment: const Alignment(0, 0.6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentTier.name.toUpperCase(),
                style: AppTheme.terminalHeader.copyWith(color: accentColor),
              ),
              const SizedBox(height: 2),
              Text(
                '${(progressToNextTier * 100).round()}% TO NEXT TIER',
                style: AppTheme.terminalLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final TierLevel currentTier;
  final double progress;
  final Color accentColor;

  _GaugePainter({
    required this.currentTier,
    required this.progress,
    required this.accentColor,
  });

  static const _tierLabels = ['IRON', 'STEEL', 'TITANIUM'];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 12;

    // Background arc track
    final trackPaint = Paint()
      ..color = AppColors.panelBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      false,
      trackPaint,
    );

    // Filled progress arc — overall position across all three tiers,
    // not just progress within the current one, so the gauge reads as
    // a whole journey rather than resetting visually each tier.
    final tierIndex = TierLevel.values.indexOf(currentTier);
    final overallProgress = (tierIndex + progress) / TierLevel.values.length;

    final glowPaint = Paint()
      ..color = accentColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final fillPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final sweep = pi * overallProgress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), pi, sweep, false, glowPaint);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), pi, sweep, false, fillPaint);

    // Tick marks + tier labels (IRON / STEEL / TITANIUM) at even thirds
    final tickPaint = Paint()
      ..color = AppColors.textDim
      ..strokeWidth = 2;

    for (int i = 0; i <= 3; i++) {
      final angle = pi + (pi * i / 3);
      final outer = Offset(
        center.dx + (radius + 8) * cos(angle),
        center.dy + (radius + 8) * sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - 8) * cos(angle),
        center.dy + (radius - 8) * sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Needle — points to overall progress position
    final needleAngle = pi + sweep;
    final needleEnd = Offset(
      center.dx + (radius - 2) * cos(needleAngle),
      center.dy + (radius - 2) * sin(needleAngle),
    );
    final needlePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);

    final hubPaint = Paint()..color = accentColor;
    canvas.drawCircle(center, 5, hubPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.currentTier != currentTier ||
        oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}
