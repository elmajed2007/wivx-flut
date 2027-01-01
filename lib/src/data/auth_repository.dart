import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Talks to the client-portal auth endpoints:
///   POST code    {mobile}          -> {ticket, minutes}
///   POST session {ticket, code}    -> sets session cookie
///   GET  me                        -> {name, confirmed, ...}
class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<String> requestCode(String mobile) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'code',
      data: {'mobile': mobile},
    );
    final ticket = res.data?['ticket'];
    if (ticket is! String) {
      throw DioException(
        requestOptions: res.requestOptions,
        response: res,
        message: 'no ticket',
      );
    }
    return ticket;
  }

  Future<String> signIn(String ticket, String code) async {
    await _dio.post('session', data: {'ticket': ticket, 'code': code});
    return await fetchName() ?? '';
  }

  Future<String?> fetchName() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('me');
      final name = res.data?['name'];
      return name is String ? name : '';
    } on DioException {
      return null;
    }
  }
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(dioProvider)));
