import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_estado.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';

class LabirintoVelozJogo extends FlameGame with DragCallbacks {
  static const double _vlLimiarArraste = 18.0;
  static const double _vlTempoMaximoDeslize = 0.22;

  final void Function(DirecaoLabirinto direcao, int qtSegundoAtual) onSolicitarMovimento;
  final ValueChanged<int> onAtualizarSegundo;
  final VoidCallback onTempoEsgotado;

  CoresJogo _cores;
  int _nrNivel = 1;
  int _qtLado = 7;
  List<int> _listaParede = <int>[];
  PosicaoLabirinto _posicaoSaida = const PosicaoLabirinto(
    nrLinha: 6,
    nrColuna: 6,
  );

  Set<int> _listaIndiceVisitado = <int>{0};
  double _vlJogadorLinha = 0.0;
  double _vlJogadorColuna = 0.0;
  List<PosicaoLabirinto> _listaCaminhoAnimacao = <PosicaoLabirinto>[];
  double _vlProgressoSegmento = 0.0;
  double _vlVelocidadeCelulas = 24.0;
  double _vlSegundoRestante = 25.0;
  int _qtSegundoReportado = 25;
  double _vlTempoPulso = 0.0;
  bool _pausado = false;
  bool _venceu = false;
  bool _tempoEsgotado = false;
  double _vlDeslocamentoArrasteX = 0.0;
  double _vlDeslocamentoArrasteY = 0.0;
  bool _arrasteDisparado = false;

  LabirintoVelozJogo({
    required this.onSolicitarMovimento,
    required this.onAtualizarSegundo,
    required this.onTempoEsgotado,
    required CoresJogo cores,
    required LabirintoVelozEstado estadoInicial,
  }) : _cores = cores {
    _carregarEstado(estadoInicial);
  }

  int buscarSegundoAtual() {
    return _vlSegundoRestante.ceil().clamp(0, 999);
  }

  void _carregarEstado(LabirintoVelozEstado estado) {
    _nrNivel = estado.nrNivel;
    _qtLado = estado.qtLado;
    _listaParede = estado.listaParede;
    _posicaoSaida = estado.posicaoSaida;
    _listaIndiceVisitado = Set<int>.from(estado.listaIndiceVisitado);
    _vlJogadorLinha = estado.posicaoAtual.nrLinha.toDouble();
    _vlJogadorColuna = estado.posicaoAtual.nrColuna.toDouble();
    _listaCaminhoAnimacao = <PosicaoLabirinto>[];
    _vlProgressoSegmento = 0.0;
    _vlSegundoRestante = estado.qtSegundoRestante.toDouble();
    _qtSegundoReportado = estado.qtSegundoRestante;
    _pausado = estado.pausada;
    _venceu = estado.venceu;
    _tempoEsgotado = estado.tempoEsgotado;
  }

  void atualizarCores(CoresJogo novasCores) {
    _cores = novasCores;
  }

  void sincronizarEstado(LabirintoVelozEstado estado) {
    if (estado.nrNivel != _nrNivel || (estado.qtPasso == 0 && _listaIndiceVisitado.length > 1 && estado.listaIndiceVisitado.length == 1)) {
      _carregarEstado(estado);
      return;
    }

    _pausado = estado.pausada;
    _venceu = estado.venceu;
    _tempoEsgotado = estado.tempoEsgotado;
    _listaIndiceVisitado = Set<int>.from(estado.listaIndiceVisitado);
  }

  void animarMovimento(PosicaoLabirinto origem, ResultadoMovimentoLabirinto resultado) {
    if (!resultado.moveu || resultado.listaIndicePercorrido.isEmpty) {
      return;
    }

    if (_listaCaminhoAnimacao.isNotEmpty) {
      final PosicaoLabirinto ultimaPosicao = _listaCaminhoAnimacao.last;

      _vlJogadorLinha = ultimaPosicao.nrLinha.toDouble();
      _vlJogadorColuna = ultimaPosicao.nrColuna.toDouble();
    } else {
      _vlJogadorLinha = origem.nrLinha.toDouble();
      _vlJogadorColuna = origem.nrColuna.toDouble();
    }

    final List<PosicaoLabirinto> listaCaminhoNova = <PosicaoLabirinto>[origem];

    for (final int indice in resultado.listaIndicePercorrido) {
      listaCaminhoNova.add(
        PosicaoLabirinto(
          nrLinha: indice ~/ _qtLado,
          nrColuna: indice % _qtLado,
        ),
      );
      _listaIndiceVisitado.add(indice);
    }

    final int qtSegmento = listaCaminhoNova.length - 1;

    _listaCaminhoAnimacao = listaCaminhoNova;
    _vlProgressoSegmento = 0.0;
    _vlVelocidadeCelulas = max(20.0, qtSegmento / _vlTempoMaximoDeslize);
    _venceu = resultado.venceu;
  }

  void _desenharFundo(Canvas canvas, Size tamanho) {
    final Paint tintaFundo = Paint()..color = _cores.usaNeon ? _cores.corFundo : _cores.corSuperficie;

    canvas.drawRect(Offset.zero & tamanho, tintaFundo);
  }

