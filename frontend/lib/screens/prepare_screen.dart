import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../theme/flooda_theme.dart';
import '../widgets/readiness_tools.dart';
import '../widgets/staggered_reveal.dart';

class PrepareScreen extends StatefulWidget {
  const PrepareScreen({
    super.key,
    required this.items,
    required this.onToggleItem,
    required this.onClearAll,
    required this.onRestoreDefaults,
    required this.saveStatus,
    this.onActivityEvent,
  });

  final List<ChecklistItem> items;
  final ValueChanged<String> onToggleItem;
  final VoidCallback onClearAll;
  final VoidCallback onRestoreDefaults;
  final String saveStatus;
  final ValueChanged<String>? onActivityEvent;

  @override
  State<PrepareScreen> createState() => _PrepareScreenState();
}

class _PrepareScreenState extends State<PrepareScreen> {
  int _sectionIndex = 0;
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedCount = widget.items.where((item) => item.isCompleted).length;
    final progress =
        widget.items.isEmpty ? 0.0 : completedCount / widget.items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        StaggeredReveal(
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FloodaColors.safeEmerald.withValues(
                            alpha: 0.14,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: FloodaColors.safeEmerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preparedness Readiness',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '$completedCount of ${widget.items.length} tasks completed',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: FloodaColors.safeEmerald,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Reset checklist options',
                        icon: const Icon(Icons.restart_alt_rounded),
                        onSelected: (value) {
                          if (value == 'clear') {
                            widget.onClearAll();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('All checklist progress cleared.'),
                              ),
                            );
                          } else if (value == 'defaults') {
                            widget.onRestoreDefaults();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Restored recommended default checklist.',
                                ),
                              ),
                            );
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'clear',
                            child: ListTile(
                              leading: Icon(Icons.clear_all_rounded),
                              title: Text('Clear All Progress'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'defaults',
                            child: ListTile(
                              leading: Icon(Icons.restore_rounded),
                              title: Text('Restore Defaults'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 10,
                          color: FloodaColors.safeEmerald,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.cloud_done_rounded,
                        size: 14,
                        color: FloodaColors.safeEmerald,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.saveStatus,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              avatar: const Icon(Icons.backpack_rounded, size: 16),
              label: const Text('Emergency Kit'),
              selected: _sectionIndex == 0,
              onSelected: (_) => setState(() => _sectionIndex = 0),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.warning_amber_rounded, size: 16),
              label: const Text('During Flood'),
              selected: _sectionIndex == 1,
              onSelected: (_) => setState(() => _sectionIndex = 1),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.alt_route_rounded, size: 16),
              label: const Text('Evacuation'),
              selected: _sectionIndex == 2,
              onSelected: (_) => setState(() => _sectionIndex = 2),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.health_and_safety_rounded, size: 16),
              label: const Text('Recovery'),
              selected: _sectionIndex == 3,
              onSelected: (_) => setState(() => _sectionIndex = 3),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.call_rounded, size: 16),
              label: const Text('Contacts'),
              selected: _sectionIndex == 4,
              onSelected: (_) => setState(() => _sectionIndex = 4),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.calculate_rounded, size: 16),
              label: const Text('Calculator'),
              selected: _sectionIndex == 5,
              onSelected: (_) => setState(() => _sectionIndex = 5),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.quiz_rounded, size: 16),
              label: const Text('Quiz'),
              selected: _sectionIndex == 6,
              onSelected: (_) => setState(() => _sectionIndex = 6),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.family_restroom_rounded, size: 16),
              label: const Text('Family Plan'),
              selected: _sectionIndex == 7,
              onSelected: (_) => setState(() => _sectionIndex = 7),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: switch (_sectionIndex) {
            0 => _KitChecklistSection(
              key: const ValueKey('kit'),
              items: widget.items,
              selectedCategory: _selectedCategory,
              onSelectCategory: (cat) {
                setState(() => _selectedCategory = cat);
              },
              onToggleItem: widget.onToggleItem,
            ),
            1 => const _DuringFloodSection(key: ValueKey('during')),
            2 => const _EvacuationAndExamplesSection(key: ValueKey('evac')),
            3 => const _RecoverySection(key: ValueKey('recovery')),
            4 => const _ContactsSection(key: ValueKey('contacts')),
            5 => SupplyCalculatorWidget(
              key: const ValueKey('calc'),
              onSyncSupplyGoal: widget.onActivityEvent,
            ),
            6 => FloodQuizWidget(
              key: const ValueKey('quiz'),
              onQuizCompleted: widget.onActivityEvent,
            ),
            _ => FamilySafetyPlanWidget(
              key: const ValueKey('family'),
              onPlanSaved: widget.onActivityEvent,
            ),
          },
        ),
      ],
    );
  }
}

