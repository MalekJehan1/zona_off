import 'dart:collection';
import 'dart:math';

class PlacaParafuso {
  final int idPlaca;
  final int nrCamada;
  final int cdCor;
  final List<int> listaFuro;
  final List<int> listaFuroBloqueado;

  const PlacaParafuso({
    required this.idPlaca,
    required this.nrCamada,
    required this.cdCor,
    required this.listaFuro,
    required this.listaFuroBloqueado,
  });
}

class NivelParafusos {
  final int nrNivel;
  final int qtLinha;
  final int qtColuna;
  final List<PlacaParafuso> listaPlaca;
  final Set<int> conjuntoParafusoInicial;

  const NivelParafusos({
    required this.nrNivel,
    required this.qtLinha,
    required this.qtColuna,
    required this.listaPlaca,
    required this.conjuntoParafusoInicial,
  });
}

class ResultadoMovimentoParafuso {
  final bool alterou;
  final Set<int> conjuntoParafuso;
  final Set<int> conjuntoPlacaAtiva;
  final List<int> listaIdPlacaSolta;
  final bool resolvido;

  const ResultadoMovimentoParafuso({
    required this.alterou,
    required this.conjuntoParafuso,
    required this.conjuntoPlacaAtiva,
    required this.listaIdPlacaSolta,
    required this.resolvido,
  });
}

class _NoResolvedorParafuso {
  final int vlMascaraParafuso;
  final int vlMascaraPlaca;

  const _NoResolvedorParafuso({
    required this.vlMascaraParafuso,
    required this.vlMascaraPlaca,
  });
}

class ParafusosRegras {
  const ParafusosRegras._();

  static const int qtCorPlaca = 6;
  static const int _vlLimiteEstadoResolvedor = 12000;
  static const int _qtTentativaGeracao = 140;

  static Set<int> criarConjuntoPlacaAtivaInicial(List<PlacaParafuso> listaPlaca) {
    final Set<int> conjuntoAtivo = <int>{};

    for (final PlacaParafuso placa in listaPlaca) {
      conjuntoAtivo.add(placa.idPlaca);
    }

    return conjuntoAtivo;
  }

  static Set<int> montarConjuntoFuroBloqueado(List<PlacaParafuso> listaPlaca, Set<int> conjuntoPlacaAtiva) {
    final Set<int> conjuntoBloqueado = <int>{};

    for (final PlacaParafuso placa in listaPlaca) {
      if (!conjuntoPlacaAtiva.contains(placa.idPlaca)) {
        continue;
      }

      conjuntoBloqueado.addAll(placa.listaFuroBloqueado);
    }

    return conjuntoBloqueado;
  }

  static bool verificarFuroAcessivel(int indiceFuro, int qtTotalFuro, List<PlacaParafuso> listaPlaca, Set<int> conjuntoPlacaAtiva) {
    if (indiceFuro < 0 || indiceFuro >= qtTotalFuro) {
      return false;
    }

    final Set<int> conjuntoBloqueado = montarConjuntoFuroBloqueado(listaPlaca, conjuntoPlacaAtiva);

    return !conjuntoBloqueado.contains(indiceFuro);
  }

  static bool verificarPodeSelecionarParafuso(
    int indiceFuro,
    int qtTotalFuro,
    List<PlacaParafuso> listaPlaca,
    Set<int> conjuntoPlacaAtiva,
    Set<int> conjuntoParafuso,
  ) {
    if (!conjuntoParafuso.contains(indiceFuro)) {
      return false;
    }

    return verificarFuroAcessivel(indiceFuro, qtTotalFuro, listaPlaca, conjuntoPlacaAtiva);
  }

  static bool verificarPodeMoverParafuso(
    int indiceOrigem,
    int indiceDestino,
    int qtTotalFuro,
    List<PlacaParafuso> listaPlaca,
    Set<int> conjuntoPlacaAtiva,
    Set<int> conjuntoParafuso,
  ) {
    if (indiceOrigem == indiceDestino) {
      return false;
    }

    if (!verificarPodeSelecionarParafuso(indiceOrigem, qtTotalFuro, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso)) {
      return false;
    }

    if (conjuntoParafuso.contains(indiceDestino)) {
      return false;
    }

    return verificarFuroAcessivel(indiceDestino, qtTotalFuro, listaPlaca, conjuntoPlacaAtiva);
  }

