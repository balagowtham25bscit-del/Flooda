import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

typedef _InitNative = Pointer<Utf8> Function(Pointer<Utf8> dbPath);
typedef _Str1Native = Pointer<Utf8> Function(Pointer<Utf8> a);
typedef _Str0Native = Pointer<Utf8> Function();
typedef _SheltersNative = Pointer<Utf8> Function(Int32 onlyOpen, Int32 onlyMed);
typedef _SheltersDart = Pointer<Utf8> Function(int onlyOpen, int onlyMed);
typedef _UpdateClNative = Pointer<Utf8> Function(Pointer<Utf8> id, Int32 done);
typedef _UpdateClDart = Pointer<Utf8> Function(Pointer<Utf8> id, int done);
typedef _ArticlesNative =
    Pointer<Utf8> Function(
      Pointer<Utf8> query,
      Pointer<Utf8> category,
      Pointer<Utf8> phase,
    );
typedef _Int1Native = Pointer<Utf8> Function(Int32 id);
typedef _Int1Dart = Pointer<Utf8> Function(int id);
typedef _Str2Native = Pointer<Utf8> Function(Pointer<Utf8> a, Pointer<Utf8> b);
typedef _FreeNative = Void Function(Pointer<Utf8> ptr);
typedef _FreeDart = void Function(Pointer<Utf8> ptr);

