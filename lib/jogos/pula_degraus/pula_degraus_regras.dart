import 'dart:math';

enum TipoDegrauPula {
  fixo,
  movel,
  fragil,
  mola,
}

class DegrauPula {
  final int idDegrau;
  final double vlX;
  final double vlY;
  final double vlLargura;
  final double vlAltura;
  final TipoDegrauPula tipo;
  final double vlVelocidadeX;

  const DegrauPula({
    required this.idDegrau,
    required this.vlX,
    required this.vlY,
    required this.vlLargura,
    required this.vlAltura,
    required this.tipo,
    required this.vlVelocidadeX,
  });

  DegrauPula copyWith({
    double? vlX,
    double? vlY,
    double? vlVelocidadeX,
  }) {
    return DegrauPula(
      idDegrau: idDegrau,
      vlX: vlX ?? this.vlX,
      vlY: vlY ?? this.vlY,
      vlLargura: vlLargura,
      vlAltura: vlAltura,
      tipo: tipo,
      vlVelocidadeX: vlVelocidadeX ?? this.vlVelocidadeX,
    );
  }
}

class ResultadoQuadroPula {
  final List<DegrauPula> listaDegrau;
  final double vlJogadorX;
  final double vlJogadorY;
  final double vlVelocidadeY;
  final double vlAlturaMaxima;
  final int vlPontuacao;
  final int idProximoDegrau;
  final bool pulouNormal;
  final bool pulouMola;
  final bool quebrouDegrau;
  final double? vlPosicaoXQuebrado;
  final double? vlPosicaoYQuebrado;
  final bool fimDeJogo;

  const ResultadoQuadroPula({
    required this.listaDegrau,
    required this.vlJogadorX,
    required this.vlJogadorY,
    required this.vlVelocidadeY,
    required this.vlAlturaMaxima,
    required this.vlPontuacao,
    required this.idProximoDegrau,
    required this.pulouNormal,
    required this.pulouMola,
    required this.quebrouDegrau,
    required this.vlPosicaoXQuebrado,
    required this.vlPosicaoYQuebrado,
    required this.fimDeJogo,
  });
}

class PulaDegrausRegras {
  const PulaDegrausRegras._();

  static const double vlLarguraArea = 1.0;
  static const double vlAlturaArea = 1.32;
  static const double _vlGravidade = 2.65;
  static const double vlImpulsoPulo = -1.28;
  static const double vlImpulsoMola = -2.18;
  static const double vlRaioJogador = 0.042;
  static const double _vlLarguraDegrau = 0.21;
  static const double _vlAlturaDegrau = 0.032;
  static const double _vlLimiteCameraY = vlAlturaArea * 0.42;
  static const double vlEspacoVerticalMaximo = 0.195;
  static const double _vlDeltaTempoMaximo = 0.033;
  static const double _vlFolgaColisaoHorizontal = 0.025;
  static const double _vlToleranciaColisaoVertical = 0.016;

  static double _limitarDeltaTempo(double vlDeltaTempo) {
    if (vlDeltaTempo < 0.0) {
      return 0.0;
    }

    if (vlDeltaTempo > _vlDeltaTempoMaximo) {
      return _vlDeltaTempoMaximo;
    }

    return vlDeltaTempo;
  }

  static double contornarBordaX(double vlX) {
    double vlAjustado = vlX;

    while (vlAjustado < 0.0) {
      vlAjustado += vlLarguraArea;
    }

    while (vlAjustado >= vlLarguraArea) {
      vlAjustado -= vlLarguraArea;
    }

    return vlAjustado;
  }

  static int _calcularPontuacaoPorAltura(double vlAlturaMaxima) {
    if (vlAlturaMaxima <= 0.0) {
      return 0;
    }

    return (vlAlturaMaxima * 100.0).round();
  }

  static double _calcularEspacoVertical(double vlAlturaMaxima, Random sorteio) {
    final double vlDificuldade = (vlAlturaMaxima / 18.0).clamp(0.0, 1.0);
    final double vlMinimo = 0.088 + (vlDificuldade * 0.038);
    final double vlMaximo = (0.135 + (vlDificuldade * 0.06)).clamp(vlMinimo, vlEspacoVerticalMaximo);

    return vlMinimo + ((vlMaximo - vlMinimo) * sorteio.nextDouble());
  }

