import 'dart:math';

class DeslizaNumerosRegras {
  const DeslizaNumerosRegras._();

  static const int qtLadoMinimo = 3;
  static const int qtLadoMaximo = 8;

  static List<int> criarTabuleiroResolvido(int qtLado) {
    final int qtTotal = qtLado * qtLado;
    final List<int> listaPeca = List<int>.filled(qtTotal, 0);

    for (int indice = 0; indice < qtTotal - 1; indice++) {
      listaPeca[indice] = indice + 1;
    }

    return listaPeca;
  }

  static List<int> embaralharTabuleiro(int qtLado, {Random? aleatorio}) {
    final Random gerador = aleatorio ?? Random();
    final List<int> listaPeca = criarTabuleiroResolvido(qtLado);
    final int qtPasso = qtLado * qtLado * 25;
    int indiceVazio = listaPeca.length - 1;
    int indiceAnterior = -1;

    for (int passo = 0; passo < qtPasso; passo++) {
      final List<int> listaVizinho = _listarVizinhos(indiceVazio, qtLado);
      final List<int> listaOpcao = <int>[];

      for (final int vizinho in listaVizinho) {
        if (vizinho != indiceAnterior) {
          listaOpcao.add(vizinho);
        }
      }

      final List<int> listaSorteio = listaOpcao.isNotEmpty ? listaOpcao : listaVizinho;
      final int indiceAlvo = listaSorteio[gerador.nextInt(listaSorteio.length)];

      listaPeca[indiceVazio] = listaPeca[indiceAlvo];
      listaPeca[indiceAlvo] = 0;
      indiceAnterior = indiceVazio;
      indiceVazio = indiceAlvo;
    }

    if (verificarResolvido(listaPeca)) {
      return embaralharTabuleiro(qtLado, aleatorio: gerador);
    }

    return listaPeca;
  }

  static List<int> _listarVizinhos(int indiceVazio, int qtLado) {
    final int nrLinha = indiceVazio ~/ qtLado;
    final int nrColuna = indiceVazio % qtLado;
    final List<int> listaVizinho = <int>[];

    if (nrLinha > 0) {
      listaVizinho.add(indiceVazio - qtLado);
    }

    if (nrLinha < qtLado - 1) {
      listaVizinho.add(indiceVazio + qtLado);
    }

    if (nrColuna > 0) {
      listaVizinho.add(indiceVazio - 1);
    }

    if (nrColuna < qtLado - 1) {
      listaVizinho.add(indiceVazio + 1);
    }

    return listaVizinho;
  }

  static bool verificarPodeDeslizar(List<int> listaPeca, int indiceToque, int qtLado) {
    if (indiceToque < 0 || indiceToque >= listaPeca.length) {
      return false;
    }

    final int indiceVazio = listaPeca.indexOf(0);

    if (indiceVazio < 0 || indiceToque == indiceVazio) {
      return false;
    }

    final int nrLinhaToque = indiceToque ~/ qtLado;
    final int nrColunaToque = indiceToque % qtLado;
    final int nrLinhaVazio = indiceVazio ~/ qtLado;
    final int nrColunaVazio = indiceVazio % qtLado;

    return nrLinhaToque == nrLinhaVazio || nrColunaToque == nrColunaVazio;
  }

  static List<int> deslizarFileira(List<int> listaPeca, int indiceToque, int qtLado) {
    if (!verificarPodeDeslizar(listaPeca, indiceToque, qtLado)) {
      return List<int>.from(listaPeca);
    }

    final List<int> listaNova = List<int>.from(listaPeca);
    final int indiceVazio = listaNova.indexOf(0);
    final int nrLinhaToque = indiceToque ~/ qtLado;
    final int nrLinhaVazio = indiceVazio ~/ qtLado;
    final int vlSentido = indiceToque > indiceVazio ? 1 : -1;
    final int vlPasso = nrLinhaToque == nrLinhaVazio ? vlSentido : vlSentido * qtLado;

    for (int indiceAtual = indiceVazio; indiceAtual != indiceToque; indiceAtual += vlPasso) {
      final int indiceProximo = indiceAtual + vlPasso;

      listaNova[indiceAtual] = listaNova[indiceProximo];
      listaNova[indiceProximo] = 0;
    }

    return listaNova;
  }

  static bool verificarResolvido(List<int> listaPeca) {
    if (listaPeca.isEmpty) {
      return false;
    }

    final int indiceUltimo = listaPeca.length - 1;

    for (int indice = 0; indice < indiceUltimo; indice++) {
      if (listaPeca[indice] != indice + 1) {
        return false;
      }
    }

    return listaPeca[indiceUltimo] == 0;
  }

  static bool verificarPecaNoLugar(int vlPeca, int indice) {
    if (vlPeca == 0) {
      return false;
    }

    return vlPeca == indice + 1;
  }

  static int contarInversoes(List<int> listaPeca) {
    int qtInversao = 0;

    for (int indiceA = 0; indiceA < listaPeca.length; indiceA++) {
      final int vlA = listaPeca[indiceA];

      if (vlA == 0) {
        continue;
      }

      for (int indiceB = indiceA + 1; indiceB < listaPeca.length; indiceB++) {
        final int vlB = listaPeca[indiceB];

        if (vlB != 0 && vlA > vlB) {
          qtInversao++;
        }
      }
    }

    return qtInversao;
  }

  static bool verificarSoluvel(List<int> listaPeca, int qtLado) {
    if (listaPeca.length != qtLado * qtLado) {
      return false;
    }

    final int qtInversao = contarInversoes(listaPeca);

    if (qtLado.isOdd) {
      return qtInversao.isEven;
    }

    final int indiceVazio = listaPeca.indexOf(0);
    final int nrLinhaVazioDeBaixo = qtLado - (indiceVazio ~/ qtLado);

    if (nrLinhaVazioDeBaixo.isEven) {
      return qtInversao.isOdd;
    }

    return qtInversao.isEven;
  }

  static String formatarTempo(int qtSegundo) {
    final int qtMinuto = qtSegundo ~/ 60;
    final int qtResto = qtSegundo % 60;
    final String dsResto = qtResto.toString().padLeft(2, '0');

    return '$qtMinuto:$dsResto';
  }
}