  static ResultadoMovimentoParafuso moverParafuso(
    int indiceOrigem,
    int indiceDestino,
    int qtTotalFuro,
    List<PlacaParafuso> listaPlaca,
    Set<int> conjuntoPlacaAtiva,
    Set<int> conjuntoParafuso,
  ) {
    if (!verificarPodeMoverParafuso(indiceOrigem, indiceDestino, qtTotalFuro, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso)) {
      return ResultadoMovimentoParafuso(
        alterou: false,
        conjuntoParafuso: conjuntoParafuso,
        conjuntoPlacaAtiva: conjuntoPlacaAtiva,
        listaIdPlacaSolta: const <int>[],
        resolvido: conjuntoPlacaAtiva.isEmpty,
      );
    }

    final Set<int> conjuntoParafusoNovo = Set<int>.from(conjuntoParafuso)
      ..remove(indiceOrigem)
      ..add(indiceDestino);

    final Set<int> conjuntoPlacaAtivaNovo = Set<int>.from(conjuntoPlacaAtiva);
    final List<int> listaIdPlacaSolta = <int>[];

    for (final PlacaParafuso placa in listaPlaca) {
      if (!conjuntoPlacaAtivaNovo.contains(placa.idPlaca)) {
        continue;
      }

      bool possuiParafuso = false;

      for (final int indiceFuro in placa.listaFuro) {
        if (conjuntoParafusoNovo.contains(indiceFuro)) {
          possuiParafuso = true;
          break;
        }
      }

      if (!possuiParafuso) {
        conjuntoPlacaAtivaNovo.remove(placa.idPlaca);
        listaIdPlacaSolta.add(placa.idPlaca);
      }
    }

    return ResultadoMovimentoParafuso(
      alterou: true,
      conjuntoParafuso: conjuntoParafusoNovo,
      conjuntoPlacaAtiva: conjuntoPlacaAtivaNovo,
      listaIdPlacaSolta: listaIdPlacaSolta,
      resolvido: conjuntoPlacaAtivaNovo.isEmpty,
    );
  }

  static int contarFurosLivresAcessiveis(int qtTotalFuro, List<PlacaParafuso> listaPlaca, Set<int> conjuntoPlacaAtiva, Set<int> conjuntoParafuso) {
    final Set<int> conjuntoBloqueado = montarConjuntoFuroBloqueado(listaPlaca, conjuntoPlacaAtiva);
    int qtLivre = 0;

    for (int indice = 0; indice < qtTotalFuro; indice++) {
      if (!conjuntoParafuso.contains(indice) && !conjuntoBloqueado.contains(indice)) {
        qtLivre++;
      }
    }

    return qtLivre;
  }

  static bool verificarPartidaValida(
    NivelParafusos nivel,
    Set<int> conjuntoParafuso,
    Set<int> conjuntoPlacaAtiva,
  ) {
    final int qtTotalFuro = nivel.qtLinha * nivel.qtColuna;

    if (conjuntoParafuso.length != nivel.conjuntoParafusoInicial.length || conjuntoPlacaAtiva.isEmpty) {
      return false;
    }

    for (final int indiceFuro in conjuntoParafuso) {
      if (indiceFuro < 0 || indiceFuro >= qtTotalFuro) {
        return false;
      }
    }

    final Map<int, PlacaParafuso> mapaPlaca = <int, PlacaParafuso>{};

    for (final PlacaParafuso placa in nivel.listaPlaca) {
      mapaPlaca[placa.idPlaca] = placa;
    }

    for (final int idPlaca in conjuntoPlacaAtiva) {
      final PlacaParafuso? placa = mapaPlaca[idPlaca];

      if (placa == null) {
        return false;
      }

      bool possuiParafuso = false;

      for (final int indiceFuro in placa.listaFuro) {
        if (conjuntoParafuso.contains(indiceFuro)) {
          possuiParafuso = true;
          break;
        }
      }

      if (!possuiParafuso) {
        return false;
      }
    }

    return true;
  }

