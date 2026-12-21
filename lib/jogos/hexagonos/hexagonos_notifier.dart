import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_estado.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';

class HexagonosNotifier extends Notifier<HexagonosEstado> {
  static const String _dsMensagemSelecionar = 'Arraste ou toque em uma peça abaixo';
  static const String _dsMensagemEncaixar = 'Toque ou arraste no tabuleiro para encaixar';
  static const Duration _tempoDestaqueLimpeza = Duration(
    milliseconds: 280,
  );

  static const Duration _tempoSaidaLimpeza = Duration(
    milliseconds: 240,
  );

  int _nrPartida = 0;

  HexagonosEstado _criarPartida() {
    _nrPartida++;

    final RecordeHexagonos recorde = ref.read(recordeRepositorioProvider).lerRecordeHexagonos();

    return HexagonosEstado(
      listaCelula: HexagonosRegras.criarTabuleiroVazio(),
      listaPeca: HexagonosRegras.sortearBandeja(),
      listaIndiceLimpando: const <int>{},
      indiceSelecionado: null,
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      dsMensagem: _dsMensagemSelecionar,
      animandoSaida: false,
      fimDeJogo: false,
      novoRecorde: false,
    );
  }

  HexagonosEstado? _restaurarPartidaSalva() {
    final PartidaHexagonos? partida = ref.read(partidaRepositorioProvider).lerPartidaHexagonos();

    if (partida == null) {
      return null;
    }

    if (!HexagonosRegras.verificarPartidaValida(partida.listaCelula, partida.listaPeca, partida.vlPontuacao)) {
      return null;
    }

    final RecordeHexagonos recorde = ref.read(recordeRepositorioProvider).lerRecordeHexagonos();
    final int vlRecorde = partida.vlPontuacao > recorde.vlPontuacao ? partida.vlPontuacao : recorde.vlPontuacao;

    return HexagonosEstado(
      listaCelula: partida.listaCelula,
      listaPeca: partida.listaPeca,
      listaIndiceLimpando: const <int>{},
      indiceSelecionado: null,
      vlPontuacao: partida.vlPontuacao,
      vlRecorde: vlRecorde,
      dsMensagem: _dsMensagemSelecionar,
      animandoSaida: false,
      fimDeJogo: false,
      novoRecorde: partida.novoRecorde,
    );
  }

  Future<void> _salvarPartida({
    required bool fimDeJogo,
    required List<int> listaCelula,
    required List<PecaHexagono?> listaPeca,
    required int vlPontuacao,
    required bool novoRecorde,
  }) async {
    if (fimDeJogo) {
      await ref.read(partidaRepositorioProvider).apagarPartidaHexagonos();
      return;
    }

    await ref
        .read(partidaRepositorioProvider)
        .salvarPartidaHexagonos(
          PartidaHexagonos(
            listaCelula: listaCelula,
            listaPeca: listaPeca,
            vlPontuacao: vlPontuacao,
            novoRecorde: novoRecorde,
          ),
        );
  }

  String _montarMensagem(ResultadoEncaixeHexagonos resultado, bool fimDeJogo) {
    if (fimDeJogo) {
      return 'Sem espaço para as peças restantes';
    }

    if (resultado.qtLinhaLimpa >= 2) {
      return 'Combo x${resultado.qtLinhaLimpa}! +${resultado.vlPontuacaoGanha} pts';
    }

    if (resultado.qtLinhaLimpa == 1) {
      return 'Linha limpa! +${resultado.vlPontuacaoGanha} pts';
    }

    return 'Peça encaixada! +${resultado.vlPontuacaoGanha} pts';
  }

