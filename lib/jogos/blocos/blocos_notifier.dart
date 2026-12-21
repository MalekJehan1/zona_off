import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/blocos/blocos_estado.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

class BlocosNotifier extends Notifier<BlocosEstado> {
  static const String _dsMensagemSelecionar = 'Arraste ou toque em uma peça abaixo';
  static const String _dsMensagemEncaixar = 'Toque ou arraste no tabuleiro para encaixar';
  static const Duration _tempoDestaqueLimpeza = Duration(milliseconds: 280);
  static const Duration _tempoSaidaLimpeza = Duration(milliseconds: 240);

  int _nrPartida = 0;

  BlocosEstado _criarPartida() {
    _nrPartida++;

    final RecordeBlocos recorde = ref.read(recordeRepositorioProvider).lerRecordeBlocos();

    return BlocosEstado(
      listaCelula: BlocosRegras.criarTabuleiroVazio(),
      listaPeca: BlocosRegras.sortearBandeja(),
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

  String _montarMensagem(ResultadoEncaixeBlocos resultado, bool fimDeJogo) {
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
      state = state.copyWith(limparSelecao: true, dsMensagem: _dsMensagemSelecionar);
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    state = state.copyWith(indiceSelecionado: indice, dsMensagem: _dsMensagemEncaixar);
  }

  Future<void> encaixarPeca(PosicaoBloco origem) async {
    final int? indiceSelecionado = state.indiceSelecionado;

    if (indiceSelecionado == null) {
      if (!state.fimDeJogo && state.listaIndiceLimpando.isEmpty) {
        state = state.copyWith(dsMensagem: _dsMensagemSelecionar);
      }

      return;
    }

    await encaixarPecaPorIndice(indiceSelecionado, origem, ajustarOrigem: true);
  }

  Future<void> encaixarPecaPorIndice(int indicePeca, PosicaoBloco origem, {bool ajustarOrigem = false}) async {
    if (state.fimDeJogo || state.listaIndiceLimpando.isNotEmpty) {
      return;
    }

    if (indicePeca < 0 || indicePeca >= state.listaPeca.length) {
      return;
    }

    final PecaBloco? peca = state.listaPeca[indicePeca];

    if (peca == null) {
      return;
    }

    final PosicaoBloco? origemAjustada = ajustarOrigem
        ? BlocosRegras.buscarMelhorOrigemEncaixe(state.listaCelula, peca, origem.nrLinha, origem.nrColuna)
        : (BlocosRegras.verificarPecaCabe(state.listaCelula, peca, origem.nrLinha, origem.nrColuna) ? origem : null);

    if (origemAjustada == null) {
      ref.read(vibracaoProvider).vibrarLeve();
      state = state.copyWith(dsMensagem: 'Essa peça não cabe nessa posição');
      return;
    }

    final ResultadoEncaixeBlocos resultado = BlocosRegras.encaixarPeca(state.listaCelula, peca, origemAjustada.nrLinha, origemAjustada.nrColuna);
    List<PecaBloco?> listaPecaNova = List<PecaBloco?>.from(state.listaPeca);
    listaPecaNova[indicePeca] = null;

    if (BlocosRegras.verificarBandejaVazia(listaPecaNova)) {
      listaPecaNova = BlocosRegras.sortearBandeja();
    }

    final int vlPontuacao = state.vlPontuacao + resultado.vlPontuacaoGanha;
    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;
    final bool fimDeJogo = BlocosRegras.verificarFimDeJogo(resultado.listaCelula, listaPecaNova);

    ref.read(vibracaoProvider).vibrarLeve();

    if (resultado.qtLinhaLimpa > 0) {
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
        novoRecorde: state.novoRecorde || bateuRecorde,
      );

      await Future<void>.delayed(_tempoDestaqueLimpeza);

      if (!ref.mounted || _nrPartida != nrPartidaAtual) {
        return;
      }

      state = state.copyWith(animandoSaida: true);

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
      final String dsMensagem = _montarMensagem(resultado, fimDeJogo);

      state = state.copyWith(
        listaCelula: resultado.listaCelula,
        listaPeca: listaPecaNova,
        limparSelecao: true,
        vlPontuacao: vlPontuacao,
        vlRecorde: vlRecorde,
        dsMensagem: dsMensagem,
        fimDeJogo: fimDeJogo,
        novoRecorde: state.novoRecorde || bateuRecorde,
      );
    }

    if (bateuRecorde || fimDeJogo) {
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeBlocos(
            RecordeBlocos(
              vlPontuacao: vlPontuacao,
            ),
          );
    }

    if (!fimDeJogo) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void reiniciarPartida() {
    state = _criarPartida();
  }

  @override
  BlocosEstado build() {
    return _criarPartida();
  }
}

final NotifierProvider<BlocosNotifier, BlocosEstado> blocosProvider = NotifierProvider.autoDispose<BlocosNotifier, BlocosEstado>(BlocosNotifier.new);