  static bool verificarSoluvel(
    int qtLinha,
    int qtColuna,
    List<PlacaParafuso> listaPlaca,
    Set<int> conjuntoPlacaAtiva,
    Set<int> conjuntoParafuso,
  ) {
    if (conjuntoPlacaAtiva.isEmpty) {
      return true;
    }

    final int qtTotalFuro = qtLinha * qtColuna;
    final int qtPlaca = listaPlaca.length;

    if (qtTotalFuro > 24 || qtPlaca > 16) {
      return false;
    }

    final List<int> listaMascaraFuro = List<int>.filled(qtPlaca, 0);
    final List<int> listaMascaraBloqueado = List<int>.filled(qtPlaca, 0);
    int vlMascaraPlacaInicial = 0;

    for (int indice = 0; indice < qtPlaca; indice++) {
      final PlacaParafuso placa = listaPlaca[indice];
      int vlMascaraFuro = 0;
      int vlMascaraBloqueado = 0;

      for (final int indiceFuro in placa.listaFuro) {
        vlMascaraFuro |= 1 << indiceFuro;
      }

      for (final int indiceFuro in placa.listaFuroBloqueado) {
        vlMascaraBloqueado |= 1 << indiceFuro;
      }

      listaMascaraFuro[indice] = vlMascaraFuro;
      listaMascaraBloqueado[indice] = vlMascaraBloqueado;

      if (conjuntoPlacaAtiva.contains(placa.idPlaca)) {
        vlMascaraPlacaInicial |= 1 << indice;
      }
    }

    int vlMascaraParafusoInicial = 0;

    for (final int indiceFuro in conjuntoParafuso) {
      vlMascaraParafusoInicial |= 1 << indiceFuro;
    }

    final int vlChaveInicial = (vlMascaraPlacaInicial << qtTotalFuro) | vlMascaraParafusoInicial;
    final Queue<_NoResolvedorParafuso> fila = Queue<_NoResolvedorParafuso>();
    final Set<int> conjuntoVisitado = <int>{vlChaveInicial};

    fila.add(
      _NoResolvedorParafuso(
        vlMascaraParafuso: vlMascaraParafusoInicial,
        vlMascaraPlaca: vlMascaraPlacaInicial,
      ),
    );

    final int vlMascaraTodosFuros = (1 << qtTotalFuro) - 1;

    while (fila.isNotEmpty && conjuntoVisitado.length <= _vlLimiteEstadoResolvedor) {
      final _NoResolvedorParafuso atual = fila.removeFirst();
      int vlMascaraBloqueadaAtual = 0;

      for (int indice = 0; indice < qtPlaca; indice++) {
        if ((atual.vlMascaraPlaca & (1 << indice)) != 0) {
          vlMascaraBloqueadaAtual |= listaMascaraBloqueado[indice];
        }
      }

      final int vlMascaraAcessivel = vlMascaraTodosFuros & ~vlMascaraBloqueadaAtual;
      final int vlMascaraOrigem = atual.vlMascaraParafuso & vlMascaraAcessivel;
      final int vlMascaraDestino = ~atual.vlMascaraParafuso & vlMascaraAcessivel;

      if (vlMascaraOrigem == 0 || vlMascaraDestino == 0) {
        continue;
      }

      int vlMascaraFuroAtivo = 0;

      for (int indice = 0; indice < qtPlaca; indice++) {
        if ((atual.vlMascaraPlaca & (1 << indice)) != 0) {
          vlMascaraFuroAtivo |= listaMascaraFuro[indice];
        }
      }

      final int vlMascaraDestinoNeutro = vlMascaraDestino & ~vlMascaraFuroAtivo;
      final int vlMascaraDestinoPreferido = vlMascaraDestinoNeutro != 0 ? vlMascaraDestinoNeutro : vlMascaraDestino;

      int qtMenorParafusoPlaca = qtTotalFuro + 1;
      int vlMascaraPlacaAlvo = vlMascaraOrigem;

      for (int indice = 0; indice < qtPlaca; indice++) {
        if ((atual.vlMascaraPlaca & (1 << indice)) == 0) {
          continue;
        }

        final int vlParafusoDaPlaca = atual.vlMascaraParafuso & listaMascaraFuro[indice];
        final int vlAcessivelDaPlaca = vlParafusoDaPlaca & vlMascaraAcessivel;

        if (vlAcessivelDaPlaca == 0) {
          continue;
        }

        int qtParafuso = 0;
        int vlResto = vlParafusoDaPlaca;

        while (vlResto != 0) {
          vlResto &= vlResto - 1;
          qtParafuso++;
        }

        if (qtParafuso < qtMenorParafusoPlaca) {
          qtMenorParafusoPlaca = qtParafuso;
          vlMascaraPlacaAlvo = vlAcessivelDaPlaca;
        }
      }

      final int vlMascaraOrigemOrdenada = vlMascaraPlacaAlvo;

      for (int indiceOrigem = 0; indiceOrigem < qtTotalFuro; indiceOrigem++) {
        final int vlBitOrigem = 1 << indiceOrigem;

        if ((vlMascaraOrigemOrdenada & vlBitOrigem) == 0) {
          continue;
        }

        for (int indiceDestino = 0; indiceDestino < qtTotalFuro; indiceDestino++) {
          final int vlBitDestino = 1 << indiceDestino;

          if ((vlMascaraDestinoPreferido & vlBitDestino) == 0) {
            continue;
          }

          final int vlProximoParafuso = (atual.vlMascaraParafuso & ~vlBitOrigem) | vlBitDestino;
          int vlProximaPlaca = atual.vlMascaraPlaca;

          for (int indice = 0; indice < qtPlaca; indice++) {
            final int vlBitPlaca = 1 << indice;

            if ((vlProximaPlaca & vlBitPlaca) != 0 && (vlProximoParafuso & listaMascaraFuro[indice]) == 0) {
              vlProximaPlaca &= ~vlBitPlaca;
            }
          }

          if (vlProximaPlaca == 0) {
            return true;
          }

          final int vlChave = (vlProximaPlaca << qtTotalFuro) | vlProximoParafuso;

          if (!conjuntoVisitado.add(vlChave)) {
            continue;
          }

          final _NoResolvedorParafuso proximo = _NoResolvedorParafuso(
            vlMascaraParafuso: vlProximoParafuso,
            vlMascaraPlaca: vlProximaPlaca,
          );

          if (vlProximaPlaca != atual.vlMascaraPlaca || vlMascaraDestinoNeutro != 0) {
            fila.addFirst(proximo);
          } else {
            fila.addLast(proximo);
          }
        }
      }
    }

    return false;
  }

