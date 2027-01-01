import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';

/// The cookie jar is created in `main()` (it needs an async storage path) and
/// injected via a ProviderScope override.
final cookieJarProvider = Provider<CookieJar>(
  (ref) => throw UnimplementedError('cookieJarProvider must be overridden in main()'),
);

/// A Dio client scoped to the current office's client portal (`/{slug}/my/`).
/// The session cookie is persisted by [cookieJarProvider] across restarts.
final dioProvider = Provider<Dio>((ref) {
  final cfg = ref.watch(configProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: cfg.clientBase,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
      validateStatus: (status) => status != null && status < 400,
    ),
  );
  dio.interceptors.add(CookieManager(ref.watch(cookieJarProvider)));
  return dio;
});
