import 'dart:collection';
import 'dart:math';

class VeiculoEstacionamento {
  final int idVeiculo;
  final int nrLinha;
  final int nrColuna;
  final int qtTamanho;
  final bool horizontal;
  final int cdCor;

  const VeiculoEstacionamento({
    required this.idVeiculo,
    required this.nrLinha,
    required this.nrColuna,
    required this.qtTamanho,
    required this.horizontal,
    required this.cdCor,
  });

  VeiculoEstacionamento copyWith({
    int? nrLinha,
    int? nrColuna,
  }) {
    return VeiculoEstacionamento(
      idVeiculo: idVeiculo,
      nrLinha: nrLinha ?? this.nrLinha,
      nrColuna: nrColuna ?? this.nrColuna,
      qtTamanho: qtTamanho,
      horizontal: horizontal,
      cdCor: cdCor,
    );
  }
}

class IntervaloMovimentoEstacionamento {
  final int nrInicioMinimo;
  final int nrInicioMaximo;

  const IntervaloMovimentoEstacionamento({
    required this.nrInicioMinimo,
    required this.nrInicioMaximo,
  });
}

class NivelEstacionamento {
  final int nrNivel;
  final int qtMeta;
  final List<VeiculoEstacionamento> listaVeiculo;

  const NivelEstacionamento({
    required this.nrNivel,
    required this.qtMeta,
    required this.listaVeiculo,
  });
}

class _NoBuscaEstacionamento {
  final List<int> listaPosicao;
  final int qtPasso;

  const _NoBuscaEstacionamento({
    required this.listaPosicao,
    required this.qtPasso,
  });
}

class _PerfilDificuldadeEstacionamento {
  final int qtVeiculoMinimo;
  final int qtVeiculoMaximo;
  final int qtMetaMinima;
  final int qtMetaMaxima;

  const _PerfilDificuldadeEstacionamento({
    required this.qtVeiculoMinimo,
    required this.qtVeiculoMaximo,
    required this.qtMetaMinima,
    required this.qtMetaMaxima,
  });
}

class EstacionamentoRegras {
  const EstacionamentoRegras._();

  static const int qtLado = 6;
  static const int nrLinhaSaida = 2;
  static const int nrColunaSaida = 4;
  static const int idVeiculoPrincipal = 0;
  static const int qtCorSecundaria = 6;
  static const int _vlLimiteEstadoResolvedor = 8000;
  static const int _qtTentativaGeracao = 90;

  static List<VeiculoEstacionamento> copiarVeiculos(List<VeiculoEstacionamento> listaVeiculo) {
    return List<VeiculoEstacionamento>.from(listaVeiculo);
  }

  static bool validarConfiguracao(List<VeiculoEstacionamento> listaVeiculo) {
    if (listaVeiculo.isEmpty) {
      return false;
    }

    final Set<int> conjuntoId = <int>{};
    final List<int> listaGrade = List<int>.filled(qtLado * qtLado, -1);
    bool possuiPrincipal = false;

    for (final VeiculoEstacionamento veiculo in listaVeiculo) {
      if (veiculo.qtTamanho != 2 && veiculo.qtTamanho != 3) {
        return false;
      }

      if (veiculo.cdCor < 0 || veiculo.cdCor > qtCorSecundaria) {
        return false;
      }

      if (!conjuntoId.add(veiculo.idVeiculo)) {
        return false;
      }

      if (veiculo.idVeiculo == idVeiculoPrincipal) {
        if (!veiculo.horizontal || veiculo.nrLinha != nrLinhaSaida || veiculo.qtTamanho != 2) {
          return false;
        }

        possuiPrincipal = true;
      }

      for (int passo = 0; passo < veiculo.qtTamanho; passo++) {
        final int nrLinha = veiculo.horizontal ? veiculo.nrLinha : veiculo.nrLinha + passo;
        final int nrColuna = veiculo.horizontal ? veiculo.nrColuna + passo : veiculo.nrColuna;

        if (nrLinha < 0 || nrLinha >= qtLado || nrColuna < 0 || nrColuna >= qtLado) {
          return false;
        }

        final int indice = nrLinha * qtLado + nrColuna;

        if (listaGrade[indice] != -1) {
          return false;
        }

        listaGrade[indice] = veiculo.idVeiculo;
      }
    }

    return possuiPrincipal;
  }

