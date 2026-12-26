import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../services/offline_cache_service.dart';
import '../theme/flooda_theme.dart';

/// Automated Emergency Supply Calculator based on Ready.gov / FEMA ratios.
class SupplyCalculatorWidget extends StatefulWidget {
  const SupplyCalculatorWidget({super.key, this.onSyncSupplyGoal});

  final ValueChanged<String>? onSyncSupplyGoal;

  @override
  State<SupplyCalculatorWidget> createState() => _SupplyCalculatorWidgetState();
}

class _SupplyCalculatorWidgetState extends State<SupplyCalculatorWidget> {
  int _adults = 2;
  int _children = 1;
  int _days = 3;
  int _pets = 0;
  bool _specialNeeds = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalPeople = _adults + _children;
    final waterGallons = (totalPeople * _days * 1.0) + (_pets * _days * 0.5);
    final waterLiters = (waterGallons * 3.785).round();
    final meals = totalPeople * _days * 3;
    final powerBanks = (totalPeople / 2).ceil();
    final cashUsd = 50 + (_adults * 25);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Household Parameters',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _StepperRow(
                  label: 'Adults',
                  value: _adults,
                  min: 1,
                  max: 10,
                  onChanged: (v) => setState(() => _adults = v),
                ),
                _StepperRow(
                  label: 'Children',
                  value: _children,
                  min: 0,
                  max: 10,
                  onChanged: (v) => setState(() => _children = v),
                ),
                _StepperRow(
                  label: 'Supply Days (72h = 3)',
                  value: _days,
                  min: 1,
                  max: 7,
                  onChanged: (v) => setState(() => _days = v),
                ),
                _StepperRow(
                  label: 'Pets',
                  value: _pets,
                  min: 0,
                  max: 5,
                  onChanged: (v) => setState(() => _pets = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Prescription / Medical Needs'),
                  value: _specialNeeds,
                  onChanged: (v) => setState(() => _specialNeeds = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: FloodaColors.hydroBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Automated Kit Targets',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ResultRow(
                  icon: Icons.water_drop_rounded,
                  label: 'Drinking & Sanitation Water',
                  value:
                      '${waterGallons.toStringAsFixed(1)} gal (~$waterLiters L)',
                  color: FloodaColors.hydroBlue,
                ),
                _ResultRow(
                  icon: Icons.restaurant_rounded,
                  label: 'Non-Perishable Meals',
                  value: '$meals meals',
                  color: FloodaColors.safeEmerald,
                ),
                _ResultRow(
                  icon: Icons.battery_charging_full_rounded,
                  label: 'Power Banks & Flashlights',
                  value: '$powerBanks units',
                  color: FloodaColors.watchAmber,
                ),
                _ResultRow(
                  icon: Icons.payments_rounded,
                  label: 'Emergency Cash (Small Bills)',
                  value: '\$$cashUsd',
                  color: FloodaColors.oceanDeep,
                ),
                if (_specialNeeds)
                  const _ResultRow(
                    icon: Icons.medical_services_rounded,
                    label: 'Medical Buffer',
                    value: '7-day Rx + waterproof pouch',
                    color: FloodaColors.criticalRed,
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final summary =
                          '${waterGallons.toStringAsFixed(1)} gal water, $meals meals for $totalPeople people ($_days days)';
                      widget.onSyncSupplyGoal?.call(summary);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Supply target saved: $summary'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.playlist_add_check_rounded),
                    label: const Text('Save Supply Target to Activity'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Flood Safety Quiz with auto-scoring & explanations.
class FloodQuizWidget extends StatefulWidget {
  const FloodQuizWidget({super.key, this.onQuizCompleted});

  final ValueChanged<String>? onQuizCompleted;

  @override
  State<FloodQuizWidget> createState() => _FloodQuizWidgetState();
}

class _FloodQuizWidgetState extends State<FloodQuizWidget> {
  final Map<int, int> _answers = {};
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final questions = FloodaSampleData.floodQuiz;
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i].correctIndex) score++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_submitted)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      score >= 3
                          ? Icons.verified_rounded
                          : Icons.school_rounded,
                      color: score >= 3
                          ? FloodaColors.safeEmerald
                          : FloodaColors.watchAmber,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quiz Score: $score / ${questions.length}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            score >= 3
                                ? 'Flood Ready! Strong knowledge of official protocols.'
                                : 'Review the explanations below and try again.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _answers.clear();
                        _submitted = false;
                      }),
                      child: const Text('Retake'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ...questions.asMap().entries.map((entry) {
          final qIdx = entry.key;
          final q = entry.value;
          final chosen = _answers[qIdx];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Q${qIdx + 1}. ${q.question}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: q.options.asMap().entries.map((opt) {
                        final optIdx = opt.key;
                        final isSelected = chosen == optIdx;
                        final isCorrect = optIdx == q.correctIndex;
                        Color? selectedColor;
                        if (_submitted && isCorrect) {
                          selectedColor = FloodaColors.safeEmerald.withValues(
                            alpha: 0.2,
                          );
                        } else if (_submitted && isSelected && !isCorrect) {
                          selectedColor = FloodaColors.criticalRed.withValues(
                            alpha: 0.2,
                          );
                        }
                        return ChoiceChip(
                          label: Text(opt.value),
                          selected: isSelected,
                          selectedColor: selectedColor,
                          onSelected: _submitted
                              ? null
                              : (_) => setState(() => _answers[qIdx] = optIdx),
                        );
                      }).toList(),
                    ),
                    if (_submitted) ...[
                      const SizedBox(height: 8),
                      Text(
                        q.explanation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: FloodaColors.hydroBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
        if (!_submitted)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _answers.length == questions.length
                  ? () {
                      setState(() => _submitted = true);
                      widget.onQuizCompleted?.call(
                        'Scored $score/${questions.length} on Flood Safety Quiz',
                      );
                    }
                  : null,
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(
                _answers.length == questions.length
                    ? 'Submit Quiz'
                    : 'Answer all ${questions.length} questions (${_answers.length}/${questions.length})',
              ),
            ),
          ),
      ],
    );
  }
}

