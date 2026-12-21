import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_estado.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_notifier.dart';
import 'package:zona_off/jogos/liga_cores/widgets/tabuleiro_liga_cores_widget.dart';

class LigaCoresPage extends ConsumerWidget {
  const LigaCoresPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _iniciarDesenho(WidgetRef ref, int indiceCelula) {
    ref.read(ligaCoresProvider.notifier).iniciarDesenho(indiceCelula);
  }

  void _moverDesenho(WidgetRef ref, int indiceCelula) {
    ref.read(ligaCoresProvider.notifier).moverDesenho(indiceCelula);
  }

  void _finalizarDesenho(WidgetRef ref) {
    ref.read(ligaCoresProvider.notifier).finalizarDesenho();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(ligaCoresProvider.notifier).reiniciarNivel();
  }

  void _avancarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    ref.read(ligaCoresProvider.notifier).avancarNivel();
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, LigaCoresEstado? anterior, LigaCoresEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, LigaCoresEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _avancarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Nível concluído!',
          dsSubtitulo: 'Nível ${estado.nrNivel}',
          dsBotaoPrincipal: 'Próximo nível',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Grade',
              dsValor: '${estado.qtLado}×${estado.qtLado}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Pares',
              dsValor: '${estado.qtTotalPar}',
            ),
          ],
        );
      },
    );
  }

  String _montarMensagem(LigaCoresEstado estado) {
    if (estado.resolvido) {
      return 'Perfeito! Tabuleiro 100% preenchido.';
    }

    if (estado.todosLigados) {
      return 'Todas ligadas! Agora preencha os espaços vazios.';
    }

    return 'Arraste para ligar as cores iguais e preencher tudo';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<LigaCoresEstado>(
      ligaCoresProvider,
      (LigaCoresEstado? anterior, LigaCoresEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final LigaCoresEstado estado = ref.watch(ligaCoresProvider);
    final String dsMensagem = _montarMensagem(estado);
    final Color corMensagem = estado.todosLigados && !estado.resolvido ? cores.corDestaqueTexto : cores.corTintaSuave;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FundoApp(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18.0, 4.0, 18.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                CabecalhoJogo(
                  onVoltar: () => _voltar(context),
                  dsTitulo: 'Liga Cores',
                  acaoDireita: PilulaInfo(
                    dsTexto: 'Nível ${estado.nrNivel}',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PilulaInfo(
                      dsTexto: '${estado.qtParLigado}/${estado.qtTotalPar} pares',
                    ),
                    PilulaInfo(
                      dsTexto: '${estado.vlPercentualPreenchido}%',
                      icone: Icons.grid_view_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12.0,
                ),
                Text(
                  dsMensagem,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall?.copyWith(color: corMensagem),
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: TabuleiroLigaCoresWidget(
                    onIniciarDesenho: (int indiceCelula) => _iniciarDesenho(ref, indiceCelula),
                    onMoverDesenho: (int indiceCelula) => _moverDesenho(ref, indiceCelula),
                    onFinalizarDesenho: () => _finalizarDesenho(ref),
                    qtLado: estado.qtLado,
                    mapaPonta: estado.mapaPonta,
                    mapaCaminho: estado.mapaCaminho,
                    cdCorDesenhando: estado.cdCorDesenhando,
                  ),
                ),
                const SizedBox(
                  height: 18.0,
                ),
                BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Reiniciar nível', icone: Icons.refresh_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
