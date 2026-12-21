import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/componentes/seletor_opcao.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_estado.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_notifier.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_regras.dart';

class JogoDaVelhaPage extends ConsumerWidget {
  const JogoDaVelhaPage({super.key});

  static const List<OpcaoSeletor<ModoJogoDaVelha>> _listaModo = <OpcaoSeletor<ModoJogoDaVelha>>[
    OpcaoSeletor<ModoJogoDaVelha>(valor: ModoJogoDaVelha.cpuNormal, dsRotulo: 'Normal'),
    OpcaoSeletor<ModoJogoDaVelha>(valor: ModoJogoDaVelha.cpuDificil, dsRotulo: 'Difícil'),
    OpcaoSeletor<ModoJogoDaVelha>(valor: ModoJogoDaVelha.doisJogadores, dsRotulo: '2 Jogadores'),
  ];

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _trocarModo(WidgetRef ref, ModoJogoDaVelha modo) {
    ref.read(jogoDaVelhaProvider.notifier).trocarModo(modo);
  }

  void _tocarCasa(WidgetRef ref, int indice) {
    ref.read(jogoDaVelhaProvider.notifier).jogarCasa(indice);
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(jogoDaVelhaProvider.notifier).reiniciarPartida();
  }

  void _jogarNovamenteDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  String _montarTituloResultado(JogoDaVelhaEstado estado) {
    if (estado.dsResultado == JogoDaVelhaRegras.resultadoEmpate) {
      return 'Deu velha!';
    }

    if (estado.modo == ModoJogoDaVelha.doisJogadores) {
      return 'Vitória de ${estado.dsResultado == JogoDaVelhaRegras.simboloX ? '✕' : '○'}!';
    }

    return estado.dsResultado == JogoDaVelhaRegras.simboloX ? 'Você venceu!' : 'A CPU venceu!';
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, JogoDaVelhaEstado? anterior, JogoDaVelhaEstado proximo) {
    if (proximo.dsResultado == null || anterior?.dsResultado != null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, JogoDaVelhaEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _jogarNovamenteDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: _montarTituloResultado(estado),
          listaEstatistica: estado.modo == ModoJogoDaVelha.doisJogadores
              ? const <EstatisticaResultado>[]
              : <EstatisticaResultado>[
                  EstatisticaResultado(
                    dsRotulo: 'Vitórias',
                    dsValor: '${estado.qtVitoria}',
                  ),
                  EstatisticaResultado(
                    dsRotulo: 'Derrotas',
                    dsValor: '${estado.qtDerrota}',
                  ),
                  EstatisticaResultado(
                    dsRotulo: 'Empates',
                    dsValor: '${estado.qtEmpate}',
                  ),
                ],
        );
      },
    );
  }

  Widget _montarCasa(BuildContext context, WidgetRef ref, String dsValor, int indice) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final bool casaX = dsValor == JogoDaVelhaRegras.simboloX;
    final Color corSimbolo = casaX ? cores.corCoral : cores.corCeu;
    final String dsExibido = dsValor.isEmpty ? '' : (casaX ? '✕' : '○');

    return GestureDetector(
      onTap: () => _tocarCasa(ref, indice),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cores.buscarCorCelulaVazia(),
          borderRadius: BorderRadius.circular(16.0),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        ),
        child: Text(
          dsExibido,
          style: tema.textTheme.headlineMedium?.copyWith(
            fontSize: 52.0,
            color: corSimbolo,
            height: 1.0,
            shadows: cores.usaNeon && dsValor.isNotEmpty ? <Shadow>[Shadow(color: corSimbolo.withValues(alpha: 0.75), blurRadius: 14.0)] : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<JogoDaVelhaEstado>(
      jogoDaVelhaProvider,
      (JogoDaVelhaEstado? anterior, JogoDaVelhaEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final JogoDaVelhaEstado estado = ref.watch(jogoDaVelhaProvider);
    final String dsMensagem = estado.modo == ModoJogoDaVelha.doisJogadores
        ? 'Vez de ${estado.dsTurnoAtual == JogoDaVelhaRegras.simboloX ? '✕' : '○'}'
        : 'Você é o ✕. Sua vez!';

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
                  dsTitulo: 'Jogo da Velha',
                  acaoDireita: PilulaInfo(
                    dsTexto: '${estado.qtVitoria} V · ${estado.qtDerrota} D · ${estado.qtEmpate} E',
                  ),
                ),
                SeletorOpcao<ModoJogoDaVelha>(
                  onSelecionar: (ModoJogoDaVelha modo) => _trocarModo(ref, modo),
                  listaOpcao: _listaModo,
                  valorSelecionado: estado.modo,
                  rolavel: false,
                ),
                const SizedBox(
                  height: 14.0,
                ),
                CartaoTabuleiro(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: estado.listaCasa.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8.0,
                        crossAxisSpacing: 8.0,
                      ),
                      itemBuilder: (BuildContext context, int indice) => _montarCasa(context, ref, estado.listaCasa[indice], indice),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 14.0,
                ),
                Text(
                  dsMensagem,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 14.0,
                ),
                BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Nova partida', icone: Icons.refresh_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