  static List<NivelParafusos> listarReservasParaTeste() {
    return _listarTabuleirosReserva();
  }

  static List<NivelParafusos> _listarTabuleirosReserva() {
    return const <NivelParafusos>[
      NivelParafusos(
        nrNivel: 1,
        qtLinha: 4,
        qtColuna: 4,
        listaPlaca: <PlacaParafuso>[
          PlacaParafuso(
            idPlaca: 0,
            nrCamada: 0,
            cdCor: 0,
            listaFuro: <int>[0, 1],
            listaFuroBloqueado: <int>[],
          ),
          PlacaParafuso(
            idPlaca: 1,
            nrCamada: 1,
            cdCor: 1,
            listaFuro: <int>[1, 9],
            listaFuroBloqueado: <int>[5],
          ),
          PlacaParafuso(
            idPlaca: 2,
            nrCamada: 2,
            cdCor: 2,
            listaFuro: <int>[4, 6],
            listaFuroBloqueado: <int>[5],
          ),
        ],
        conjuntoParafusoInicial: <int>{0, 1, 4, 6, 9},
      ),
      NivelParafusos(
        nrNivel: 2,
        qtLinha: 4,
        qtColuna: 4,
        listaPlaca: <PlacaParafuso>[
          PlacaParafuso(
            idPlaca: 0,
            nrCamada: 0,
            cdCor: 3,
            listaFuro: <int>[4, 5],
            listaFuroBloqueado: <int>[],
          ),
          PlacaParafuso(
            idPlaca: 1,
            nrCamada: 0,
            cdCor: 4,
            listaFuro: <int>[10, 11],
            listaFuroBloqueado: <int>[],
          ),
          PlacaParafuso(
            idPlaca: 2,
            nrCamada: 1,
            cdCor: 1,
            listaFuro: <int>[2, 10],
            listaFuroBloqueado: <int>[6],
          ),
          PlacaParafuso(
            idPlaca: 3,
            nrCamada: 2,
            cdCor: 0,
            listaFuro: <int>[5, 7],
            listaFuroBloqueado: <int>[6],
          ),
        ],
        conjuntoParafusoInicial: <int>{2, 4, 5, 7, 10, 11},
      ),
      NivelParafusos(
        nrNivel: 3,
        qtLinha: 5,
        qtColuna: 4,
        listaPlaca: <PlacaParafuso>[
          PlacaParafuso(
            idPlaca: 0,
            nrCamada: 0,
            cdCor: 2,
            listaFuro: <int>[0, 2],
            listaFuroBloqueado: <int>[1],
          ),
          PlacaParafuso(
            idPlaca: 1,
            nrCamada: 0,
            cdCor: 5,
            listaFuro: <int>[12, 14],
            listaFuroBloqueado: <int>[13],
          ),
          PlacaParafuso(
            idPlaca: 2,
            nrCamada: 1,
            cdCor: 3,
            listaFuro: <int>[4, 12],
            listaFuroBloqueado: <int>[8],
          ),
          PlacaParafuso(
            idPlaca: 3,
            nrCamada: 1,
            cdCor: 4,
            listaFuro: <int>[7, 15],
            listaFuroBloqueado: <int>[11],
          ),
          PlacaParafuso(
            idPlaca: 4,
            nrCamada: 2,
            cdCor: 0,
            listaFuro: <int>[16, 18],
            listaFuroBloqueado: <int>[17],
          ),
        ],
        conjuntoParafusoInicial: <int>{0, 2, 4, 7, 12, 14, 15, 16, 18},
      ),
    ];
  }

