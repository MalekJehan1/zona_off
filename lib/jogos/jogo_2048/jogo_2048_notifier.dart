import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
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

  Jogo2048Estado? _restaurarPartidaSalva() {
    final Partida2048? partida = ref.read(partidaRepositorioProvider).lerPartida2048();

    if (partida == null) {
      return null;
    }

    if (Jogo2048Regras.verificarFimDeJogo(partida.listaPeca)) {
      return null;
    }

    final Recorde2048 recorde = ref.read(recordeRepositorioProvider).lerRecorde2048();
    final int vlRecorde = partida.vlPontuacao > recorde.vlPontuacao ? partida.vlPontuacao : recorde.vlPontuacao;

    return Jogo2048Estado(
      listaPeca: partida.listaPeca,
      vlPontuacao: partida.vlPontuacao,
      vlRecorde: vlRecorde,
      vlMaiorPeca: partida.vlMaiorPeca,
      venceu: partida.venceu,
      continuandoAposVitoria: partida.venceu,
      fimDeJogo: false,
      dialogoVitoriaPendente: false,
    );
  }

  void reiniciarPartida() {
    ref.read(partidaRepositorioProvider).apagarPartida2048();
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

      if (venceuAgora) {
        ref.read(somServicoProvider).tocarVitoria();
      } else {
        ref.read(somServicoProvider).tocarDerrota();
      }
    } else {
      ref.read(somServicoProvider).tocarToque();
    }

    if (fimDeJogo) {
      await ref.read(partidaRepositorioProvider).apagarPartida2048();
    } else {
      await ref
          .read(partidaRepositorioProvider)
          .salvarPartida2048(
            Partida2048(
              listaPeca: listaComNova,
              vlPontuacao: vlPontuacao,
              vlMaiorPeca: vlMaiorPeca,
              venceu: state.venceu,
            ),
          );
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
    final Jogo2048Estado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    return _criarPartida();
  }
}

final NotifierProvider<Jogo2048Notifier, Jogo2048Estado> jogo2048Provider = NotifierProvider.autoDispose<Jogo2048Notifier, Jogo2048Estado>(
  Jogo2048Notifier.new,
);
