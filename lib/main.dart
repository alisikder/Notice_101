import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/core/localization/localization_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();

  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: supportedLocales
            .map((e) => Locale(e))
            .toList(),
        path: translationAssetPath,
        fallbackLocale: Locale(fallbackLocale),
        child: const Notice101App(),
      ),
    ),
  );
}
