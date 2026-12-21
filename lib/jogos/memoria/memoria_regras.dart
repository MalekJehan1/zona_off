import 'dart:math';

class CartaMemoria {
  final int idCarta;
  final String dsSimbolo;
  final bool aberta;
  final bool combinada;

  const CartaMemoria({required this.idCarta, required this.dsSimbolo, required this.aberta, required this.combinada});

  CartaMemoria copyWith({int? idCarta, String? dsSimbolo, bool? aberta, bool? combinada}) {
    return CartaMemoria(
      idCarta: idCarta ?? this.idCarta,
      dsSimbolo: dsSimbolo ?? this.dsSimbolo,
      aberta: aberta ?? this.aberta,
      combinada: combinada ?? this.combinada,
    );
  }
}

class MemoriaRegras {
  const MemoriaRegras._();

  static const List<String> listaSimboloBase = <String>['🍕', '🚀', '🐱', '🎸', '🌈', '⚽', '🍩', '👾'];

  static List<CartaMemoria> criarBaralho({Random? aleatorio}) {
    final Random gerador = aleatorio ?? Random();
    final List<String> listaPar = <String>[...listaSimboloBase, ...listaSimboloBase];

    for (int indice = listaPar.length - 1; indice > 0; indice--) {
      final int indiceTroca = gerador.nextInt(indice + 1);
      final String dsAtual = listaPar[indice];

      listaPar[indice] = listaPar[indiceTroca];
      listaPar[indiceTroca] = dsAtual;
    }

    final List<CartaMemoria> listaCarta = <CartaMemoria>[];

    for (int indice = 0; indice < listaPar.length; indice++) {
      listaCarta.add(
        CartaMemoria(
          idCarta: indice,
          dsSimbolo: listaPar[indice],
          aberta: false,
          combinada: false,
        ),
      );
    }

    return listaCarta;
  }

  static bool verificarPodeVirar(List<CartaMemoria> listaCarta, int indice, bool bloqueado) {
    if (bloqueado) {
      return false;
    }

    if (indice < 0 || indice >= listaCarta.length) {
      return false;
    }

    final CartaMemoria carta = listaCarta[indice];

    return !carta.aberta && !carta.combinada;
  }

  static bool verificarParIgual(List<CartaMemoria> listaCarta, int indiceUm, int indiceDois) {
    if (indiceUm == indiceDois) {
      return false;
    }

    return listaCarta[indiceUm].dsSimbolo == listaCarta[indiceDois].dsSimbolo;
  }

  static bool verificarConcluido(List<CartaMemoria> listaCarta) {
    if (listaCarta.isEmpty) {
      return false;
    }

    for (final CartaMemoria carta in listaCarta) {
      if (!carta.combinada) {
        return false;
      }
    }

    return true;
  }
}