  static bool _verificarSobreposicaoMesmaCamada(PlacaParafuso candidata, List<PlacaParafuso> listaPlaca) {
    final Set<int> conjuntoCandidata = <int>{...candidata.listaFuro, ...candidata.listaFuroBloqueado};

    for (final PlacaParafuso existente in listaPlaca) {
      if (existente.nrCamada != candidata.nrCamada) {
        continue;
      }

      final Set<int> conjuntoExistente = <int>{...existente.listaFuro, ...existente.listaFuroBloqueado};

      if (conjuntoCandidata.intersection(conjuntoExistente).isNotEmpty) {
        return true;
      }
    }

    return false;
  }

  static bool _verificarBloqueiaFuroDeCamadaIgualOuAcima(PlacaParafuso candidata, List<PlacaParafuso> listaPlaca) {
    final Set<int> conjuntoBloqueadoNovo = Set<int>.from(candidata.listaFuroBloqueado);

    for (final PlacaParafuso existente in listaPlaca) {
      if (existente.nrCamada < candidata.nrCamada) {
        continue;
      }

      for (final int indiceFuro in existente.listaFuro) {
        if (conjuntoBloqueadoNovo.contains(indiceFuro)) {
          return true;
        }
      }
    }

    return false;
  }

  static PlacaParafuso? _sortearPlaca(Random sorteio, int idPlaca, int nrCamada, int qtLinha, int qtColuna, List<PlacaParafuso> listaExistente) {
    for (int tentativa = 0; tentativa < 28; tentativa++) {
      final bool horizontal = sorteio.nextBool();
      final bool barraLonga = sorteio.nextInt(10) < 5;
      final int qtTamanho = barraLonga ? 3 : 2;
      final int nrLinha = horizontal ? sorteio.nextInt(qtLinha) : sorteio.nextInt(qtLinha - qtTamanho + 1);
      final int nrColuna = horizontal ? sorteio.nextInt(qtColuna - qtTamanho + 1) : sorteio.nextInt(qtColuna);

      final List<int> listaCelula = <int>[];

      for (int passo = 0; passo < qtTamanho; passo++) {
        final int nrLinhaAtual = horizontal ? nrLinha : nrLinha + passo;
        final int nrColunaAtual = horizontal ? nrColuna + passo : nrColuna;

        listaCelula.add(nrLinhaAtual * qtColuna + nrColunaAtual);
      }

      final List<int> listaFuro = qtTamanho == 3 ? <int>[listaCelula.first, listaCelula.last] : listaCelula;
      final List<int> listaFuroBloqueado = qtTamanho == 3 ? <int>[listaCelula[1]] : const <int>[];

      final PlacaParafuso candidata = PlacaParafuso(
        idPlaca: idPlaca,
        nrCamada: nrCamada,
        cdCor: (idPlaca + sorteio.nextInt(qtCorPlaca)) % qtCorPlaca,
        listaFuro: listaFuro,
        listaFuroBloqueado: listaFuroBloqueado,
      );

      if (_verificarSobreposicaoMesmaCamada(candidata, listaExistente)) {
        continue;
      }

      if (_verificarBloqueiaFuroDeCamadaIgualOuAcima(candidata, listaExistente)) {
        continue;
      }

      return candidata;
    }

    return null;
  }

