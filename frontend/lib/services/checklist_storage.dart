import 'package:shared_preferences/shared_preferences.dart';

/// Persists preparedness checklist completion state locally.
class ChecklistStorage {
  ChecklistStorage._();

  static const String _completedIdsKey = 'flooda_checklist_completed_ids';

  /// Returns saved completed item IDs, or `null` if no state has been saved yet.
  static Future<Set<String>?> loadCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_completedIdsKey);
    return stored?.toSet();
  }

  /// Automatically saves the current set of completed item IDs.
  static Future<void> saveCompletedIds(Set<String> completedIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_completedIdsKey, completedIds.toList());
  }

  /// Clears saved checklist state so defaults can be restored.
  static Future<void> clearSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedIdsKey);
  }
}
