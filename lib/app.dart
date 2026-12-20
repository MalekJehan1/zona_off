import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/ajustes/ajustes_notifier.dart';
import 'package:zona_off/core/rotas/rotas.dart';
import 'package:zona_off/core/tema/tema_claro.dart';
import 'package:zona_off/core/tema/tema_escuro.dart';

class ZonaOffApp extends ConsumerWidget {
  const ZonaOffApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AjustesEstado ajustes = ref.watch(ajustesProvider);
    final GoRouter roteador = ref.watch(roteadorProvider);

    return MaterialApp.router(
      title: 'Zona Off',
      debugShowCheckedModeBanner: false,
      theme: criarTemaClaro(),
      darkTheme: criarTemaEscuro(),
      themeMode: ajustes.buscarModoTema(),
      routerConfig: roteador,
    );
  }
}
