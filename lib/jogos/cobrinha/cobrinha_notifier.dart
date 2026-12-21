import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_estado.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

class CobrinhaNotifier extends Notifier<CobrinhaEstado> {
  CobrinhaEstado _criarPartida({bool iniciarEmExecucao = false}) {
    final RecordeCobrinha recorde = ref.read(recordeRepositorioProvider).lerRecordeCobrinha();
    final List<PosicaoCobrinha> listaCorpo = CobrinhaRegras.criarCorpoInicial();
    final PosicaoCobrinha? posicaoComida = CobrinhaRegras.sortearPosicaoComida(listaCorpo);

    return CobrinhaEstado(
      listaCorpo: listaCorpo,
      direcaoAtual: DirecaoCobrinha.direita,
      listaFilaDirecao: const <DirecaoCobrinha>[],
      posicaoComida: posicaoComida,
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      qtComida: 0,
      emExecucao: iniciarEmExecucao,
      pausada: false,
      fimDeJogo: false,
      venceu: false,
      novoRecorde: false,
    );
  }

  void iniciarPartida() {
    if (state.fimDeJogo || state.venceu) {
      state = _criarPartida(iniciarEmExecucao: true);
      return;
    }

    if (state.emExecucao && !state.pausada) {
      return;
    }

    state = state.copyWith(emExecucao: true, pausada: false);
  }

  void alternarPausa() {
    if (!state.emExecucao || state.fimDeJogo || state.venceu) {
      return;
    }

    state = state.copyWith(pausada: !state.pausada);
  }

  void pausarPartida() {
    if (!state.emExecucao || state.pausada || state.fimDeJogo || state.venceu) {
      return;
    }

    state = state.copyWith(pausada: true);
  }

  void reiniciarPartida() {
    state = _criarPartida(iniciarEmExecucao: true);
  }

  void mudarDirecao(DirecaoCobrinha novaDirecao) {
    if (state.fimDeJogo || state.venceu) {
      return;
    }

    if (!state.emExecucao || state.pausada) {
      final List<DirecaoCobrinha> listaFilaNova = CobrinhaRegras.enfileirarDirecao(state.direcaoAtual, state.listaFilaDirecao, novaDirecao);

      state = state.copyWith(listaFilaDirecao: listaFilaNova, emExecucao: true, pausada: false);
      return;
    }

    final List<DirecaoCobrinha> listaFilaNova = CobrinhaRegras.enfileirarDirecao(state.direcaoAtual, state.listaFilaDirecao, novaDirecao);

    if (identical(listaFilaNova, state.listaFilaDirecao)) {
      return;
    }

    state = state.copyWith(listaFilaDirecao: listaFilaNova);
  }

  Future<void> avancarPasso() async {
    if (!state.emExecucao || state.pausada || state.fimDeJogo || state.venceu) {
      return;
    }

    final ResultadoPassoCobrinha resultado = CobrinhaRegras.avancarPasso(state.listaCorpo, state.direcaoAtual, state.listaFilaDirecao, state.posicaoComida);

    if (resultado.colidiu) {
      state = state.copyWith(
        direcaoAtual: resultado.direcaoAtual,
        listaFilaDirecao: resultado.listaFilaDirecao,
        emExecucao: false,
        pausada: false,
        fimDeJogo: true,
      );

      ref.read(vibracaoProvider).vibrarSucesso();
      ref.read(somServicoProvider).tocarDerrota();
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeCobrinha(
            RecordeCobrinha(
              vlPontuacao: state.vlPontuacao,
            ),
          );
      await ref.read(hubProvider.notifier).registrarPartidaJogada();
      return;
    }

    final int vlPontuacao = state.vlPontuacao + resultado.vlPontuacaoGanha;
    final int qtComida = resultado.comeuComida ? state.qtComida + 1 : state.qtComida;
    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;

    if (resultado.comeuComida) {
      ref.read(vibracaoProvider).vibrarLeve();

      if (!resultado.venceu) {
        ref.read(somServicoProvider).tocarAcerto();
      }
    }

    state = state.copyWith(
      listaCorpo: resultado.listaCorpo,
      direcaoAtual: resultado.direcaoAtual,
      listaFilaDirecao: resultado.listaFilaDirecao,
      posicaoComida: resultado.posicaoComida,
      limparComida: resultado.venceu,
      vlPontuacao: vlPontuacao,
      vlRecorde: vlRecorde,
      qtComida: qtComida,
      emExecucao: !resultado.venceu,
      venceu: resultado.venceu,
      novoRecorde: state.novoRecorde || bateuRecorde,
    );

    if (bateuRecorde) {
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeCobrinha(
            RecordeCobrinha(
              vlPontuacao: vlPontuacao,
            ),
          );
    }

    if (!resultado.venceu) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  @override
  CobrinhaEstado build() {
    return _criarPartida();
  }
}

final NotifierProvider<CobrinhaNotifier, CobrinhaEstado> cobrinhaProvider = NotifierProvider.autoDispose<CobrinhaNotifier, CobrinhaEstado>(
  CobrinhaNotifier.new,
);