  static TipoDegrauPula _sortearTipoDegrau(double vlAlturaMaxima, Random sorteio) {
    final int vlSorteado = sorteio.nextInt(100);

    if (vlAlturaMaxima < 1.5) {
      if (vlSorteado < 10) {
        return TipoDegrauPula.mola;
      }

      return TipoDegrauPula.fixo;
    }

    final int vlLimiteMovel = vlAlturaMaxima < 6.0 ? 18 : (vlAlturaMaxima < 14.0 ? 32 : 44);
    final int vlLimiteFragil = vlLimiteMovel + (vlAlturaMaxima < 6.0 ? 14 : 22);
    final int vlLimiteMola = vlLimiteFragil + 10;

    if (vlSorteado < vlLimiteMovel) {
      return TipoDegrauPula.movel;
    }

    if (vlSorteado < vlLimiteFragil) {
      return TipoDegrauPula.fragil;
    }

    if (vlSorteado < vlLimiteMola) {
      return TipoDegrauPula.mola;
    }

    return TipoDegrauPula.fixo;
  }

  static DegrauPula _criarDegrau(int idDegrau, double vlY, double vlAlturaMaxima, Random sorteio) {
    final TipoDegrauPula tipo = _sortearTipoDegrau(vlAlturaMaxima, sorteio);
    final double vlLimiteX = vlLarguraArea - _vlLarguraDegrau;
    final double vlX = sorteio.nextDouble() * vlLimiteX;
    final double vlModuloVelocidade = 0.24 + ((vlAlturaMaxima / 20.0).clamp(0.0, 1.0) * 0.28);
    final double vlVelocidadeX = tipo == TipoDegrauPula.movel ? (sorteio.nextBool() ? vlModuloVelocidade : -vlModuloVelocidade) : 0.0;

    return DegrauPula(
      idDegrau: idDegrau,
      vlX: vlX,
      vlY: vlY,
      vlLargura: _vlLarguraDegrau,
      vlAltura: _vlAlturaDegrau,
      tipo: tipo,
      vlVelocidadeX: vlVelocidadeX,
    );
  }

  static List<DegrauPula> criarDegrausIniciais(Random sorteio) {
    final List<DegrauPula> listaDegrau = <DegrauPula>[
      const DegrauPula(
        idDegrau: 0,
        vlX: 0.0,
        vlY: vlAlturaArea - 0.06,
        vlLargura: vlLarguraArea,
        vlAltura: _vlAlturaDegrau,
        tipo: TipoDegrauPula.fixo,
        vlVelocidadeX: 0.0,
      ),
    ];

    double vlPosicaoYAtual = vlAlturaArea - 0.06;
    int idDegrau = 1;

    while (vlPosicaoYAtual > -0.25) {
      vlPosicaoYAtual -= _calcularEspacoVertical(0.0, sorteio);
      listaDegrau.add(
        _criarDegrau(idDegrau, vlPosicaoYAtual, 0.0, sorteio),
      );
      idDegrau++;
    }

    return listaDegrau;
  }

  static bool _verificarSobreposicaoHorizontal(double vlJogadorX, DegrauPula degrau) {
    final double vlInicio = degrau.vlX - _vlFolgaColisaoHorizontal;
    final double vlFim = degrau.vlX + degrau.vlLargura + _vlFolgaColisaoHorizontal;

    if (vlJogadorX >= vlInicio && vlJogadorX <= vlFim) {
      return true;
    }

    if ((vlJogadorX + vlLarguraArea) >= vlInicio && (vlJogadorX + vlLarguraArea) <= vlFim) {
      return true;
    }

    if ((vlJogadorX - vlLarguraArea) >= vlInicio && (vlJogadorX - vlLarguraArea) <= vlFim) {
      return true;
    }

    return false;
  }

