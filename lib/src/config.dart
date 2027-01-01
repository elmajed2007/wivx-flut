import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the app talks to. The office slug is chosen at sign-in;
/// the server defaults to the trial host and can be overridden later.
class AppConfig {
  const AppConfig({required this.server, required this.slug});

  final String server;
  final String slug;

  String get clientBase => '$server/$slug/my/';

  AppConfig copyWith({String? server, String? slug}) =>
      AppConfig(server: server ?? this.server, slug: slug ?? this.slug);
}

const defaultConfig = AppConfig(
  server: 'https://office.lm.6sigmacode.at',
  slug: 'manara',
);

final configProvider =
    StateProvider<AppConfig>((ref) => defaultConfig);
