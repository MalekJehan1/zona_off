import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_estado.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_regras.dart';

class JogoDaVelhaNotifier extends Notifier<JogoDaVelhaEstado> {
  JogoDaVelhaEstado _criarPartida(ModoJogoDaVelha modo) {
    final RecordeJogoDaVelha recorde = ref.read(recordeRepositorioProvider).lerRecordeJogoDaVelha();

    return JogoDaVelhaEstado(
      modo: modo,
      listaCasa: List<String>.filled(9, ''),
      dsTurnoAtual: JogoDaVelhaRegras.simboloX,
      dsResultado: null,
      qtVitoria: recorde.qtVitoria,
      qtDerrota: recorde.qtDerrota,
      qtEmpate: recorde.qtEmpate,
    );
  }

  void trocarModo(ModoJogoDaVelha modo) {
    state = _criarPartida(modo);
  }

  void reiniciarPartida() {
    state = _criarPartida(state.modo);
  }

  Future<void> jogarCasa(int indice) async {
    if (state.dsResultado != null) {
      return;
    }

    if (indice < 0 || indice >= state.listaCasa.length || state.listaCasa[indice].isNotEmpty) {
      return;
    }

    final List<String> listaAtualizada = List<String>.from(state.listaCasa);
    final String dsSimbolo = state.dsTurnoAtual;

    listaAtualizada[indice] = dsSimbolo;
    ref.read(vibracaoProvider).vibrarLeve();

    final String? dsFimJogador = JogoDaVelhaRegras.verificarVencedor(listaAtualizada);

    if (dsFimJogador != null) {
      await _finalizarPartida(listaAtualizada, dsFimJogador);
      return;
    }

    if (state.modo == ModoJogoDaVelha.doisJogadores) {
      final String dsProximo = dsSimbolo == JogoDaVelhaRegras.simboloX ? JogoDaVelhaRegras.simboloO : JogoDaVelhaRegras.simboloX;

      ref.read(somServicoProvider).tocarToque();
      state = state.copyWith(listaCasa: listaAtualizada, dsTurnoAtual: dsProximo);
      return;
    }

    final int indiceCpu = state.modo == ModoJogoDaVelha.cpuDificil
        ? JogoDaVelhaRegras.escolherJogadaMinimax(listaAtualizada)
        : JogoDaVelhaRegras.escolherJogadaNormal(listaAtualizada);

    if (indiceCpu >= 0) {
      listaAtualizada[indiceCpu] = JogoDaVelhaRegras.simboloO;
    }

    final String? dsFimCpu = JogoDaVelhaRegras.verificarVencedor(listaAtualizada);

    if (dsFimCpu != null) {
      await _finalizarPartida(listaAtualizada, dsFimCpu);
      return;
    }

    ref.read(somServicoProvider).tocarToque();
    state = state.copyWith(listaCasa: listaAtualizada, dsTurnoAtual: JogoDaVelhaRegras.simboloX);
  }

  Future<void> _finalizarPartida(List<String> listaCasa, String dsResultado) async {
    int qtVitoria = state.qtVitoria;
    int qtDerrota = state.qtDerrota;
    int qtEmpate = state.qtEmpate;
    final bool contraCpu = state.modo != ModoJogoDaVelha.doisJogadores;

    if (contraCpu) {
      if (dsResultado == JogoDaVelhaRegras.simboloX) {
        qtVitoria++;
      } else if (dsResultado == JogoDaVelhaRegras.simboloO) {
        qtDerrota++;
      } else {
        qtEmpate++;
      }
    }

    state = state.copyWith(listaCasa: listaCasa, dsResultado: dsResultado, qtVitoria: qtVitoria, qtDerrota: qtDerrota, qtEmpate: qtEmpate);

    ref.read(vibracaoProvider).vibrarSucesso();

    if (dsResultado == JogoDaVelhaRegras.simboloX) {
      ref.read(somServicoProvider).tocarVitoria();
    } else if (dsResultado == JogoDaVelhaRegras.simboloO) {
      if (contraCpu) {
        ref.read(somServicoProvider).tocarDerrota();
      } else {
        ref.read(somServicoProvider).tocarVitoria();
      }
    } else {
      ref.read(somServicoProvider).tocarToque();
    }

    if (contraCpu) {
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeJogoDaVelha(
            RecordeJogoDaVelha(
              qtVitoria: qtVitoria,
              qtDerrota: qtDerrota,
              qtEmpate: qtEmpate,
            ),
          );
    }

    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  @override
  JogoDaVelhaEstado build() {
    return _criarPartida(ModoJogoDaVelha.cpuNormal);
  }
}

final NotifierProvider<JogoDaVelhaNotifier, JogoDaVelhaEstado> jogoDaVelhaProvider = NotifierProvider.autoDispose<JogoDaVelhaNotifier, JogoDaVelhaEstado>(
  JogoDaVelhaNotifier.new,
);
