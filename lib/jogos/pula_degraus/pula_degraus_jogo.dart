import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_regras.dart';

class _ParticulaQuebra {
  double vlX;
  double vlY;
  final double vlVelocidadeX;
  double vlVelocidadeY;
  double vlVidaRestante;

  _ParticulaQuebra({
    required this.vlX,
    required this.vlY,
    required this.vlVelocidadeX,
    required this.vlVelocidadeY,
    required this.vlVidaRestante,
  });
}

class PulaDegrausJogo extends FlameGame with DragCallbacks {
  static const double _vlDuracaoParticula = 0.34;

  final ValueChanged<int> onAtualizarPontuacao;
  final VoidCallback onPuloNormal;
  final VoidCallback onPuloMola;
  final VoidCallback onQuebraDegrau;
  final ValueChanged<int> onFimDeJogo;

  final Random _sorteio = Random();
  final List<_ParticulaQuebra> _listaParticula = <_ParticulaQuebra>[];

  CoresJogo _cores;
  List<DegrauPula> _listaDegrau = <DegrauPula>[];
  double _vlJogadorX = PulaDegrausRegras.vlLarguraArea * 0.5;
  double _vlJogadorY = PulaDegrausRegras.vlAlturaArea - 0.14;
  double _vlVelocidadeY = PulaDegrausRegras.vlImpulsoPulo;
  double _vlAlturaMaxima = 0.0;
  int _vlPontuacaoReportada = 0;
  int _idProximoDegrau = 1;
  bool _olhandoDireita = true;
  bool _pausado = false;
  bool _fimDeJogo = false;

  PulaDegrausJogo({
    required this.onAtualizarPontuacao,
    required this.onPuloNormal,
    required this.onPuloMola,
    required this.onQuebraDegrau,
    required this.onFimDeJogo,
    required CoresJogo cores,
  }) : _cores = cores {
    _iniciarPartida();
  }

  void _iniciarPartida() {
    _listaDegrau = PulaDegrausRegras.criarDegrausIniciais(_sorteio);
    _idProximoDegrau = _listaDegrau.length + 1;
    _vlJogadorX = PulaDegrausRegras.vlLarguraArea * 0.5;
    _vlJogadorY = PulaDegrausRegras.vlAlturaArea - 0.12;
    _vlVelocidadeY = PulaDegrausRegras.vlImpulsoPulo;
    _vlAlturaMaxima = 0.0;
    _vlPontuacaoReportada = 0;
    _olhandoDireita = true;
    _pausado = false;
    _fimDeJogo = false;
    _listaParticula.clear();
  }

  void atualizarCores(CoresJogo novasCores) {
    _cores = novasCores;
  }

  void atualizarPausa(bool pausado) {
    _pausado = pausado;
  }

  void moverPorDeltaX(double vlDeltaX) {
    if (_pausado || _fimDeJogo) {
      return;
    }

    if (vlDeltaX > 0.001) {
      _olhandoDireita = true;
    } else if (vlDeltaX < -0.001) {
      _olhandoDireita = false;
    }

    _vlJogadorX = PulaDegrausRegras.contornarBordaX(_vlJogadorX + vlDeltaX);
  }

  void reiniciarPartida() {
    _iniciarPartida();
  }

  void _gerarParticulasQuebra(double vlX, double vlY) {
    for (int indice = 0; indice < 6; indice++) {
      final double vlVelocidadeX = (_sorteio.nextDouble() - 0.5) * 0.7;
      final double vlVelocidadeY = -0.25 + (_sorteio.nextDouble() * 0.45);

      _listaParticula.add(
        _ParticulaQuebra(
          vlX: vlX,
          vlY: vlY,
          vlVelocidadeX: vlVelocidadeX,
          vlVelocidadeY: vlVelocidadeY,
          vlVidaRestante: _vlDuracaoParticula,
        ),
      );
    }
  }

