import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/sudoku/sudoku_estado.dart';
import 'package:zona_off/jogos/sudoku/sudoku_gerador.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

class SudokuNotifier extends Notifier<SudokuEstado> {
  int _nrGeracao = 0;

  Future<void> _gerarPartida(DificuldadeSudoku dificuldade) async {
    _nrGeracao++;
    final int nrSolicitacao = _nrGeracao;
    final RecordeSudoku recorde = ref.read(recordeRepositorioProvider).lerRecordeSudoku();

    state = SudokuEstado(
      dificuldade: dificuldade,
      listaDada: List<int>.filled(SudokuRegras.qtTotalCasa, 0),
      listaAtual: List<int>.filled(SudokuRegras.qtTotalCasa, 0),
      listaConflito: const <int>{},
      indiceSelecionado: null,
      gerando: true,
      resolvido: false,
      recorde: recorde,
    );

    final SudokuPartidaGerada partida = await Isolate.run(() {
      return SudokuGerador.gerarPartida(dificuldade);
    });

    if (!ref.mounted || nrSolicitacao != _nrGeracao) {
      return;
    }

    state = state.copyWith(
      listaDada: partida.listaDada,
      listaAtual: List<int>.from(partida.listaDada),
      listaConflito: const <int>{},
      limparSelecao: true,
      gerando: false,
      resolvido: false,
    );
  }

  SudokuEstado? _restaurarPartidaSalva(RecordeSudoku recorde) {
    final PartidaSudoku? partida = ref.read(partidaRepositorioProvider).lerPartidaSudoku();

    if (partida == null) {
      return null;
    }

    for (int indice = 0; indice < SudokuRegras.qtTotalCasa; indice++) {
      final int vlDada = partida.listaDada[indice];

      if (vlDada != 0 && partida.listaAtual[indice] != vlDada) {
        return null;
      }
    }

    if (SudokuRegras.verificarResolvido(partida.listaAtual)) {
      return null;
    }

    return SudokuEstado(
      dificuldade: partida.dificuldade,
      listaDada: partida.listaDada,
      listaAtual: partida.listaAtual,
      listaConflito: SudokuRegras.listarIndicesConflito(partida.listaAtual),
      indiceSelecionado: null,
      gerando: false,
      resolvido: false,
      recorde: recorde,
    );
  }

  void trocarDificuldade(DificuldadeSudoku dificuldade) {
    if (dificuldade == state.dificuldade && state.gerando) {
      return;
    }

    ref.read(partidaRepositorioProvider).apagarPartidaSudoku();
    _gerarPartida(dificuldade);
  }

  void reiniciarPartida() {
    ref.read(partidaRepositorioProvider).apagarPartidaSudoku();
    _gerarPartida(state.dificuldade);
  }

  void selecionarCasa(int indice) {
    if (state.gerando || state.resolvido) {
      return;
    }

    if (indice < 0 || indice >= SudokuRegras.qtTotalCasa) {
      return;
    }

    state = state.copyWith(indiceSelecionado: indice);
  }

  Future<void> preencherNumero(int nrDigito) async {
    final int? indice = state.indiceSelecionado;

    if (state.gerando || state.resolvido || indice == null) {
      return;
    }

    if (state.listaDada[indice] != 0) {
      return;
    }

    final List<int> listaNova = List<int>.from(state.listaAtual);
    listaNova[indice] = nrDigito;

    final Set<int> listaConflito = SudokuRegras.listarIndicesConflito(listaNova);
    final bool resolvido = SudokuRegras.verificarResolvido(listaNova);

    ref.read(vibracaoProvider).vibrarLeve();

    if (!resolvido) {
      final bool gerouConflito = nrDigito != 0 && listaConflito.contains(indice);

      if (gerouConflito) {
        ref.read(somServicoProvider).tocarErro();
      } else {
        ref.read(somServicoProvider).tocarToque();
      }

      state = state.copyWith(
        listaAtual: listaNova,
        listaConflito: listaConflito,
      );

      await ref
          .read(partidaRepositorioProvider)
          .salvarPartidaSudoku(
            PartidaSudoku(
              dificuldade: state.dificuldade,
              listaDada: state.listaDada,
              listaAtual: listaNova,
            ),
          );

      return;
    }

    final RecordeSudoku recordeAtual = state.recorde;
    final RecordeSudoku recordeNovo = _incrementarRecorde(recordeAtual, state.dificuldade);

    state = state.copyWith(
      listaAtual: listaNova,
      listaConflito: const <int>{},
      resolvido: true,
      recorde: recordeNovo,
    );

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();
    await ref.read(partidaRepositorioProvider).apagarPartidaSudoku();
    await ref.read(recordeRepositorioProvider).salvarRecordeSudoku(recordeNovo);
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  RecordeSudoku _incrementarRecorde(RecordeSudoku atual, DificuldadeSudoku dificuldade) {
    switch (dificuldade) {
      case DificuldadeSudoku.facil:
        return RecordeSudoku(
          qtResolvidoFacil: atual.qtResolvidoFacil + 1,
          qtResolvidoMedio: atual.qtResolvidoMedio,
          qtResolvidoDificil: atual.qtResolvidoDificil,
        );
      case DificuldadeSudoku.medio:
        return RecordeSudoku(
          qtResolvidoFacil: atual.qtResolvidoFacil,
          qtResolvidoMedio: atual.qtResolvidoMedio + 1,
          qtResolvidoDificil: atual.qtResolvidoDificil,
        );
      case DificuldadeSudoku.dificil:
        return RecordeSudoku(
          qtResolvidoFacil: atual.qtResolvidoFacil,
          qtResolvidoMedio: atual.qtResolvidoMedio,
          qtResolvidoDificil: atual.qtResolvidoDificil + 1,
        );
    }
  }

  @override
  SudokuEstado build() {
    final RecordeSudoku recorde = ref.read(recordeRepositorioProvider).lerRecordeSudoku();
    final SudokuEstado? restaurada = _restaurarPartidaSalva(recorde);

    if (restaurada != null) {
      return restaurada;
    }

    Future<void>.microtask(() {
      if (ref.mounted) {
        _gerarPartida(DificuldadeSudoku.facil);
      }
    });

    return SudokuEstado(
      dificuldade: DificuldadeSudoku.facil,
      listaDada: List<int>.filled(SudokuRegras.qtTotalCasa, 0),
      listaAtual: List<int>.filled(SudokuRegras.qtTotalCasa, 0),
      listaConflito: const <int>{},
      indiceSelecionado: null,
      gerando: true,
      resolvido: false,
      recorde: recorde,
    );
  }
}

final NotifierProvider<SudokuNotifier, SudokuEstado> sudokuProvider = NotifierProvider.autoDispose<SudokuNotifier, SudokuEstado>(SudokuNotifier.new);
