import 'dart:math';

class NivelLigaCores {
  final int nrNivel;
  final int qtLado;
  final int qtCor;
  final Map<int, int> mapaPonta;
  final List<List<int>> listaSolucao;

  const NivelLigaCores({required this.nrNivel, required this.qtLado, required this.qtCor, required this.mapaPonta, required this.listaSolucao});
}

class ResultadoInicioLigaCores {
  final int cdCor;
  final Map<int, List<int>> mapaCaminho;

  const ResultadoInicioLigaCores({required this.cdCor, required this.mapaCaminho});
}

class LigaCoresRegras {
  const LigaCoresRegras._();

  static const int _qtTentativaGeracao = 30;
  static const int _qtComprimentoMinimo = 3;

  static int calcularLado(int nrNivel) {
    if (nrNivel <= 10) {
      return 5;
    }

    if (nrNivel <= 30) {
      return 6;
    }

    return 7;
  }

  static int calcularQuantidadeCor(int nrNivel) {
    if (nrNivel <= 5) {
      return 4;
    }

    if (nrNivel <= 20) {
      return 5;
    }

    if (nrNivel <= 45) {
      return 6;
    }

    return 7;
  }

  static NivelLigaCores gerarNivel(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final int qtLado = calcularLado(nrNivelSeguro);
    final int qtCor = calcularQuantidadeCor(nrNivelSeguro);
    final Random gerador = Random(nrNivelSeguro * 7919 + qtLado * 101);
    final List<int> listaTrilha = _criarTrilhaSerpentina(qtLado);

    List<List<int>> listaMelhorSolucao = <List<int>>[];
    int qtMenorPontaAdjacente = qtCor + 1;

    for (int tentativa = 0; tentativa < _qtTentativaGeracao; tentativa++) {
      final int qtPasso = tentativa == 0 ? qtLado * qtLado * 24 : qtLado * qtLado * 6;

      _aplicarBackbite(listaTrilha, qtLado, qtPasso, gerador);

      final List<List<int>> listaCandidata = _fatiarTrilha(listaTrilha, qtCor, gerador);
      final int qtAdjacente = _contarPontasAdjacentes(listaCandidata, qtLado);

      if (qtAdjacente < qtMenorPontaAdjacente) {
        qtMenorPontaAdjacente = qtAdjacente;
        listaMelhorSolucao = listaCandidata;
      }

      if (qtAdjacente == 0) {
        break;
      }
    }

    final Map<int, int> mapaPonta = <int, int>{};

    for (int cdCor = 0; cdCor < listaMelhorSolucao.length; cdCor++) {
      final List<int> listaCaminho = listaMelhorSolucao[cdCor];

      mapaPonta[listaCaminho.first] = cdCor;
      mapaPonta[listaCaminho.last] = cdCor;
    }

    return NivelLigaCores(
      nrNivel: nrNivelSeguro,
      qtLado: qtLado,
      qtCor: qtCor,
      mapaPonta: mapaPonta,
      listaSolucao: listaMelhorSolucao,
    );
  }

