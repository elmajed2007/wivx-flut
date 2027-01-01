import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/login/login_screen.dart';
import 'features/matters/document_viewer_screen.dart';
import 'features/matters/matter_detail_screen.dart';
import 'features/matters/matter_messages_screen.dart';
import 'features/matters/matters_list_screen.dart';
import 'features/matters/request_screen.dart';
import 'state/auth_controller.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(authProvider).status;
      final atLogin = state.matchedLocation == '/login';
      if (status != AuthStatus.loggedIn && !atLogin) return '/login';
      if (status == AuthStatus.loggedIn && atLogin) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/home', builder: (_, __) => const MattersListScreen()),
      GoRoute(
        path: '/matter/:id',
        builder: (_, state) =>
            MatterDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/matter/:id/messages',
        builder: (_, state) =>
            MatterMessagesScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/request/:id',
        builder: (_, state) => RequestScreen(rid: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/doc/:id',
        builder: (_, state) {
          final extra = state.extra;
          final map = extra is Map ? extra : const {};
          return DocumentViewerScreen(
            docId: state.pathParameters['id']!,
            pages: (map['pages'] as int?) ?? 1,
            name: map['name'] as String?,
          );
        },
      ),
    ],
  );
});
