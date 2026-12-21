import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_estado.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_regras.dart';

class Jogo2048Notifier extends Notifier<Jogo2048Estado> {
  Jogo2048Estado _criarPartida() {
    final Recorde2048 recorde = ref.read(recordeRepositorioProvider).lerRecorde2048();
    final List<int> listaPeca = Jogo2048Regras.criarTabuleiroInicial();

    return Jogo2048Estado(
      listaPeca: listaPeca,
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      vlMaiorPeca: Jogo2048Regras.buscarMaiorPeca(listaPeca),
      venceu: false,
      continuandoAposVitoria: false,
      fimDeJogo: false,
      dialogoVitoriaPendente: false,
    );
  }

  void reiniciarPartida() {
    state = _criarPartida();
  }

  void continuarPartida() {
    state = state.copyWith(continuandoAposVitoria: true, dialogoVitoriaPendente: false);
  }

  Future<void> deslizar(Direcao2048 direcao) async {
    if (state.fimDeJogo || state.dialogoVitoriaPendente) {
      return;
    }

    final ResultadoMovimento2048 resultado = Jogo2048Regras.deslizarTabuleiro(state.listaPeca, direcao);

    if (!resultado.alterou) {
      return;
    }

    final List<int> listaComNova = Jogo2048Regras.adicionarPecaAleatoria(resultado.listaPeca);
    final int vlPontuacao = state.vlPontuacao + resultado.vlPontosGanhos;
    final int vlMaiorPeca = Jogo2048Regras.buscarMaiorPeca(listaComNova);
    final int vlRecorde = vlPontuacao > state.vlRecorde ? vlPontuacao : state.vlRecorde;
    final bool venceuAgora = !state.venceu && !state.continuandoAposVitoria && Jogo2048Regras.verificarVitoria(listaComNova);
    final bool fimDeJogo = Jogo2048Regras.verificarFimDeJogo(listaComNova);

    ref.read(vibracaoProvider).vibrarLeve();

    state = state.copyWith(
      listaPeca: listaComNova,
      vlPontuacao: vlPontuacao,
      vlRecorde: vlRecorde,
      vlMaiorPeca: vlMaiorPeca,
      venceu: state.venceu || venceuAgora,
      fimDeJogo: fimDeJogo,
      dialogoVitoriaPendente: venceuAgora,
    );

    if (venceuAgora || fimDeJogo) {
      ref.read(vibracaoProvider).vibrarSucesso();
    }

    await ref
        .read(recordeRepositorioProvider)
        .salvarRecorde2048(
          Recorde2048(
            vlPontuacao: vlPontuacao,
            vlMaiorPeca: vlMaiorPeca,
          ),
        );

    if (venceuAgora || fimDeJogo) {
      await ref.read(hubProvider.notifier).registrarPartidaJogada();
    }
  }

  @override
  Jogo2048Estado build() {
    return _criarPartida();
  }
}

final NotifierProvider<Jogo2048Notifier, Jogo2048Estado> jogo2048Provider = NotifierProvider.autoDispose<Jogo2048Notifier, Jogo2048Estado>(
  Jogo2048Notifier.new,
);
