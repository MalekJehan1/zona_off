import 'dart:math';

class _MovimentoCandidato {
  final int indiceOrigem;
  final int indiceDestino;
  final int vlPrioridade;

  const _MovimentoCandidato({required this.indiceOrigem, required this.indiceDestino, required this.vlPrioridade});
}

class TubosDeCorRegras {
  const TubosDeCorRegras._();

  static const int qtCapacidade = 4;
  static const int qtTuboVazio = 2;
  static const int qtCorMinimo = 3;
  static const int qtCorMaximo = 7;
  static const int _vlLimiteEstadoResolvedor = 12000;
  static const int _qtTentativaMaxima = 100;

  static int calcularQuantidadeCor(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final int qtCor = qtCorMinimo + nrNivelSeguro - 1;

    if (qtCor > qtCorMaximo) {
      return qtCorMaximo;
    }

    return qtCor;
  }

  static List<List<int>> copiarTubos(List<List<int>> listaTubo) {
    final List<List<int>> listaCopia = <List<int>>[];

    for (final List<int> listaSegmento in listaTubo) {
      listaCopia.add(List<int>.from(listaSegmento));
    }

    return listaCopia;
  }

  static int contarTopoContiguo(List<int> listaSegmento) {
    if (listaSegmento.isEmpty) {
      return 0;
    }

    final int cdCorTopo = listaSegmento.last;
    int qtContiguo = 0;

    for (int indice = listaSegmento.length - 1; indice >= 0; indice--) {
      if (listaSegmento[indice] != cdCorTopo) {
        break;
      }

      qtContiguo++;
    }

    return qtContiguo;
  }

  static bool verificarTuboMonocromatico(List<int> listaSegmento) {
    if (listaSegmento.isEmpty) {
      return false;
    }

    final int cdPrimeiro = listaSegmento.first;

    for (final int cdCor in listaSegmento) {
      if (cdCor != cdPrimeiro) {
        return false;
      }
    }

    return true;
  }

  static bool verificarTuboCompleto(List<int> listaSegmento) {
    return listaSegmento.length == qtCapacidade && verificarTuboMonocromatico(listaSegmento);
  }

  static bool verificarPodeDespejar(List<List<int>> listaTubo, int indiceOrigem, int indiceDestino) {
    if (indiceOrigem < 0 || indiceOrigem >= listaTubo.length || indiceDestino < 0 || indiceDestino >= listaTubo.length) {
      return false;
    }

    if (indiceOrigem == indiceDestino) {
      return false;
    }

    final List<int> listaOrigem = listaTubo[indiceOrigem];
    final List<int> listaDestino = listaTubo[indiceDestino];

    if (listaOrigem.isEmpty || listaDestino.length >= qtCapacidade) {
      return false;
    }

    return listaDestino.isEmpty || listaDestino.last == listaOrigem.last;
  }

  static bool verificarMovimentoUtil(List<List<int>> listaTubo, int indiceOrigem, int indiceDestino) {
    if (!verificarPodeDespejar(listaTubo, indiceOrigem, indiceDestino)) {
      return false;
    }

    final List<int> listaOrigem = listaTubo[indiceOrigem];
    final List<int> listaDestino = listaTubo[indiceDestino];

    if (verificarTuboCompleto(listaOrigem)) {
      return false;
    }

    if (listaDestino.isEmpty && verificarTuboMonocromatico(listaOrigem)) {
      return false;
    }

    return true;
  }

  static List<List<int>> despejar(List<List<int>> listaTubo, int indiceOrigem, int indiceDestino) {
    if (!verificarPodeDespejar(listaTubo, indiceOrigem, indiceDestino)) {
      return copiarTubos(listaTubo);
    }

    final List<List<int>> listaNova = copiarTubos(listaTubo);
    final List<int> listaOrigem = listaNova[indiceOrigem];
    final List<int> listaDestino = listaNova[indiceDestino];
    final int cdCorTopo = listaOrigem.last;

    while (listaOrigem.isNotEmpty && listaOrigem.last == cdCorTopo && listaDestino.length < qtCapacidade) {
      listaDestino.add(listaOrigem.removeLast());
    }

    return listaNova;
  }

  static bool verificarResolvido(List<List<int>> listaTubo) {
    if (listaTubo.isEmpty) {
      return false;
    }

    for (final List<int> listaSegmento in listaTubo) {
      if (listaSegmento.isEmpty) {
        continue;
      }

      if (!verificarTuboCompleto(listaSegmento)) {
        return false;
      }
    }

    return true;
  }

  static bool verificarTravado(List<List<int>> listaTubo) {
    if (verificarResolvido(listaTubo)) {
      return false;
    }

    for (int indiceOrigem = 0; indiceOrigem < listaTubo.length; indiceOrigem++) {
      for (int indiceDestino = 0; indiceDestino < listaTubo.length; indiceDestino++) {
        if (verificarMovimentoUtil(listaTubo, indiceOrigem, indiceDestino)) {
          return false;
        }
      }
    }

    return true;
  }

  static bool verificarSoluvel(List<List<int>> listaTubo, {int vlLimiteEstado = _vlLimiteEstadoResolvedor}) {
    final Set<String> conjuntoVisitado = <String>{};
    final List<int> listaContador = <int>[0];

    return _resolverComLimite(listaTubo, conjuntoVisitado, listaContador, vlLimiteEstado);
  }

