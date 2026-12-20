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
}
