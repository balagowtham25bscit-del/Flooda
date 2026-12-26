import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../theme/flooda_theme.dart';
import '../widgets/staggered_reveal.dart';

class SheltersScreen extends StatefulWidget {
  const SheltersScreen({
    super.key,
    this.shelters = FloodaSampleData.shelters,
  });

  final List<ShelterLocation> shelters;

  @override
  State<SheltersScreen> createState() => _SheltersScreenState();
}

class _SheltersScreenState extends State<SheltersScreen> {
  bool _onlyOpen = false;
  bool _onlyMedical = false;

  @override
  Widget build(BuildContext context) {
    final shelters = widget.shelters.where((s) {
      if (_onlyOpen && !s.isOpen) return false;
      if (_onlyMedical && !s.hasMedical) return false;
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  avatar: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text('Open Now'),
                  selected: _onlyOpen,
                  onSelected: (v) => setState(() => _onlyOpen = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.medical_services_outlined, size: 18),
                  label: const Text('Medical Aid'),
                  selected: _onlyMedical,
                  onSelected: (v) => setState(() => _onlyMedical = v),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 680) {
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: shelters.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 460,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 196,
                  ),
                  itemBuilder: (context, index) => StaggeredReveal(
                    delay: Duration(milliseconds: index * 50),
                    child: _ShelterCard(shelter: shelters[index]),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: shelters.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => StaggeredReveal(
                  delay: Duration(milliseconds: index * 50),
                  child: _ShelterCard(shelter: shelters[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ShelterCard extends StatelessWidget {
  const _ShelterCard({required this.shelter});

  final ShelterLocation shelter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = shelter.isOpen
        ? FloodaColors.safeEmerald
        : FloodaColors.criticalRed;
    final ratio = shelter.occupancyRatio;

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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: FloodaColors.hydroBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: FloodaColors.hydroBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shelter.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        shelter.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    shelter.isOpen ? 'OPEN' : 'FULL',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${shelter.availableBeds} beds available',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${shelter.distanceKm.toStringAsFixed(1)} km away',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: ratio > 0.9
                    ? FloodaColors.criticalRed
                    : ratio > 0.7
                    ? FloodaColors.watchAmber
                    : FloodaColors.safeEmerald,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (shelter.hasMedical)
                  const _FacilityTag(
                    icon: Icons.medical_services_rounded,
                    label: 'Medical Aid',
                  ),
                if (shelter.hasFoodWater)
                  const _FacilityTag(
                    icon: Icons.restaurant_rounded,
                    label: 'Food & Water',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityTag extends StatelessWidget {
  const _FacilityTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
