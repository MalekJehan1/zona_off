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
import 'package:zona_off/jogos/memoria/memoria_estado.dart';
import 'package:zona_off/jogos/memoria/memoria_notifier.dart';
import 'package:zona_off/jogos/memoria/memoria_regras.dart';

class MemoriaPage extends ConsumerWidget {
  const MemoriaPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(memoriaProvider.notifier).reiniciarPartida();
  }

  void _tocarCarta(WidgetRef ref, int indice) {
    ref.read(memoriaProvider.notifier).virarCarta(indice);
  }

  void _jogarNovamenteDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, MemoriaEstado? anterior, MemoriaEstado proximo) {
    if (!proximo.concluido || (anterior?.concluido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, MemoriaEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _jogarNovamenteDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: estado.novoRecorde ? 'Novo recorde!' : 'Todos os pares!',
          dsSubtitulo: 'Você completou os 8 pares',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Jogadas',
              dsValor: '${estado.qtJogada}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Recorde',
              dsValor: estado.qtJogadaRecorde == null ? '—' : '${estado.qtJogadaRecorde}',
            ),
          ],
        );
      },
    );
  }

  Widget _montarCarta(BuildContext context, WidgetRef ref, CartaMemoria carta, int indice) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final bool visivel = carta.aberta || carta.combinada;
    final Color corFundo = visivel ? (cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque) : cores.corVioleta;
    final Color corBorda = carta.combinada ? cores.corMenta : (visivel ? cores.corCiano : cores.corVioleta);

    return GestureDetector(
      onTap: () => _tocarCarta(ref, indice),
      child: Opacity(
        opacity: carta.combinada ? 0.50 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: corFundo,
            borderRadius: BorderRadius.circular(14.0),
            border: cores.usaNeon ? Border.all(color: corBorda, width: 1.5) : (visivel ? Border.all(color: cores.corLinha, width: 1.5) : null),
            boxShadow: cores.usaNeon
                ? <BoxShadow>[BoxShadow(color: corBorda.withValues(alpha: 0.35), blurRadius: 10.0)]
                : <BoxShadow>[BoxShadow(color: visivel ? cores.corLinha : cores.corVioletaEscuro, offset: const Offset(0.0, 4.0))],
          ),
          child: Text(
            visivel ? carta.dsSimbolo : '?',
            style: tema.textTheme.headlineMedium?.copyWith(
              fontSize: visivel ? 30.0 : 24.0,
              color: visivel ? cores.corTinta : cores.corTextoSobreDestaque,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<MemoriaEstado>(memoriaProvider, (MemoriaEstado? anterior, MemoriaEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo));

    final ThemeData tema = Theme.of(context);
    final MemoriaEstado estado = ref.watch(memoriaProvider);
    final String dsRecorde = estado.qtJogadaRecorde == null ? '—' : '${estado.qtJogadaRecorde} jogadas';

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
                  dsTitulo: 'Memória',
                  acaoDireita: PilulaInfo(
                    dsTexto: '${estado.qtJogada} jogadas',
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: PilulaInfo(
                    dsTexto: 'Recorde: $dsRecorde',
                    icone: Icons.emoji_events_rounded,
                  ),
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: estado.listaCarta.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8.0,
                      crossAxisSpacing: 8.0,
                      childAspectRatio: 0.80,
                    ),
                    itemBuilder: (BuildContext context, int indice) => _montarCarta(context, ref, estado.listaCarta[indice], indice),
                  ),
                ),
                const SizedBox(
                  height: 14.0,
                ),
                Text(
                  'Encontre todos os 8 pares iguais',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 14.0,
                ),
                BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Embaralhar', icone: Icons.shuffle_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
