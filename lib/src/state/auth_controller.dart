import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../data/api_client.dart';
import '../data/auth_repository.dart';

enum AuthStatus { loggedOut, awaitingCode, loggedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.loggedOut,
    this.ticket,
    this.name,
    this.mobile,
    this.error,
    this.busy = false,
  });

  final AuthStatus status;
  final String? ticket;
  final String? name;
  final String? mobile;
  final String? error;
  final bool busy;

  AuthState copyWith({
    AuthStatus? status,
    String? ticket,
    String? name,
    String? mobile,
    String? error,
    bool? busy,
  }) {
    return AuthState(
      status: status ?? this.status,
      ticket: ticket ?? this.ticket,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      error: error,
      busy: busy ?? this.busy,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> requestCode(String slug, String mobile) async {
    state = state.copyWith(busy: true, error: null);
    ref.read(configProvider.notifier).state =
        ref.read(configProvider).copyWith(slug: slug.trim());
    try {
      final ticket = await _repo.requestCode(mobile.trim());
      state = AuthState(
        status: AuthStatus.awaitingCode,
        ticket: ticket,
        mobile: mobile.trim(),
      );
    } on DioException catch (e) {
      state = state.copyWith(busy: false, error: _message(e));
    }
  }

  Future<void> verify(String code) async {
    final ticket = state.ticket;
    if (ticket == null) return;
    state = state.copyWith(busy: true, error: null);
    try {
      final name = await _repo.signIn(ticket, code.trim());
      state = AuthState(status: AuthStatus.loggedIn, name: name);
    } on DioException catch (e) {
      state = state.copyWith(busy: false, error: _message(e));
    }
  }

  void backToMobile() {
    state = const AuthState();
  }

  void logout() {
    // Drop the Dio client (and its cookie jar) so the session is cleared.
    ref.invalidate(dioProvider);
    state = const AuthState();
  }

  String? _message(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final err = data['error'];
      if (err is Map && err['message'] is String) return err['message'] as String;
      if (data['detail'] is String) return data['detail'] as String;
      if (data['message'] is String) return data['message'] as String;
    }
    return null;
  }
}

final authProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
