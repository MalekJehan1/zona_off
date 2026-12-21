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
import 'package:zona_off/jogos/parafusos/parafusos_estado.dart';
import 'package:zona_off/jogos/parafusos/parafusos_notifier.dart';
import 'package:zona_off/jogos/parafusos/widgets/tabuleiro_parafusos_widget.dart';

class ParafusosPage extends ConsumerWidget {
  const ParafusosPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _tocarFuro(WidgetRef ref, int indiceFuro) {
    ref.read(parafusosProvider.notifier).tocarFuro(indiceFuro);
  }

  void _desfazer(WidgetRef ref) {
    ref.read(parafusosProvider.notifier).desfazerMovimento();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(parafusosProvider.notifier).reiniciarNivel();
  }

  void _avancarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    ref.read(parafusosProvider.notifier).avancarNivel();
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, ParafusosEstado? anterior, ParafusosEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, ParafusosEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _avancarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Placas soltas!',
          dsSubtitulo: 'Nível ${estado.nrNivel}',
          dsBotaoPrincipal: 'Próximo nível',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Movimentos',
              dsValor: '${estado.qtMovimento}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Placas',
              dsValor: '${estado.qtPlacaTotal}',
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<ParafusosEstado>(
      parafusosProvider,
      (ParafusosEstado? anterior, ParafusosEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final ParafusosEstado estado = ref.watch(parafusosProvider);
    final int qtRestante = estado.conjuntoPlacaAtiva.length;
    final bool animando = estado.conjuntoPlacaCaindo.isNotEmpty;
    final bool podeDesfazer = estado.listaHistorico.isNotEmpty && !estado.resolvido && !animando;
    final String dsAjuda = estado.dsMensagem.isNotEmpty ? estado.dsMensagem : 'Toque em um parafuso livre e depois em um furo vazio';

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
                  dsTitulo: 'Parafusos',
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
                      dsTexto: 'Placas: $qtRestante/${estado.qtPlacaTotal}',
                      icone: Icons.layers_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12.0,
                ),
                Text(
                  dsAjuda,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: cores.corTintaSuave,
                  ),
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: TabuleiroParafusosWidget(
                    onTocarFuro: (int indiceFuro) => _tocarFuro(ref, indiceFuro),
                    qtLinha: estado.qtLinha,
                    qtColuna: estado.qtColuna,
                    listaPlaca: estado.listaPlaca,
                    conjuntoPlacaAtiva: estado.conjuntoPlacaAtiva,
                    conjuntoPlacaCaindo: estado.conjuntoPlacaCaindo,
                    conjuntoParafuso: estado.conjuntoParafuso,
                    indiceSelecionado: estado.indiceSelecionado,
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
