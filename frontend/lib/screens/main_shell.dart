import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/flooda_models.dart';
import '../services/checklist_storage.dart';
import '../services/flooda_api_client.dart';
import '../services/offline_cache_service.dart';
import '../theme/flooda_theme.dart';
import 'alerts_screen.dart';
import 'articles_screen.dart';
import 'home_screen.dart';
import 'prepare_screen.dart';
import 'shelters_screen.dart';

const double _largeScreenMinWidth = 600.0;

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.apiClient});

  final FloodaApiClient? apiClient;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  late final FloodaApiClient _apiClient;

  late List<ChecklistItem> _checklistItems;
  List<FloodAlert> _alerts = FloodaSampleData.alerts;
  List<ShelterLocation> _shelters = FloodaSampleData.shelters;
  List<SafetyArticle> _articles = FloodaSampleData.safetyArticles;
  List<CommunityPost> _communityPosts = FloodaSampleData.communityPosts;
  List<UserActivityEntry> _activityLog = const [];

  bool _isSyncing = false;
  bool _isOnline = false;
  String? _connectionError;
  String _saveStatus = 'Auto-save ready';

  static const _titles = [
    'FLOODA',
    'Relief Shelters',
    'Safety Checklist',
    'Safety Guides',
    'Live Alerts',
  ];

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? FloodaApiClient();
    _checklistItems = List<ChecklistItem>.from(FloodaSampleData.initialChecklist);
    _loadSavedChecklist();
    _loadOfflineCache();
    _syncWithBackend();
  }

  Future<void> _loadOfflineCache() async {
    try {
      final cachedArticles = await OfflineCacheService.loadArticles();
      final cachedAlerts = await OfflineCacheService.loadAlerts();
      final cachedShelters = await OfflineCacheService.loadShelters();
      final cachedCommunity = await OfflineCacheService.loadCommunityPosts();
      final cachedActivity = await OfflineCacheService.loadActivity();
      if (!mounted) return;
      setState(() {
        if (cachedArticles != null && cachedArticles.isNotEmpty) {
          _articles = cachedArticles;
        }
        if (cachedAlerts != null && cachedAlerts.isNotEmpty) {
          _alerts = cachedAlerts;
        }
        if (cachedShelters != null && cachedShelters.isNotEmpty) {
          _shelters = cachedShelters;
        }
        if (cachedCommunity != null && cachedCommunity.isNotEmpty) {
          _communityPosts = cachedCommunity;
        }
        _activityLog = cachedActivity;
      });
    } catch (_) {
      // Ignore cache read failures
    }
  }

  Future<void> _recordActivity(String actionType, String detail) async {
    final entry = UserActivityEntry(
      actionType: actionType,
      detail: detail,
      timestamp: DateTime.now().toIso8601String(),
    );
    try {
      final updated = await OfflineCacheService.appendActivity(entry);
      if (mounted) {
        setState(() => _activityLog = updated);
      }
    } catch (_) {}

    try {
      await _apiClient.logActivity(actionType: actionType, detail: detail);
    } catch (_) {
      // Activity stays persisted locally even when offline
    }
  }

  Future<void> _loadSavedChecklist() async {
    try {
      final savedIds = await ChecklistStorage.loadCompletedIds();
      if (!mounted || savedIds == null) return;
      setState(() {
        _checklistItems = _checklistItems
            .map((item) => item.copyWith(isCompleted: savedIds.contains(item.id)))
            .toList();
        _saveStatus = 'Loaded saved progress';
      });
    } catch (_) {
      // Fallback gracefully if local storage is unavailable
    }
  }

  Future<void> _syncWithBackend() async {
    if (mounted) {
      setState(() {
        _isSyncing = true;
        _connectionError = null;
      });
    }

    try {
      final results = await Future.wait([
        _apiClient.fetchAlerts(),
        _apiClient.fetchShelters(),
        _apiClient.fetchChecklist(),
        _apiClient.fetchArticles(),
        _apiClient.fetchCommunityPosts(),
      ]);

      if (!mounted) return;
      final alerts = results[0] as List<FloodAlert>;
      final shelters = results[1] as List<ShelterLocation>;
      final checklist = results[2] as List<ChecklistItem>;
      final articles = results[3] as List<SafetyArticle>;
      final community = results[4] as List<CommunityPost>;

      setState(() {
        if (alerts.isNotEmpty) _alerts = alerts;
        if (shelters.isNotEmpty) _shelters = shelters;
        if (checklist.isNotEmpty) _checklistItems = checklist;
        if (articles.isNotEmpty) _articles = articles;
        if (community.isNotEmpty) _communityPosts = community;
        _isOnline = true;
        _isSyncing = false;
        _connectionError = null;
        _saveStatus = 'Synced with server';
      });
      await _persistLocalChecklist();
      await OfflineCacheService.saveAlerts(_alerts);
      await OfflineCacheService.saveShelters(_shelters);
      await OfflineCacheService.saveArticles(_articles);
      await OfflineCacheService.saveCommunityPosts(_communityPosts);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _isSyncing = false;
        _connectionError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _isSyncing = false;
        _connectionError = 'Unexpected error: $e';
      });
    }
  }

  Future<void> _persistLocalChecklist() async {
    try {
      final completedIds = _checklistItems
          .where((item) => item.isCompleted)
          .map((item) => item.id)
          .toSet();
      await ChecklistStorage.saveCompletedIds(completedIds);
    } catch (_) {
      // Ignore storage errors in constrained test environments
    }
  }

  Future<void> _toggleChecklistItem(String id) async {
    late bool newValue;
    setState(() {
      _checklistItems = _checklistItems.map((item) {
        if (item.id == id) {
          newValue = !item.isCompleted;
          return item.copyWith(isCompleted: newValue);
        }
        return item;
      }).toList();
      _saveStatus = 'Auto-saved';
    });

    await _persistLocalChecklist();
    _recordActivity(
      'checklist_toggle',
      '$id ${newValue ? "completed" : "unchecked"}',
    );

    try {
      await _apiClient.updateChecklistItem(id, newValue);
      if (!mounted) return;
      setState(() {
        _isOnline = true;
        _connectionError = null;
        _saveStatus = 'Synced with server';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _connectionError = e.message;
        _saveStatus = 'Auto-saved (offline)';
      });
    }
  }

  Future<void> _clearAllChecklist() async {
    setState(() {
      _checklistItems = _checklistItems
          .map((item) => item.copyWith(isCompleted: false))
          .toList();
      _saveStatus = 'Auto-saved';
    });
    await _persistLocalChecklist();
    _recordActivity('checklist_reset', 'Cleared all checklist progress');

    try {
      await _apiClient.resetChecklist('clear');
      if (!mounted) return;
      setState(() {
        _isOnline = true;
        _connectionError = null;
        _saveStatus = 'Synced with server';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _connectionError = e.message;
        _saveStatus = 'Auto-saved (offline)';
      });
    }
  }

  Future<void> _restoreDefaultChecklist() async {
    setState(() {
      _checklistItems = List<ChecklistItem>.from(
        FloodaSampleData.initialChecklist,
      );
      _saveStatus = 'Auto-saved';
    });
    await _persistLocalChecklist();
    _recordActivity('checklist_reset', 'Restored default checklist');

    try {
      final serverItems = await _apiClient.resetChecklist('defaults');
      if (!mounted) return;
      setState(() {
        if (serverItems.isNotEmpty) _checklistItems = serverItems;
        _isOnline = true;
        _connectionError = null;
        _saveStatus = 'Synced with server';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _connectionError = e.message;
        _saveStatus = 'Auto-saved (offline)';
      });
    }
  }

  void _navigateTo(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _createCommunityPost({
    required String authorName,
    required String zone,
    required String category,
    required String title,
    required String message,
  }) async {
    try {
      final created = await _apiClient.createCommunityPost(
        authorName: authorName,
        zone: zone,
        category: category,
        title: title,
        message: message,
      );
      if (!mounted) return;
      setState(() {
        _communityPosts = [created, ..._communityPosts];
        _isOnline = true;
        _connectionError = null;
      });
      await OfflineCacheService.saveCommunityPosts(_communityPosts);
      await _recordActivity('community_post', title);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Community safety post published.')),
      );
    } on ApiException {
      final localPost = CommunityPost(
        id: DateTime.now().millisecondsSinceEpoch,
        authorName: authorName,
        zone: zone,
        category: category,
        title: title,
        message: message,
        helpfulCount: 0,
        createdAt: 'Just now',
      );
      if (!mounted) return;
      setState(() {
        _communityPosts = [localPost, ..._communityPosts];
      });
      await OfflineCacheService.saveCommunityPosts(_communityPosts);
      await _recordActivity('community_post', '$title (saved offline)');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved community post locally (offline mode).'),
        ),
      );
    }
  }

  Future<void> _markCommunityPostHelpful(int id) async {
    setState(() {
      _communityPosts = _communityPosts
          .map(
            (p) => p.id == id ? p.copyWith(helpfulCount: p.helpfulCount + 1) : p,
          )
          .toList();
    });
    await OfflineCacheService.saveCommunityPosts(_communityPosts);
    try {
      final updatedCount = await _apiClient.markCommunityPostHelpful(id);
      if (!mounted) return;
      setState(() {
        _communityPosts = _communityPosts
            .map(
              (p) => p.id == id ? p.copyWith(helpfulCount: updatedCount) : p,
            )
            .toList();
      });
      await OfflineCacheService.saveCommunityPosts(_communityPosts);
    } on ApiException {
      // Keep optimistic local count when offline
    }
  }

  void _showActivitySheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent User Activity',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Stored locally for offline access and synced with SQLite.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (_activityLog.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('No activity recorded yet.'),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _activityLog.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = _activityLog[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.history_rounded, size: 18),
                        title: Text(entry.detail),
                        subtitle: Text(entry.actionType),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showSosSheet() {
    HapticFeedback.mediumImpact();
    final zoneController = TextEditingController(text: 'Zone B • East Riverbank');
    final notesController = TextEditingController();
    bool isSubmitting = false;
    String? submitError;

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
                24,
                8,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FloodaColors.criticalRed.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.sos_rounded,
                          color: FloodaColors.criticalRed,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Emergency SOS Dispatch',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Sends location & distress signal to C++ rescue server',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: zoneController,
                    decoration: const InputDecoration(
                      labelText: 'Zone / Location',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'Situation Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (submitError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      submitError!,
                      style: const TextStyle(
                        color: FloodaColors.criticalRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final zone = zoneController.text.trim();
                              if (zone.isEmpty) {
                                setSheetState(
                                  () => submitError = 'Please enter your zone.',
                                );
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = true;
                                submitError = null;
                              });
                              try {
                                final res = await _apiClient.submitSos(
                                  zone: zone,
                                  notes: notesController.text.trim(),
                                );
                                if (!sheetContext.mounted) return;
                                Navigator.pop(sheetContext);
                                if (!mounted) return;
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'SOS #${res['id']} dispatched (${res['status']}).',
                                    ),
                                  ),
                                );
                              } on ApiException catch (e) {
                                setSheetState(() {
                                  isSubmitting = false;
                                  submitError = e.message;
                                });
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: FloodaColors.criticalRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.emergency_share_rounded),
                      label: Text(
                        isSubmitting ? 'Sending SOS...' : 'Send Emergency SOS',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showReportSheet() {
    final zoneController = TextEditingController(text: 'Zone B');
    final levelController = TextEditingController(text: '0.5');
    final descController = TextEditingController();
    bool isSubmitting = false;
    String? submitError;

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
                24,
                8,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Report Flood Incident',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Submit local water-level observations to the FLOODA server.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: zoneController,
                    decoration: const InputDecoration(
                      labelText: 'Zone',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: levelController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Estimated Water Level (meters)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Observation Details',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (submitError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      submitError!,
                      style: const TextStyle(
                        color: FloodaColors.criticalRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final zone = zoneController.text.trim();
                              final desc = descController.text.trim();
                              final level =
                                  double.tryParse(levelController.text.trim()) ??
                                  0.0;
                              if (zone.isEmpty || desc.isEmpty) {
                                setSheetState(
                                  () => submitError =
                                      'Zone and observation details are required.',
                                );
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = true;
                                submitError = null;
                              });
                              try {
                                final res = await _apiClient.submitIncident(
                                  zone: zone,
                                  description: desc,
                                  waterLevelMeters: level,
                                );
                                if (!sheetContext.mounted) return;
                                Navigator.pop(sheetContext);
                                if (!mounted) return;
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Incident #${res['id']} logged to server.',
                                    ),
                                  ),
                                );
                              } on ApiException catch (e) {
                                setSheetState(() {
                                  isSubmitting = false;
                                  submitError = e.message;
                                });
                              }
                            },
                      icon: const Icon(Icons.campaign_rounded),
                      label: Text(
                        isSubmitting ? 'Submitting...' : 'Submit Observation',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildConnectionBanner(BuildContext context) {
    if (_isOnline && _connectionError == null) {
      return const SizedBox.shrink();
    }
    if (_isSyncing) {
      return const LinearProgressIndicator(minHeight: 2);
    }
    if (_connectionError == null) {
      return const SizedBox.shrink();
    }

    return Material(
      color: FloodaColors.watchAmber.withValues(alpha: 0.16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 16,
              color: FloodaColors.warningOrange,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Offline mode • $_connectionError',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: _syncWithBackend,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final screen = switch (_selectedIndex) {
      0 => HomeScreen(
        checklistItems: _checklistItems,
        alerts: _alerts,
        onToggleChecklistItem: _toggleChecklistItem,
        onNavigateTab: _navigateTo,
        onOpenSos: _showSosSheet,
        onOpenReport: _showReportSheet,
      ),
      1 => SheltersScreen(shelters: _shelters),
      2 => PrepareScreen(
        items: _checklistItems,
        onToggleItem: _toggleChecklistItem,
        onClearAll: _clearAllChecklist,
        onRestoreDefaults: _restoreDefaultChecklist,
        saveStatus: _saveStatus,
        onActivityEvent: (detail) => _recordActivity('readiness_tool', detail),
      ),
      3 => ArticlesScreen(
        articles: _articles,
        onArticleViewed: (article) {
          _recordActivity('article_viewed', article.title);
        },
      ),
      _ => AlertsScreen(
        alerts: _alerts,
        communityPosts: _communityPosts,
        onCreateCommunityPost: _createCommunityPost,
        onHelpfulCommunityPost: _markCommunityPostHelpful,
      ),
    };

    return Column(
      children: [
        _buildConnectionBanner(context),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: KeyedSubtree(key: ValueKey(_selectedIndex), child: screen),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > _largeScreenMinWidth;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: FloodaColors.hydroBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: FloodaColors.hydroBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _titles[_selectedIndex],
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: _syncWithBackend,
                icon: Icon(
                  _isOnline
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_sync_rounded,
                  color: _isOnline ? FloodaColors.safeEmerald : null,
                ),
                tooltip: _isOnline ? 'Connected to API' : 'Sync with API',
              ),
              IconButton(
                onPressed: _showActivitySheet,
                icon: const Icon(Icons.history_rounded),
                tooltip: 'User Activity Log',
              ),
              IconButton(
                onPressed: () => _navigateTo(3),
                icon: const Icon(Icons.search_rounded),
                tooltip: 'Search Safety Guides',
              ),
              IconButton(
                onPressed: () => _navigateTo(4),
                icon: const Icon(Icons.notifications_active_outlined),
                tooltip: 'Alerts',
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isLargeScreen
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _navigateTo,
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FloatingActionButton(
                          heroTag: 'rail_sos',
                          onPressed: _showSosSheet,
                          backgroundColor: FloodaColors.criticalRed,
                          foregroundColor: Colors.white,
                          tooltip: 'Emergency SOS',
                          child: const Icon(Icons.sos_rounded),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard_rounded),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.home_work_outlined),
                          selectedIcon: Icon(Icons.home_work_rounded),
                          label: Text('Shelters'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.checklist_outlined),
                          selectedIcon: Icon(Icons.checklist_rounded),
                          label: Text('Prepare'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book_rounded),
                          label: Text('Guides'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.crisis_alert_outlined),
                          selectedIcon: Icon(Icons.crisis_alert_rounded),
                          label: Text('Alerts'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1080),
                          child: _buildBody(),
                        ),
                      ),
                    ),
                  ],
                )
              : _buildBody(),
          floatingActionButton: isLargeScreen
              ? null
              : FloatingActionButton.extended(
                  onPressed: _showSosSheet,
                  backgroundColor: FloodaColors.criticalRed,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.sos_rounded),
                  label: const Text(
                    'SOS',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
          bottomNavigationBar: isLargeScreen
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _navigateTo,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.home_work_outlined),
                      selectedIcon: Icon(Icons.home_work_rounded),
                      label: 'Shelters',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Prepare',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: 'Guides',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.crisis_alert_outlined),
                      selectedIcon: Icon(Icons.crisis_alert_rounded),
                      label: 'Alerts',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
