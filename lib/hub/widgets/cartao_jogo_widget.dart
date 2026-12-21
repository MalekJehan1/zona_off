import 'package:flutter/material.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class CartaoJogoWidget extends StatelessWidget {
  final VoidCallback? onTap;
  final JogoInfo jogo;
  final String dsRecorde;
  final bool possuiPartidaSalva;

  const CartaoJogoWidget({
    super.key,
    required this.onTap,
    required this.jogo,
    required this.dsRecorde,
    this.possuiPartidaSalva = false,
  });

  void _acionarToque() {
    if (!jogo.disponivel || onTap == null) {
      return;
    }

    onTap!();
  }

  Widget _montarSelo(ThemeData tema, String dsTexto, Color corFundo, Color corTexto) {
    return Positioned(
      top: 8.0,
      right: 8.0,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7.0,
          vertical: 3.0,
        ),
        decoration: BoxDecoration(
          color: corFundo,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Text(
          dsTexto,
          style: tema.textTheme.bodySmall?.copyWith(
            color: corTexto,
            fontSize: 9.0,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final List<Color> listaCorArte = jogo.buscarCoresCartao(cores);
    final String dsNome = cores.usaNeon ? jogo.nmJogo.toUpperCase() : jogo.nmJogo;

    return GestureDetector(
      onTap: jogo.disponivel ? () => _acionarToque() : null,
      child: Opacity(
        opacity: jogo.disponivel ? 1.0 : 0.72,
        child: Container(
          decoration: BoxDecoration(
            color: cores.corSuperficie,
            borderRadius: BorderRadius.circular(cores.vlRaioCartao),
            border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
            boxShadow: cores.usaNeon
                ? <BoxShadow>[BoxShadow(color: cores.corSombraEscura.withValues(alpha: 0.45), offset: const Offset(0.0, 8.0), blurRadius: 18.0)]
                : <BoxShadow>[
                    BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 5.0)),
                    BoxShadow(color: cores.corTinta.withValues(alpha: 0.06), offset: const Offset(0.0, 10.0), blurRadius: 16.0),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 94.0,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: cores.usaNeon
                            ? RadialGradient(center: const Alignment(0.0, 1.1), radius: 1.1, colors: <Color>[listaCorArte.first, cores.corArteFundoEscuro])
                            : LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: listaCorArte,
                              ),
                      ),
                    ),
                    Center(child: jogo.construtorMiniatura(context)),
                    if (!jogo.disponivel)
                      _montarSelo(
                        tema,
                        'EM BREVE',
                        cores.usaNeon ? cores.corMagenta : cores.corTinta,
                        cores.corTextoSobreDestaque,
                      )
                    else if (possuiPartidaSalva)
                      _montarSelo(
                        tema,
                        'CONTINUAR',
                        cores.usaNeon ? cores.corCiano : cores.corMenta,
                        cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12.0, 9.0, 12.0, 11.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(dsNome, style: tema.textTheme.titleMedium?.copyWith(fontSize: 14.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(
                      height: 2.0,
                    ),
                    Text(dsRecorde, style: tema.textTheme.bodySmall?.copyWith(fontSize: 11.0), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
