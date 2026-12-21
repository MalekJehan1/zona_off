import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';

void main() {
  group('RecordeRepositorio', () {
    test('salva apenas melhor recorde do Desliza Números', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeDesliza(4), isNull);

      await repositorio.salvarRecordeDesliza(
        4,
        const RecordeDesliza(
          qtMovimento: 120,
          qtSegundo: 90,
        ),
      );
      await repositorio.salvarRecordeDesliza(
        4,
        const RecordeDesliza(
          qtMovimento: 130,
          qtSegundo: 50,
        ),
      );
      expect(repositorio.lerRecordeDesliza(4)?.qtMovimento, 120);

      await repositorio.salvarRecordeDesliza(
        4,
        const RecordeDesliza(
          qtMovimento: 120,
          qtSegundo: 70,
        ),
      );
      expect(repositorio.lerRecordeDesliza(4)?.qtSegundo, 70);

      await repositorio.salvarRecordeDesliza(
        4,
        const RecordeDesliza(
          qtMovimento: 95,
          qtSegundo: 110,
        ),
      );
      expect(repositorio.lerRecordeDesliza(4)?.qtMovimento, 95);
      expect(repositorio.lerRecordeDesliza(4)?.qtSegundo, 110);
    });

    test('mantém maior pontuação e maior peça no 2048', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      await repositorio.salvarRecorde2048(
        const Recorde2048(
          vlPontuacao: 1000,
          vlMaiorPeca: 256,
        ),
      );
      await repositorio.salvarRecorde2048(
        const Recorde2048(
          vlPontuacao: 800,
          vlMaiorPeca: 512,
        ),
      );

      final Recorde2048 lido = repositorio.lerRecorde2048();

      expect(lido.vlPontuacao, 1000);
      expect(lido.vlMaiorPeca, 512);
    });

    test('salva menor quantidade de jogadas na Memória', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      await repositorio.salvarRecordeMemoria(
        const RecordeMemoria(
          qtJogadaMinima: 16,
        ),
      );
      await repositorio.salvarRecordeMemoria(
        const RecordeMemoria(
          qtJogadaMinima: 20,
        ),
      );
      expect(repositorio.lerRecordeMemoria()?.qtJogadaMinima, 16);

      await repositorio.salvarRecordeMemoria(
        const RecordeMemoria(
          qtJogadaMinima: 11,
        ),
      );
      expect(repositorio.lerRecordeMemoria()?.qtJogadaMinima, 11);
    });

    test('salva apenas o maior nível concluído no Tubos de Cor', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeTubosDeCor().qtNivelConcluido, 0);

      await repositorio.salvarRecordeTubosDeCor(
        const RecordeTubosDeCor(
          qtNivelConcluido: 3,
        ),
      );
      await repositorio.salvarRecordeTubosDeCor(
        const RecordeTubosDeCor(
          qtNivelConcluido: 2,
        ),
      );
      expect(repositorio.lerRecordeTubosDeCor().qtNivelConcluido, 3);

      await repositorio.salvarRecordeTubosDeCor(
        const RecordeTubosDeCor(
          qtNivelConcluido: 4,
        ),
      );
      expect(repositorio.lerRecordeTubosDeCor().qtNivelConcluido, 4);
    });

    test('salva apenas a maior pontuação no Blocos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeBlocos().vlPontuacao, 0);

      await repositorio.salvarRecordeBlocos(
        const RecordeBlocos(
          vlPontuacao: 150,
        ),
      );
      await repositorio.salvarRecordeBlocos(
        const RecordeBlocos(
          vlPontuacao: 90,
        ),
      );
      expect(repositorio.lerRecordeBlocos().vlPontuacao, 150);

      await repositorio.salvarRecordeBlocos(
        const RecordeBlocos(
          vlPontuacao: 240,
        ),
      );
      expect(repositorio.lerRecordeBlocos().vlPontuacao, 240);
    });

    test('salva apenas o maior nível concluído no Liga Cores', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeLigaCores().qtNivelConcluido, 0);

      await repositorio.salvarRecordeLigaCores(
        const RecordeLigaCores(
          qtNivelConcluido: 2,
        ),
      );
      await repositorio.salvarRecordeLigaCores(
        const RecordeLigaCores(
          qtNivelConcluido: 1,
        ),
      );
      expect(repositorio.lerRecordeLigaCores().qtNivelConcluido, 2);

      await repositorio.salvarRecordeLigaCores(
        const RecordeLigaCores(
          qtNivelConcluido: 5,
        ),
      );
      expect(repositorio.lerRecordeLigaCores().qtNivelConcluido, 5);
    });

    test('salva apenas a maior pontuação no Cobrinha', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeCobrinha().vlPontuacao, 0);

      await repositorio.salvarRecordeCobrinha(
        const RecordeCobrinha(
          vlPontuacao: 60,
        ),
      );
      await repositorio.salvarRecordeCobrinha(
        const RecordeCobrinha(
          vlPontuacao: 40,
        ),
      );
      expect(repositorio.lerRecordeCobrinha().vlPontuacao, 60);

      await repositorio.salvarRecordeCobrinha(
        const RecordeCobrinha(
          vlPontuacao: 120,
        ),
      );
      expect(repositorio.lerRecordeCobrinha().vlPontuacao, 120);
    });

    test('salva apenas a maior pontuação no Quebra-Tijolos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeQuebraTijolos().vlPontuacao, 0);

      await repositorio.salvarRecordeQuebraTijolos(
        const RecordeQuebraTijolos(
          vlPontuacao: 180,
        ),
      );
      await repositorio.salvarRecordeQuebraTijolos(
        const RecordeQuebraTijolos(
          vlPontuacao: 110,
        ),
      );
      expect(repositorio.lerRecordeQuebraTijolos().vlPontuacao, 180);

      await repositorio.salvarRecordeQuebraTijolos(
        const RecordeQuebraTijolos(
          vlPontuacao: 320,
        ),
      );
      expect(repositorio.lerRecordeQuebraTijolos().vlPontuacao, 320);
    });

    test('salva apenas o maior nível concluído no Estacionamento', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeEstacionamento().qtNivelConcluido, 0);

      await repositorio.salvarRecordeEstacionamento(
        const RecordeEstacionamento(
          qtNivelConcluido: 4,
        ),
      );
      await repositorio.salvarRecordeEstacionamento(
        const RecordeEstacionamento(
          qtNivelConcluido: 2,
        ),
      );
      expect(repositorio.lerRecordeEstacionamento().qtNivelConcluido, 4);

      await repositorio.salvarRecordeEstacionamento(
        const RecordeEstacionamento(
          qtNivelConcluido: 6,
        ),
      );
      expect(repositorio.lerRecordeEstacionamento().qtNivelConcluido, 6);
    });

    test('salva apenas o maior nível concluído no Parafusos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeParafusos().qtNivelConcluido, 0);

      await repositorio.salvarRecordeParafusos(
        const RecordeParafusos(
          qtNivelConcluido: 3,
        ),
      );
      await repositorio.salvarRecordeParafusos(
        const RecordeParafusos(
          qtNivelConcluido: 1,
        ),
      );
      expect(repositorio.lerRecordeParafusos().qtNivelConcluido, 3);

      await repositorio.salvarRecordeParafusos(
        const RecordeParafusos(
          qtNivelConcluido: 7,
        ),
      );
      expect(repositorio.lerRecordeParafusos().qtNivelConcluido, 7);
    });

    test('salva apenas a maior pontuação no Hexágonos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeHexagonos().vlPontuacao, 0);

      await repositorio.salvarRecordeHexagonos(
        const RecordeHexagonos(
          vlPontuacao: 210,
        ),
      );
      await repositorio.salvarRecordeHexagonos(
        const RecordeHexagonos(
          vlPontuacao: 150,
        ),
      );
      expect(repositorio.lerRecordeHexagonos().vlPontuacao, 210);

      await repositorio.salvarRecordeHexagonos(
        const RecordeHexagonos(
          vlPontuacao: 340,
        ),
      );
      expect(repositorio.lerRecordeHexagonos().vlPontuacao, 340);
    });

    test('salva apenas o maior nível concluído no Labirinto Veloz', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordeLabirintoVeloz().qtNivelConcluido, 0);

      await repositorio.salvarRecordeLabirintoVeloz(
        const RecordeLabirintoVeloz(
          qtNivelConcluido: 4,
        ),
      );
      await repositorio.salvarRecordeLabirintoVeloz(
        const RecordeLabirintoVeloz(
          qtNivelConcluido: 2,
        ),
      );
      expect(repositorio.lerRecordeLabirintoVeloz().qtNivelConcluido, 4);

      await repositorio.salvarRecordeLabirintoVeloz(
        const RecordeLabirintoVeloz(
          qtNivelConcluido: 9,
        ),
      );
      expect(repositorio.lerRecordeLabirintoVeloz().qtNivelConcluido, 9);
    });

    test('salva apenas a maior pontuação no Pula-Degraus', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final RecordeRepositorio repositorio = RecordeRepositorio(armazenamento);

      expect(repositorio.lerRecordePulaDegraus().vlPontuacao, 0);

      await repositorio.salvarRecordePulaDegraus(
        const RecordePulaDegraus(
          vlPontuacao: 310,
        ),
      );
      await repositorio.salvarRecordePulaDegraus(
        const RecordePulaDegraus(
          vlPontuacao: 180,
        ),
      );
      expect(repositorio.lerRecordePulaDegraus().vlPontuacao, 310);

      await repositorio.salvarRecordePulaDegraus(
        const RecordePulaDegraus(
          vlPontuacao: 540,
        ),
      );
      expect(repositorio.lerRecordePulaDegraus().vlPontuacao, 540);
    });
  });
}
