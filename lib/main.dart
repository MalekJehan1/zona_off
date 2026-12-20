import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/app.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[DeviceOrientation.portraitUp]);

  final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criar();

  runApp(ProviderScope(overrides: [armazenamentoLocalProvider.overrideWithValue(armazenamento)], child: const ZonaOffApp()));
}
