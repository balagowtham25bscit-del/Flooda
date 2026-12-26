import 'package:material_ui/material_ui.dart';
import '../theme/flooda_theme.dart';

class QuickActionData {
  const QuickActionData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

/// Responsive grid of interactive quick-action cards with press animation.
class QuickActionGrid extends StatelessWidget {
  const QuickActionGrid({
    super.key,
    required this.onSosTap,
    required this.onSheltersTap,
    required this.onChecklistTap,
    required this.onReportTap,
  });

  final VoidCallback onSosTap;
  final VoidCallback onSheltersTap;
  final VoidCallback onChecklistTap;
  final VoidCallback onReportTap;

  @override
  Widget build(BuildContext context) {
    final actions = [
      QuickActionData(
        title: 'SOS Emergency',
        subtitle: 'Request rescue',
        icon: Icons.sos_rounded,
        color: FloodaColors.criticalRed,
        onTap: onSosTap,
      ),
      QuickActionData(
        title: 'Find Shelter',
        subtitle: 'Nearest open camps',
        icon: Icons.home_work_rounded,
        color: FloodaColors.hydroBlue,
        onTap: onSheltersTap,
      ),
      QuickActionData(
        title: 'Safety Kit',
        subtitle: 'Preparedness tasks',
        icon: Icons.checklist_rounded,
        color: FloodaColors.safeEmerald,
        onTap: onChecklistTap,
      ),
      QuickActionData(
        title: 'Report Flood',
        subtitle: 'Log water level',
        icon: Icons.campaign_rounded,
        color: FloodaColors.warningOrange,
        onTap: onReportTap,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 108,
          ),
          itemBuilder: (context, index) => _AnimatedActionTile(actions[index]),
        );
      },
    );
  }
}

class _AnimatedActionTile extends StatefulWidget {
  const _AnimatedActionTile(this.data);

  final QuickActionData data;

  @override
  State<_AnimatedActionTile> createState() => _AnimatedActionTileState();
}

class _AnimatedActionTileState extends State<_AnimatedActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.data.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.data.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.data.icon,
                    color: widget.data.color,
                    size: 22,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.data.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
