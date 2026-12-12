import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/core/localization/localization_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'SharedPreferences must be overridden via ProviderScope overrides in main()',
  );
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  await EasyLocalization.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: EasyLocalization(
        supportedLocales: supportedLocales.map((e) => Locale(e)).toList(),
        path: translationAssetPath,
        fallbackLocale: Locale(fallbackLocale),
        child: const Notice101App(),
      ),
    ),
  );
}
