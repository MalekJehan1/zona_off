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
import 'package:zona_off/jogos/estacionamento/estacionamento_estado.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_notifier.dart';
import 'package:zona_off/jogos/estacionamento/widgets/tabuleiro_estacionamento_widget.dart';

class EstacionamentoPage extends ConsumerWidget {
  const EstacionamentoPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _moverVeiculo(WidgetRef ref, int idVeiculo, int nrNovaPosicao) {
    ref.read(estacionamentoProvider.notifier).moverVeiculo(idVeiculo, nrNovaPosicao);
  }

  void _desfazer(WidgetRef ref) {
    ref.read(estacionamentoProvider.notifier).desfazerMovimento();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(estacionamentoProvider.notifier).reiniciarNivel();
  }

  void _avancarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    ref.read(estacionamentoProvider.notifier).avancarNivel();
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, EstacionamentoEstado? anterior, EstacionamentoEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, EstacionamentoEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _avancarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Saída liberada!',
          dsSubtitulo: 'Nível ${estado.nrNivel}',
          dsBotaoPrincipal: 'Próximo nível',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Movimentos',
              dsValor: '${estado.qtMovimento}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Meta',
              dsValor: '${estado.qtMeta}',
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<EstacionamentoEstado>(
      estacionamentoProvider,
      (EstacionamentoEstado? anterior, EstacionamentoEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final EstacionamentoEstado estado = ref.watch(estacionamentoProvider);
    final bool podeDesfazer = estado.listaHistorico.isNotEmpty && !estado.resolvido && !estado.saindo;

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
                  dsTitulo: 'Estacionamento',
                  acaoDireita: PilulaInfo(
                    dsTexto: 'Nível ${estado.nrNivel}',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PilulaInfo(
                      dsTexto: 'Mov: ${estado.qtMovimento}',
                    ),
                    PilulaInfo(
                      dsTexto: 'Meta: ${estado.qtMeta}',
                      icone: Icons.flag_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12.0,
                ),
                Text(
                  'Arraste os carros para liberar a saída à direita',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: cores.corTintaSuave,
                  ),
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: TabuleiroEstacionamentoWidget(
                    onMoverVeiculo: (int idVeiculo, int nrNovaPosicao) => _moverVeiculo(ref, idVeiculo, nrNovaPosicao),
                    listaVeiculo: estado.listaVeiculo,
                    saindo: estado.saindo,
                    resolvido: estado.resolvido,
                  ),
                ),
                const SizedBox(
                  height: 18.0,
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BotaoJogo(
                        onTap: podeDesfazer ? () => _desfazer(ref) : null,
                        dsRotulo: 'Desfazer',
                        icone: Icons.undo_rounded,
                        estilo: EstiloBotaoJogo.secundario,
                        expandido: true,
                      ),
                    ),
                    const SizedBox(
                      width: 12.0,
                    ),
                    Expanded(
                      child: BotaoJogo(
                        onTap: () => _reiniciar(ref),
                        dsRotulo: 'Reiniciar nível',
                        icone: Icons.refresh_rounded,
                        expandido: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