  static bool _resolverComLimite(List<List<int>> listaTubo, Set<String> conjuntoVisitado, List<int> listaContador, int vlLimiteEstado) {
    if (verificarResolvido(listaTubo)) {
      return true;
    }

    if (listaContador[0] >= vlLimiteEstado) {
      return false;
    }

    final String dsChave = _gerarChaveCanonica(listaTubo);

    if (!conjuntoVisitado.add(dsChave)) {
      return false;
    }

    listaContador[0]++;

    final List<_MovimentoCandidato> listaMovimento = _listarMovimentosOrdenados(listaTubo);

    for (final _MovimentoCandidato movimento in listaMovimento) {
      final List<List<int>> listaProxima = despejar(listaTubo, movimento.indiceOrigem, movimento.indiceDestino);

      if (_resolverComLimite(listaProxima, conjuntoVisitado, listaContador, vlLimiteEstado)) {
        return true;
      }

      if (listaContador[0] >= vlLimiteEstado) {
        return false;
      }
    }

    return false;
  }

  static String _gerarChaveCanonica(List<List<int>> listaTubo) {
    final List<String> listaRepresentacao = <String>[];

    for (final List<int> listaSegmento in listaTubo) {
      listaRepresentacao.add(listaSegmento.join(','));
    }

    listaRepresentacao.sort();

    return listaRepresentacao.join('|');
  }

  static List<_MovimentoCandidato> _listarMovimentosOrdenados(List<List<int>> listaTubo) {
    final List<_MovimentoCandidato> listaMovimento = <_MovimentoCandidato>[];
    final int indicePrimeiroVazio = _buscarPrimeiroTuboVazio(listaTubo);

    for (int indiceOrigem = 0; indiceOrigem < listaTubo.length; indiceOrigem++) {
      final List<int> listaOrigem = listaTubo[indiceOrigem];

      if (listaOrigem.isEmpty || verificarTuboCompleto(listaOrigem)) {
        continue;
      }

      final int qtTopo = contarTopoContiguo(listaOrigem);
      final bool origemMonocromatica = verificarTuboMonocromatico(listaOrigem);

      for (int indiceDestino = 0; indiceDestino < listaTubo.length; indiceDestino++) {
        if (indiceOrigem == indiceDestino) {
          continue;
        }

        final List<int> listaDestino = listaTubo[indiceDestino];

        if (listaDestino.isEmpty) {
          // Usa apenas o primeiro tubo vazio para cortar estados simétricos
          if (indiceDestino != indicePrimeiroVazio || origemMonocromatica) {
            continue;
          }

          listaMovimento.add(_MovimentoCandidato(indiceOrigem: indiceOrigem, indiceDestino: indiceDestino, vlPrioridade: 3));
          continue;
        }

        if (!verificarPodeDespejar(listaTubo, indiceOrigem, indiceDestino)) {
          continue;
        }

        final int qtEspaco = qtCapacidade - listaDestino.length;
        final bool transfereBlocoInteiro = qtTopo <= qtEspaco;
        final bool destinoMonocromatico = verificarTuboMonocromatico(listaDestino);
        int vlPrioridade = 2;

        if (transfereBlocoInteiro && destinoMonocromatico) {
          vlPrioridade = 0;
        } else if (transfereBlocoInteiro) {
          vlPrioridade = 1;
        }

        listaMovimento.add(_MovimentoCandidato(indiceOrigem: indiceOrigem, indiceDestino: indiceDestino, vlPrioridade: vlPrioridade));
      }
    }

    listaMovimento.sort((_MovimentoCandidato primeiro, _MovimentoCandidato segundo) {
      return primeiro.vlPrioridade.compareTo(segundo.vlPrioridade);
    });

    return listaMovimento;
  }

  static int _buscarPrimeiroTuboVazio(List<List<int>> listaTubo) {
    for (int indice = 0; indice < listaTubo.length; indice++) {
      if (listaTubo[indice].isEmpty) {
        return indice;
      }
    }

    return -1;
  }

  static List<List<int>> gerarNivel(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final int qtCor = calcularQuantidadeCor(nrNivelSeguro);
    final Random gerador = Random(nrNivelSeguro * 1009 + 42);

    for (int tentativa = 0; tentativa < _qtTentativaMaxima; tentativa++) {
      final List<int> listaSegmento = <int>[];

      for (int cdCor = 0; cdCor < qtCor; cdCor++) {
        for (int copia = 0; copia < qtCapacidade; copia++) {
          listaSegmento.add(cdCor);
        }
      }

      _embaralharLista(listaSegmento, gerador);

      final List<List<int>> listaTubo = <List<int>>[];
      bool temTuboResolvido = false;

      for (int indiceTubo = 0; indiceTubo < qtCor; indiceTubo++) {
        final int indiceInicio = indiceTubo * qtCapacidade;
        final List<int> listaAtual = listaSegmento.sublist(indiceInicio, indiceInicio + qtCapacidade);

        if (verificarTuboMonocromatico(listaAtual)) {
          temTuboResolvido = true;
          break;
        }

        listaTubo.add(listaAtual);
      }

      if (temTuboResolvido) {
        continue;
      }

      for (int extra = 0; extra < qtTuboVazio; extra++) {
        listaTubo.add(<int>[]);
      }

      if (!verificarTravado(listaTubo) && verificarSoluvel(listaTubo)) {
        return listaTubo;
      }
    }

    throw StateError('Não foi possível gerar um nível solúvel para Tubos de Cor ($nrNivelSeguro)');
  }

  static void _embaralharLista(List<int> listaValor, Random gerador) {
    for (int indice = listaValor.length - 1; indice > 0; indice--) {
      final int indiceTroca = gerador.nextInt(indice + 1);
      final int vlAtual = listaValor[indice];

      listaValor[indice] = listaValor[indiceTroca];
      listaValor[indiceTroca] = vlAtual;
    }
  }
}
