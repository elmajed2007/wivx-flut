import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';

/// A Dio client scoped to the current office's client portal (`/{slug}/my/`).
///
/// Cookies are kept in memory for now (the server issues a session cookie on
/// sign-in); persistence across app restarts is a later step.
final dioProvider = Provider<Dio>((ref) {
  final cfg = ref.watch(configProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: cfg.clientBase,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
      // The portal uses 2xx (202 on code request) for success.
      validateStatus: (status) => status != null && status < 400,
    ),
  );
  dio.interceptors.add(CookieManager(CookieJar()));
  return dio;
});
