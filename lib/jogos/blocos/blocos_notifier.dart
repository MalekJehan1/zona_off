import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/blocos/blocos_estado.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

class BlocosNotifier extends Notifier<BlocosEstado> {
  static const String _dsMensagemSelecionar = 'Selecione uma peça abaixo';
  static const String _dsMensagemEncaixar = 'Toque ou arraste no tabuleiro para encaixar';

  BlocosEstado _criarPartida() {
    final RecordeBlocos recorde = ref.read(recordeRepositorioProvider).lerRecordeBlocos();

    return BlocosEstado(
      listaCelula: BlocosRegras.criarTabuleiroVazio(),
      listaPeca: BlocosRegras.sortearBandeja(),
      indiceSelecionado: null,
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      dsMensagem: _dsMensagemSelecionar,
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
    if (state.fimDeJogo) {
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
    if (state.fimDeJogo) {
      return;
    }

    final int? indiceSelecionado = state.indiceSelecionado;

    if (indiceSelecionado == null) {
      state = state.copyWith(dsMensagem: _dsMensagemSelecionar);
      return;
    }

    final PecaBloco? peca = state.listaPeca[indiceSelecionado];

    if (peca == null) {
      return;
    }

    final PosicaoBloco? origemAjustada = BlocosRegras.buscarMelhorOrigemEncaixe(state.listaCelula, peca, origem.nrLinha, origem.nrColuna);

    if (origemAjustada == null) {
      ref.read(vibracaoProvider).vibrarLeve();
      state = state.copyWith(dsMensagem: 'Essa peça não cabe nessa posição');
      return;
    }

    final ResultadoEncaixeBlocos resultado = BlocosRegras.encaixarPeca(state.listaCelula, peca, origemAjustada.nrLinha, origemAjustada.nrColuna);
    List<PecaBloco?> listaPecaNova = List<PecaBloco?>.from(state.listaPeca);
    listaPecaNova[indiceSelecionado] = null;

    if (BlocosRegras.verificarBandejaVazia(listaPecaNova)) {
      listaPecaNova = BlocosRegras.sortearBandeja();
    }

    final int vlPontuacao = state.vlPontuacao + resultado.vlPontuacaoGanha;
    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;
    final bool fimDeJogo = BlocosRegras.verificarFimDeJogo(resultado.listaCelula, listaPecaNova);
    final String dsMensagem = _montarMensagem(resultado, fimDeJogo);

    ref.read(vibracaoProvider).vibrarLeve();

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

    if (bateuRecorde || fimDeJogo) {
      await ref.read(recordeRepositorioProvider).salvarRecordeBlocos(RecordeBlocos(vlPontuacao: vlPontuacao));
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