  static List<int> montarGradeOcupacao(List<VeiculoEstacionamento> listaVeiculo) {
    final List<int> listaGrade = List<int>.filled(qtLado * qtLado, -1);

    for (final VeiculoEstacionamento veiculo in listaVeiculo) {
      for (int passo = 0; passo < veiculo.qtTamanho; passo++) {
        final int nrLinha = veiculo.horizontal ? veiculo.nrLinha : veiculo.nrLinha + passo;
        final int nrColuna = veiculo.horizontal ? veiculo.nrColuna + passo : veiculo.nrColuna;

        if (nrLinha >= 0 && nrLinha < qtLado && nrColuna >= 0 && nrColuna < qtLado) {
          listaGrade[nrLinha * qtLado + nrColuna] = veiculo.idVeiculo;
        }
      }
    }

    return listaGrade;
  }

  static VeiculoEstacionamento? buscarVeiculoPorId(List<VeiculoEstacionamento> listaVeiculo, int idVeiculo) {
    for (final VeiculoEstacionamento veiculo in listaVeiculo) {
      if (veiculo.idVeiculo == idVeiculo) {
        return veiculo;
      }
    }

    return null;
  }

  static bool verificarResolvido(List<VeiculoEstacionamento> listaVeiculo) {
    final VeiculoEstacionamento? principal = buscarVeiculoPorId(listaVeiculo, idVeiculoPrincipal);

    if (principal == null) {
      return false;
    }

    return principal.nrColuna == nrColunaSaida;
  }

  static IntervaloMovimentoEstacionamento calcularIntervaloMovimento(List<VeiculoEstacionamento> listaVeiculo, int idVeiculo) {
    final VeiculoEstacionamento? veiculo = buscarVeiculoPorId(listaVeiculo, idVeiculo);

    if (veiculo == null) {
      return const IntervaloMovimentoEstacionamento(
        nrInicioMinimo: 0,
        nrInicioMaximo: 0,
      );
    }

    final List<int> listaGrade = montarGradeOcupacao(listaVeiculo);

    if (veiculo.horizontal) {
      int nrMinimo = veiculo.nrColuna;
      int nrMaximo = veiculo.nrColuna;

      while (nrMinimo > 0 && listaGrade[veiculo.nrLinha * qtLado + (nrMinimo - 1)] == -1) {
        nrMinimo--;
      }

      while (nrMaximo + veiculo.qtTamanho < qtLado && listaGrade[veiculo.nrLinha * qtLado + (nrMaximo + veiculo.qtTamanho)] == -1) {
        nrMaximo++;
      }

      return IntervaloMovimentoEstacionamento(
        nrInicioMinimo: nrMinimo,
        nrInicioMaximo: nrMaximo,
      );
    }

    int nrMinimo = veiculo.nrLinha;
    int nrMaximo = veiculo.nrLinha;

    while (nrMinimo > 0 && listaGrade[(nrMinimo - 1) * qtLado + veiculo.nrColuna] == -1) {
      nrMinimo--;
    }

    while (nrMaximo + veiculo.qtTamanho < qtLado && listaGrade[(nrMaximo + veiculo.qtTamanho) * qtLado + veiculo.nrColuna] == -1) {
      nrMaximo++;
    }

    return IntervaloMovimentoEstacionamento(
      nrInicioMinimo: nrMinimo,
      nrInicioMaximo: nrMaximo,
    );
  }

