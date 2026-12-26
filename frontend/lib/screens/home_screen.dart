import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../theme/flooda_theme.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/staggered_reveal.dart';
import '../widgets/wave_risk_hero.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.checklistItems,
    required this.alerts,
    required this.onToggleChecklistItem,
    required this.onNavigateTab,
    required this.onOpenSos,
    required this.onOpenReport,
  });

  final List<ChecklistItem> checklistItems;
  final List<FloodAlert> alerts;
  final ValueChanged<String> onToggleChecklistItem;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSos;
  final VoidCallback onOpenReport;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedSafetyPhase = 0;

  static const _safetyPhases = [
    _SafetyPhaseData(
      label: 'Before',
      icon: Icons.inventory_2_rounded,
      color: FloodaColors.hydroBlue,
      tips: [
        'Store 1 gallon (~3.8 L) of water per person per day for 3+ days.',
        'Keep IDs, insurance policies, and cash in a waterproof container.',
        'Map 2 evacuation routes to higher ground and clear storm drains.',
      ],
    ),
    _SafetyPhaseData(
      label: 'During',
      icon: Icons.warning_amber_rounded,
      color: FloodaColors.warningOrange,
      tips: [
        'Turn Around, Don\'t Drown: 6 in of moving water can knock you down.',
        '12 in (1 ft) of rushing water can float and sweep away most cars.',
        'Shut off main electricity & gas if dry; move to higher ground.',
      ],
    ),
    _SafetyPhaseData(
      label: 'After',
      icon: Icons.health_and_safety_rounded,
      color: FloodaColors.safeEmerald,
      tips: [
        'Return only after authorities declare the area safe.',
        'Avoid downed power lines; boil tap water until cleared safe.',
        'Photograph flood damage before cleanup for relief/insurance claims.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recentAlerts = widget.alerts.take(2).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        StaggeredReveal(
          child: WaveRiskHero(
            zoneName: 'Zone B • East Riverbank Basin',
            statusLabel: 'Watch',
            waterLevelMeters: 3.4,
            rainfallMmPerHour: 48,
            onDetailsTap: () => widget.onNavigateTab(4),
          ),
        ),
        const SizedBox(height: 18),
        StaggeredReveal(
          delay: const Duration(milliseconds: 60),
          child: _PreparationProgressCard(
            items: widget.checklistItems,
            onToggleItem: widget.onToggleChecklistItem,
            onOpenChecklist: () => widget.onNavigateTab(2),
          ),
        ),
        const SizedBox(height: 22),
        StaggeredReveal(
          delay: const Duration(milliseconds: 110),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Offline Ready',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StaggeredReveal(
          delay: const Duration(milliseconds: 150),
          child: QuickActionGrid(
            onSosTap: widget.onOpenSos,
            onSheltersTap: () => widget.onNavigateTab(1),
            onChecklistTap: () => widget.onNavigateTab(2),
            onReportTap: widget.onOpenReport,
          ),
        ),
        const SizedBox(height: 22),
        StaggeredReveal(
          delay: const Duration(milliseconds: 190),
          child: _FloodSafetyInfoCard(
            phases: _safetyPhases,
            selectedIndex: _selectedSafetyPhase,
            onSelectPhase: (index) {
              setState(() => _selectedSafetyPhase = index);
            },
          ),
        ),
        const SizedBox(height: 22),
        StaggeredReveal(
          delay: const Duration(milliseconds: 230),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Active Advisories',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton.icon(
                onPressed: () => widget.onNavigateTab(4),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('View All'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...recentAlerts.asMap().entries.map((entry) {
          final alert = entry.value;
          return StaggeredReveal(
            delay: Duration(milliseconds: 260 + (entry.key * 50)),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AlertPreviewCard(alert: alert),
            ),
          );
        }),
      ],
    );
  }
}

class _PreparationProgressCard extends StatelessWidget {
  const _PreparationProgressCard({
    required this.items,
    required this.onToggleItem,
    required this.onOpenChecklist,
  });

  final List<ChecklistItem> items;
  final ValueChanged<String> onToggleItem;
  final VoidCallback onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completed = items.where((i) => i.isCompleted).length;
    final total = items.length;
    final progress = total == 0 ? 0.0 : completed / total;
    final nextTasks = items.where((i) => !i.isCompleted).take(2).toList();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: FloodaColors.safeEmerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.checklist_rtl_rounded,
                    color: FloodaColors.safeEmerald,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preparation Progress',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$completed of $total tasks completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: FloodaColors.safeEmerald,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    color: FloodaColors.safeEmerald,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                );
              },
            ),
            if (nextTasks.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...nextTasks.map(
                (task) => InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onToggleItem(task.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onOpenChecklist,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Open Full Checklist'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyPhaseData {
  const _SafetyPhaseData({
    required this.label,
    required this.icon,
    required this.color,
    required this.tips,
  });

  final String label;
  final IconData icon;
  final Color color;
  final List<String> tips;
}

class _FloodSafetyInfoCard extends StatelessWidget {
  const _FloodSafetyInfoCard({
    required this.phases,
    required this.selectedIndex,
    required this.onSelectPhase,
  });

  final List<_SafetyPhaseData> phases;
  final int selectedIndex;
  final ValueChanged<int> onSelectPhase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = phases[selectedIndex];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.health_and_safety_rounded,
                  color: active.color,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Flood Safety Information',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: phases.asMap().entries.map((entry) {
                final idx = entry.key;
                final phase = entry.value;
                return ChoiceChip(
                  avatar: Icon(phase.icon, size: 16, color: phase.color),
                  label: Text(phase.label),
                  selected: idx == selectedIndex,
                  onSelected: (_) => onSelectPhase(idx),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey(selectedIndex),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: active.tips
                    .map(
                      (tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: active.color,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tip,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(
                  Icons.call_rounded,
                  size: 16,
                  color: FloodaColors.criticalRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Helplines: 112 (Rescue) • 1070 (Flood Control)',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Guidance: Ready.gov (FEMA) & National Weather Service (NWS)',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertPreviewCard extends StatelessWidget {
  const _AlertPreviewCard({required this.alert});

  final FloodAlert alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final severityColor = alert.severity.color;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: severityColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(alert.severity.icon, color: severityColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: severityColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          alert.severity.label.toUpperCase(),
                          style: TextStyle(
                            color: severityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        alert.timeAgo,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    alert.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
