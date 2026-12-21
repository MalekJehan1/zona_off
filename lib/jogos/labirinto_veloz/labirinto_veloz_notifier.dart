import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_estado.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';

class LabirintoVelozNotifier extends Notifier<LabirintoVelozEstado> {
  LabirintoVelozEstado _criarEstadoNivel(int nrNivel) {
    final NivelLabirinto nivel = LabirintoVelozRegras.gerarNivel(nrNivel);
    final int indiceInicial = LabirintoVelozRegras.calcularIndice(nivel.posicaoInicial, nivel.qtLado);

    return LabirintoVelozEstado(
      nrNivel: nivel.nrNivel,
      qtLado: nivel.qtLado,
      listaParede: nivel.listaParede,
      posicaoAtual: nivel.posicaoInicial,
      posicaoSaida: nivel.posicaoSaida,
      listaIndiceVisitado: <int>[indiceInicial],
      qtSegundoLimite: nivel.qtSegundoLimite,
      qtSegundoRestante: nivel.qtSegundoLimite,
      qtPasso: 0,
      pausada: false,
      venceu: false,
      tempoEsgotado: false,
    );
  }

  LabirintoVelozEstado? _restaurarPartidaSalva() {
    final PartidaLabirintoVeloz? partida = ref.read(partidaRepositorioProvider).lerPartidaLabirintoVeloz();

    if (partida == null) {
      return null;
    }

    final NivelLabirinto nivel = LabirintoVelozRegras.gerarNivel(partida.nrNivel);

    return LabirintoVelozEstado(
      nrNivel: nivel.nrNivel,
      qtLado: nivel.qtLado,
      listaParede: nivel.listaParede,
      posicaoAtual: PosicaoLabirinto(
        nrLinha: partida.nrLinha,
        nrColuna: partida.nrColuna,
      ),
      posicaoSaida: nivel.posicaoSaida,
      listaIndiceVisitado: List<int>.from(partida.listaIndiceVisitado),
      qtSegundoLimite: nivel.qtSegundoLimite,
      qtSegundoRestante: partida.qtSegundoRestante,
      qtPasso: partida.qtPasso,
      pausada: false,
      venceu: false,
      tempoEsgotado: false,
    );
  }

  Future<void> _salvarEstadoAtual(LabirintoVelozEstado estadoAtual) async {
    if (estadoAtual.venceu || estadoAtual.tempoEsgotado || estadoAtual.qtSegundoRestante <= 0) {
      return;
    }

    await ref
        .read(partidaRepositorioProvider)
        .salvarPartidaLabirintoVeloz(
          PartidaLabirintoVeloz(
            nrNivel: estadoAtual.nrNivel,
            nrLinha: estadoAtual.posicaoAtual.nrLinha,
            nrColuna: estadoAtual.posicaoAtual.nrColuna,
            qtPasso: estadoAtual.qtPasso,
            qtSegundoRestante: estadoAtual.qtSegundoRestante,
            listaIndiceVisitado: estadoAtual.listaIndiceVisitado,
          ),
        );
  }

  ResultadoMovimentoLabirinto moverDirecao(DirecaoLabirinto direcao, int qtSegundoAtual) {
    if (state.pausada || state.venceu || state.tempoEsgotado) {
      return ResultadoMovimentoLabirinto(
        moveu: false,
        posicaoFinal: state.posicaoAtual,
        listaIndicePercorrido: const <int>[],
        venceu: state.venceu,
      );
    }

    final ResultadoMovimentoLabirinto resultado = LabirintoVelozRegras.moverCorredor(
      state.qtLado,
      state.listaParede,
      state.posicaoAtual,
      state.posicaoSaida,
      direcao,
    );

    if (!resultado.moveu) {
      ref.read(somServicoProvider).tocarErro();
      return resultado;
    }

    final Set<int> listaIndiceUnico = Set<int>.from(state.listaIndiceVisitado)..addAll(resultado.listaIndicePercorrido);
    final List<int> listaIndiceVisitadoNova = listaIndiceUnico.toList();
    final int qtPasso = state.qtPasso + 1;
    final int qtSegundoSeguro = qtSegundoAtual.clamp(1, state.qtSegundoLimite);

    if (!resultado.venceu) {
      ref.read(vibracaoProvider).vibrarLeve();
      ref.read(somServicoProvider).tocarToque();

      final LabirintoVelozEstado novoEstado = state.copyWith(
        posicaoAtual: resultado.posicaoFinal,
        listaIndiceVisitado: listaIndiceVisitadoNova,
        qtSegundoRestante: qtSegundoSeguro,
        qtPasso: qtPasso,
      );

      state = novoEstado;
      _salvarEstadoAtual(novoEstado);
      return resultado;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();

    state = state.copyWith(
      posicaoAtual: resultado.posicaoFinal,
      listaIndiceVisitado: listaIndiceVisitadoNova,
      qtSegundoRestante: qtSegundoAtual.clamp(0, state.qtSegundoLimite),
      qtPasso: qtPasso,
      pausada: false,
      venceu: true,
    );

    _finalizarVitoria(state.nrNivel);
    return resultado;
  }

  Future<void> _finalizarVitoria(int nrNivel) async {
    await ref.read(partidaRepositorioProvider).apagarPartidaLabirintoVeloz();
    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeLabirintoVeloz(
          RecordeLabirintoVeloz(
            qtNivelConcluido: nrNivel,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void atualizarSegundoRestante(int qtSegundoRestante) {
    if (state.pausada || state.venceu || state.tempoEsgotado) {
      return;
    }

    final int qtSegundoSeguro = qtSegundoRestante.clamp(0, state.qtSegundoLimite);

    if (qtSegundoSeguro == state.qtSegundoRestante) {
      return;
    }

    state = state.copyWith(
      qtSegundoRestante: qtSegundoSeguro,
    );
  }

  Future<void> esgotarTempo() async {
    if (state.venceu || state.tempoEsgotado) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarDerrota();

    state = state.copyWith(
      qtSegundoRestante: 0,
      pausada: false,
      tempoEsgotado: true,
    );

    await ref.read(partidaRepositorioProvider).apagarPartidaLabirintoVeloz();
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void alternarPausa() {
    if (state.venceu || state.tempoEsgotado) {
      return;
    }

    final bool pausadaNova = !state.pausada;

    state = state.copyWith(
      pausada: pausadaNova,
    );

    if (pausadaNova) {
      _salvarEstadoAtual(state);
    }
  }

  void pausarPartida() {
    if (state.pausada || state.venceu || state.tempoEsgotado) {
      return;
    }

    state = state.copyWith(
      pausada: true,
    );

    _salvarEstadoAtual(state);
  }

  void reiniciarNivel() {
    ref.read(partidaRepositorioProvider).apagarPartidaLabirintoVeloz();
    state = _criarEstadoNivel(state.nrNivel);
  }

  void avancarNivel() {
    ref.read(partidaRepositorioProvider).apagarPartidaLabirintoVeloz();
    state = _criarEstadoNivel(state.nrNivel + 1);
  }

  @override
  LabirintoVelozEstado build() {
    final LabirintoVelozEstado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    final RecordeLabirintoVeloz recorde = ref.read(recordeRepositorioProvider).lerRecordeLabirintoVeloz();

    return _criarEstadoNivel(recorde.qtNivelConcluido + 1);
  }
}

final NotifierProvider<LabirintoVelozNotifier, LabirintoVelozEstado> labirintoVelozProvider =
    NotifierProvider.autoDispose<LabirintoVelozNotifier, LabirintoVelozEstado>(
      LabirintoVelozNotifier.new,
    );
