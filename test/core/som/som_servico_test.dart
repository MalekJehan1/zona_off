import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/core/som/som_servico.dart';

void main() {
  group('SomServico', () {
    test('dispara os cinco arquivos de som quando ativo', () async {
      final List<String> listaTocado = <String>[];

      bool verificarAtivo() {
        return true;
      }

      Future<void> tocar(String nmArquivo) async {
        listaTocado.add(nmArquivo);
      }

      final SomServico servico = SomServico(
        verificarAtivo,
        tocar: tocar,
      );

      await servico.tocarToque();
      await servico.tocarAcerto();
      await servico.tocarErro();
      await servico.tocarVitoria();
      await servico.tocarDerrota();

      expect(
        listaTocado,
        <String>[
          SomServico.nmArquivoToque,
          SomServico.nmArquivoAcerto,
          SomServico.nmArquivoErro,
          SomServico.nmArquivoVitoria,
          SomServico.nmArquivoDerrota,
        ],
      );
    });

    test('nao reproduz som quando desativado', () async {
      final List<String> listaTocado = <String>[];

      bool verificarAtivo() {
        return false;
      }

      Future<void> tocar(String nmArquivo) async {
        listaTocado.add(nmArquivo);
      }

      final SomServico servico = SomServico(
        verificarAtivo,
        tocar: tocar,
      );

      await servico.tocarToque();
      await servico.tocarVitoria();

      expect(listaTocado, isEmpty);
    });

    test('ignora excecoes do reprodutor sem travar', () async {
      bool verificarAtivo() {
        return true;
      }

      Future<void> tocar(String nmArquivo) async {
        throw Exception('Falha simulada de audio');
      }

      final SomServico servico = SomServico(
        verificarAtivo,
        tocar: tocar,
      );

      await expectLater(servico.tocarErro(), completes);
    });
  });
}