  void _desenharRastro(Canvas canvas, double vlTamanhoCelula) {
    final Paint tintaRastro = Paint()
      ..color = (_cores.usaNeon ? _cores.corCiano : _cores.corVioleta).withValues(
        alpha: _cores.usaNeon ? 0.14 : 0.12,
      );

    final double vlRecuo = vlTamanhoCelula * 0.14;
    final Radius raio = Radius.circular((vlTamanhoCelula * 0.2).clamp(3.0, 8.0));

    for (final int indice in _listaIndiceVisitado) {
      final int nrLinha = indice ~/ _qtLado;
      final int nrColuna = indice % _qtLado;
      final Rect retangulo = Rect.fromLTWH(
        (nrColuna * vlTamanhoCelula) + vlRecuo,
        (nrLinha * vlTamanhoCelula) + vlRecuo,
        vlTamanhoCelula - (vlRecuo * 2.0),
        vlTamanhoCelula - (vlRecuo * 2.0),
      );

      canvas.drawRRect(RRect.fromRectAndRadius(retangulo, raio), tintaRastro);
    }
  }

  void _desenharSaida(Canvas canvas, double vlTamanhoCelula) {
    final Offset centro = Offset(
      (_posicaoSaida.nrColuna + 0.5) * vlTamanhoCelula,
      (_posicaoSaida.nrLinha + 0.5) * vlTamanhoCelula,
    );

    final double vlPulso = 0.85 + (0.15 * sin(_vlTempoPulso * 5.0));
    final double vlRaioBase = vlTamanhoCelula * 0.28;
    final Color corSaida = _cores.usaNeon ? _cores.corLima : _cores.corMenta;

    final Paint tintaBrilho = Paint()
      ..color = corSaida.withValues(
        alpha: _cores.usaNeon ? 0.36 : 0.28,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    final Paint tintaAnel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (vlTamanhoCelula * 0.08).clamp(2.0, 3.6)
      ..color = corSaida;

    final Paint tintaCentro = Paint()..color = corSaida;

    canvas.drawCircle(centro, vlRaioBase * 1.25 * vlPulso, tintaBrilho);
    canvas.drawCircle(centro, vlRaioBase * vlPulso, tintaAnel);
    canvas.drawCircle(centro, vlRaioBase * 0.42, tintaCentro);
  }

  void _desenharParedes(Canvas canvas, double vlTamanhoCelula) {
    final double vlEspessura = (vlTamanhoCelula * 0.085).clamp(2.0, 3.8);
    final Color corParede = _cores.usaNeon ? _cores.corCiano : _cores.corTinta;

    final Paint tintaParede = Paint()
      ..color = corParede
      ..strokeWidth = vlEspessura
      ..strokeCap = StrokeCap.round;

    if (_cores.usaNeon) {
      final Paint tintaBrilho = Paint()
        ..color = _cores.corCiano.withValues(
          alpha: 0.24,
        )
        ..strokeWidth = vlEspessura + 2.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

      _percorrerParedes(canvas, vlTamanhoCelula, tintaBrilho);
    }

    _percorrerParedes(canvas, vlTamanhoCelula, tintaParede);
  }

  void _percorrerParedes(Canvas canvas, double vlTamanhoCelula, Paint tinta) {
    for (int nrLinha = 0; nrLinha < _qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < _qtLado; nrColuna++) {
        final int vlMascara = _listaParede[(nrLinha * _qtLado) + nrColuna];
        final double vlEsquerda = nrColuna * vlTamanhoCelula;
        final double vlTopo = nrLinha * vlTamanhoCelula;
        final double vlDireita = vlEsquerda + vlTamanhoCelula;
        final double vlBase = vlTopo + vlTamanhoCelula;

        if ((vlMascara & LabirintoVelozRegras.vlMascaraCima) != 0) {
          canvas.drawLine(Offset(vlEsquerda, vlTopo), Offset(vlDireita, vlTopo), tinta);
        }

        if ((vlMascara & LabirintoVelozRegras.vlMascaraEsquerda) != 0) {
          canvas.drawLine(Offset(vlEsquerda, vlTopo), Offset(vlEsquerda, vlBase), tinta);
        }

        if (nrLinha == _qtLado - 1 && (vlMascara & LabirintoVelozRegras.vlMascaraBaixo) != 0) {
          canvas.drawLine(Offset(vlEsquerda, vlBase), Offset(vlDireita, vlBase), tinta);
        }

        if (nrColuna == _qtLado - 1 && (vlMascara & LabirintoVelozRegras.vlMascaraDireita) != 0) {
          canvas.drawLine(Offset(vlDireita, vlTopo), Offset(vlDireita, vlBase), tinta);
        }
      }
    }
  }

