import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../theme/flooda_theme.dart';
import '../widgets/staggered_reveal.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    this.alerts = FloodaSampleData.alerts,
    this.communityPosts = FloodaSampleData.communityPosts,
    this.onCreateCommunityPost,
    this.onHelpfulCommunityPost,
  });

  final List<FloodAlert> alerts;
  final List<CommunityPost> communityPosts;
  final Future<void> Function({
    required String authorName,
    required String zone,
    required String category,
    required String title,
    required String message,
  })?
  onCreateCommunityPost;
  final ValueChanged<int>? onHelpfulCommunityPost;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _sectionIndex = 0;
  String _selectedCategory = 'All';

  static const _postCategories = [
    'All',
    'Road Update',
    'Supplies',
    'Safety Tip',
    'Volunteer',
  ];

  void _openNewPostSheet() {
    final authorController = TextEditingController(text: 'Community Member');
    final zoneController = TextEditingController(text: 'Zone B • East Riverbank');
    final titleController = TextEditingController();
    final messageController = TextEditingController();
    String category = 'Safety Tip';
    String? errorText;
    bool isSubmitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Share Community Safety Post',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Help neighbors with road updates, supply points, or safety tips.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _postCategories
                          .where((c) => c != 'All')
                          .map(
                            (c) => ChoiceChip(
                              label: Text(c),
                              selected: category == c,
                              onSelected: (_) =>
                                  setSheetState(() => category = c),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: authorController,
                      decoration: const InputDecoration(
                        labelText: 'Your Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: zoneController,
                      decoration: const InputDecoration(
                        labelText: 'Zone / Area',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Post Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Safety Update / Details',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: const TextStyle(
                          color: FloodaColors.criticalRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final title = titleController.text.trim();
                                final msg = messageController.text.trim();
                                final zone = zoneController.text.trim();
                                if (title.isEmpty ||
                                    msg.isEmpty ||
                                    zone.isEmpty) {
                                  setSheetState(
                                    () => errorText =
                                        'Zone, title, and message are required.',
                                  );
                                  return;
                                }
                                setSheetState(() {
                                  isSubmitting = true;
                                  errorText = null;
                                });
                                await widget.onCreateCommunityPost?.call(
                                  authorName: authorController.text.trim().isEmpty
                                      ? 'Community Member'
                                      : authorController.text.trim(),
                                  zone: zone,
                                  category: category,
                                  title: title,
                                  message: msg,
                                );
                                if (!sheetContext.mounted) return;
                                Navigator.pop(sheetContext);
                              },
                        icon: const Icon(Icons.send_rounded),
                        label: Text(isSubmitting ? 'Posting...' : 'Publish Post'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPosts = _selectedCategory == 'All'
        ? widget.communityPosts
        : widget.communityPosts
              .where((p) => p.category == _selectedCategory)
              .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.crisis_alert_rounded, size: 16),
                label: const Text('Advisories'),
                selected: _sectionIndex == 0,
                onSelected: (_) => setState(() => _sectionIndex = 0),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(Icons.forum_rounded, size: 16),
                label: const Text('Community Posts'),
                selected: _sectionIndex == 1,
                onSelected: (_) => setState(() => _sectionIndex = 1),
              ),
              const Spacer(),
              if (_sectionIndex == 1)
                FilledButton.tonalIcon(
                  onPressed: _openNewPostSheet,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Share'),
                ),
            ],
          ),
        ),
        if (_sectionIndex == 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _postCategories
                    .map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(c),
                          selected: c == _selectedCategory,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = c),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _sectionIndex == 0
                ? _buildAlertsList(widget.alerts)
                : _buildCommunityList(filteredPosts),
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsList(List<FloodAlert> alerts) {
    return LayoutBuilder(
      key: const ValueKey('advisories'),
      builder: (context, constraints) {
        if (constraints.maxWidth > 680) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: alerts.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 480,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 172,
            ),
            itemBuilder: (context, index) => StaggeredReveal(
              delay: Duration(milliseconds: index * 50),
              child: _AlertDetailCard(alert: alerts[index]),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: alerts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => StaggeredReveal(
            delay: Duration(milliseconds: index * 50),
            child: _AlertDetailCard(alert: alerts[index]),
          ),
        );
      },
    );
  }

  Widget _buildCommunityList(List<CommunityPost> posts) {
    return LayoutBuilder(
      key: const ValueKey('community'),
      builder: (context, constraints) {
        if (constraints.maxWidth > 680) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            itemCount: posts.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 480,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 204,
            ),
            itemBuilder: (context, index) => StaggeredReveal(
              delay: Duration(milliseconds: index * 40),
              child: _CommunityPostCard(
                post: posts[index],
                onHelpful: () =>
                    widget.onHelpfulCommunityPost?.call(posts[index].id),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: posts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => StaggeredReveal(
            delay: Duration(milliseconds: index * 40),
            child: _CommunityPostCard(
              post: posts[index],
              onHelpful: () =>
                  widget.onHelpfulCommunityPost?.call(posts[index].id),
            ),
          ),
        );
      },
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({
    required this.post,
    required this.onHelpful,
  });

  final CommunityPost post;
  final VoidCallback onHelpful;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FloodaColors.hydroBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    post.category,
                    style: const TextStyle(
                      color: FloodaColors.hydroBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    post.zone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  post.createdAt,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              post.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              post.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'By ${post.authorName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onHelpful,
                  icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                  label: Text('Helpful (${post.helpfulCount})'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertDetailCard extends StatelessWidget {
  const _AlertDetailCard({required this.alert});

  final FloodAlert alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final severityColor = alert.severity.color;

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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        alert.severity.icon,
                        size: 14,
                        color: severityColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        alert.severity.label.toUpperCase(),
                        style: TextStyle(
                          color: severityColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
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
            const SizedBox(height: 10),
            Text(
              alert.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              alert.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 15,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    alert.zone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${alert.waterLevelMeters.toStringAsFixed(1)} m',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: severityColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