  static List<VeiculoEstacionamento> moverVeiculo(List<VeiculoEstacionamento> listaVeiculo, int idVeiculo, int nrNovaPosicao) {
    int indiceAlvo = -1;

    for (int indice = 0; indice < listaVeiculo.length; indice++) {
      if (listaVeiculo[indice].idVeiculo == idVeiculo) {
        indiceAlvo = indice;
        break;
      }
    }

    if (indiceAlvo < 0) {
      return listaVeiculo;
    }

    final VeiculoEstacionamento veiculo = listaVeiculo[indiceAlvo];
    final IntervaloMovimentoEstacionamento intervalo = calcularIntervaloMovimento(listaVeiculo, idVeiculo);
    final int nrPosicaoFinal = nrNovaPosicao.clamp(intervalo.nrInicioMinimo, intervalo.nrInicioMaximo);
    final int nrPosicaoAtual = veiculo.horizontal ? veiculo.nrColuna : veiculo.nrLinha;

    if (nrPosicaoFinal == nrPosicaoAtual) {
      return listaVeiculo;
    }

    final List<VeiculoEstacionamento> listaNova = copiarVeiculos(listaVeiculo);
    listaNova[indiceAlvo] = veiculo.horizontal
        ? veiculo.copyWith(
            nrColuna: nrPosicaoFinal,
          )
        : veiculo.copyWith(
            nrLinha: nrPosicaoFinal,
          );

    return listaNova;
  }

  static int? calcularMinimoMovimentos(List<VeiculoEstacionamento> listaVeiculo) {
    if (!validarConfiguracao(listaVeiculo)) {
      return null;
    }

    int indicePrincipal = -1;

    for (int indice = 0; indice < listaVeiculo.length; indice++) {
      if (listaVeiculo[indice].idVeiculo == idVeiculoPrincipal) {
        indicePrincipal = indice;
        break;
      }
    }

    if (indicePrincipal < 0) {
      return null;
    }

    final List<int> listaInicial = <int>[];

    for (final VeiculoEstacionamento veiculo in listaVeiculo) {
      listaInicial.add(veiculo.horizontal ? veiculo.nrColuna : veiculo.nrLinha);
    }

    if (listaInicial[indicePrincipal] == nrColunaSaida) {
      return 0;
    }

    final Queue<_NoBuscaEstacionamento> fila = Queue<_NoBuscaEstacionamento>();
    final Set<String> conjuntoVisitado = <String>{};
    final String dsChaveInicial = listaInicial.join();

    conjuntoVisitado.add(dsChaveInicial);
    fila.add(
      _NoBuscaEstacionamento(
        listaPosicao: listaInicial,
        qtPasso: 0,
      ),
    );

    final List<bool> listaOcupado = List<bool>.filled(qtLado * qtLado, false);

    while (fila.isNotEmpty && conjuntoVisitado.length <= _vlLimiteEstadoResolvedor) {
      final _NoBuscaEstacionamento atual = fila.removeFirst();

      listaOcupado.fillRange(0, listaOcupado.length, false);

      for (int indice = 0; indice < listaVeiculo.length; indice++) {
        final VeiculoEstacionamento veiculo = listaVeiculo[indice];
        final int nrPosicao = atual.listaPosicao[indice];

        for (int passo = 0; passo < veiculo.qtTamanho; passo++) {
          final int nrLinha = veiculo.horizontal ? veiculo.nrLinha : nrPosicao + passo;
          final int nrColuna = veiculo.horizontal ? nrPosicao + passo : veiculo.nrColuna;

          listaOcupado[nrLinha * qtLado + nrColuna] = true;
        }
      }

      for (int indice = 0; indice < listaVeiculo.length; indice++) {
        final VeiculoEstacionamento veiculo = listaVeiculo[indice];
        final int nrPosicaoAtual = atual.listaPosicao[indice];
        int nrMinimo = nrPosicaoAtual;
        int nrMaximo = nrPosicaoAtual;

        if (veiculo.horizontal) {
          while (nrMinimo > 0 && !listaOcupado[veiculo.nrLinha * qtLado + (nrMinimo - 1)]) {
            nrMinimo--;
          }

          while (nrMaximo + veiculo.qtTamanho < qtLado && !listaOcupado[veiculo.nrLinha * qtLado + (nrMaximo + veiculo.qtTamanho)]) {
            nrMaximo++;
          }
        } else {
          while (nrMinimo > 0 && !listaOcupado[(nrMinimo - 1) * qtLado + veiculo.nrColuna]) {
            nrMinimo--;
          }

          while (nrMaximo + veiculo.qtTamanho < qtLado && !listaOcupado[(nrMaximo + veiculo.qtTamanho) * qtLado + veiculo.nrColuna]) {
            nrMaximo++;
          }
        }

        for (int nrDestino = nrMinimo; nrDestino <= nrMaximo; nrDestino++) {
          if (nrDestino == nrPosicaoAtual) {
            continue;
          }

          if (indice == indicePrincipal && nrDestino == nrColunaSaida) {
            return atual.qtPasso + 1;
          }

          final List<int> listaProxima = List<int>.from(atual.listaPosicao);
          listaProxima[indice] = nrDestino;

          final String dsChave = listaProxima.join();

          if (conjuntoVisitado.add(dsChave)) {
            fila.add(
              _NoBuscaEstacionamento(
                listaPosicao: listaProxima,
                qtPasso: atual.qtPasso + 1,
              ),
            );
          }
        }
      }
    }

    return null;
  }