  void _desenharJogador(Canvas canvas, double vlTamanhoCelula) {
    final Offset centro = Offset(
      (_vlJogadorColuna + 0.5) * vlTamanhoCelula,
      (_vlJogadorLinha + 0.5) * vlTamanhoCelula,
    );

    final double vlRaio = (vlTamanhoCelula * 0.28).clamp(5.0, 14.0);
    final Color corJogador = _cores.usaNeon ? _cores.corMagenta : _cores.corCoral;

    if (_cores.usaNeon) {
      final Paint tintaHalo = Paint()
        ..color = corJogador.withValues(
          alpha: 0.42,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

      canvas.drawCircle(centro, vlRaio * 1.45, tintaHalo);
    } else {
      final Paint tintaSombra = Paint()
        ..color = _cores.corTinta.withValues(
          alpha: 0.24,
        );

      canvas.drawCircle(centro.translate(0.0, 2.0), vlRaio, tintaSombra);
    }

    final Paint tintaCorpo = Paint()..color = corJogador;
    final Paint tintaBrilho = Paint()
      ..color = _cores.corTextoSobreDestaque.withValues(
        alpha: 0.48,
      );

    canvas.drawCircle(centro, vlRaio, tintaCorpo);
    canvas.drawCircle(centro.translate(-vlRaio * 0.26, -vlRaio * 0.26), vlRaio * 0.26, tintaBrilho);
  }

  @override
  Color backgroundColor() {
    return Colors.transparent;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _vlDeslocamentoArrasteX = 0.0;
    _vlDeslocamentoArrasteY = 0.0;
    _arrasteDisparado = false;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_pausado || _venceu || _tempoEsgotado || _arrasteDisparado) {
      return;
    }

    _vlDeslocamentoArrasteX += event.localDelta.x;
    _vlDeslocamentoArrasteY += event.localDelta.y;

    final double vlAbsolutoX = _vlDeslocamentoArrasteX.abs();
    final double vlAbsolutoY = _vlDeslocamentoArrasteY.abs();

    if (vlAbsolutoX < _vlLimiarArraste && vlAbsolutoY < _vlLimiarArraste) {
      return;
    }

    _arrasteDisparado = true;

    final DirecaoLabirinto direcao;

    if (vlAbsolutoX >= vlAbsolutoY) {
      direcao = _vlDeslocamentoArrasteX > 0.0 ? DirecaoLabirinto.direita : DirecaoLabirinto.esquerda;
    } else {
      direcao = _vlDeslocamentoArrasteY > 0.0 ? DirecaoLabirinto.baixo : DirecaoLabirinto.cima;
    }

    onSolicitarMovimento(direcao, buscarSegundoAtual());
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _arrasteDisparado = false;
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _arrasteDisparado = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _vlTempoPulso += dt;

    if (_listaCaminhoAnimacao.length >= 2) {
      _vlProgressoSegmento += dt * _vlVelocidadeCelulas;

      final int qtSegmento = _listaCaminhoAnimacao.length - 1;

      if (_vlProgressoSegmento >= qtSegmento) {
        final PosicaoLabirinto destino = _listaCaminhoAnimacao.last;

        _vlJogadorLinha = destino.nrLinha.toDouble();
        _vlJogadorColuna = destino.nrColuna.toDouble();
        _listaCaminhoAnimacao = <PosicaoLabirinto>[];
        _vlProgressoSegmento = 0.0;
      } else {
        final int indiceSegmento = _vlProgressoSegmento.floor();
        final double vlFracao = _vlProgressoSegmento - indiceSegmento;
        final PosicaoLabirinto inicio = _listaCaminhoAnimacao[indiceSegmento];
        final PosicaoLabirinto fim = _listaCaminhoAnimacao[indiceSegmento + 1];

        _vlJogadorLinha = inicio.nrLinha + ((fim.nrLinha - inicio.nrLinha) * vlFracao);
        _vlJogadorColuna = inicio.nrColuna + ((fim.nrColuna - inicio.nrColuna) * vlFracao);
      }
    }

    if (_pausado || _venceu || _tempoEsgotado) {
      return;
    }

    _vlSegundoRestante -= dt;

    if (_vlSegundoRestante <= 0.0) {
      _vlSegundoRestante = 0.0;
      _qtSegundoReportado = 0;
      _tempoEsgotado = true;
      onAtualizarSegundo(0);
      onTempoEsgotado();
      return;
    }

    final int qtSegundoAtual = _vlSegundoRestante.ceil();

    if (qtSegundoAtual != _qtSegundoReportado) {
      _qtSegundoReportado = qtSegundoAtual;
      onAtualizarSegundo(qtSegundoAtual);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0.0 || size.y <= 0.0 || _listaParede.length != _qtLado * _qtLado) {
      return;
    }

    final double vlTamanhoCelula = min(size.x, size.y) / _qtLado;

    _desenharFundo(canvas, Size(size.x, size.y));
    _desenharRastro(canvas, vlTamanhoCelula);
    _desenharSaida(canvas, vlTamanhoCelula);
    _desenharParedes(canvas, vlTamanhoCelula);
    _desenharJogador(canvas, vlTamanhoCelula);
  }
}
