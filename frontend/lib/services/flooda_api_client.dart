import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/flooda_models.dart';
import 'flooda_native_bridge.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// REST API client connecting Flutter to the FLOODA C++ backend.
/// On Android, uses the bundled C++ NDK + SQLite library via FFI (no laptop/localhost required).
/// On Web/Desktop or when FLOODA_API_URL is set, communicates over HTTP JSON.
class FloodaApiClient {
  FloodaApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 4),
  }) : _useNativeFfi =
           httpClient == null &&
           baseUrl == null &&
           const String.fromEnvironment('FLOODA_API_URL').isEmpty &&
           FloodaNativeBridge.isSupported,
       baseUrl = baseUrl ?? _resolveDefaultBaseUrl(),
       _client = httpClient ?? http.Client();

  final bool _useNativeFfi;
  final String baseUrl;
  final http.Client _client;
  final Duration timeout;
  final FloodaNativeBridge? _nativeBridge = null;

  static String _resolveDefaultBaseUrl() {
    const envUrl = String.fromEnvironment('FLOODA_API_URL');
    if (envUrl.isNotEmpty) return envUrl;
    return 'http://127.0.0.1:8080';
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final parsed = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) return parsed;
    return parsed.replace(queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> _callNative(
    Future<Map<String, dynamic>> Function(FloodaNativeBridge bridge) fn,
  ) async {
    try {
      final bridge = _nativeBridge ?? await FloodaNativeBridge.ensureInitialized();
      final res = await fn(bridge);
      if (res.containsKey('error')) {
        throw ApiException(res['error'].toString(), statusCode: 500);
      }
      return res;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Native C++ backend error: $e');
    }
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn().timeout(timeout);
      final decoded = _decodeJsonMap(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final serverError = decoded['error'] as String?;
        throw ApiException(
          serverError ?? 'Server error (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Cannot reach FLOODA server. Check that the backend is running.',
        isNetworkError: true,
      );
    } on TimeoutException {
      throw const ApiException(
        'Request timed out while contacting FLOODA server.',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        'Network error: ${e.message}',
        isNetworkError: true,
      );
    } on FormatException {
      throw const ApiException('Received invalid JSON from server.');
    }
  }

  Map<String, dynamic> _decodeJsonMap(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('Expected JSON object');
  }

  Future<Map<String, dynamic>> checkHealth() {
    if (_useNativeFfi) return _callNative((b) => b.checkHealth());
    return _send(() => _client.get(_uri('/api/health')));
  }

  Future<List<FloodAlert>> fetchAlerts({String? severity}) async {
    final data = _useNativeFfi
        ? await _callNative((b) => b.getAlerts(severity))
        : await _send(
            () => _client.get(
              _uri(
                '/api/alerts',
                (severity != null && severity.isNotEmpty)
                    ? {'severity': severity}
                    : null,
              ),
            ),
          );
    final list = data['alerts'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(FloodAlert.fromJson)
        .toList();
  }

  Future<List<ShelterLocation>> fetchShelters({
    bool onlyOpen = false,
    bool onlyMedical = false,
  }) async {
    final params = <String, String>{};
    if (onlyOpen) params['open'] = 'true';
    if (onlyMedical) params['medical'] = 'true';
    final data = _useNativeFfi
        ? await _callNative(
            (b) => b.getShelters(onlyOpen: onlyOpen, onlyMedical: onlyMedical),
          )
        : await _send(() => _client.get(_uri('/api/shelters', params)));
    final list = data['shelters'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ShelterLocation.fromJson)
        .toList();
  }

  Future<List<ChecklistItem>> fetchChecklist() async {
    final data = _useNativeFfi
        ? await _callNative((b) => b.getChecklist())
        : await _send(() => _client.get(_uri('/api/checklist')));
    final list = data['items'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ChecklistItem.fromJson)
        .toList();
  }

  Future<void> updateChecklistItem(String id, bool isCompleted) async {
    if (_useNativeFfi) {
      await _callNative((b) => b.updateChecklistItem(id, isCompleted));
      return;
    }
    await _send(
      () => _client.patch(
        _uri('/api/checklist/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'is_completed': isCompleted}),
      ),
    );
  }

  Future<List<ChecklistItem>> resetChecklist(String mode) async {
    final data = _useNativeFfi
        ? await _callNative((b) => b.resetChecklist(mode))
        : await _send(
            () => _client.post(
              _uri('/api/checklist/reset'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'mode': mode}),
            ),
          );
    final list = data['items'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ChecklistItem.fromJson)
        .toList();
  }

  Future<List<SafetyArticle>> fetchArticles({
    String? query,
    String? category,
    String? phase,
  }) async {
    final params = <String, String>{};
    if (query != null && query.isNotEmpty) params['q'] = query;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (phase != null && phase.isNotEmpty) params['phase'] = phase;
    final data = _useNativeFfi
        ? await _callNative(
            (b) => b.getArticles(query: query, category: category, phase: phase),
          )
        : await _send(() => _client.get(_uri('/api/articles', params)));
    final list = data['articles'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(SafetyArticle.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> submitIncident({
    required String zone,
    required String description,
    required double waterLevelMeters,
    String reporterName = 'Resident',
  }) {
    final payload = {
      'zone': zone,
      'description': description,
      'water_level_meters': waterLevelMeters,
      'reporter_name': reporterName,
    };
    if (_useNativeFfi) return _callNative((b) => b.submitIncident(payload));
    return _send(
      () => _client.post(
        _uri('/api/incidents'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ),
    );
  }

  Future<Map<String, dynamic>> submitSos({
    required String zone,
    String reporterName = 'Resident',
    String phone = '',
    double latitude = 0.0,
    double longitude = 0.0,
    String notes = '',
  }) {
    final payload = {
      'zone': zone,
      'reporter_name': reporterName,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'notes': notes,
    };
    if (_useNativeFfi) return _callNative((b) => b.submitSos(payload));
    return _send(
      () => _client.post(
        _uri('/api/sos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ),
    );
  }

  Future<List<UserActivityEntry>> fetchActivity() async {
    final data = _useNativeFfi
        ? await _callNative((b) => b.getActivity())
        : await _send(() => _client.get(_uri('/api/activity')));
    final list = data['activity'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(UserActivityEntry.fromJson)
        .toList();
  }

  Future<void> logActivity({
    required String actionType,
    required String detail,
  }) async {
    if (_useNativeFfi) {
      await _callNative((b) => b.logActivity(actionType, detail));
      return;
    }
    await _send(
      () => _client.post(
        _uri('/api/activity'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action_type': actionType,
          'detail': detail,
        }),
      ),
    );
  }

  Future<List<CommunityPost>> fetchCommunityPosts({String? category}) async {
    final params = <String, String>{};
    if (category != null && category.isNotEmpty && category != 'All') {
      params['category'] = category;
    }
    final data = _useNativeFfi
        ? await _callNative((b) => b.getCommunityPosts(category))
        : await _send(() => _client.get(_uri('/api/community', params)));
    final list = data['posts'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CommunityPost.fromJson)
        .toList();
  }

  Future<CommunityPost> createCommunityPost({
    required String authorName,
    required String zone,
    required String category,
    required String title,
    required String message,
  }) async {
    final payload = {
      'author_name': authorName,
      'zone': zone,
      'category': category,
      'title': title,
      'message': message,
    };
    final data = _useNativeFfi
        ? await _callNative((b) => b.createCommunityPost(payload))
        : await _send(
            () => _client.post(
              _uri('/api/community'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            ),
          );
    return CommunityPost.fromJson(data);
  }

  Future<int> markCommunityPostHelpful(int id) async {
    final data = _useNativeFfi
        ? await _callNative((b) => b.incrementHelpful(id))
        : await _send(() => _client.post(_uri('/api/community/$id/helpful')));
    return (data['helpful_count'] as num?)?.toInt() ?? 0;
  }
}