  void selecionarPeca(int indice) {
    if (state.fimDeJogo || state.listaIndiceLimpando.isNotEmpty) {
      return;
    }

    if (indice < 0 || indice >= state.listaPeca.length) {
      return;
    }

    if (state.listaPeca[indice] == null) {
      return;
    }

    if (state.indiceSelecionado == indice) {
      state = state.copyWith(
        limparSelecao: true,
        dsMensagem: _dsMensagemSelecionar,
      );

      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarToque();

    state = state.copyWith(
      indiceSelecionado: indice,
      dsMensagem: _dsMensagemEncaixar,
    );
  }

  Future<void> encaixarPeca(CoordenadaHexagono origem) async {
    final int? indiceSelecionado = state.indiceSelecionado;

    if (indiceSelecionado == null) {
      if (!state.fimDeJogo && state.listaIndiceLimpando.isEmpty) {
        state = state.copyWith(
          dsMensagem: _dsMensagemSelecionar,
        );
      }

      return;
    }

    await encaixarPecaPorIndice(
      indiceSelecionado,
      origem,
      ajustarOrigem: true,
    );
  }

  Future<void> encaixarPecaPorIndice(int indicePeca, CoordenadaHexagono origem, {bool ajustarOrigem = false}) async {
    if (state.fimDeJogo || state.listaIndiceLimpando.isNotEmpty) {
      return;
    }

    if (indicePeca < 0 || indicePeca >= state.listaPeca.length) {
      return;
    }

    final PecaHexagono? peca = state.listaPeca[indicePeca];

    if (peca == null) {
      return;
    }

    final CoordenadaHexagono? origemAjustada = ajustarOrigem
        ? HexagonosRegras.buscarMelhorOrigemEncaixe(state.listaCelula, peca, origem)
        : (HexagonosRegras.verificarPecaCabe(state.listaCelula, peca, origem) ? origem : null);

    if (origemAjustada == null) {
      ref.read(vibracaoProvider).vibrarLeve();
      ref.read(somServicoProvider).tocarErro();

      state = state.copyWith(
        dsMensagem: 'Essa peça não cabe nessa posição',
      );

      return;
    }

    final ResultadoEncaixeHexagonos resultado = HexagonosRegras.encaixarPeca(state.listaCelula, peca, origemAjustada);
    List<PecaHexagono?> listaPecaNova = List<PecaHexagono?>.from(state.listaPeca);
    listaPecaNova[indicePeca] = null;

    if (HexagonosRegras.verificarBandejaVazia(listaPecaNova)) {
      listaPecaNova = HexagonosRegras.sortearBandeja();
    }

    final int vlPontuacao = state.vlPontuacao + resultado.vlPontuacaoGanha;
    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;
    final bool fimDeJogo = HexagonosRegras.verificarFimDeJogo(resultado.listaCelula, listaPecaNova);
    final bool novoRecorde = state.novoRecorde || bateuRecorde;

    ref.read(vibracaoProvider).vibrarLeve();

    if (resultado.qtLinhaLimpa > 0) {
      ref.read(somServicoProvider).tocarAcerto();

      final int nrPartidaAtual = _nrPartida;
      final String dsMensagemLimpeza = _montarMensagem(resultado, false);

      state = state.copyWith(
        listaCelula: resultado.listaCelulaComPeca,
        listaPeca: listaPecaNova,
        listaIndiceLimpando: resultado.listaIndiceLimpo,
        limparSelecao: true,
        vlPontuacao: vlPontuacao,
        vlRecorde: vlRecorde,
        dsMensagem: dsMensagemLimpeza,
        animandoSaida: false,
        novoRecorde: novoRecorde,
      );

      await _salvarPartida(
        fimDeJogo: fimDeJogo,
        listaCelula: resultado.listaCelula,
        listaPeca: listaPecaNova,
        vlPontuacao: vlPontuacao,
        novoRecorde: novoRecorde,
      );

      await Future<void>.delayed(_tempoDestaqueLimpeza);

      if (!ref.mounted || _nrPartida != nrPartidaAtual) {
        return;
      }

      state = state.copyWith(
        animandoSaida: true,
      );

      await Future<void>.delayed(_tempoSaidaLimpeza);

      if (!ref.mounted || _nrPartida != nrPartidaAtual) {
        return;
      }

      state = state.copyWith(
        listaCelula: resultado.listaCelula,
        listaIndiceLimpando: const <int>{},
        animandoSaida: false,
        dsMensagem: fimDeJogo ? _montarMensagem(resultado, true) : dsMensagemLimpeza,
        fimDeJogo: fimDeJogo,
      );
    } else {
      if (!fimDeJogo) {
        ref.read(somServicoProvider).tocarToque();
      }

      final String dsMensagem = _montarMensagem(resultado, fimDeJogo);

      state = state.copyWith(
        listaCelula: resultado.listaCelula,
        listaPeca: listaPecaNova,
        limparSelecao: true,
        vlPontuacao: vlPontuacao,
        vlRecorde: vlRecorde,
        dsMensagem: dsMensagem,
        fimDeJogo: fimDeJogo,
        novoRecorde: novoRecorde,
      );

      await _salvarPartida(
        fimDeJogo: fimDeJogo,
        listaCelula: resultado.listaCelula,
        listaPeca: listaPecaNova,
        vlPontuacao: vlPontuacao,
        novoRecorde: novoRecorde,
      );
    }

    if (bateuRecorde || fimDeJogo) {
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeHexagonos(
            RecordeHexagonos(
              vlPontuacao: vlPontuacao,
            ),
          );
    }

    if (!fimDeJogo) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarDerrota();
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void reiniciarPartida() {
    ref.read(partidaRepositorioProvider).apagarPartidaHexagonos();
    state = _criarPartida();
  }

  @override
  HexagonosEstado build() {
    final HexagonosEstado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    return _criarPartida();
  }
}

final NotifierProvider<HexagonosNotifier, HexagonosEstado> hexagonosProvider = NotifierProvider.autoDispose<HexagonosNotifier, HexagonosEstado>(
  HexagonosNotifier.new,
);
