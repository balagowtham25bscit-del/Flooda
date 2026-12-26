import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flooda/services/flooda_api_client.dart';

void main() {
  group('FloodaApiClient', () {
    test('parses health, alerts, and shelters on 200 OK', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/health') {
          return http.Response(
            jsonEncode({'status': 'ok', 'sqlite_version': '3.55.0'}),
            200,
          );
        }
        if (request.url.path == '/api/alerts') {
          return http.Response(
            jsonEncode({
              'alerts': [
                {
                  'id': 'a1',
                  'title': 'River Rising',
                  'zone': 'Zone B',
                  'description': 'Watch level',
                  'severity': 'warning',
                  'water_level_meters': 3.4,
                  'created_at': '2026-12-24T12:00:00Z',
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final client = FloodaApiClient(
        baseUrl: 'http://127.0.0.1:8080',
        httpClient: mockHttp,
      );

      final health = await client.checkHealth();
      expect(health['status'], 'ok');

      final alerts = await client.fetchAlerts();
      expect(alerts, hasLength(1));
      expect(alerts.first.title, 'River Rising');
      expect(alerts.first.waterLevelMeters, 3.4);
    });

    test('throws ApiException with server message on HTTP 400', () async {
      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Missing required field: zone'}),
          400,
        );
      });

      final client = FloodaApiClient(
        baseUrl: 'http://127.0.0.1:8080',
        httpClient: mockHttp,
      );

      expect(
        () => client.submitSos(zone: ''),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.isNetworkError, 'isNetworkError', false)
              .having(
                (e) => e.message,
                'message',
                'Missing required field: zone',
              ),
        ),
      );
    });

    test('throws ApiException with isNetworkError on SocketException', () async {
      final mockHttp = MockClient((_) async {
        throw const SocketException('Connection refused');
      });

      final client = FloodaApiClient(
        baseUrl: 'http://127.0.0.1:8080',
        httpClient: mockHttp,
      );

      expect(
        () => client.fetchShelters(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', true)
              .having(
                (e) => e.message,
                'message',
                contains('Cannot reach FLOODA server'),
              ),
        ),
      );
    });

    test('throws ApiException with isNetworkError on TimeoutException', () async {
      final mockHttp = MockClient((_) async {
        throw TimeoutException('Timed out');
      });

      final client = FloodaApiClient(
        baseUrl: 'http://127.0.0.1:8080',
        httpClient: mockHttp,
      );

      expect(
        () => client.fetchChecklist(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.isNetworkError,
            'isNetworkError',
            true,
          ),
        ),
      );
    });

    test('fetches and creates community flood safety posts', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/community' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'count': 1,
              'posts': [
                {
                  'id': 1,
                  'author_name': 'Meera K.',
                  'zone': 'Zone B',
                  'category': 'Road Update',
                  'title': 'Bridge Closed',
                  'message': 'Use North Bypass',
                  'helpful_count': 5,
                  'created_at': '2026-12-24T12:00:00Z',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/community' && request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'id': 2,
              'author_name': 'Alex',
              'zone': 'Zone C',
              'category': 'Supplies',
              'title': 'Water Point',
              'message': 'Clean water at Gate 2',
              'helpful_count': 0,
              'created_at': '2026-12-24T12:05:00Z',
            }),
            201,
          );
        }
        return http.Response('{}', 404);
      });

      final client = FloodaApiClient(
        baseUrl: 'http://127.0.0.1:8080',
        httpClient: mockHttp,
      );

      final posts = await client.fetchCommunityPosts();
      expect(posts, hasLength(1));
      expect(posts.first.title, 'Bridge Closed');

      final created = await client.createCommunityPost(
        authorName: 'Alex',
        zone: 'Zone C',
        category: 'Supplies',
        title: 'Water Point',
        message: 'Clean water at Gate 2',
      );
      expect(created.id, 2);
      expect(created.category, 'Supplies');
    });
  });
}
