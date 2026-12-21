import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_estado.dart';

class PulaDegrausNotifier extends Notifier<PulaDegrausEstado> {
  static const String _dsMensagemJogando = 'Arraste para os lados e suba sem cair';
  static const String _dsMensagemPausado = 'Jogo pausado';

  PulaDegrausEstado _criarPartida() {
    final RecordePulaDegraus recorde = ref.read(recordeRepositorioProvider).lerRecordePulaDegraus();

    return PulaDegrausEstado(
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      pausado: false,
      fimDeJogo: false,
      novoRecorde: false,
      dsMensagem: _dsMensagemJogando,
    );
  }

  void alternarPausa() {
    if (state.fimDeJogo) {
      return;
    }

    final bool pausadoNovo = !state.pausado;

    state = state.copyWith(
      pausado: pausadoNovo,
      dsMensagem: pausadoNovo ? _dsMensagemPausado : _dsMensagemJogando,
    );
  }

  void pausarPartida() {
    if (state.fimDeJogo || state.pausado) {
      return;
    }

    state = state.copyWith(
      pausado: true,
      dsMensagem: _dsMensagemPausado,
    );
  }

  void reiniciarPartida() {
    state = _criarPartida();
  }

  void registrarPuloNormal() {
    if (state.fimDeJogo || state.pausado) {
      return;
    }

    ref.read(somServicoProvider).tocarToque();
  }

  void registrarPuloMola() {
    if (state.fimDeJogo || state.pausado) {
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarAcerto();
  }

  void registrarQuebraDegrau() {
    if (state.fimDeJogo || state.pausado) {
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarErro();
  }

  Future<void> registrarPontuacao(int vlPontuacao) async {
    if (state.fimDeJogo || vlPontuacao <= state.vlPontuacao) {
      return;
    }

    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;

    state = state.copyWith(
      vlPontuacao: vlPontuacao,
      vlRecorde: vlRecorde,
      novoRecorde: state.novoRecorde || bateuRecorde,
    );

    if (!bateuRecorde) {
      return;
    }

    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordePulaDegraus(
          RecordePulaDegraus(
            vlPontuacao: vlPontuacao,
          ),
        );
  }

  Future<void> registrarFimDeJogo(int vlPontuacao) async {
    if (state.fimDeJogo) {
      return;
    }

    final int vlPontuacaoFinal = vlPontuacao > state.vlPontuacao ? vlPontuacao : state.vlPontuacao;
    final bool bateuRecorde = vlPontuacaoFinal > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacaoFinal : state.vlRecorde;

    state = state.copyWith(
      vlPontuacao: vlPontuacaoFinal,
      vlRecorde: vlRecorde,
      pausado: false,
      fimDeJogo: true,
      novoRecorde: state.novoRecorde || bateuRecorde,
      dsMensagem: 'Fim de jogo!',
    );

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarDerrota();

    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordePulaDegraus(
          RecordePulaDegraus(
            vlPontuacao: vlPontuacaoFinal,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  @override
  PulaDegrausEstado build() {
    return _criarPartida();
  }
}

final NotifierProvider<PulaDegrausNotifier, PulaDegrausEstado> pulaDegrausProvider = NotifierProvider.autoDispose<PulaDegrausNotifier, PulaDegrausEstado>(
  PulaDegrausNotifier.new,
);