/// Persisted Family Safety Plan with auto-save & one-tap shareable summary.
class FamilySafetyPlanWidget extends StatefulWidget {
  const FamilySafetyPlanWidget({super.key, this.onPlanSaved});

  final ValueChanged<String>? onPlanSaved;

  @override
  State<FamilySafetyPlanWidget> createState() => _FamilySafetyPlanWidgetState();
}

class _FamilySafetyPlanWidgetState extends State<FamilySafetyPlanWidget> {
  final _meetingCtrl = TextEditingController();
  final _primaryRouteCtrl = TextEditingController();
  final _backupRouteCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _utilityCtrl = TextEditingController();
  String _status = 'Auto-saves locally';

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  @override
  void dispose() {
    _meetingCtrl.dispose();
    _primaryRouteCtrl.dispose();
    _backupRouteCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _utilityCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPlan() async {
    try {
      final plan = await OfflineCacheService.loadFamilyPlan();
      if (!mounted) return;
      _meetingCtrl.text = plan.meetingPoint;
      _primaryRouteCtrl.text = plan.primaryRoute;
      _backupRouteCtrl.text = plan.backupRoute;
      _contactNameCtrl.text = plan.emergencyContactName;
      _contactPhoneCtrl.text = plan.emergencyContactPhone;
      _utilityCtrl.text = plan.utilityNotes;
      setState(() {});
    } catch (_) {}
  }

  FamilySafetyPlan get _currentPlan => FamilySafetyPlan(
    meetingPoint: _meetingCtrl.text,
    primaryRoute: _primaryRouteCtrl.text,
    backupRoute: _backupRouteCtrl.text,
    emergencyContactName: _contactNameCtrl.text,
    emergencyContactPhone: _contactPhoneCtrl.text,
    utilityNotes: _utilityCtrl.text,
  );

  Future<void> _autoSave() async {
    final plan = _currentPlan;
    setState(() => _status = 'Auto-saved (${plan.completedFields}/4 ready)');
    try {
      await OfflineCacheService.saveFamilyPlan(plan);
    } catch (_) {}
  }

  Future<void> _copySummary() async {
    final p = _currentPlan;
    final text = [
      'FLOODA Family Safety Plan',
      'Meeting Point: ${p.meetingPoint}',
      'Primary Route: ${p.primaryRoute}',
      'Backup Route: ${p.backupRoute}',
      'Out-of-Area Contact: ${p.emergencyContactName} (${p.emergencyContactPhone})',
      'Utility Shutoffs: ${p.utilityNotes}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    widget.onPlanSaved?.call('Copied Family Safety Plan summary');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Family Safety Plan copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completed = _currentPlan.completedFields;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.family_restroom_rounded,
                  color: FloodaColors.hydroBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Family Safety Plan ($completed/4)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  _status,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: FloodaColors.safeEmerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _meetingCtrl,
              onChanged: (_) => _autoSave(),
              decoration: const InputDecoration(
                labelText: 'High-Ground Meeting Point',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _primaryRouteCtrl,
              onChanged: (_) => _autoSave(),
              decoration: const InputDecoration(
                labelText: 'Primary Evacuation Route',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _backupRouteCtrl,
              onChanged: (_) => _autoSave(),
              decoration: const InputDecoration(
                labelText: 'Backup Evacuation Route',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _contactNameCtrl,
              onChanged: (_) => _autoSave(),
              decoration: const InputDecoration(
                labelText: 'Out-of-Area Contact Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _contactPhoneCtrl,
              onChanged: (_) => _autoSave(),
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Out-of-Area Contact Phone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _utilityCtrl,
              onChanged: (_) => _autoSave(),
              decoration: const InputDecoration(
                labelText: 'Main Breaker / Gas / Water Valve Locations',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _copySummary,
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Shareable Family Plan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
