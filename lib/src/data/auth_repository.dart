import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

String _s(dynamic v) => v == null ? '' : v.toString();

class Profile {
  Profile({required this.name, required this.office, required this.phone, required this.lawyers, required this.clients});
  final String name;
  final String office;
  final String phone;
  final List<String> lawyers;
  final List<String> clients;
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: _s(j['name']),
        office: _s(j['office']),
        phone: _s(j['phone']),
        lawyers: ((j['lawyers'] as List?) ?? const []).map(_s).toList(),
        clients: ((j['clients'] as List?) ?? const []).map(_s).toList(),
      );
}

/// Talks to the client-portal auth endpoints:
///   POST code    {mobile}          -> {ticket, minutes}
///   POST session {ticket, code}    -> sets session cookie
///   GET  me                        -> {name, office, lawyers, phone, ...}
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

  Future<Profile> profile() async {
    final res = await _dio.get<Map<String, dynamic>>('me');
    return Profile.fromJson(res.data ?? const {});
  }
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(dioProvider)));

final profileProvider = FutureProvider.autoDispose<Profile>(
    (ref) => ref.watch(authRepositoryProvider).profile());
