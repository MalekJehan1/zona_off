import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/catalogo/catalogo_jogos.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/componentes/seletor_opcao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/rotas/rotas.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/hub/hub_regras.dart';
import 'package:zona_off/hub/widgets/cartao_desafio_widget.dart';
import 'package:zona_off/hub/widgets/cartao_jogo_widget.dart';

class HubPage extends ConsumerWidget {
  const HubPage({super.key});

  static const List<OpcaoSeletor<CategoriaJogo>> _listaCategoria = <OpcaoSeletor<CategoriaJogo>>[
    OpcaoSeletor<CategoriaJogo>(valor: CategoriaJogo.todos, dsRotulo: 'Todos'),
    OpcaoSeletor<CategoriaJogo>(valor: CategoriaJogo.numeros, dsRotulo: 'Números'),
    OpcaoSeletor<CategoriaJogo>(valor: CategoriaJogo.logica, dsRotulo: 'Lógica'),
    OpcaoSeletor<CategoriaJogo>(valor: CategoriaJogo.classicos, dsRotulo: 'Clássicos'),
    OpcaoSeletor<CategoriaJogo>(valor: CategoriaJogo.acao, dsRotulo: 'Ação'),
  ];

  void _selecionarCategoria(WidgetRef ref, CategoriaJogo categoria) {
    ref.read(hubProvider.notifier).selecionarCategoria(categoria);
  }

  Future<void> _abrirJogo(BuildContext context, WidgetRef ref, JogoInfo jogo) async {
    if (!jogo.disponivel) {
      return;
    }

    await context.push(RotasApp.montarRotaJogo(jogo.idJogo));

    if (!context.mounted) {
      return;
    }

    ref.read(hubProvider.notifier).recarregarRecordes();
  }

  bool _verificarPartidaSalva(PartidaRepositorio partidaRepositorio, JogoInfo jogo) {
    final String? dsChavePartida = jogo.dsChavePartida;

    if (dsChavePartida == null) {
      return false;
    }

    return partidaRepositorio.verificarPartidaSalva(dsChavePartida);
  }

  List<JogoInfo> _filtrarJogos(CategoriaJogo categoria) {
    if (categoria == CategoriaJogo.todos) {
      return listaJogo;
    }

    final List<JogoInfo> listaFiltrada = <JogoInfo>[];

    for (final JogoInfo jogo in listaJogo) {
      if (jogo.categoria == categoria) {
        listaFiltrada.add(jogo);
      }
    }

    return listaFiltrada;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final HubEstado estado = ref.watch(hubProvider);
    final RecordeRepositorio repositorio = ref.watch(recordeRepositorioProvider);
    final PartidaRepositorio partidaRepositorio = ref.watch(partidaRepositorioProvider);
    final DateTime dtAgora = DateTime.now();
    final List<JogoInfo> listaDisponivel = listarJogosDisponiveis();
    final int indiceDesafio = HubRegras.escolherIndiceDesafioDoDia(dtAgora, listaDisponivel.length);
    final JogoInfo jogoDesafio = listaDisponivel[indiceDesafio];
    final List<JogoInfo> listaFiltrada = _filtrarJogos(estado.categoriaSelecionada);
    final String dsSaudacao = HubRegras.saudarPorHorario(dtAgora.hour);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 12.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44.0,
                      height: 44.0,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: cores.usaNeon
                            ? null
                            : LinearGradient(
                                colors: <Color>[cores.corSol, cores.corCoral],
                              ),
                        color: cores.usaNeon ? cores.corFundo : null,
                        borderRadius: BorderRadius.circular(16.0),
                        border: cores.usaNeon ? Border.all(color: cores.corMagenta, width: 1.5) : null,
                        boxShadow: cores.usaNeon
                            ? <BoxShadow>[BoxShadow(color: cores.corMagenta.withValues(alpha: 0.65), blurRadius: 14.0)]
                            : <BoxShadow>[BoxShadow(color: cores.corCoralEscuro, offset: const Offset(0.0, 4.0))],
                      ),
                      child: const Text(
                        '😺',
                        style: TextStyle(
                          fontSize: 22.0,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 12.0,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            dsSaudacao,
                            style: tema.textTheme.bodySmall,
                          ),
                          Text(cores.usaNeon ? 'BORA JOGAR?' : 'Bora jogar?', style: tema.textTheme.headlineMedium?.copyWith(fontSize: 22.0)),
                        ],
                      ),
                    ),
                    PilulaInfo(
                      dsTexto: '🔥 ${estado.qtDiaSequencia}',
                    ),
                  ],
                ),
                const SizedBox(
                  height: 16.0,
                ),
                CartaoDesafioWidget(
                  onJogar: () => _abrirJogo(context, ref, jogoDesafio),
                  jogo: jogoDesafio,
                ),
                const SizedBox(
                  height: 16.0,
                ),
                SeletorOpcao<CategoriaJogo>(
                  onSelecionar: (CategoriaJogo categoria) => _selecionarCategoria(ref, categoria),
                  listaOpcao: _listaCategoria,
                  valorSelecionado: estado.categoriaSelecionada,
                ),
                const SizedBox(
                  height: 8.0,
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18.0, 0.0, 18.0, 24.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14.0,
                crossAxisSpacing: 14.0,
                childAspectRatio: 0.96,
              ),
              delegate: SliverChildBuilderDelegate((BuildContext context, int indice) {
                final JogoInfo jogo = listaFiltrada[indice];

                return CartaoJogoWidget(
                  onTap: () => _abrirJogo(context, ref, jogo),
                  jogo: jogo,
                  dsRecorde: jogo.formatarRecorde(repositorio),
                  possuiPartidaSalva: _verificarPartidaSalva(partidaRepositorio, jogo),
                );
              }, childCount: listaFiltrada.length),
            ),
          ),
        ],
      ),
    );
  }
}
