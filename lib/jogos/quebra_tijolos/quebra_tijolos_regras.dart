import 'dart:math';

class TijoloQuebra {
  final double vlX;
  final double vlY;
  final double vlLargura;
  final double vlAltura;
  final int qtResistencia;
  final int cdCor;

  const TijoloQuebra({required this.vlX, required this.vlY, required this.vlLargura, required this.vlAltura, required this.qtResistencia, required this.cdCor});

  TijoloQuebra copyWith({int? qtResistencia}) {
    return TijoloQuebra(
      vlX: vlX,
      vlY: vlY,
      vlLargura: vlLargura,
      vlAltura: vlAltura,
      qtResistencia: qtResistencia ?? this.qtResistencia,
      cdCor: cdCor,
    );
  }
}

class VelocidadeBolaQuebra {
  final double vlVelocidadeX;
  final double vlVelocidadeY;

  const VelocidadeBolaQuebra({required this.vlVelocidadeX, required this.vlVelocidadeY});
}

class ResultadoQuadroQuebra {
  final List<TijoloQuebra> listaTijolo;
  final double vlBolaX;
  final double vlBolaY;
  final double vlVelocidadeX;
  final double vlVelocidadeY;
  final int qtVida;
  final int vlPontuacaoGanha;
  final bool bolaPresa;
  final bool perdeuVida;
  final bool faseConcluida;
  final bool fimDeJogo;
  final bool rebotouParede;
  final bool rebotouRaquete;
  final bool acertouTijolo;

  const ResultadoQuadroQuebra({
    required this.listaTijolo,
    required this.vlBolaX,
    required this.vlBolaY,
    required this.vlVelocidadeX,
    required this.vlVelocidadeY,
    required this.qtVida,
    required this.vlPontuacaoGanha,
    required this.bolaPresa,
    required this.perdeuVida,
    required this.faseConcluida,
    required this.fimDeJogo,
    required this.rebotouParede,
    required this.rebotouRaquete,
    required this.acertouTijolo,
  });
}

class QuebraTijolosRegras {
  const QuebraTijolosRegras._();

  static const double vlLarguraArea = 1.0;
  static const double vlAlturaArea = 1.25;
  static const double vlLarguraRaquete = 0.24;
  static const double vlAlturaRaquete = 0.036;
  static const double vlRaqueteY = 1.13;
  static const double vlRaioBola = 0.024;
  static const double vlDeltaTempoMaximo = 0.033;
  static const int qtVidaInicial = 3;
  static const int qtColunaTijolo = 6;
  static const int qtLinhaTijolo = 5;
  static const int vlPontosDano = 5;
  static const int vlPontosDestruir = 10;
  static const int vlBonusFase = 50;
  static const double _vlMargemLateral = 0.04;
  static const double _vlMargemTopo = 0.12;
  static const double _vlEspacoTijolo = 0.018;
  static const double _vlAlturaTijolo = 0.056;
  static const double _vlVelocidadeBase = 0.82;
  static const double _vlAumentoVelocidade = 0.06;
  static const double _vlVelocidadeMaxima = 1.3;
  static const double _vlFatorVerticalMinimo = 0.35;
  static const double _vlAnguloLancamento = 0.55;
  static const double _vlAnguloMaximoRaquete = 1.05;

  static double limitarRaqueteX(double vlCentroX) {
    final double vlMetade = vlLarguraRaquete * 0.5;

    return vlCentroX.clamp(vlMetade, vlLarguraArea - vlMetade);
  }

  static double calcularBolaPresaY() {
    return vlRaqueteY - vlRaioBola - 0.002;
  }

  static double calcularVelocidadeBola(int nrFase) {
    final int nrFaseSegura = nrFase < 1 ? 1 : nrFase;
    final double vlCalculada = _vlVelocidadeBase + (nrFaseSegura - 1) * _vlAumentoVelocidade;

    return vlCalculada > _vlVelocidadeMaxima ? _vlVelocidadeMaxima : vlCalculada;
  }

  static VelocidadeBolaQuebra calcularVelocidadeLancamento(int nrFase, {bool paraDireita = true}) {
    final double vlVelocidade = calcularVelocidadeBola(nrFase);
    final double vlSinal = paraDireita ? 1.0 : -1.0;

    return VelocidadeBolaQuebra(vlVelocidadeX: vlVelocidade * sin(_vlAnguloLancamento) * vlSinal, vlVelocidadeY: -vlVelocidade * cos(_vlAnguloLancamento));
  }