  static _PerfilDificuldadeEstacionamento _buscarPerfilDificuldade(int nrNivel) {
    if (nrNivel <= 10) {
      return const _PerfilDificuldadeEstacionamento(
        qtVeiculoMinimo: 6,
        qtVeiculoMaximo: 7,
        qtMetaMinima: 4,
        qtMetaMaxima: 9,
      );
    }

    if (nrNivel <= 30) {
      return const _PerfilDificuldadeEstacionamento(
        qtVeiculoMinimo: 7,
        qtVeiculoMaximo: 9,
        qtMetaMinima: 7,
        qtMetaMaxima: 15,
      );
    }

    return const _PerfilDificuldadeEstacionamento(
      qtVeiculoMinimo: 9,
      qtVeiculoMaximo: 11,
      qtMetaMinima: 10,
      qtMetaMaxima: 30,
    );
  }

  static bool _verificarEspacoLivre(List<bool> listaOcupado, int nrLinha, int nrColuna, int qtTamanho, bool horizontal) {
    for (int passo = 0; passo < qtTamanho; passo++) {
      final int nrLinhaAtual = horizontal ? nrLinha : nrLinha + passo;
      final int nrColunaAtual = horizontal ? nrColuna + passo : nrColuna;

      if (nrLinhaAtual < 0 || nrLinhaAtual >= qtLado || nrColunaAtual < 0 || nrColunaAtual >= qtLado) {
        return false;
      }

      if (listaOcupado[nrLinhaAtual * qtLado + nrColunaAtual]) {
        return false;
      }
    }

    return true;
  }

  static void _marcarOcupacao(List<bool> listaOcupado, VeiculoEstacionamento veiculo) {
    for (int passo = 0; passo < veiculo.qtTamanho; passo++) {
      final int nrLinhaAtual = veiculo.horizontal ? veiculo.nrLinha : veiculo.nrLinha + passo;
      final int nrColunaAtual = veiculo.horizontal ? veiculo.nrColuna + passo : veiculo.nrColuna;

      listaOcupado[nrLinhaAtual * qtLado + nrColunaAtual] = true;
    }
  }