  static NivelParafusos _pintarTabuleiroReserva(NivelParafusos base, int nrNivel) {
    final List<PlacaParafuso> listaColorida = <PlacaParafuso>[];

    for (final PlacaParafuso placa in base.listaPlaca) {
      listaColorida.add(
        PlacaParafuso(
          idPlaca: placa.idPlaca,
          nrCamada: placa.nrCamada,
          cdCor: (placa.cdCor + nrNivel) % qtCorPlaca,
          listaFuro: placa.listaFuro,
          listaFuroBloqueado: placa.listaFuroBloqueado,
        ),
      );
    }

    return NivelParafusos(
      nrNivel: nrNivel,
      qtLinha: base.qtLinha,
      qtColuna: base.qtColuna,
      listaPlaca: listaColorida,
      conjuntoParafusoInicial: Set<int>.from(base.conjuntoParafusoInicial),
    );
  }

  static NivelParafusos gerarNivel(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final Random sorteio = Random(nrNivelSeguro * 6151 + 293);
    final int qtLinha = nrNivelSeguro <= 10 ? 4 : 5;
    final int qtColuna = 4;
    final int qtTotalFuro = qtLinha * qtColuna;
    final int qtPlacaAlvo = nrNivelSeguro <= 10 ? (3 + nrNivelSeguro % 2) : (nrNivelSeguro <= 30 ? (4 + nrNivelSeguro % 3) : (5 + nrNivelSeguro % 3));

    for (int tentativa = 0; tentativa < _qtTentativaGeracao; tentativa++) {
      final List<PlacaParafuso> listaPlaca = <PlacaParafuso>[];

      for (int idPlaca = 0; idPlaca < qtPlacaAlvo; idPlaca++) {
        final int nrCamada = idPlaca ~/ 2;
        final PlacaParafuso? placa = _sortearPlaca(sorteio, idPlaca, nrCamada > 2 ? 2 : nrCamada, qtLinha, qtColuna, listaPlaca);

        if (placa != null) {
          listaPlaca.add(placa);
        }
      }

      if (listaPlaca.length < 3) {
        continue;
      }

      final Set<int> conjuntoPlacaAtiva = criarConjuntoPlacaAtivaInicial(listaPlaca);
      final Set<int> conjuntoBloqueado = montarConjuntoFuroBloqueado(listaPlaca, conjuntoPlacaAtiva);
      final Set<int> conjuntoParafuso = <int>{};

      for (final PlacaParafuso placa in listaPlaca) {
        for (final int indiceFuro in placa.listaFuro) {
          if (!conjuntoBloqueado.contains(indiceFuro)) {
            conjuntoParafuso.add(indiceFuro);
          }
        }
      }

      if (conjuntoParafuso.length < listaPlaca.length) {
        continue;
      }

      bool todasPresas = true;

      for (final PlacaParafuso placa in listaPlaca) {
        if (conjuntoParafuso.intersection(placa.listaFuro.toSet()).isEmpty) {
          todasPresas = false;
          break;
        }
      }

      if (!todasPresas) {
        continue;
      }

      final int qtLivre = contarFurosLivresAcessiveis(qtTotalFuro, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso);

      if (qtLivre < 2) {
        continue;
      }

      if (verificarSoluvel(qtLinha, qtColuna, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso)) {
        return NivelParafusos(
          nrNivel: nrNivelSeguro,
          qtLinha: qtLinha,
          qtColuna: qtColuna,
          listaPlaca: listaPlaca,
          conjuntoParafusoInicial: conjuntoParafuso,
        );
      }
    }

    final List<NivelParafusos> listaReserva = _listarTabuleirosReserva();
    final NivelParafusos baseReserva = nrNivelSeguro <= 10 ? listaReserva[nrNivelSeguro % 2] : listaReserva[2];

    return _pintarTabuleiroReserva(baseReserva, nrNivelSeguro);
  }
}