  static VelocidadeBolaQuebra calcularLancamentoPorRaquete(int nrFase, double vlRaqueteX) {
    return calcularVelocidadeLancamento(nrFase, paraDireita: vlRaqueteX <= vlLarguraArea * 0.5);
  }

  static List<TijoloQuebra> gerarFase(int nrFase) {
    final int nrFaseSegura = nrFase < 1 ? 1 : nrFase;
    final int nrPadrao = (nrFaseSegura - 1) % 5;
    final double vlLarguraTotal = vlLarguraArea - (_vlMargemLateral * 2.0) - (_vlEspacoTijolo * (qtColunaTijolo - 1));
    final double vlLarguraTijolo = vlLarguraTotal / qtColunaTijolo;
    final List<TijoloQuebra> listaTijolo = <TijoloQuebra>[];

    for (int nrLinha = 0; nrLinha < qtLinhaTijolo; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtColunaTijolo; nrColuna++) {
        if (!_verificarCelulaAtiva(nrPadrao, nrLinha, nrColuna)) {
          continue;
        }

        final int qtResistencia = _calcularResistencia(nrFaseSegura, nrLinha, nrColuna);
        final double vlX = _vlMargemLateral + nrColuna * (vlLarguraTijolo + _vlEspacoTijolo);
        final double vlY = _vlMargemTopo + nrLinha * (_vlAlturaTijolo + _vlEspacoTijolo);

        listaTijolo.add(
          TijoloQuebra(
            vlX: vlX,
            vlY: vlY,
            vlLargura: vlLarguraTijolo,
            vlAltura: _vlAlturaTijolo,
            qtResistencia: qtResistencia,
            cdCor: nrLinha,
          ),
        );
      }
    }

