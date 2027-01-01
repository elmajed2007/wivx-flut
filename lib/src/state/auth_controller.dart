import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../data/api_client.dart';
import '../data/auth_repository.dart';
import 'prefs.dart';

enum AuthStatus { unknown, loggedOut, awaitingCode, loggedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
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

  /// Called at launch: restore the last office and any live session.
  Future<void> restore() async {
    final slug = ref.read(prefsProvider).getString(kOfficeSlug);
    if (slug != null && slug.isNotEmpty) {
      ref.read(configProvider.notifier).state =
          ref.read(configProvider).copyWith(slug: slug);
    }
    final name = await _repo.fetchName();
    state = name != null
        ? AuthState(status: AuthStatus.loggedIn, name: name)
        : const AuthState(status: AuthStatus.loggedOut);
  }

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
      await ref.read(prefsProvider).setString(kOfficeSlug, ref.read(configProvider).slug);
      state = AuthState(status: AuthStatus.loggedIn, name: name);
    } on DioException catch (e) {
      state = state.copyWith(busy: false, error: _message(e));
    }
  }

  void backToMobile() {
    state = const AuthState(status: AuthStatus.loggedOut);
  }

  Future<void> logout() async {
    try {
      await ref.read(cookieJarProvider).deleteAll();
    } catch (_) {
      // best effort
    }
    await ref.read(prefsProvider).remove(kOfficeSlug);
    ref.invalidate(dioProvider);
    state = const AuthState(status: AuthStatus.loggedOut);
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
