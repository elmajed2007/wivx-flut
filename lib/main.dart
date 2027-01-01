import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/data/api_client.dart';
import 'src/state/prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationSupportDirectory();
  final jar = PersistCookieJar(
    ignoreExpires: false,
    storage: FileStorage('${dir.path}/wivx_cookies'),
  );
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        cookieJarProvider.overrideWithValue(jar),
        prefsProvider.overrideWithValue(prefs),
      ],
      child: const WivxApp(),
    ),
  );
}