  void _desenharFundo(Canvas canvas, Size tamanho) {
    final Paint tintaFundo = Paint()..color = _cores.usaNeon ? _cores.corFundo : _cores.corSuperficie;

    canvas.drawRect(Offset.zero & tamanho, tintaFundo);

    final Paint tintaLinha = Paint()
      ..color = _cores.corLinha.withValues(
        alpha: _cores.usaNeon ? 0.2 : 0.35,
      )
      ..strokeWidth = 1.0;

    final double vlPasso = tamanho.height / 8.0;

    for (double vlY = vlPasso; vlY < tamanho.height; vlY += vlPasso) {
      canvas.drawLine(Offset(0.0, vlY), Offset(tamanho.width, vlY), tintaLinha);
    }
  }

  Color _buscarCorDegrau(TipoDegrauPula tipo) {
    switch (tipo) {
      case TipoDegrauPula.fixo:
        return _cores.usaNeon ? _cores.corLima : _cores.corMenta;
      case TipoDegrauPula.movel:
        return _cores.usaNeon ? _cores.corCiano : _cores.corCeu;
      case TipoDegrauPula.fragil:
        return _cores.usaNeon ? _cores.corCoral : _cores.corSol;
      case TipoDegrauPula.mola:
        return _cores.usaNeon ? _cores.corLima : _cores.corMenta;
    }
  }