class _KitChecklistSection extends StatelessWidget {
  const _KitChecklistSection({
    super.key,
    required this.items,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.onToggleItem,
  });

  final List<ChecklistItem> items;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onToggleItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ['All', ...{for (final i in items) i.category}];
    final filtered = selectedCategory == 'All'
        ? items
        : items.where((i) => i.category == selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories
              .map(
                (cat) => FilterChip(
                  label: Text(cat),
                  selected: cat == selectedCategory,
                  onSelected: (_) => onSelectCategory(cat),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        ...filtered.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onToggleItem(item.id),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (item.isCompleted
                                ? FloodaColors.safeEmerald
                                : FloodaColors.hydroBlue)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        item.icon,
                        color: item.isCompleted
                            ? FloodaColors.safeEmerald
                            : FloodaColors.hydroBlue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        item.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        key: ValueKey(item.isCompleted),
                        color: item.isCompleted
                            ? FloodaColors.safeEmerald
                            : theme.colorScheme.outline,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
      ],
    );
  }
}

class _DuringFloodSection extends StatelessWidget {
  const _DuringFloodSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'During-Flood Safety Instructions',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.duringFloodInstructions.map(
          (rule) => _InstructionCard(instruction: rule),
        ),
        const SizedBox(height: 10),
        Text(
          'Water Depth Danger Scale (NWS)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.waterHazards.map(
          (hazard) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: hazard.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        hazard.depth,
                        style: TextStyle(
                          color: hazard.color,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hazard.impact,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EvacuationAndExamplesSection extends StatelessWidget {
  const _EvacuationAndExamplesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Evacuation Guidance (Ready.gov)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.evacuationSteps.map(
          (step) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: FloodaColors.hydroBlue.withValues(
                        alpha: 0.14,
                      ),
                      child: Text(
                        '${step.stepNumber}',
                        style: const TextStyle(
                          color: FloodaColors.hydroBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step.detail,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Practical Scenarios',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.practicalExamples.map((example) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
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
                            color: FloodaColors.hydroBlue.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            example.icon,
                            color: FloodaColors.hydroBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            example.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Scenario: ${example.scenario}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Action: ${example.action}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: FloodaColors.safeEmerald.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Source: ${example.sourceTag}',
                        style: const TextStyle(
                          color: FloodaColors.safeEmerald,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _RecoverySection extends StatelessWidget {
  const _RecoverySection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Post-Flood Recovery Information',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.postFloodRecovery.map(
          (step) => _InstructionCard(instruction: step),
        ),
      ],
    );
  }
}

class _ContactsSection extends StatelessWidget {
  const _ContactsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emergency Contacts & Helplines',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...FloodaSampleData.emergencyContacts.map((contact) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: contact.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(contact.icon, color: contact.color, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            contact.role,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: contact.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        contact.number,
                        style: TextStyle(
                          color: contact.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard({required this.instruction});

  final SafetyInstruction instruction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: instruction.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  instruction.icon,
                  color: instruction.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instruction.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      instruction.detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