/// Native C++ SQLite bridge via dart:ffi (libflooda_native.so on Android).
class FloodaNativeBridge {
  FloodaNativeBridge._(this._lib) {
    _init = _lib.lookupFunction<_InitNative, _InitNative>('flooda_init');
    _getAlerts = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_get_alerts',
    );
    _getShelters = _lib.lookupFunction<_SheltersNative, _SheltersDart>(
      'flooda_get_shelters',
    );
    _getChecklist = _lib.lookupFunction<_Str0Native, _Str0Native>(
      'flooda_get_checklist',
    );
    _updateChecklist = _lib.lookupFunction<_UpdateClNative, _UpdateClDart>(
      'flooda_update_checklist_item',
    );
    _resetChecklist = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_reset_checklist',
    );
    _getArticles = _lib.lookupFunction<_ArticlesNative, _ArticlesNative>(
      'flooda_get_articles',
    );
    _getCommunity = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_get_community_posts',
    );
    _createCommunity = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_create_community_post',
    );
    _helpful = _lib.lookupFunction<_Int1Native, _Int1Dart>(
      'flooda_increment_helpful',
    );
    _submitIncident = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_submit_incident',
    );
    _submitSos = _lib.lookupFunction<_Str1Native, _Str1Native>(
      'flooda_submit_sos',
    );
    _getActivity = _lib.lookupFunction<_Str0Native, _Str0Native>(
      'flooda_get_activity',
    );
    _logActivity = _lib.lookupFunction<_Str2Native, _Str2Native>(
      'flooda_log_activity',
    );
    _freeString = _lib.lookupFunction<_FreeNative, _FreeDart>(
      'flooda_free_string',
    );
  }

  static FloodaNativeBridge? _instance;
  static bool _initialized = false;

  final DynamicLibrary _lib;
  late final _InitNative _init;
  late final _Str1Native _getAlerts;
  late final _SheltersDart _getShelters;
  late final _Str0Native _getChecklist;
  late final _UpdateClDart _updateChecklist;
  late final _Str1Native _resetChecklist;
  late final _ArticlesNative _getArticles;
  late final _Str1Native _getCommunity;
  late final _Str1Native _createCommunity;
  late final _Int1Dart _helpful;
  late final _Str1Native _submitIncident;
  late final _Str1Native _submitSos;
  late final _Str0Native _getActivity;
  late final _Str2Native _logActivity;
  late final _FreeDart _freeString;

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<FloodaNativeBridge> ensureInitialized() async {
    if (_instance != null && _initialized) return _instance!;
    final lib = DynamicLibrary.open('libflooda_native.so');
    final bridge = FloodaNativeBridge._(lib);
    final dir = await getApplicationSupportDirectory();
    final dbPath = '${dir.path}/flooda_mobile.db';
    final initRes = bridge._consumeJson(() {
      final p = dbPath.toNativeUtf8();
      try {
        return bridge._init(p);
      } finally {
        calloc.free(p);
      }
    });
    if (initRes.containsKey('error')) {
      throw StateError(initRes['error'].toString());
    }
    _instance = bridge;
    _initialized = true;
    return bridge;
  }

  Map<String, dynamic> _consumeJson(Pointer<Utf8> Function() call) {
    final ptr = call();
    if (ptr == nullptr) {
      return const {'error': 'Null response from native C++ backend'};
    }
    try {
      final text = ptr.toDartString();
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) return decoded;
      return const {'error': 'Unexpected JSON type from native C++ backend'};
    } finally {
      _freeString(ptr);
    }
  }

  Future<Map<String, dynamic>> checkHealth() async {
    final db = await ensureInitialized();
    return {
      'status': 'ok',
      'service': 'flooda_native_ndk',
      'sqlite_version': db._consumeJson(() {
        final p = ''.toNativeUtf8();
        try {
          return db._getAlerts(p);
        } finally {
          calloc.free(p);
        }
      }).containsKey('error')
          ? 'unknown'
          : 'bundled',
    };
  }

  Future<Map<String, dynamic>> getAlerts([String? severity]) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = (severity ?? '').toNativeUtf8();
      try {
        return db._getAlerts(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> getShelters({
    bool onlyOpen = false,
    bool onlyMedical = false,
  }) async {
    final db = await ensureInitialized();
    return db._consumeJson(
      () => db._getShelters(onlyOpen ? 1 : 0, onlyMedical ? 1 : 0),
    );
  }

  Future<Map<String, dynamic>> getChecklist() async {
    final db = await ensureInitialized();
    return db._consumeJson(() => db._getChecklist());
  }

  Future<Map<String, dynamic>> updateChecklistItem(
    String id,
    bool isCompleted,
  ) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = id.toNativeUtf8();
      try {
        return db._updateChecklist(p, isCompleted ? 1 : 0);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> resetChecklist(String mode) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = mode.toNativeUtf8();
      try {
        return db._resetChecklist(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> getArticles({
    String? query,
    String? category,
    String? phase,
  }) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final q = (query ?? '').toNativeUtf8();
      final c = (category ?? '').toNativeUtf8();
      final ph = (phase ?? '').toNativeUtf8();
      try {
        return db._getArticles(q, c, ph);
      } finally {
        calloc.free(q);
        calloc.free(c);
        calloc.free(ph);
      }
    });
  }

  Future<Map<String, dynamic>> getCommunityPosts([String? category]) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = (category ?? '').toNativeUtf8();
      try {
        return db._getCommunity(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> createCommunityPost(
    Map<String, dynamic> payload,
  ) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = jsonEncode(payload).toNativeUtf8();
      try {
        return db._createCommunity(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> incrementHelpful(int id) async {
    final db = await ensureInitialized();
    return db._consumeJson(() => db._helpful(id));
  }

  Future<Map<String, dynamic>> submitIncident(
    Map<String, dynamic> payload,
  ) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = jsonEncode(payload).toNativeUtf8();
      try {
        return db._submitIncident(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> submitSos(Map<String, dynamic> payload) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final p = jsonEncode(payload).toNativeUtf8();
      try {
        return db._submitSos(p);
      } finally {
        calloc.free(p);
      }
    });
  }

  Future<Map<String, dynamic>> getActivity() async {
    final db = await ensureInitialized();
    return db._consumeJson(() => db._getActivity());
  }

  Future<Map<String, dynamic>> logActivity(
    String actionType,
    String detail,
  ) async {
    final db = await ensureInitialized();
    return db._consumeJson(() {
      final a = actionType.toNativeUtf8();
      final d = detail.toNativeUtf8();
      try {
        return db._logActivity(a, d);
      } finally {
        calloc.free(a);
        calloc.free(d);
      }
    });
  }
}