  static List<VeiculoEstacionamento> _gerarCandidato(Random sorteio, _PerfilDificuldadeEstacionamento perfil) {
    final List<bool> listaOcupado = List<bool>.filled(qtLado * qtLado, false);
    final int qtAlvo = perfil.qtVeiculoMinimo + sorteio.nextInt(perfil.qtVeiculoMaximo - perfil.qtVeiculoMinimo + 1);
    final int nrColunaPrincipal = sorteio.nextInt(3);

    final VeiculoEstacionamento principal = VeiculoEstacionamento(
      idVeiculo: idVeiculoPrincipal,
      nrLinha: nrLinhaSaida,
      nrColuna: nrColunaPrincipal,
      qtTamanho: 2,
      horizontal: true,
      cdCor: 0,
    );

    final List<VeiculoEstacionamento> listaVeiculo = <VeiculoEstacionamento>[principal];
    _marcarOcupacao(listaOcupado, principal);

    int idProximo = 1;
    final int qtBloqueioInicial = 1 + sorteio.nextInt(2);

    for (int tentativa = 0; tentativa < 24 && idProximo <= qtBloqueioInicial; tentativa++) {
      final int nrColunaBloqueio = nrColunaPrincipal + 2 + sorteio.nextInt(qtLado - (nrColunaPrincipal + 2));
      final int qtTamanho = sorteio.nextInt(3) == 0 ? 3 : 2;
      final int nrLinhaMinima = max(0, nrLinhaSaida - qtTamanho + 1);
      final int nrLinhaMaxima = min(qtLado - qtTamanho, nrLinhaSaida);
      final int nrLinhaBloqueio = nrLinhaMinima + sorteio.nextInt(nrLinhaMaxima - nrLinhaMinima + 1);

      if (!_verificarEspacoLivre(listaOcupado, nrLinhaBloqueio, nrColunaBloqueio, qtTamanho, false)) {
        continue;
      }

      final VeiculoEstacionamento bloqueador = VeiculoEstacionamento(
        idVeiculo: idProximo,
        nrLinha: nrLinhaBloqueio,
        nrColuna: nrColunaBloqueio,
        qtTamanho: qtTamanho,
        horizontal: false,
        cdCor: 1 + ((idProximo - 1) % qtCorSecundaria),
      );

      listaVeiculo.add(bloqueador);
      _marcarOcupacao(listaOcupado, bloqueador);
      idProximo++;
    }

    for (int tentativa = 0; tentativa < 140 && listaVeiculo.length < qtAlvo; tentativa++) {
      final bool horizontal = sorteio.nextBool();
      final int qtTamanho = sorteio.nextInt(4) == 0 ? 3 : 2;
      final int nrLinha = horizontal ? sorteio.nextInt(qtLado) : sorteio.nextInt(qtLado - qtTamanho + 1);
      final int nrColuna = horizontal ? sorteio.nextInt(qtLado - qtTamanho + 1) : sorteio.nextInt(qtLado);

      if (horizontal && nrLinha == nrLinhaSaida) {
        continue;
      }

      if (!_verificarEspacoLivre(listaOcupado, nrLinha, nrColuna, qtTamanho, horizontal)) {
        continue;
      }

      final VeiculoEstacionamento veiculo = VeiculoEstacionamento(
        idVeiculo: idProximo,
        nrLinha: nrLinha,
        nrColuna: nrColuna,
        qtTamanho: qtTamanho,
        horizontal: horizontal,
        cdCor: 1 + ((idProximo - 1) % qtCorSecundaria),
      );

      listaVeiculo.add(veiculo);
      _marcarOcupacao(listaOcupado, veiculo);
      idProximo++;
    }

    return listaVeiculo;
  }

