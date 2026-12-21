import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/memoria/memoria_estado.dart';
import 'package:zona_off/jogos/memoria/memoria_regras.dart';

class MemoriaNotifier extends Notifier<MemoriaEstado> {
  Timer? _temporizador;

  void _cancelarTemporizador() {
    _temporizador?.cancel();
    _temporizador = null;
  }

  MemoriaEstado _criarPartida() {
    final RecordeMemoria? recorde = ref.read(recordeRepositorioProvider).lerRecordeMemoria();

    return MemoriaEstado(
      listaCarta: MemoriaRegras.criarBaralho(),
      listaIndiceAberta: const <int>[],
      qtJogada: 0,
      qtJogadaRecorde: recorde?.qtJogadaMinima,
      bloqueado: false,
      concluido: false,
      novoRecorde: false,
    );
  }

  void reiniciarPartida() {
    _cancelarTemporizador();
    state = _criarPartida();
  }

  void _desvirarPar(int indiceUm, int indiceDois) {
    _temporizador = null;
    final List<CartaMemoria> listaAtualizada = List<CartaMemoria>.from(state.listaCarta);

    listaAtualizada[indiceUm] = listaAtualizada[indiceUm].copyWith(aberta: false);
    listaAtualizada[indiceDois] = listaAtualizada[indiceDois].copyWith(aberta: false);

    state = state.copyWith(listaCarta: listaAtualizada, listaIndiceAberta: const <int>[], bloqueado: false);
  }

  Future<void> virarCarta(int indice) async {
    if (!MemoriaRegras.verificarPodeVirar(state.listaCarta, indice, state.bloqueado)) {
      return;
    }

    final List<CartaMemoria> listaAtualizada = List<CartaMemoria>.from(state.listaCarta);
    listaAtualizada[indice] = listaAtualizada[indice].copyWith(aberta: true);

    final List<int> listaAberta = <int>[...state.listaIndiceAberta, indice];
    ref.read(vibracaoProvider).vibrarLeve();

    if (listaAberta.length < 2) {
      ref.read(somServicoProvider).tocarToque();
      state = state.copyWith(listaCarta: listaAtualizada, listaIndiceAberta: listaAberta);
      return;
    }

    final int indiceUm = listaAberta[0];
    final int indiceDois = listaAberta[1];
    final int qtJogada = state.qtJogada + 1;

    if (!MemoriaRegras.verificarParIgual(listaAtualizada, indiceUm, indiceDois)) {
      ref.read(somServicoProvider).tocarErro();
      state = state.copyWith(listaCarta: listaAtualizada, listaIndiceAberta: const <int>[], qtJogada: qtJogada, bloqueado: true);

      _cancelarTemporizador();
      _temporizador = Timer(const Duration(milliseconds: 700), () {
        _desvirarPar(indiceUm, indiceDois);
      });

      return;
    }

    listaAtualizada[indiceUm] = listaAtualizada[indiceUm].copyWith(combinada: true);
    listaAtualizada[indiceDois] = listaAtualizada[indiceDois].copyWith(combinada: true);

    final bool concluido = MemoriaRegras.verificarConcluido(listaAtualizada);
    final int? recordeAnterior = state.qtJogadaRecorde;
    final bool melhorou = concluido && (recordeAnterior == null || qtJogada < recordeAnterior);

    state = state.copyWith(
      listaCarta: listaAtualizada,
      listaIndiceAberta: const <int>[],
      qtJogada: qtJogada,
      qtJogadaRecorde: melhorou ? qtJogada : recordeAnterior,
      concluido: concluido,
      novoRecorde: melhorou,
    );

    if (!concluido) {
      ref.read(somServicoProvider).tocarAcerto();
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();

    if (melhorou) {
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeMemoria(
            RecordeMemoria(
              qtJogadaMinima: qtJogada,
            ),
          );
    }

    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  @override
  MemoriaEstado build() {
    ref.onDispose(() {
      _cancelarTemporizador();
    });
    return _criarPartida();
  }
}

final NotifierProvider<MemoriaNotifier, MemoriaEstado> memoriaProvider = NotifierProvider.autoDispose<MemoriaNotifier, MemoriaEstado>(MemoriaNotifier.new);
