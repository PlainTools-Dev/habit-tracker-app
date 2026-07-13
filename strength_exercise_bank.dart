import '../models/enums.dart';
import '../models/task.dart';

/// Curated bodyweight exercise bank for the Strength path.
///
/// Sourcing philosophy: exercises here reflect mainstream, widely-taught
/// progressions consistent with ACSM (American College of Sports Medicine)
/// resistance-training guidelines and CDC physical activity guidance —
/// not influencer programming. Where older conventional wisdom has since
/// been revised (e.g. traditional sit-ups), the revised version is used.
///
/// This bank is intentionally small and conservative for the MVP.
/// Expand carefully — every addition should have a real rationale,
/// not just "more variety."
final List<Task> strengthExerciseBank = [
  Task(
    id: 'pushup_kneeling',
    title: 'Kneeling Push-Up',
    path: PathType.strength,
    estimatedMinutes: 5,
    baseQuantity: 8,
    unit: 'reps',
    instructions:
        'Hands under shoulders, knees down, body straight from knee to head. '
        'Lower chest toward floor, push back up.',
    formCues: [
      'Keep a straight line from knees to head — no sagging hips.',
      'Elbows track roughly 45° from the body, not flared straight out.',
    ],
    contraindications: ['Acute wrist injury', 'Recent shoulder surgery'],
    source: 'ACSM bodyweight progression guidance',
    minTier: TierLevel.iron,
  ),
  Task(
    id: 'pushup_standard',
    title: 'Standard Push-Up',
    path: PathType.strength,
    estimatedMinutes: 5,
    baseQuantity: 10,
    unit: 'reps',
    instructions:
        'Hands under shoulders, body straight from heels to head. '
        'Lower chest to just above floor, push back up without flaring elbows.',
    formCues: [
      'Brace core — hips should not sag or pike.',
      'Full range of motion beats fast partial reps.',
    ],
    contraindications: ['Acute wrist or shoulder pain'],
    source: 'ACSM bodyweight progression guidance',
    minTier: TierLevel.steel,
  ),
  Task(
    id: 'squat_bodyweight',
    title: 'Bodyweight Squat',
    path: PathType.strength,
    estimatedMinutes: 5,
    baseQuantity: 12,
    unit: 'reps',
    instructions:
        'Feet shoulder-width, sit hips back and down as if sitting in a chair, '
        'chest up. Go as low as comfortable while keeping heels down.',
    formCues: [
      'Knees track over toes, not caving inward.',
      'Depth over speed — a controlled half-squat beats a rushed full one.',
    ],
    contraindications: ['Acute knee injury', 'Uncontrolled balance issues'],
    source: 'CDC physical activity guidelines / ACSM',
    minTier: TierLevel.iron,
  ),
  Task(
    id: 'plank_hold',
    title: 'Plank Hold',
    path: PathType.strength,
    estimatedMinutes: 3,
    baseQuantity: 20,
    unit: 'seconds',
    instructions:
        'Forearms and toes on the ground, body in a straight line from '
        'head to heels. Hold, breathing normally.',
    formCues: [
      'Do not let hips sag or pike up — straight line is the whole point.',
      'Squeeze glutes and brace core rather than holding your breath.',
    ],
    contraindications: ['Lower back injury flare-up', 'Late-stage pregnancy'],
    source:
        'ACSM core-training guidance (used in place of traditional sit-ups, '
        'which involve repeated spinal flexion under load — a known lower-back '
        'stressor for many people)',
    minTier: TierLevel.iron,
  ),
  Task(
    id: 'row_towel_door',
    title: 'Towel Row (Doorframe)',
    path: PathType.strength,
    estimatedMinutes: 5,
    baseQuantity: 10,
    unit: 'reps',
    instructions:
        'Loop a towel around a sturdy doorframe or anchor point, lean back '
        'holding both ends, pull chest toward the anchor, control the return.',
    formCues: [
      'Keep elbows close to the body, squeeze shoulder blades together.',
      'This substitutes for pull-ups when no bar is available — beginner-safe.',
    ],
    contraindications: ['Acute shoulder injury'],
    source: 'ACSM beginner pulling-strength progression',
    minTier: TierLevel.iron,
  ),
  Task(
    id: 'pullup_assisted',
    title: 'Pull-Up (or Negative Pull-Up)',
    path: PathType.strength,
    estimatedMinutes: 5,
    baseQuantity: 3,
    unit: 'reps',
    instructions:
        'If a full pull-up is not yet possible, jump/step to the top position '
        'and lower down as slowly as controllable (a "negative").',
    formCues: [
      'Full range of motion — dead hang to chin over bar.',
      'Slow negatives build the same strength faster than kipping or momentum.',
    ],
    contraindications: ['Shoulder impingement history without medical clearance'],
    source: 'ACSM resistance training progression guidance',
    minTier: TierLevel.titanium,
  ),
];

/// Rest-day / recovery reminder — not an exercise, but part of the same
/// evidence base: ACSM and CDC guidance both call for recovery days as
/// a required component, not an optional afterthought.
final Task restDayReminder = Task(
  id: 'rest_day',
  title: 'Rest Day',
  path: PathType.strength,
  estimatedMinutes: 0,
  baseQuantity: 1,
  unit: 'day',
  instructions:
      'No structured Strength tasks today. Light walking is fine. '
      'Recovery is when the adaptation actually happens.',
  source: 'ACSM / CDC recovery guidance — muscles adapt during rest, not just work',
);