  static List<List<VeiculoEstacionamento>> _listarTabuleirosReserva() {
    return const <List<VeiculoEstacionamento>>[
      <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 0,
          nrColuna: 3,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 1,
        ),
        VeiculoEstacionamento(
          idVeiculo: 2,
          nrLinha: 3,
          nrColuna: 3,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 2,
        ),
        VeiculoEstacionamento(
          idVeiculo: 3,
          nrLinha: 3,
          nrColuna: 5,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 3,
        ),
        VeiculoEstacionamento(
          idVeiculo: 4,
          nrLinha: 4,
          nrColuna: 2,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 4,
        ),
        VeiculoEstacionamento(
          idVeiculo: 5,
          nrLinha: 0,
          nrColuna: 0,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 5,
        ),
      ],
      <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 0,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 0,
          nrColuna: 2,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 1,
        ),
        VeiculoEstacionamento(
          idVeiculo: 2,
          nrLinha: 1,
          nrColuna: 4,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 2,
        ),
        VeiculoEstacionamento(
          idVeiculo: 3,
          nrLinha: 3,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 3,
        ),
        VeiculoEstacionamento(
          idVeiculo: 4,
          nrLinha: 4,
          nrColuna: 3,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 4,
        ),
        VeiculoEstacionamento(
          idVeiculo: 5,
          nrLinha: 0,
          nrColuna: 0,
          qtTamanho: 2,
          horizontal: false,
          cdCor: 5,
        ),
        VeiculoEstacionamento(
          idVeiculo: 6,
          nrLinha: 5,
          nrColuna: 0,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 6,
        ),
      ],
      <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 0,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 1,
          nrColuna: 2,
          qtTamanho: 2,
          horizontal: false,
          cdCor: 1,
        ),
        VeiculoEstacionamento(
          idVeiculo: 2,
          nrLinha: 0,
          nrColuna: 3,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 2,
        ),
        VeiculoEstacionamento(
          idVeiculo: 3,
          nrLinha: 1,
          nrColuna: 5,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 3,
        ),
        VeiculoEstacionamento(
          idVeiculo: 4,
          nrLinha: 3,
          nrColuna: 0,
          qtTamanho: 3,
          horizontal: true,
          cdCor: 4,
        ),
        VeiculoEstacionamento(
          idVeiculo: 5,
          nrLinha: 4,
          nrColuna: 2,
          qtTamanho: 2,
          horizontal: false,
          cdCor: 5,
        ),
        VeiculoEstacionamento(
          idVeiculo: 6,
          nrLinha: 0,
          nrColuna: 4,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 6,
        ),
        VeiculoEstacionamento(
          idVeiculo: 7,
          nrLinha: 0,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 1,
        ),
      ],
    ];
  }

  static List<VeiculoEstacionamento> _colorirTabuleiroReserva(List<VeiculoEstacionamento> listaBase, int nrDeslocamentoCor) {
    final List<VeiculoEstacionamento> listaNova = <VeiculoEstacionamento>[];

    for (final VeiculoEstacionamento veiculo in listaBase) {
      if (veiculo.idVeiculo == idVeiculoPrincipal) {
        listaNova.add(veiculo);
        continue;
      }

      final int cdCorNova = 1 + ((veiculo.cdCor - 1 + nrDeslocamentoCor) % qtCorSecundaria);

      listaNova.add(
        VeiculoEstacionamento(
          idVeiculo: veiculo.idVeiculo,
          nrLinha: veiculo.nrLinha,
          nrColuna: veiculo.nrColuna,
          qtTamanho: veiculo.qtTamanho,
          horizontal: veiculo.horizontal,
          cdCor: cdCorNova,
        ),
      );
    }

    return listaNova;
  }

  static List<List<VeiculoEstacionamento>> listarReservasParaTeste() {
    return _listarTabuleirosReserva();
  }

  static NivelEstacionamento gerarNivel(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final Random sorteio = Random(nrNivelSeguro * 7919 + 137);
    final _PerfilDificuldadeEstacionamento perfil = _buscarPerfilDificuldade(nrNivelSeguro);

    List<VeiculoEstacionamento>? listaMelhor;
    int qtMetaMelhor = -1;

    for (int tentativa = 0; tentativa < _qtTentativaGeracao; tentativa++) {
      final List<VeiculoEstacionamento> listaCandidata = _gerarCandidato(sorteio, perfil);
      final int? qtMeta = calcularMinimoMovimentos(listaCandidata);

      if (qtMeta == null || qtMeta < 3) {
        continue;
      }

      if (qtMeta >= perfil.qtMetaMinima && qtMeta <= perfil.qtMetaMaxima) {
        return NivelEstacionamento(
          nrNivel: nrNivelSeguro,
          qtMeta: qtMeta,
          listaVeiculo: listaCandidata,
        );
      }

      if (qtMeta > qtMetaMelhor) {
        qtMetaMelhor = qtMeta;
        listaMelhor = listaCandidata;
      }
    }

    if (listaMelhor != null && qtMetaMelhor >= 3) {
      return NivelEstacionamento(
        nrNivel: nrNivelSeguro,
        qtMeta: qtMetaMelhor,
        listaVeiculo: listaMelhor,
      );
    }

    final List<List<VeiculoEstacionamento>> listaReserva = _listarTabuleirosReserva();
    final List<VeiculoEstacionamento> listaEscolhida = _colorirTabuleiroReserva(listaReserva[nrNivelSeguro % listaReserva.length], nrNivelSeguro);
    final int qtMetaReserva = calcularMinimoMovimentos(listaEscolhida) ?? 1;

    return NivelEstacionamento(
      nrNivel: nrNivelSeguro,
      qtMeta: qtMetaReserva,
      listaVeiculo: listaEscolhida,
    );
  }
}
