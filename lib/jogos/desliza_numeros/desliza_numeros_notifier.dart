import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_estado.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_regras.dart';

class DeslizaNumerosNotifier extends Notifier<DeslizaNumerosEstado> {
  Timer? _temporizador;
  DateTime? _dtInicio;

  void _pararTemporizador() {
    _temporizador?.cancel();
    _temporizador = null;
  }

  void _iniciarTemporizador({int qtSegundoInicial = 0}) {
    if (_temporizador != null) {
      return;
    }

    _dtInicio = DateTime.now().subtract(
      Duration(
        seconds: qtSegundoInicial,
      ),
    );

    _temporizador = Timer.periodic(const Duration(milliseconds: 500), (Timer timer) {
      _atualizarTempo();
    });
  }

  void _atualizarTempo() {
    final DateTime? dtInicio = _dtInicio;

    if (dtInicio == null || state.resolvido) {
      return;
    }

    final int qtSegundo = DateTime.now().difference(dtInicio).inSeconds;

    if (qtSegundo != state.qtSegundo) {
      state = state.copyWith(qtSegundo: qtSegundo);
    }
  }

  DeslizaNumerosEstado _criarPartida(int qtLado) {
    final RecordeRepositorio repositorio = ref.read(recordeRepositorioProvider);

    return DeslizaNumerosEstado(
      qtLado: qtLado,
      listaPeca: DeslizaNumerosRegras.embaralharTabuleiro(qtLado),
      qtMovimento: 0,
      qtSegundo: 0,
      iniciado: false,
      resolvido: false,
      novoRecorde: false,
      recordeAtual: repositorio.lerRecordeDesliza(qtLado),
    );
  }

  DeslizaNumerosEstado? _restaurarPartidaSalva() {
    final PartidaDesliza? partida = ref.read(partidaRepositorioProvider).lerPartidaDesliza();

    if (partida == null) {
      return null;
    }

    if (DeslizaNumerosRegras.verificarResolvido(partida.listaPeca)) {
      return null;
    }

    final RecordeRepositorio repositorio = ref.read(recordeRepositorioProvider);

    return DeslizaNumerosEstado(
      qtLado: partida.qtLado,
      listaPeca: partida.listaPeca,
      qtMovimento: partida.qtMovimento,
      qtSegundo: partida.qtSegundo,
      iniciado: true,
      resolvido: false,
      novoRecorde: false,
      recordeAtual: repositorio.lerRecordeDesliza(partida.qtLado),
    );
  }

  void trocarTamanho(int qtLado) {
    if (qtLado < DeslizaNumerosRegras.qtLadoMinimo || qtLado > DeslizaNumerosRegras.qtLadoMaximo) {
      return;
    }

    _pararTemporizador();
    _dtInicio = null;
    ref.read(partidaRepositorioProvider).apagarPartidaDesliza();
    state = _criarPartida(qtLado);
  }

  void reiniciarPartida() {
    _pararTemporizador();
    _dtInicio = null;
    ref.read(partidaRepositorioProvider).apagarPartidaDesliza();
    state = _criarPartida(state.qtLado);
  }

  Future<void> deslizarPeca(int indiceToque) async {
    if (state.resolvido) {
      return;
    }

    if (!DeslizaNumerosRegras.verificarPodeDeslizar(state.listaPeca, indiceToque, state.qtLado)) {
      return;
    }

    if (_temporizador == null) {
      _iniciarTemporizador(
        qtSegundoInicial: state.qtSegundo,
      );
    }

    final List<int> listaNova = DeslizaNumerosRegras.deslizarFileira(state.listaPeca, indiceToque, state.qtLado);
    final int qtMovimento = state.qtMovimento + 1;
    final bool resolvido = DeslizaNumerosRegras.verificarResolvido(listaNova);

    ref.read(vibracaoProvider).vibrarLeve();

    if (!resolvido) {
      ref.read(somServicoProvider).tocarToque();

      state = state.copyWith(
        listaPeca: listaNova,
        qtMovimento: qtMovimento,
        iniciado: true,
      );

      await ref
          .read(partidaRepositorioProvider)
          .salvarPartidaDesliza(
            PartidaDesliza(
              qtLado: state.qtLado,
              listaPeca: listaNova,
              qtMovimento: qtMovimento,
              qtSegundo: state.qtSegundo,
            ),
          );

      return;
    }

    _pararTemporizador();

    final DateTime? dtInicio = _dtInicio;
    final int qtSegundoFinal = dtInicio == null ? state.qtSegundo : DateTime.now().difference(dtInicio).inSeconds;
    final RecordeDesliza? recordeAnterior = state.recordeAtual;
    final bool melhorou =
        recordeAnterior == null ||
        qtMovimento < recordeAnterior.qtMovimento ||
        (qtMovimento == recordeAnterior.qtMovimento && qtSegundoFinal < recordeAnterior.qtSegundo);

    final RecordeDesliza novoRecorde = RecordeDesliza(qtMovimento: qtMovimento, qtSegundo: qtSegundoFinal);

    state = state.copyWith(
      listaPeca: listaNova,
      qtMovimento: qtMovimento,
      qtSegundo: qtSegundoFinal,
      iniciado: true,
      resolvido: true,
      novoRecorde: melhorou,
      recordeAtual: melhorou ? novoRecorde : recordeAnterior,
    );

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();
    await ref.read(partidaRepositorioProvider).apagarPartidaDesliza();

    if (melhorou) {
      await ref.read(recordeRepositorioProvider).salvarRecordeDesliza(state.qtLado, novoRecorde);
    }

    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  @override
  DeslizaNumerosEstado build() {
    ref.onDispose(() {
      _pararTemporizador();
    });

    final DeslizaNumerosEstado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    return _criarPartida(4);
  }
}

final NotifierProvider<DeslizaNumerosNotifier, DeslizaNumerosEstado> deslizaNumerosProvider =
    NotifierProvider.autoDispose<DeslizaNumerosNotifier, DeslizaNumerosEstado>(DeslizaNumerosNotifier.new);
