import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/catalogo/catalogo_jogos.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/hub/hub_notifier.dart';

class RecordesPage extends ConsumerWidget {
  const RecordesPage({super.key});

  Widget _montarLinhaRecorde(BuildContext context, JogoInfo jogo, String dsRecorde) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final List<Color> listaCor = jogo.buscarCoresCartao(cores);

    return Container(
      margin: const EdgeInsets.only(
        bottom: 10.0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 13.0,
      ),
      decoration: BoxDecoration(
        color: cores.corSuperficie,
        borderRadius: BorderRadius.circular(16.0),
        border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        boxShadow: cores.usaNeon ? null : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 4.0))],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36.0,
            height: 36.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: listaCor,
              ),
              borderRadius: BorderRadius.circular(11.0),
            ),
            child: Text(
              jogo.dsEmoji,
              style: const TextStyle(
                fontSize: 18.0,
              ),
            ),
          ),
          const SizedBox(
            width: 12.0,
          ),
          Expanded(child: Text(cores.usaNeon ? jogo.nmJogo.toUpperCase() : jogo.nmJogo, style: tema.textTheme.bodyMedium)),
          const SizedBox(
            width: 8.0,
          ),
          Text(
            dsRecorde,
            style: tema.textTheme.bodySmall?.copyWith(color: cores.corDestaqueTexto, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    ref.watch(hubProvider);
    final RecordeRepositorio repositorio = ref.watch(recordeRepositorioProvider);
    final List<JogoInfo> listaDisponivel = listarJogosDisponiveis();
    final String dsTitulo = cores.usaNeon ? 'Recordes'.toUpperCase() : 'Recordes';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 24.0),
        children: <Widget>[
          Text(
            dsTitulo,
            style: tema.textTheme.headlineMedium,
          ),
          const SizedBox(
            height: 4.0,
          ),
          Text(
            'Tudo salvo no seu aparelho',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(
            height: 18.0,
          ),
          for (final JogoInfo jogo in listaDisponivel) _montarLinhaRecorde(context, jogo, jogo.formatarRecorde(repositorio)),
        ],
      ),
    );
  }
}