  static List<int> _criarTrilhaSerpentina(int qtLado) {
    final List<int> listaTrilha = <int>[];

    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      if (nrLinha.isEven) {
        for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
          listaTrilha.add(nrLinha * qtLado + nrColuna);
        }
      } else {
        for (int nrColuna = qtLado - 1; nrColuna >= 0; nrColuna--) {
          listaTrilha.add(nrLinha * qtLado + nrColuna);
        }
      }
    }

    return listaTrilha;
  }

  static void _aplicarBackbite(List<int> listaTrilha, int qtLado, int qtPasso, Random gerador) {
    final int qtCelula = listaTrilha.length;
    final List<int> listaPosicao = List<int>.filled(qtCelula, 0);

    for (int indice = 0; indice < qtCelula; indice++) {
      listaPosicao[listaTrilha[indice]] = indice;
    }

    for (int passo = 0; passo < qtPasso; passo++) {
      final bool comecaNoInicio = gerador.nextBool();
      final int indicePonta = comecaNoInicio ? listaTrilha.first : listaTrilha.last;
      final int indiceProximo = comecaNoInicio ? listaTrilha[1] : listaTrilha[qtCelula - 2];
      final List<int> listaVizinho = _listarVizinhosOrtogonais(indicePonta, qtLado);
      final List<int> listaCandidato = <int>[];

      for (final int indiceVizinho in listaVizinho) {
        if (indiceVizinho != indiceProximo) {
          listaCandidato.add(indiceVizinho);
        }
      }

      if (listaCandidato.isEmpty) {
        continue;
      }

      final int indiceEscolhido = listaCandidato[gerador.nextInt(listaCandidato.length)];
      final int indiceNaTrilha = listaPosicao[indiceEscolhido];

      if (comecaNoInicio) {
        _reverterTrecho(listaTrilha, listaPosicao, 0, indiceNaTrilha - 1);
      } else {
        _reverterTrecho(listaTrilha, listaPosicao, indiceNaTrilha + 1, qtCelula - 1);
      }
    }
  }

  static void _reverterTrecho(List<int> listaTrilha, List<int> listaPosicao, int indiceInicio, int indiceFim) {
    int indiceEsquerda = indiceInicio;
    int indiceDireita = indiceFim;

    while (indiceEsquerda < indiceDireita) {
      final int vlEsquerda = listaTrilha[indiceEsquerda];
      final int vlDireita = listaTrilha[indiceDireita];

      listaTrilha[indiceEsquerda] = vlDireita;
      listaTrilha[indiceDireita] = vlEsquerda;
      listaPosicao[vlDireita] = indiceEsquerda;
      listaPosicao[vlEsquerda] = indiceDireita;
      indiceEsquerda++;
      indiceDireita--;
    }
  }

  static List<int> _listarVizinhosOrtogonais(int indiceCelula, int qtLado) {
    final int nrLinha = indiceCelula ~/ qtLado;
    final int nrColuna = indiceCelula % qtLado;
    final List<int> listaVizinho = <int>[];

    if (nrLinha > 0) {
      listaVizinho.add((nrLinha - 1) * qtLado + nrColuna);
    }

    if (nrLinha < qtLado - 1) {
      listaVizinho.add((nrLinha + 1) * qtLado + nrColuna);
    }

    if (nrColuna > 0) {
      listaVizinho.add(nrLinha * qtLado + nrColuna - 1);
    }

    if (nrColuna < qtLado - 1) {
      listaVizinho.add(nrLinha * qtLado + nrColuna + 1);
    }

    return listaVizinho;
  }

  static List<List<int>> _fatiarTrilha(List<int> listaTrilha, int qtCor, Random gerador) {
    final List<int> listaTamanho = List<int>.filled(qtCor, _qtComprimentoMinimo);
    final int qtSobra = listaTrilha.length - (qtCor * _qtComprimentoMinimo);
    final int qtMaximo = (listaTrilha.length / qtCor).ceil() + 3;

    for (int extra = 0; extra < qtSobra; extra++) {
      final List<int> listaIndiceDisponivel = <int>[];

      for (int indice = 0; indice < qtCor; indice++) {
        if (listaTamanho[indice] < qtMaximo) {
          listaIndiceDisponivel.add(indice);
        }
      }

      if (listaIndiceDisponivel.isEmpty) {
        listaTamanho[gerador.nextInt(qtCor)]++;
      } else {
        final int indiceEscolhido = listaIndiceDisponivel[gerador.nextInt(listaIndiceDisponivel.length)];

        listaTamanho[indiceEscolhido]++;
      }
    }

    final List<List<int>> listaSegmento = <List<int>>[];
    int indiceCursor = 0;

    for (int indice = 0; indice < qtCor; indice++) {
      final int qtCelula = listaTamanho[indice];

      listaSegmento.add(listaTrilha.sublist(indiceCursor, indiceCursor + qtCelula));
      indiceCursor += qtCelula;
    }

    return listaSegmento;
  }

  static int _contarPontasAdjacentes(List<List<int>> listaSolucao, int qtLado) {
    int qtAdjacente = 0;

    for (final List<int> listaCaminho in listaSolucao) {
      if (verificarAdjacente(listaCaminho.first, listaCaminho.last, qtLado)) {
        qtAdjacente++;
      }
    }

    return qtAdjacente;
  }

  static Map<int, List<int>> criarMapaCaminhoVazio(int qtCor) {
    final Map<int, List<int>> mapaCaminho = <int, List<int>>{};

    for (int cdCor = 0; cdCor < qtCor; cdCor++) {
      mapaCaminho[cdCor] = <int>[];
    }

    return mapaCaminho;
  }

  static Map<int, List<int>> copiarMapaCaminho(Map<int, List<int>> mapaOrigem) {
    final Map<int, List<int>> mapaCopia = <int, List<int>>{};

    for (final MapEntry<int, List<int>> entrada in mapaOrigem.entries) {
      mapaCopia[entrada.key] = List<int>.from(entrada.value);
    }

    return mapaCopia;
  }

  static int? buscarCorDona(Map<int, List<int>> mapaCaminho, int indiceCelula) {
    for (final MapEntry<int, List<int>> entrada in mapaCaminho.entries) {
      if (entrada.value.contains(indiceCelula)) {
        return entrada.key;
      }
    }

    return null;
  }

  static bool verificarAdjacente(int indiceOrigem, int indiceDestino, int qtLado) {
    final int nrLinhaOrigem = indiceOrigem ~/ qtLado;
    final int nrColunaOrigem = indiceOrigem % qtLado;
    final int nrLinhaDestino = indiceDestino ~/ qtLado;
    final int nrColunaDestino = indiceDestino % qtLado;

    return (nrLinhaOrigem - nrLinhaDestino).abs() + (nrColunaOrigem - nrColunaDestino).abs() == 1;
  }

  static ResultadoInicioLigaCores? iniciarDesenho(Map<int, int> mapaPonta, Map<int, List<int>> mapaCaminho, int indiceCelula) {
    final int? cdCorPonta = mapaPonta[indiceCelula];

    if (cdCorPonta != null) {
      final Map<int, List<int>> mapaNovo = copiarMapaCaminho(mapaCaminho);

      mapaNovo[cdCorPonta] = <int>[indiceCelula];

      return ResultadoInicioLigaCores(
        cdCor: cdCorPonta,
        mapaCaminho: mapaNovo,
      );
    }

    final int? cdCorDona = buscarCorDona(mapaCaminho, indiceCelula);

    if (cdCorDona == null) {
      return null;
    }

    final Map<int, List<int>> mapaNovo = copiarMapaCaminho(mapaCaminho);
    final List<int> listaAtual = mapaNovo[cdCorDona]!;
    final int indiceNaTrilha = listaAtual.indexOf(indiceCelula);

    mapaNovo[cdCorDona] = listaAtual.sublist(0, indiceNaTrilha + 1);

    return ResultadoInicioLigaCores(
      cdCor: cdCorDona,
      mapaCaminho: mapaNovo,
    );
  }

  static Map<int, List<int>> moverDesenho(Map<int, int> mapaPonta, Map<int, List<int>> mapaCaminho, int cdCor, int indiceDestino, int qtLado) {
    final List<int>? listaOriginal = mapaCaminho[cdCor];

    if (listaOriginal == null || listaOriginal.isEmpty) {
      return mapaCaminho;
    }

    final int indiceUltimo = listaOriginal.last;

    if (indiceDestino == indiceUltimo || !verificarAdjacente(indiceUltimo, indiceDestino, qtLado)) {
      return mapaCaminho;
    }

    if (listaOriginal.length > 1 && indiceDestino == listaOriginal[listaOriginal.length - 2]) {
      final Map<int, List<int>> mapaNovo = copiarMapaCaminho(mapaCaminho);

      mapaNovo[cdCor]!.removeLast();

      return mapaNovo;
    }

    if (listaOriginal.contains(indiceDestino)) {
      return mapaCaminho;
    }

    final int? cdCorPontaDestino = mapaPonta[indiceDestino];

    if (cdCorPontaDestino != null && cdCorPontaDestino != cdCor) {
      return mapaCaminho;
    }

    // Impede continuar desenhando após conectar as duas pontas da própria cor
    if (listaOriginal.length > 1 && mapaPonta[indiceUltimo] == cdCor && indiceUltimo != listaOriginal.first) {
      return mapaCaminho;
    }

    final Map<int, List<int>> mapaNovo = copiarMapaCaminho(mapaCaminho);
    final int? cdCorDona = buscarCorDona(mapaNovo, indiceDestino);

    if (cdCorDona != null && cdCorDona != cdCor) {
      final List<int> listaOutra = mapaNovo[cdCorDona]!;
      final int indiceCorte = listaOutra.indexOf(indiceDestino);

      mapaNovo[cdCorDona] = listaOutra.sublist(0, indiceCorte);
    }

    mapaNovo[cdCor]!.add(indiceDestino);

    return mapaNovo;
  }

  static bool verificarParLigado(Map<int, int> mapaPonta, List<int> listaCaminho, int cdCor) {
    if (listaCaminho.length < 2) {
      return false;
    }

    if (listaCaminho.first == listaCaminho.last) {
      return false;
    }

    return mapaPonta[listaCaminho.first] == cdCor && mapaPonta[listaCaminho.last] == cdCor;
  }

  static int contarParesLigados(Map<int, int> mapaPonta, Map<int, List<int>> mapaCaminho) {
    int qtLigado = 0;

    for (final MapEntry<int, List<int>> entrada in mapaCaminho.entries) {
      if (verificarParLigado(mapaPonta, entrada.value, entrada.key)) {
        qtLigado++;
      }
    }

    return qtLigado;
  }

  static int calcularCelulasPreenchidas(Map<int, List<int>> mapaCaminho) {
    int qtPreenchida = 0;

    for (final List<int> listaCaminho in mapaCaminho.values) {
      qtPreenchida += listaCaminho.length;
    }

    return qtPreenchida;
  }

  static int calcularPercentualPreenchido(Map<int, List<int>> mapaCaminho, int qtLado) {
    final int qtTotal = qtLado * qtLado;

    if (qtTotal <= 0) {
      return 0;
    }

    final int qtPreenchida = calcularCelulasPreenchidas(mapaCaminho);

    return ((qtPreenchida / qtTotal) * 100.0).round().clamp(0, 100);
  }

  static bool verificarTodosLigados(Map<int, int> mapaPonta, Map<int, List<int>> mapaCaminho) {
    return contarParesLigados(mapaPonta, mapaCaminho) == mapaCaminho.length;
  }

  static bool verificarResolvido(Map<int, int> mapaPonta, Map<int, List<int>> mapaCaminho, int qtLado) {
    if (!verificarTodosLigados(mapaPonta, mapaCaminho)) {
      return false;
    }

    return calcularCelulasPreenchidas(mapaCaminho) == qtLado * qtLado;
  }
}