    return listaTijolo;
  }

  static bool _verificarCelulaAtiva(int nrPadrao, int nrLinha, int nrColuna) {
    switch (nrPadrao) {
      case 0:
        return nrLinha < 4;
      case 1:
        return (nrLinha + nrColuna).isEven;
      case 2:
        final double vlDistanciaCentro = (nrColuna - (qtColunaTijolo - 1) * 0.5).abs();

        return vlDistanciaCentro <= (qtLinhaTijolo - nrLinha) * 0.7;
      case 3:
        final bool estaNaBorda = nrLinha == 0 || nrLinha == qtLinhaTijolo - 1 || nrColuna == 0 || nrColuna == qtColunaTijolo - 1;
        final bool estaNoMiolo = nrLinha == 2 && (nrColuna == 2 || nrColuna == 3);

        return estaNaBorda || estaNoMiolo;
      default:
        return nrLinha == 0 || nrColuna.isEven || nrLinha == 3;
    }
  }

  static int _calcularResistencia(int nrFase, int nrLinha, int nrColuna) {
    if (nrFase >= 3 && nrLinha <= 1) {
      return 2;
    }

    if (nrFase == 2 && nrLinha == 0) {
      return 2;
    }

    if (nrFase >= 4 && nrLinha == 2 && (nrColuna + nrFase).isEven) {
      return 2;
    }

    return 1;
  }

  static VelocidadeBolaQuebra _ajustarVelocidadeVerticalMinima(double vlVelocidadeX, double vlVelocidadeY, double vlVelocidade) {
    final double vlMinimoY = vlVelocidade * _vlFatorVerticalMinimo;

    if (vlVelocidadeY.abs() >= vlMinimoY) {
      return VelocidadeBolaQuebra(
        vlVelocidadeX: vlVelocidadeX,
        vlVelocidadeY: vlVelocidadeY,
      );
    }

    final double vlSinalY = vlVelocidadeY < 0.0 ? -1.0 : 1.0;
    final double vlSinalX = vlVelocidadeX < 0.0 ? -1.0 : 1.0;
    final double vlNovoY = vlMinimoY * vlSinalY;
    final double vlRestante = max(0.0, vlVelocidade * vlVelocidade - vlNovoY * vlNovoY);

    return VelocidadeBolaQuebra(vlVelocidadeX: sqrt(vlRestante) * vlSinalX, vlVelocidadeY: vlNovoY);
  }

  static ResultadoQuadroQuebra avancarQuadro({
    required int nrFase,
    required List<TijoloQuebra> listaTijolo,
    required double vlRaqueteX,
    required double vlBolaX,
    required double vlBolaY,
    required double vlVelocidadeX,
    required double vlVelocidadeY,
    required int qtVida,
    required bool bolaPresa,
    required double vlDeltaTempo,
  }) {
    if (bolaPresa) {
      return ResultadoQuadroQuebra(
        listaTijolo: listaTijolo,
        vlBolaX: vlRaqueteX,
        vlBolaY: calcularBolaPresaY(),
        vlVelocidadeX: vlVelocidadeX,
        vlVelocidadeY: vlVelocidadeY,
        qtVida: qtVida,
        vlPontuacaoGanha: 0,
        bolaPresa: true,
        perdeuVida: false,
        faseConcluida: false,
        fimDeJogo: false,
        rebotouParede: false,
        rebotouRaquete: false,
        acertouTijolo: false,
      );
    }

    final double vlDeltaTempoLimitado = vlDeltaTempo.clamp(0.0, vlDeltaTempoMaximo);
    final double vlVelocidade = calcularVelocidadeBola(nrFase);
    final double vlDeslocamentoMaximo = vlVelocidade * vlDeltaTempoLimitado;
    final int qtSubpasso = max(1, (vlDeslocamentoMaximo / (vlRaioBola * 0.45)).ceil());
    final double vlDeltaTempoPasso = vlDeltaTempoLimitado / qtSubpasso;

    List<TijoloQuebra> listaNova = listaTijolo;
    double vlAtualX = vlBolaX;
    double vlAtualY = vlBolaY;
    double vlAtualVelocidadeX = vlVelocidadeX;
    double vlAtualVelocidadeY = vlVelocidadeY;
    int qtVidaAtual = qtVida;
    int vlPontuacaoGanha = 0;
    bool perdeuVida = false;
    bool faseConcluida = false;
    bool fimDeJogo = false;
    bool rebotouParede = false;
    bool rebotouRaquete = false;
    bool acertouTijolo = false;
    bool novaBolaPresa = false;

    for (int subpasso = 0; subpasso < qtSubpasso; subpasso++) {
      vlAtualX += vlAtualVelocidadeX * vlDeltaTempoPasso;
      vlAtualY += vlAtualVelocidadeY * vlDeltaTempoPasso;

      if (vlAtualX - vlRaioBola < 0.0) {
        vlAtualX = vlRaioBola;
        vlAtualVelocidadeX = vlAtualVelocidadeX.abs();
        rebotouParede = true;
      } else if (vlAtualX + vlRaioBola > vlLarguraArea) {
        vlAtualX = vlLarguraArea - vlRaioBola;
        vlAtualVelocidadeX = -vlAtualVelocidadeX.abs();
        rebotouParede = true;
      }

      if (vlAtualY - vlRaioBola < 0.0) {
        vlAtualY = vlRaioBola;
        vlAtualVelocidadeY = vlAtualVelocidadeY.abs();
        rebotouParede = true;
      }

      if (vlAtualY - vlRaioBola > vlAlturaArea) {
        qtVidaAtual = qtVidaAtual - 1;
        perdeuVida = true;

        if (qtVidaAtual <= 0) {
          qtVidaAtual = 0;
          fimDeJogo = true;
        } else {
          novaBolaPresa = true;
          vlAtualX = vlRaqueteX;
          vlAtualY = calcularBolaPresaY();
        }

        break;
      }

      final double vlEsquerdaRaquete = vlRaqueteX - vlLarguraRaquete * 0.5;
      final double vlDireitaRaquete = vlRaqueteX + vlLarguraRaquete * 0.5;
      final bool dentroHorizontalRaquete = vlAtualX + vlRaioBola >= vlEsquerdaRaquete && vlAtualX - vlRaioBola <= vlDireitaRaquete;
      final bool tocouTopoRaquete = vlAtualY + vlRaioBola >= vlRaqueteY && vlAtualY - vlRaioBola <= vlRaqueteY + vlAlturaRaquete;

      if (vlAtualVelocidadeY > 0.0 && dentroHorizontalRaquete && tocouTopoRaquete) {
        final double vlDeslocamento = ((vlAtualX - vlRaqueteX) / (vlLarguraRaquete * 0.5)).clamp(-1.0, 1.0);
        final double vlAngulo = vlDeslocamento * _vlAnguloMaximoRaquete;
        final VelocidadeBolaQuebra velocidadeAjustada = _ajustarVelocidadeVerticalMinima(
          vlVelocidade * sin(vlAngulo),
          -vlVelocidade * cos(vlAngulo),
          vlVelocidade,
        );

        vlAtualY = vlRaqueteY - vlRaioBola;
        vlAtualVelocidadeX = velocidadeAjustada.vlVelocidadeX;
        vlAtualVelocidadeY = velocidadeAjustada.vlVelocidadeY;
        rebotouRaquete = true;
      }

      final int indiceAcertado = _encontrarTijoloAcertado(listaNova, vlAtualX, vlAtualY);

      if (indiceAcertado >= 0) {
        final TijoloQuebra tijolo = listaNova[indiceAcertado];
        final double vlMaisProximoX = vlAtualX.clamp(tijolo.vlX, tijolo.vlX + tijolo.vlLargura);
        final double vlMaisProximoY = vlAtualY.clamp(tijolo.vlY, tijolo.vlY + tijolo.vlAltura);
        final double vlDiferencaX = vlAtualX - vlMaisProximoX;
        final double vlDiferencaY = vlAtualY - vlMaisProximoY;

        if (vlDiferencaX.abs() > vlDiferencaY.abs()) {
          vlAtualVelocidadeX = -vlAtualVelocidadeX;
        } else {
          vlAtualVelocidadeY = -vlAtualVelocidadeY;
        }

        final VelocidadeBolaQuebra velocidadeAjustada = _ajustarVelocidadeVerticalMinima(vlAtualVelocidadeX, vlAtualVelocidadeY, vlVelocidade);

        vlAtualVelocidadeX = velocidadeAjustada.vlVelocidadeX;
        vlAtualVelocidadeY = velocidadeAjustada.vlVelocidadeY;

        listaNova = List<TijoloQuebra>.from(listaNova);
        final int qtNovaResistencia = tijolo.qtResistencia - 1;

        if (qtNovaResistencia <= 0) {
          listaNova.removeAt(indiceAcertado);
          vlPontuacaoGanha += vlPontosDestruir;
        } else {
          listaNova[indiceAcertado] = tijolo.copyWith(qtResistencia: qtNovaResistencia);
          vlPontuacaoGanha += vlPontosDano;
        }

        acertouTijolo = true;

        if (listaNova.isEmpty) {
          vlPontuacaoGanha += vlBonusFase;
          faseConcluida = true;
          novaBolaPresa = true;
          vlAtualX = vlRaqueteX;
          vlAtualY = calcularBolaPresaY();
          break;
        }
      }
    }

    return ResultadoQuadroQuebra(
      listaTijolo: listaNova,
      vlBolaX: vlAtualX,
      vlBolaY: vlAtualY,
      vlVelocidadeX: vlAtualVelocidadeX,
      vlVelocidadeY: vlAtualVelocidadeY,
      qtVida: qtVidaAtual,
      vlPontuacaoGanha: vlPontuacaoGanha,
      bolaPresa: novaBolaPresa,
      perdeuVida: perdeuVida,
      faseConcluida: faseConcluida,
      fimDeJogo: fimDeJogo,
      rebotouParede: rebotouParede,
      rebotouRaquete: rebotouRaquete,
      acertouTijolo: acertouTijolo,
    );
  }

  static int _encontrarTijoloAcertado(List<TijoloQuebra> listaTijolo, double vlBolaX, double vlBolaY) {
    final double vlRaioQuadrado = vlRaioBola * vlRaioBola;

    for (int indice = 0; indice < listaTijolo.length; indice++) {
      final TijoloQuebra tijolo = listaTijolo[indice];
      final double vlMaisProximoX = vlBolaX.clamp(tijolo.vlX, tijolo.vlX + tijolo.vlLargura);
      final double vlMaisProximoY = vlBolaY.clamp(tijolo.vlY, tijolo.vlY + tijolo.vlAltura);
      final double vlDiferencaX = vlBolaX - vlMaisProximoX;
      final double vlDiferencaY = vlBolaY - vlMaisProximoY;

      if (vlDiferencaX * vlDiferencaX + vlDiferencaY * vlDiferencaY <= vlRaioQuadrado) {
        return indice;
      }
    }

    return -1;
  }
}
