import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/flooda_models.dart';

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

/// REST API client connecting Flutter to the FLOODA C++ Crow backend.
class FloodaApiClient {
  FloodaApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 4),
  }) : baseUrl = baseUrl ?? _resolveDefaultBaseUrl(),
       _client = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  static String _resolveDefaultBaseUrl() {
    const envUrl = String.fromEnvironment('FLOODA_API_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://127.0.0.1:8080';
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final parsed = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) return parsed;
    return parsed.replace(queryParameters: queryParameters);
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
    return _send(() => _client.get(_uri('/api/health')));
  }

  Future<List<FloodAlert>> fetchAlerts({String? severity}) async {
    final params = <String, String>{};
    if (severity != null && severity.isNotEmpty) params['severity'] = severity;
    final data = await _send(() => _client.get(_uri('/api/alerts', params)));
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
    final data = await _send(() => _client.get(_uri('/api/shelters', params)));
    final list = data['shelters'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ShelterLocation.fromJson)
        .toList();
  }

  Future<List<ChecklistItem>> fetchChecklist() async {
    final data = await _send(() => _client.get(_uri('/api/checklist')));
    final list = data['items'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ChecklistItem.fromJson)
        .toList();
  }

  Future<void> updateChecklistItem(String id, bool isCompleted) async {
    await _send(
      () => _client.patch(
        _uri('/api/checklist/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'is_completed': isCompleted}),
      ),
    );
  }

  Future<List<ChecklistItem>> resetChecklist(String mode) async {
    final data = await _send(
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
    final data = await _send(() => _client.get(_uri('/api/articles', params)));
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
    return _send(
      () => _client.post(
        _uri('/api/incidents'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'zone': zone,
          'description': description,
          'water_level_meters': waterLevelMeters,
          'reporter_name': reporterName,
        }),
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
    return _send(
      () => _client.post(
        _uri('/api/sos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'zone': zone,
          'reporter_name': reporterName,
          'phone': phone,
          'latitude': latitude,
          'longitude': longitude,
          'notes': notes,
        }),
      ),
    );
  }

  Future<List<UserActivityEntry>> fetchActivity() async {
    final data = await _send(() => _client.get(_uri('/api/activity')));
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
    final data = await _send(() => _client.get(_uri('/api/community', params)));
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
    final data = await _send(
      () => _client.post(
        _uri('/api/community'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'author_name': authorName,
          'zone': zone,
          'category': category,
          'title': title,
          'message': message,
        }),
      ),
    );
    return CommunityPost.fromJson(data);
  }

  Future<int> markCommunityPostHelpful(int id) async {
    final data = await _send(
      () => _client.post(_uri('/api/community/$id/helpful')),
    );
    return (data['helpful_count'] as num?)?.toInt() ?? 0;
  }
}