  static ResultadoQuadroPula avancarQuadro({
    required List<DegrauPula> listaDegrau,
    required double vlJogadorX,
    required double vlJogadorY,
    required double vlVelocidadeY,
    required double vlAlturaMaxima,
    required int idProximoDegrau,
    required double vlDeltaTempo,
    required Random sorteio,
  }) {
    final double vlDeltaSeguro = _limitarDeltaTempo(vlDeltaTempo);
    final List<DegrauPula> listaDegrauAtualizada = <DegrauPula>[];

    for (final DegrauPula degrau in listaDegrau) {
      if (degrau.tipo != TipoDegrauPula.movel) {
        listaDegrauAtualizada.add(degrau);
        continue;
      }

      double vlNovoX = degrau.vlX + (degrau.vlVelocidadeX * vlDeltaSeguro);
      double vlNovaVelocidade = degrau.vlVelocidadeX;
      final double vlLimiteDireito = vlLarguraArea - degrau.vlLargura;

      if (vlNovoX <= 0.0) {
        vlNovoX = 0.0;
        vlNovaVelocidade = vlNovaVelocidade.abs();
      } else if (vlNovoX >= vlLimiteDireito) {
        vlNovoX = vlLimiteDireito;
        vlNovaVelocidade = -vlNovaVelocidade.abs();
      }

      listaDegrauAtualizada.add(
        degrau.copyWith(
          vlX: vlNovoX,
          vlVelocidadeX: vlNovaVelocidade,
        ),
      );
    }

    final double vlNovoJogadorX = contornarBordaX(vlJogadorX);
    final double vlBaseAnterior = vlJogadorY + vlRaioJogador;
    double vlNovaVelocidadeY = vlVelocidadeY + (_vlGravidade * vlDeltaSeguro);
    double vlNovoJogadorY = vlJogadorY + (vlNovaVelocidadeY * vlDeltaSeguro);
    final double vlBaseNova = vlNovoJogadorY + vlRaioJogador;

    bool pulouNormal = false;
    bool pulouMola = false;
    bool quebrouDegrau = false;
    double? vlPosicaoXQuebrado;
    double? vlPosicaoYQuebrado;
    int? indiceRemovido;

    if (vlNovaVelocidadeY > 0.0) {
      for (int indice = 0; indice < listaDegrauAtualizada.length; indice++) {
        final DegrauPula degrau = listaDegrauAtualizada[indice];
        final bool cruzouVerticalmente = vlBaseAnterior <= (degrau.vlY + _vlToleranciaColisaoVertical) && vlBaseNova >= degrau.vlY;

        if (!cruzouVerticalmente || !_verificarSobreposicaoHorizontal(vlNovoJogadorX, degrau)) {
          continue;
        }

        vlNovoJogadorY = degrau.vlY - vlRaioJogador;

        if (degrau.tipo == TipoDegrauPula.mola) {
          vlNovaVelocidadeY = vlImpulsoMola;
          pulouMola = true;
        } else if (degrau.tipo == TipoDegrauPula.fragil) {
          vlNovaVelocidadeY = vlImpulsoPulo;
          quebrouDegrau = true;
          vlPosicaoXQuebrado = degrau.vlX + (degrau.vlLargura * 0.5);
          vlPosicaoYQuebrado = degrau.vlY + (degrau.vlAltura * 0.5);
          indiceRemovido = indice;
        } else {
          vlNovaVelocidadeY = vlImpulsoPulo;
          pulouNormal = true;
        }

        break;
      }
    }

    if (indiceRemovido != null) {
      listaDegrauAtualizada.removeAt(indiceRemovido);
    }

    double vlNovaAlturaMaxima = vlAlturaMaxima;
    int idNovoProximoDegrau = idProximoDegrau;

    if (vlNovoJogadorY < _vlLimiteCameraY) {
      final double vlDeslocamento = _vlLimiteCameraY - vlNovoJogadorY;

      vlNovoJogadorY = _vlLimiteCameraY;
      vlNovaAlturaMaxima += vlDeslocamento;

      final List<DegrauPula> listaDeslocada = <DegrauPula>[];
      double vlMenorY = vlAlturaArea;

      for (final DegrauPula degrau in listaDegrauAtualizada) {
        final double vlNovoY = degrau.vlY + vlDeslocamento;

        if (vlNovoY > vlAlturaArea + 0.08) {
          continue;
        }

        if (vlNovoY < vlMenorY) {
          vlMenorY = vlNovoY;
        }

        listaDeslocada.add(
          degrau.copyWith(
            vlY: vlNovoY,
          ),
        );
      }

      while (vlMenorY > -0.25) {
        vlMenorY -= _calcularEspacoVertical(vlNovaAlturaMaxima, sorteio);
        listaDeslocada.add(
          _criarDegrau(idNovoProximoDegrau, vlMenorY, vlNovaAlturaMaxima, sorteio),
        );
        idNovoProximoDegrau++;
      }

      listaDegrauAtualizada
        ..clear()
        ..addAll(listaDeslocada);
    }

    final bool fimDeJogo = (vlNovoJogadorY - vlRaioJogador) > vlAlturaArea;

    return ResultadoQuadroPula(
      listaDegrau: listaDegrauAtualizada,
      vlJogadorX: vlNovoJogadorX,
      vlJogadorY: vlNovoJogadorY,
      vlVelocidadeY: vlNovaVelocidadeY,
      vlAlturaMaxima: vlNovaAlturaMaxima,
      vlPontuacao: _calcularPontuacaoPorAltura(vlNovaAlturaMaxima),
      idProximoDegrau: idNovoProximoDegrau,
      pulouNormal: pulouNormal,
      pulouMola: pulouMola,
      quebrouDegrau: quebrouDegrau,
      vlPosicaoXQuebrado: vlPosicaoXQuebrado,
      vlPosicaoYQuebrado: vlPosicaoYQuebrado,
      fimDeJogo: fimDeJogo,
    );
  }
}
