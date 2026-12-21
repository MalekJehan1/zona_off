import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/ajustes/ajustes_page.dart';
import 'package:zona_off/catalogo/catalogo_jogos.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/hub/hub_page.dart';
import 'package:zona_off/hub/widgets/navegacao_inferior_widget.dart';
import 'package:zona_off/recordes/recordes_page.dart';

class RotasApp {
  const RotasApp._();

  static const String inicio = '/';
  static const String recordes = '/recordes';
  static const String ajustes = '/ajustes';
  static const String jogo = '/jogo/:id';

  static String montarRotaJogo(String idJogo) {
    return '/jogo/$idJogo';
  }
}

class _CascaNavegacao extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _CascaNavegacao({required this.navigationShell});

  void _trocarAba(int indice) {
    navigationShell.goBranch(indice, initialLocation: indice == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FundoApp(
        child: Column(
          children: <Widget>[
            Expanded(
              child: navigationShell,
            ),
            NavegacaoInferiorWidget(onSelecionarAba: (int indice) => _trocarAba(indice), indiceAtual: navigationShell.currentIndex),
          ],
        ),
      ),
    );
  }
}

GoRouter _criarRoteador() {
  return GoRouter(
    initialLocation: RotasApp.inicio,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) {
          return _CascaNavegacao(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RotasApp.inicio,
                builder: (BuildContext context, GoRouterState state) {
                  return const HubPage();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RotasApp.recordes,
                builder: (BuildContext context, GoRouterState state) {
                  return const RecordesPage();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RotasApp.ajustes,
                builder: (BuildContext context, GoRouterState state) {
                  return const AjustesPage();
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RotasApp.jogo,
        builder: (BuildContext context, GoRouterState state) {
          final String idJogo = state.pathParameters['id'] ?? '';
          final JogoInfo? jogo = buscarJogoPorId(idJogo);
          final WidgetBuilder? construtor = jogo?.construtorPagina;

          if (jogo == null || !jogo.disponivel || construtor == null) {
            return const HubPage();
          }

          return construtor(context);
        },
      ),
    ],
  );
}

final Provider<GoRouter> roteadorProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter roteador = _criarRoteador();

  ref.onDispose(roteador.dispose);
  return roteador;
});
