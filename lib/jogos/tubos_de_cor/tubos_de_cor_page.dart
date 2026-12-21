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
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_estado.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_notifier.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_regras.dart';
import 'package:zona_off/jogos/tubos_de_cor/widgets/tubo_widget.dart';

class TubosDeCorPage extends ConsumerWidget {
  const TubosDeCorPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _tocarTubo(WidgetRef ref, int indice) {
    ref.read(tubosDeCorProvider.notifier).tocarTubo(indice);
  }

  void _desfazer(WidgetRef ref) {
    ref.read(tubosDeCorProvider.notifier).desfazerMovimento();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(tubosDeCorProvider.notifier).reiniciarNivel();
  }

  void _avancarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    ref.read(tubosDeCorProvider.notifier).avancarNivel();
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, TubosDeCorEstado? anterior, TubosDeCorEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, TubosDeCorEstado estado) {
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
              dsRotulo: 'Movimentos',
              dsValor: '${estado.qtMovimento}',
            ),
          ],
        );
      },
    );
  }

  Widget _montarLinhaTubos(
    WidgetRef ref,
    TubosDeCorEstado estado,
    int indiceInicio,
    int indiceFim,
    double vlLarguraTubo,
    double vlAlturaTubo,
    double vlEspaco,
  ) {
    final List<Widget> listaFilho = <Widget>[];

    for (int indice = indiceInicio; indice < indiceFim; indice++) {
      if (indice > indiceInicio) {
        listaFilho.add(
          SizedBox(
            width: vlEspaco,
          ),
        );
      }

      listaFilho.add(
        TuboWidget(
          onTocar: () => _tocarTubo(ref, indice),
          listaSegmento: estado.listaTubo[indice],
          selecionado: estado.indiceSelecionado == indice,
          vlLargura: vlLarguraTubo,
          vlAltura: vlAlturaTubo,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: listaFilho,
    );
  }

  Widget _montarGradeTubos(BuildContext context, WidgetRef ref, TubosDeCorEstado estado) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int qtTubo = estado.listaTubo.length;
        final bool duasLinhas = qtTubo > 5;
        final int qtPrimeiraLinha = duasLinhas ? (qtTubo / 2.0).ceil() : qtTubo;
        final int qtMaximoNaLinha = qtPrimeiraLinha;
        final double vlEspaco = qtMaximoNaLinha >= 5 ? 12.0 : 16.0;
        final double vlLarguraCalculada = (constraints.maxWidth - (qtMaximoNaLinha - 1) * vlEspaco) / qtMaximoNaLinha;
        final double vlLarguraTubo = vlLarguraCalculada.clamp(38.0, 52.0);
        final double vlAlturaTubo = vlLarguraTubo * 3.15;

        return Padding(
          padding: const EdgeInsets.fromLTRB(4.0, 22.0, 4.0, 10.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _montarLinhaTubos(ref, estado, 0, qtPrimeiraLinha, vlLarguraTubo, vlAlturaTubo, vlEspaco),
              if (duasLinhas) ...<Widget>[
                const SizedBox(
                  height: 24.0,
                ),
                _montarLinhaTubos(ref, estado, qtPrimeiraLinha, qtTubo, vlLarguraTubo, vlAlturaTubo, vlEspaco),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<TubosDeCorEstado>(
      tubosDeCorProvider,
      (TubosDeCorEstado? anterior, TubosDeCorEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final TubosDeCorEstado estado = ref.watch(tubosDeCorProvider);
    final bool podeDesfazer = estado.listaHistorico.isNotEmpty && !estado.resolvido;
    final String dsMensagem = estado.travado ? 'Sem movimentos úteis! Use Desfazer ou Reiniciar.' : 'Toque num tubo e depois em outro para despejar';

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
                  dsTitulo: 'Tubos de Cor',
                  acaoDireita: PilulaInfo(
                    dsTexto: 'Nível ${estado.nrNivel}',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PilulaInfo(
                      dsTexto: '${estado.qtMovimento} mov',
                    ),
                    PilulaInfo(
                      dsTexto: '${estado.listaTubo.length - TubosDeCorRegras.qtTuboVazio} cores',
                      icone: Icons.science_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12.0,
                ),
                Text(
                  dsMensagem,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall?.copyWith(color: estado.travado ? cores.corCoral : cores.corTintaSuave),
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(child: _montarGradeTubos(context, ref, estado)),
                const SizedBox(
                  height: 18.0,
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BotaoJogo(
                        onTap: podeDesfazer ? () => _desfazer(ref) : null,
                        dsRotulo: 'Desfazer',
                        estilo: EstiloBotaoJogo.secundario,
                        icone: Icons.undo_rounded,
                        expandido: true,
                      ),
                    ),
                    const SizedBox(
                      width: 12.0,
                    ),
                    Expanded(
                      child: BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Reiniciar', icone: Icons.refresh_rounded, expandido: true),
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
