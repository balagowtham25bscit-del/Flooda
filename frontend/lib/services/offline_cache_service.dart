import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../models/flooda_models.dart';

/// Persists flood safety content, shelters, alerts, and user activity offline.
class OfflineCacheService {
  OfflineCacheService._();

  static const String _articlesKey = 'flooda_cached_articles';
  static const String _alertsKey = 'flooda_cached_alerts';
  static const String _sheltersKey = 'flooda_cached_shelters';
  static const String _activityKey = 'flooda_user_activity';
  static const String _communityKey = 'flooda_cached_community_posts';
  static const String _familyPlanKey = 'flooda_family_safety_plan';

  static Future<void> saveArticles(List<SafetyArticle> articles) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _articlesKey,
      jsonEncode(articles.map((a) => a.toJson()).toList()),
    );
  }

  static Future<List<SafetyArticle>?> loadArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_articlesKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(SafetyArticle.fromJson)
        .toList();
  }

  static Future<void> saveAlerts(List<FloodAlert> alerts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _alertsKey,
      jsonEncode(alerts.map((a) => a.toJson()).toList()),
    );
  }

  static Future<List<FloodAlert>?> loadAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_alertsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(FloodAlert.fromJson)
        .toList();
  }

  static Future<void> saveShelters(List<ShelterLocation> shelters) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _sheltersKey,
      jsonEncode(shelters.map((s) => s.toJson()).toList()),
    );
  }

  static Future<List<ShelterLocation>?> loadShelters() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sheltersKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(ShelterLocation.fromJson)
        .toList();
  }

  static Future<List<UserActivityEntry>> loadActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_activityKey);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(UserActivityEntry.fromJson)
        .toList();
  }

  static Future<List<UserActivityEntry>> appendActivity(
    UserActivityEntry entry,
  ) async {
    final current = List<UserActivityEntry>.from(await loadActivity());
    current.insert(0, entry);
    if (current.length > 50) {
      current.removeRange(50, current.length);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _activityKey,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
    return current;
  }

  static Future<void> saveCommunityPosts(List<CommunityPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _communityKey,
      jsonEncode(posts.map((p) => p.toJson()).toList()),
    );
  }

  static Future<List<CommunityPost>?> loadCommunityPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_communityKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(CommunityPost.fromJson)
        .toList();
  }

  static Future<void> saveFamilyPlan(FamilySafetyPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_familyPlanKey, jsonEncode(plan.toJson()));
  }

  static Future<FamilySafetyPlan> loadFamilyPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_familyPlanKey);
    if (raw == null) return FamilySafetyPlan.empty;
    return FamilySafetyPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