  void _desenharDegraus(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    for (final DegrauPula degrau in _listaDegrau) {
      final Color corDegrau = _buscarCorDegrau(degrau.tipo);
      final Rect retangulo = Rect.fromLTWH(
        degrau.vlX * vlEscalaX,
        degrau.vlY * vlEscalaY,
        degrau.vlLargura * vlEscalaX,
        degrau.vlAltura * vlEscalaY,
      );

      final Radius raio = Radius.circular(retangulo.height * 0.48);
      final RRect corpoArredondado = RRect.fromRectAndRadius(retangulo, raio);

      if (_cores.usaNeon) {
        final Paint tintaBrilho = Paint()
          ..color = corDegrau.withValues(
            alpha: 0.32,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

        canvas.drawRRect(corpoArredondado, tintaBrilho);
      } else {
        final Paint tintaSombra = Paint()
          ..color = _cores.corTinta.withValues(
            alpha: 0.16,
          );

        canvas.drawRRect(corpoArredondado.shift(const Offset(0.0, 2.5)), tintaSombra);
      }

      final Paint tintaCorpo = Paint()..color = corDegrau;

      canvas.drawRRect(corpoArredondado, tintaCorpo);

      if (degrau.tipo == TipoDegrauPula.fragil) {
        final Paint tintaTrinca = Paint()
          ..color = _cores.corTinta.withValues(
            alpha: _cores.usaNeon ? 0.8 : 0.45,
          )
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;

        final Path trinca = Path()
          ..moveTo(retangulo.center.dx - 5.0, retangulo.top)
          ..lineTo(retangulo.center.dx, retangulo.center.dy)
          ..lineTo(retangulo.center.dx - 3.0, retangulo.bottom);

        canvas.drawPath(trinca, tintaTrinca);
      } else if (degrau.tipo == TipoDegrauPula.mola) {
        final double vlLarguraMola = (retangulo.width * 0.36).clamp(14.0, 24.0);
        final double vlAlturaMola = 8.0;
        final Rect baseMola = Rect.fromLTWH(
          retangulo.center.dx - (vlLarguraMola * 0.5),
          retangulo.top - vlAlturaMola,
          vlLarguraMola,
          vlAlturaMola,
        );

        final Paint tintaMola = Paint()..color = _cores.usaNeon ? _cores.corMagenta : _cores.corCoral;

        canvas.drawRRect(
          RRect.fromRectAndRadius(baseMola, const Radius.circular(4.0)),
          tintaMola,
        );
      }
    }
  }

  void _desenharRaposa(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    final double vlCentroX = _vlJogadorX * vlEscalaX;
    final double vlCentroY = _vlJogadorY * vlEscalaY;
    final double vlRaio = PulaDegrausRegras.vlRaioJogador * vlEscalaX;

    _desenharRaposaEmPosicao(canvas, Offset(vlCentroX, vlCentroY), vlRaio);

    if (_vlJogadorX < PulaDegrausRegras.vlRaioJogador * 2.0) {
      _desenharRaposaEmPosicao(canvas, Offset(vlCentroX + size.x, vlCentroY), vlRaio);
    } else if (_vlJogadorX > PulaDegrausRegras.vlLarguraArea - (PulaDegrausRegras.vlRaioJogador * 2.0)) {
      _desenharRaposaEmPosicao(canvas, Offset(vlCentroX - size.x, vlCentroY), vlRaio);
    }
  }

  void _desenharRaposaEmPosicao(Canvas canvas, Offset centro, double vlRaio) {
    final Color corRaposa = _cores.usaNeon ? _cores.corMagenta : _cores.corCoral;
    final Color corFocinho = _cores.usaNeon ? _cores.corTextoSobreDestaque : _cores.corSuperficie;
    final Color corOlho = _cores.usaNeon ? _cores.corFundo : _cores.corTinta;

    if (_cores.usaNeon) {
      final Paint tintaHalo = Paint()
        ..color = corRaposa.withValues(
          alpha: 0.34,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

      canvas.drawCircle(centro, vlRaio * 1.25, tintaHalo);
    } else {
      final Paint tintaSombra = Paint()
        ..color = _cores.corTinta.withValues(
          alpha: 0.18,
        );

      canvas.drawCircle(centro.translate(0.0, 2.5), vlRaio, tintaSombra);
    }

    final Paint tintaCorpo = Paint()..color = corRaposa;
    final Path orelhaEsquerda = Path()
      ..moveTo(centro.dx - (vlRaio * 0.72), centro.dy - (vlRaio * 0.25))
      ..lineTo(centro.dx - (vlRaio * 0.45), centro.dy - (vlRaio * 1.25))
      ..lineTo(centro.dx - (vlRaio * 0.08), centro.dy - (vlRaio * 0.6))
      ..close();

    final Path orelhaDireita = Path()
      ..moveTo(centro.dx + (vlRaio * 0.72), centro.dy - (vlRaio * 0.25))
      ..lineTo(centro.dx + (vlRaio * 0.45), centro.dy - (vlRaio * 1.25))
      ..lineTo(centro.dx + (vlRaio * 0.08), centro.dy - (vlRaio * 0.6))
      ..close();

    canvas.drawPath(orelhaEsquerda, tintaCorpo);
    canvas.drawPath(orelhaDireita, tintaCorpo);
    canvas.drawCircle(centro, vlRaio, tintaCorpo);

    final double vlDirecao = _olhandoDireita ? 1.0 : -1.0;
    final Paint tintaFocinho = Paint()..color = corFocinho;
    final Offset centroFocinho = Offset(centro.dx + (vlDirecao * vlRaio * 0.2), centro.dy + (vlRaio * 0.3));

    canvas.drawOval(
      Rect.fromCenter(
        center: centroFocinho,
        width: vlRaio * 1.05,
        height: vlRaio * 0.68,
      ),
      tintaFocinho,
    );

    final Paint tintaOlho = Paint()..color = corOlho;

    canvas.drawCircle(Offset(centro.dx - (vlRaio * 0.22) + (vlDirecao * vlRaio * 0.14), centro.dy - (vlRaio * 0.1)), vlRaio * 0.15, tintaOlho);
    canvas.drawCircle(Offset(centro.dx + (vlRaio * 0.32) + (vlDirecao * vlRaio * 0.14), centro.dy - (vlRaio * 0.1)), vlRaio * 0.15, tintaOlho);
    canvas.drawCircle(Offset(centro.dx + (vlDirecao * vlRaio * 0.28), centro.dy + (vlRaio * 0.26)), vlRaio * 0.13, tintaOlho);
  }

  void _desenharParticulas(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    final Color corBase = _cores.usaNeon ? _cores.corCoral : _cores.corSol;

    for (final _ParticulaQuebra particula in _listaParticula) {
      final double vlOpacidade = (particula.vlVidaRestante / _vlDuracaoParticula).clamp(0.0, 1.0);
      final Paint tintaParticula = Paint()
        ..color = corBase.withValues(
          alpha: vlOpacidade,
        );

      canvas.drawCircle(
        Offset(particula.vlX * vlEscalaX, particula.vlY * vlEscalaY),
        3.5 * vlOpacidade + 1.0,
        tintaParticula,
      );
    }
  }

  @override
  Color backgroundColor() {
    return Colors.transparent;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_pausado || _fimDeJogo || size.x <= 0.0) {
      return;
    }

    final double vlDeltaX = (event.localDelta.x / size.x) * 1.2;

    moverPorDeltaX(vlDeltaX);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_pausado || _fimDeJogo) {
      return;
    }

    for (int indice = _listaParticula.length - 1; indice >= 0; indice--) {
      final _ParticulaQuebra particula = _listaParticula[indice];

      particula.vlVidaRestante -= dt;

      if (particula.vlVidaRestante <= 0.0) {
        _listaParticula.removeAt(indice);
        continue;
      }

      particula.vlVelocidadeY += 2.2 * dt;
      particula.vlX += particula.vlVelocidadeX * dt;
      particula.vlY += particula.vlVelocidadeY * dt;
    }

    final ResultadoQuadroPula resultado = PulaDegrausRegras.avancarQuadro(
      listaDegrau: _listaDegrau,
      vlJogadorX: _vlJogadorX,
      vlJogadorY: _vlJogadorY,
      vlVelocidadeY: _vlVelocidadeY,
      vlAlturaMaxima: _vlAlturaMaxima,
      idProximoDegrau: _idProximoDegrau,
      vlDeltaTempo: dt,
      sorteio: _sorteio,
    );

    _listaDegrau = resultado.listaDegrau;
    _vlJogadorX = resultado.vlJogadorX;
    _vlJogadorY = resultado.vlJogadorY;
    _vlVelocidadeY = resultado.vlVelocidadeY;
    _vlAlturaMaxima = resultado.vlAlturaMaxima;
    _idProximoDegrau = resultado.idProximoDegrau;
    _fimDeJogo = resultado.fimDeJogo;

    if (resultado.pulouMola) {
      onPuloMola();
    } else if (resultado.quebrouDegrau) {
      if (resultado.vlPosicaoXQuebrado != null && resultado.vlPosicaoYQuebrado != null) {
        _gerarParticulasQuebra(resultado.vlPosicaoXQuebrado!, resultado.vlPosicaoYQuebrado!);
      }

      onQuebraDegrau();
    } else if (resultado.pulouNormal) {
      onPuloNormal();
    }

    if (resultado.vlPontuacao != _vlPontuacaoReportada) {
      _vlPontuacaoReportada = resultado.vlPontuacao;
      onAtualizarPontuacao(resultado.vlPontuacao);
    }

    if (resultado.fimDeJogo) {
      onFimDeJogo(resultado.vlPontuacao);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0.0 || size.y <= 0.0) {
      return;
    }

    final double vlEscalaX = size.x / PulaDegrausRegras.vlLarguraArea;
    final double vlEscalaY = size.y / PulaDegrausRegras.vlAlturaArea;

    _desenharFundo(canvas, Size(size.x, size.y));
    _desenharDegraus(canvas, vlEscalaX, vlEscalaY);
    _desenharParticulas(canvas, vlEscalaX, vlEscalaY);
    _desenharRaposa(canvas, vlEscalaX, vlEscalaY);
  }
}
