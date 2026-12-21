import 'dart:convert';

class LeitorJson {
  const LeitorJson._();

  static int lerInt(Map<String, dynamic> mapa, String dsChave, {int vlPadrao = 0}) {
    final Object? valor = mapa[dsChave];

    if (valor is int) {
      return valor;
    }

    if (valor is num) {
      return valor.toInt();
    }

    if (valor is String) {
      final int? convertido = int.tryParse(valor);

      if (convertido != null) {
        return convertido;
      }
    }

    return vlPadrao;
  }

  static bool lerBool(Map<String, dynamic> mapa, String dsChave, {bool padrao = false}) {
    final Object? valor = mapa[dsChave];

    if (valor is bool) {
      return valor;
    }

    if (valor is String) {
      if (valor == 'true') {
        return true;
      }

      if (valor == 'false') {
        return false;
      }
    }

    return padrao;
  }

  static String lerString(Map<String, dynamic> mapa, String dsChave, {String dsPadrao = ''}) {
    final Object? valor = mapa[dsChave];

    if (valor is String) {
      return valor;
    }

    return dsPadrao;
  }

  static Map<String, dynamic> lerMapa(String? dsJson) {
    if (dsJson == null || dsJson.isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final Object? decodificado = jsonDecode(dsJson);

      if (decodificado is Map<String, dynamic>) {
        return decodificado;
      }

      if (decodificado is Map) {
        final Map<String, dynamic> mapaConvertido = <String, dynamic>{};

        for (final MapEntry<Object?, Object?> entrada in decodificado.entries) {
          final Object? chave = entrada.key;

          if (chave is String) {
            mapaConvertido[chave] = entrada.value;
          }
        }

        return mapaConvertido;
      }
    } catch (_) {
      return <String, dynamic>{};
    }

    return <String, dynamic>{};
  }

  static List<int> lerListaInt(Map<String, dynamic> mapa, String dsChave) {
    final Object? valor = mapa[dsChave];

    if (valor is! List) {
      return <int>[];
    }

    final List<int> listaConvertida = <int>[];

    for (final Object? item in valor) {
      if (item is int) {
        listaConvertida.add(item);
        continue;
      }

      if (item is num) {
        listaConvertida.add(item.toInt());
        continue;
      }

      return <int>[];
    }

    return listaConvertida;
  }

  static List<Map<String, dynamic>?> lerListaMapaOuNulo(Map<String, dynamic> mapa, String dsChave) {
    final Object? valor = mapa[dsChave];

    if (valor is! List) {
      return <Map<String, dynamic>?>[];
    }

    final List<Map<String, dynamic>?> listaConvertida = <Map<String, dynamic>?>[];

    for (final Object? item in valor) {
      if (item == null) {
        listaConvertida.add(null);
        continue;
      }

      if (item is Map<String, dynamic>) {
        listaConvertida.add(item);
        continue;
      }

      if (item is Map) {
        final Map<String, dynamic> mapaItem = <String, dynamic>{};

        for (final MapEntry<Object?, Object?> entrada in item.entries) {
          final Object? chave = entrada.key;

          if (chave is String) {
            mapaItem[chave] = entrada.value;
          }
        }

        listaConvertida.add(mapaItem);
        continue;
      }

      return <Map<String, dynamic>?>[];
    }

    return listaConvertida;
  }

  static Map<int, List<int>> lerMapaListaInt(Map<String, dynamic> mapa, String dsChave) {
    final Object? valor = mapa[dsChave];

    if (valor is! Map) {
      return <int, List<int>>{};
    }

    final Map<int, List<int>> mapaConvertido = <int, List<int>>{};

    for (final MapEntry<Object?, Object?> entrada in valor.entries) {
      final Object? chaveBruta = entrada.key;

      if (chaveBruta is! String) {
        return <int, List<int>>{};
      }

      final int? cdChave = int.tryParse(chaveBruta);

      if (cdChave == null) {
        return <int, List<int>>{};
      }

      final Object? valorLista = entrada.value;

      if (valorLista is! List) {
        return <int, List<int>>{};
      }

      final List<int> listaItem = <int>[];

      for (final Object? numero in valorLista) {
        if (numero is int) {
          listaItem.add(numero);
          continue;
        }

        if (numero is num) {
          listaItem.add(numero.toInt());
          continue;
        }

        return <int, List<int>>{};
      }

      mapaConvertido[cdChave] = listaItem;
    }

    return mapaConvertido;
  }
}
