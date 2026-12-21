import 'package:flutter/material.dart';

class CoresJogo extends ThemeExtension<CoresJogo> {
  final Color corFundo;
  final Color corManchaUm;
  final Color corManchaDois;
  final Color corManchaTres;
  final Color corGrade;
  final Color corSuperficie;
  final Color corSuperficieSecundaria;
  final Color corLinha;
  final Color corTinta;
  final Color corTintaSuave;
  final Color corCoral;
  final Color corCoralEscuro;
  final Color corVioleta;
  final Color corVioletaEscuro;
  final Color corMenta;
  final Color corMentaEscuro;
  final Color corSol;
  final Color corSolEscuro;
  final Color corCeu;
  final Color corCeuEscuro;
  final Color corRosa;
  final Color corRosaEscuro;
  final Color corCiano;
  final Color corMagenta;
  final Color corLima;
  final Color corSombraEscura;
  final Color corDestaqueTexto;
  final Color corHeroInicio;
  final Color corHeroFim;
  final Color corNavAtivoFundo;
  final Color corNavAtivoTexto;
  final Color corTextoSobreDestaque;
  final Color corFundoDesliza;
  final Color corPecaDesliza;
  final Color corPecaDeslizaTexto;
  final Color corDegrauDesliza;
  final Color corPecaDeslizaOkTexto;
  final Color corDegrauDeslizaOk;
  final Color corArteFundoEscuro;
  final Color corCartaoDeslizaInicio;
  final Color corCartaoDeslizaFim;
  final Color corCartao2048Inicio;
  final Color corCartao2048Fim;
  final Color corCartaoSudokuInicio;
  final Color corCartaoSudokuFim;
  final Color corCartaoVelhaInicio;
  final Color corCartaoVelhaFim;
  final Color corCartaoMemoriaInicio;
  final Color corCartaoMemoriaFim;
  final Color corCartaoTubosInicio;
  final Color corCartaoTubosFim;
  final Color corCartaoBlocosInicio;
  final Color corCartaoBlocosFim;
  final Color corCartaoLigaCoresInicio;
  final Color corCartaoLigaCoresFim;
  final Color corCartaoCobrinhaInicio;
  final Color corCartaoCobrinhaFim;
  final Color corCartaoEstacionamentoInicio;
  final Color corCartaoEstacionamentoFim;
  final Color corCartaoParafusosInicio;
  final Color corCartaoParafusosFim;
  final Color corCartaoHexagonosInicio;
  final Color corCartaoHexagonosFim;
  final Color corCartaoLabirintoVelozInicio;
  final Color corCartaoLabirintoVelozFim;
  final Color corCartaoPulaDegrausInicio;
  final Color corCartaoPulaDegrausFim;
  final Color corFundoCobrinha;
  final Color corGradeCobrinha;
  final Color corSombraCobrinha;
  final Color corCabecaCobrinha;
  final Color corOlhoCobrinha;
  final Color corCartaoQuebraTijolosInicio;
  final Color corCartaoQuebraTijolosFim;
  final Color corCartaoEmBreve;
  final double vlDegrau;
  final double vlBordaNeon;
  final double vlBrilho;
  final double vlRaioCartao;
  final double vlRaioBotao;
  final bool usaNeon;

  const CoresJogo({
    required this.corFundo,
    required this.corManchaUm,
    required this.corManchaDois,
    required this.corManchaTres,
    required this.corGrade,
    required this.corSuperficie,
    required this.corSuperficieSecundaria,
    required this.corLinha,
    required this.corTinta,
    required this.corTintaSuave,
    required this.corCoral,
    required this.corCoralEscuro,
    required this.corVioleta,
    required this.corVioletaEscuro,
    required this.corMenta,
    required this.corMentaEscuro,
    required this.corSol,
    required this.corSolEscuro,
    required this.corCeu,
    required this.corCeuEscuro,
    required this.corRosa,
    required this.corRosaEscuro,
    required this.corCiano,
    required this.corMagenta,
    required this.corLima,
    required this.corSombraEscura,
    required this.corDestaqueTexto,
    required this.corHeroInicio,
    required this.corHeroFim,
    required this.corNavAtivoFundo,
    required this.corNavAtivoTexto,
    required this.corTextoSobreDestaque,
    required this.corFundoDesliza,
    required this.corPecaDesliza,
    required this.corPecaDeslizaTexto,
    required this.corDegrauDesliza,
    required this.corPecaDeslizaOkTexto,
    required this.corDegrauDeslizaOk,
    required this.corArteFundoEscuro,
    required this.corCartaoDeslizaInicio,
    required this.corCartaoDeslizaFim,
    required this.corCartao2048Inicio,
    required this.corCartao2048Fim,
    required this.corCartaoSudokuInicio,
    required this.corCartaoSudokuFim,
    required this.corCartaoVelhaInicio,
    required this.corCartaoVelhaFim,
    required this.corCartaoMemoriaInicio,
    required this.corCartaoMemoriaFim,
    required this.corCartaoTubosInicio,
    required this.corCartaoTubosFim,
    required this.corCartaoBlocosInicio,
    required this.corCartaoBlocosFim,
    required this.corCartaoLigaCoresInicio,
    required this.corCartaoLigaCoresFim,
    required this.corCartaoCobrinhaInicio,
    required this.corCartaoCobrinhaFim,
    required this.corCartaoEstacionamentoInicio,
    required this.corCartaoEstacionamentoFim,
    required this.corCartaoParafusosInicio,
    required this.corCartaoParafusosFim,
    required this.corCartaoHexagonosInicio,
    required this.corCartaoHexagonosFim,
    required this.corCartaoLabirintoVelozInicio,
    required this.corCartaoLabirintoVelozFim,
    required this.corCartaoPulaDegrausInicio,
    required this.corCartaoPulaDegrausFim,
    required this.corFundoCobrinha,
    required this.corGradeCobrinha,
    required this.corSombraCobrinha,
    required this.corCabecaCobrinha,
    required this.corOlhoCobrinha,
    required this.corCartaoQuebraTijolosInicio,
    required this.corCartaoQuebraTijolosFim,
    required this.corCartaoEmBreve,
    required this.vlDegrau,
    required this.vlBordaNeon,
    required this.vlBrilho,
    required this.vlRaioCartao,
    required this.vlRaioBotao,
    required this.usaNeon,
  });

  static const CoresJogo claro = CoresJogo(
    corFundo: Color(0xFFFFF8F1),
    corManchaUm: Color(0xFFFFE0EC),
    corManchaDois: Color(0xFFE3DCFF),
    corManchaTres: Color(0xFFD8F6EC),
    corGrade: Color(0x00000000),
    corSuperficie: Color(0xFFFFFFFF),
    corSuperficieSecundaria: Color(0xFFF6F2FF),
    corLinha: Color(0xFFECE6F7),
    corTinta: Color(0xFF2B2140),
    corTintaSuave: Color(0xFF6F6690),
    corCoral: Color(0xFFFF6B5B),
    corCoralEscuro: Color(0xFFE04A3A),
    corVioleta: Color(0xFF7B5CFF),
    corVioletaEscuro: Color(0xFF5A3DE0),
    corMenta: Color(0xFF22C993),
    corMentaEscuro: Color(0xFF12A477),
    corSol: Color(0xFFFFBF2E),
    corSolEscuro: Color(0xFFE09A00),
    corCeu: Color(0xFF34AAFF),
    corCeuEscuro: Color(0xFF1585D8),
    corRosa: Color(0xFFFF5FA8),
    corRosaEscuro: Color(0xFFDB3A86),
    corCiano: Color(0xFF34AAFF),
    corMagenta: Color(0xFFFF5FA8),
    corLima: Color(0xFF22C993),
    corSombraEscura: Color(0xFF120C20),
    corDestaqueTexto: Color(0xFF7B5CFF),
    corHeroInicio: Color(0xFF8B6BFF),
    corHeroFim: Color(0xFF6A4CF5),
    corNavAtivoFundo: Color(0xFFF0EBFF),
    corNavAtivoTexto: Color(0xFF7B5CFF),
    corTextoSobreDestaque: Color(0xFFFFFFFF),
    corFundoDesliza: Color(0xFFFFE9C9),
    corPecaDesliza: Color(0xFFFFFFFF),
    corPecaDeslizaTexto: Color(0xFFFF6B5B),
    corDegrauDesliza: Color(0xFFF1C98F),
    corPecaDeslizaOkTexto: Color(0xFF22C993),
    corDegrauDeslizaOk: Color(0xFF9FE6CC),
    corArteFundoEscuro: Color(0xFF100D26),
    corCartaoDeslizaInicio: Color(0xFFFFE1A8),
    corCartaoDeslizaFim: Color(0xFFFFC178),
    corCartao2048Inicio: Color(0xFFFFD0B5),
    corCartao2048Fim: Color(0xFFFF9E7D),
    corCartaoSudokuInicio: Color(0xFFC4E4FF),
    corCartaoSudokuFim: Color(0xFF86C5FF),
    corCartaoVelhaInicio: Color(0xFFFFB3A8),
    corCartaoVelhaFim: Color(0xFFFF8A7A),
    corCartaoMemoriaInicio: Color(0xFFD6CCFF),
    corCartaoMemoriaFim: Color(0xFFB3A2FF),
    corCartaoTubosInicio: Color(0xFF9FDCFF),
    corCartaoTubosFim: Color(0xFF5FBFFF),
    corCartaoBlocosInicio: Color(0xFFC7B8FF),
    corCartaoBlocosFim: Color(0xFF9D85FF),
    corCartaoLigaCoresInicio: Color(0xFFFFC2DD),
    corCartaoLigaCoresFim: Color(0xFFFF8FC0),
    corCartaoCobrinhaInicio: Color(0xFF7EE8C4),
    corCartaoCobrinhaFim: Color(0xFF22C993),
    corCartaoEstacionamentoInicio: Color(0xFFFFE1A8),
    corCartaoEstacionamentoFim: Color(0xFFFFB76B),
    corCartaoParafusosInicio: Color(0xFFE1DCEF),
    corCartaoParafusosFim: Color(0xFFC3B5E8),
    corCartaoHexagonosInicio: Color(0xFF9FDCFF),
    corCartaoHexagonosFim: Color(0xFF5BC2FF),
    corCartaoLabirintoVelozInicio: Color(0xFFFFC2DD),
    corCartaoLabirintoVelozFim: Color(0xFFFF8FC0),
    corCartaoPulaDegrausInicio: Color(0xFF7EE8C4),
    corCartaoPulaDegrausFim: Color(0xFF39D2A2),
    corFundoCobrinha: Color(0xFFEAFAF3),
    corGradeCobrinha: Color(0xFFDCF5EA),
    corSombraCobrinha: Color(0xFF12A477),
    corCabecaCobrinha: Color(0xFF22C993),
    corOlhoCobrinha: Color(0xFF2B2140),
    corCartaoQuebraTijolosInicio: Color(0xFFFFB3A8),
    corCartaoQuebraTijolosFim: Color(0xFFFF7A6B),
    corCartaoEmBreve: Color(0xFFEAE3F5),
    vlDegrau: 5.0,
    vlBordaNeon: 0.0,
    vlBrilho: 0.0,
    vlRaioCartao: 22.0,
    vlRaioBotao: 16.0,
    usaNeon: false,
  );

  static const CoresJogo escuro = CoresJogo(
    corFundo: Color(0xFF0B0920),
    corManchaUm: Color(0x47FF3CAC),
    corManchaDois: Color(0x3822E6FF),
    corManchaTres: Color(0x28A855FF),
    corGrade: Color(0x0D22E6FF),
    corSuperficie: Color(0xFF15122F),
    corSuperficieSecundaria: Color(0xFF120F2A),
    corLinha: Color(0xFF2E2862),
    corTinta: Color(0xFFEEF0FF),
    corTintaSuave: Color(0xFF8B88B8),
    corCoral: Color(0xFFFF3CAC),
    corCoralEscuro: Color(0xFFCC2888),
    corVioleta: Color(0xFFA855FF),
    corVioletaEscuro: Color(0xFF7A2ED0),
    corMenta: Color(0xFFB6FF3C),
    corMentaEscuro: Color(0xFF82C419),
    corSol: Color(0xFF22E6FF),
    corSolEscuro: Color(0xFF13A8BC),
    corCeu: Color(0xFF22E6FF),
    corCeuEscuro: Color(0xFF13A8BC),
    corRosa: Color(0xFFFF3CAC),
    corRosaEscuro: Color(0xFFCC2888),
    corCiano: Color(0xFF22E6FF),
    corMagenta: Color(0xFFFF3CAC),
    corLima: Color(0xFFB6FF3C),
    corSombraEscura: Color(0xFF050409),
    corDestaqueTexto: Color(0xFF22E6FF),
    corHeroInicio: Color(0xFF2B0F5E),
    corHeroFim: Color(0xFF12082E),
    corNavAtivoFundo: Color(0x00000000),
    corNavAtivoTexto: Color(0xFF22E6FF),
    corTextoSobreDestaque: Color(0xFFFFFFFF),
    corFundoDesliza: Color(0xFF0B0920),
    corPecaDesliza: Color(0xFF17133A),
    corPecaDeslizaTexto: Color(0xFFFF3CAC),
    corDegrauDesliza: Color(0xFFFF3CAC),
    corPecaDeslizaOkTexto: Color(0xFFB6FF3C),
    corDegrauDeslizaOk: Color(0xFFB6FF3C),
    corArteFundoEscuro: Color(0xFF100D26),
    corCartaoDeslizaInicio: Color(0x8CA855FF),
    corCartaoDeslizaFim: Color(0xFF100D26),
    corCartao2048Inicio: Color(0x8CA855FF),
    corCartao2048Fim: Color(0xFF100D26),
    corCartaoSudokuInicio: Color(0x8CA855FF),
    corCartaoSudokuFim: Color(0xFF100D26),
    corCartaoVelhaInicio: Color(0x8CA855FF),
    corCartaoVelhaFim: Color(0xFF100D26),
    corCartaoMemoriaInicio: Color(0x8CA855FF),
    corCartaoMemoriaFim: Color(0xFF100D26),
    corCartaoTubosInicio: Color(0x8CA855FF),
    corCartaoTubosFim: Color(0xFF100D26),
    corCartaoBlocosInicio: Color(0x8CA855FF),
    corCartaoBlocosFim: Color(0xFF100D26),
    corCartaoLigaCoresInicio: Color(0x8CA855FF),
    corCartaoLigaCoresFim: Color(0xFF100D26),
    corCartaoCobrinhaInicio: Color(0x8CA855FF),
    corCartaoCobrinhaFim: Color(0xFF100D26),
    corCartaoEstacionamentoInicio: Color(0x8CA855FF),
    corCartaoEstacionamentoFim: Color(0xFF100D26),
    corCartaoParafusosInicio: Color(0x8CA855FF),
    corCartaoParafusosFim: Color(0xFF100D26),
    corCartaoHexagonosInicio: Color(0x8C22E6FF),
    corCartaoHexagonosFim: Color(0xFF100D26),
    corCartaoLabirintoVelozInicio: Color(0x8CFF3CAC),
    corCartaoLabirintoVelozFim: Color(0xFF100D26),
    corCartaoPulaDegrausInicio: Color(0x8CB6FF3C),
    corCartaoPulaDegrausFim: Color(0xFF100D26),
    corFundoCobrinha: Color(0xFF0B0920),
    corGradeCobrinha: Color(0xFF110E2C),
    corSombraCobrinha: Color(0x00000000),
    corCabecaCobrinha: Color(0xFFB6FF3C),
    corOlhoCobrinha: Color(0xFF0B0920),
    corCartaoQuebraTijolosInicio: Color(0x8CA855FF),
    corCartaoQuebraTijolosFim: Color(0xFF100D26),
    corCartaoEmBreve: Color(0xFF15122F),
    vlDegrau: 0.0,
    vlBordaNeon: 1.5,
    vlBrilho: 18.0,
    vlRaioCartao: 22.0,
    vlRaioBotao: 16.0,
    usaNeon: true,
  );

  @override
  CoresJogo copyWith({
    Color? corFundo,
    Color? corManchaUm,
    Color? corManchaDois,
    Color? corManchaTres,
    Color? corGrade,
    Color? corSuperficie,
    Color? corSuperficieSecundaria,
    Color? corLinha,
    Color? corTinta,
    Color? corTintaSuave,
    Color? corCoral,
    Color? corCoralEscuro,
    Color? corVioleta,
    Color? corVioletaEscuro,
    Color? corMenta,
    Color? corMentaEscuro,
    Color? corSol,
    Color? corSolEscuro,
    Color? corCeu,
    Color? corCeuEscuro,
    Color? corRosa,
    Color? corRosaEscuro,
    Color? corCiano,
    Color? corMagenta,
    Color? corLima,
    Color? corSombraEscura,
    Color? corDestaqueTexto,
    Color? corHeroInicio,
    Color? corHeroFim,
    Color? corNavAtivoFundo,
    Color? corNavAtivoTexto,
    Color? corTextoSobreDestaque,
    Color? corFundoDesliza,
    Color? corPecaDesliza,
    Color? corPecaDeslizaTexto,
    Color? corDegrauDesliza,
    Color? corPecaDeslizaOkTexto,
    Color? corDegrauDeslizaOk,
    Color? corArteFundoEscuro,
    Color? corCartaoDeslizaInicio,
    Color? corCartaoDeslizaFim,
    Color? corCartao2048Inicio,
    Color? corCartao2048Fim,
    Color? corCartaoSudokuInicio,
    Color? corCartaoSudokuFim,
    Color? corCartaoVelhaInicio,
    Color? corCartaoVelhaFim,
    Color? corCartaoMemoriaInicio,
    Color? corCartaoMemoriaFim,
    Color? corCartaoTubosInicio,
    Color? corCartaoTubosFim,
    Color? corCartaoBlocosInicio,
    Color? corCartaoBlocosFim,
    Color? corCartaoLigaCoresInicio,
    Color? corCartaoLigaCoresFim,
    Color? corCartaoCobrinhaInicio,
    Color? corCartaoCobrinhaFim,
    Color? corCartaoEstacionamentoInicio,
    Color? corCartaoEstacionamentoFim,
    Color? corCartaoParafusosInicio,
    Color? corCartaoParafusosFim,
    Color? corCartaoHexagonosInicio,
    Color? corCartaoHexagonosFim,
    Color? corCartaoLabirintoVelozInicio,
    Color? corCartaoLabirintoVelozFim,
    Color? corCartaoPulaDegrausInicio,
    Color? corCartaoPulaDegrausFim,
    Color? corFundoCobrinha,
    Color? corGradeCobrinha,
    Color? corSombraCobrinha,
    Color? corCabecaCobrinha,
    Color? corOlhoCobrinha,
    Color? corCartaoQuebraTijolosInicio,
    Color? corCartaoQuebraTijolosFim,
    Color? corCartaoEmBreve,
    double? vlDegrau,
    double? vlBordaNeon,
    double? vlBrilho,
    double? vlRaioCartao,
    double? vlRaioBotao,
    bool? usaNeon,
  }) {
    return CoresJogo(
      corFundo: corFundo ?? this.corFundo,
      corManchaUm: corManchaUm ?? this.corManchaUm,
      corManchaDois: corManchaDois ?? this.corManchaDois,
      corManchaTres: corManchaTres ?? this.corManchaTres,
      corGrade: corGrade ?? this.corGrade,
      corSuperficie: corSuperficie ?? this.corSuperficie,
      corSuperficieSecundaria: corSuperficieSecundaria ?? this.corSuperficieSecundaria,
      corLinha: corLinha ?? this.corLinha,
      corTinta: corTinta ?? this.corTinta,
      corTintaSuave: corTintaSuave ?? this.corTintaSuave,
      corCoral: corCoral ?? this.corCoral,
      corCoralEscuro: corCoralEscuro ?? this.corCoralEscuro,
      corVioleta: corVioleta ?? this.corVioleta,
      corVioletaEscuro: corVioletaEscuro ?? this.corVioletaEscuro,
      corMenta: corMenta ?? this.corMenta,
      corMentaEscuro: corMentaEscuro ?? this.corMentaEscuro,
      corSol: corSol ?? this.corSol,
      corSolEscuro: corSolEscuro ?? this.corSolEscuro,
      corCeu: corCeu ?? this.corCeu,
      corCeuEscuro: corCeuEscuro ?? this.corCeuEscuro,
      corRosa: corRosa ?? this.corRosa,
      corRosaEscuro: corRosaEscuro ?? this.corRosaEscuro,
      corCiano: corCiano ?? this.corCiano,
      corMagenta: corMagenta ?? this.corMagenta,
      corLima: corLima ?? this.corLima,
      corSombraEscura: corSombraEscura ?? this.corSombraEscura,
      corDestaqueTexto: corDestaqueTexto ?? this.corDestaqueTexto,
      corHeroInicio: corHeroInicio ?? this.corHeroInicio,
      corHeroFim: corHeroFim ?? this.corHeroFim,
      corNavAtivoFundo: corNavAtivoFundo ?? this.corNavAtivoFundo,
      corNavAtivoTexto: corNavAtivoTexto ?? this.corNavAtivoTexto,
      corTextoSobreDestaque: corTextoSobreDestaque ?? this.corTextoSobreDestaque,
      corFundoDesliza: corFundoDesliza ?? this.corFundoDesliza,
      corPecaDesliza: corPecaDesliza ?? this.corPecaDesliza,
      corPecaDeslizaTexto: corPecaDeslizaTexto ?? this.corPecaDeslizaTexto,
      corDegrauDesliza: corDegrauDesliza ?? this.corDegrauDesliza,
      corPecaDeslizaOkTexto: corPecaDeslizaOkTexto ?? this.corPecaDeslizaOkTexto,
      corDegrauDeslizaOk: corDegrauDeslizaOk ?? this.corDegrauDeslizaOk,
      corArteFundoEscuro: corArteFundoEscuro ?? this.corArteFundoEscuro,
      corCartaoDeslizaInicio: corCartaoDeslizaInicio ?? this.corCartaoDeslizaInicio,
      corCartaoDeslizaFim: corCartaoDeslizaFim ?? this.corCartaoDeslizaFim,
      corCartao2048Inicio: corCartao2048Inicio ?? this.corCartao2048Inicio,
      corCartao2048Fim: corCartao2048Fim ?? this.corCartao2048Fim,
      corCartaoSudokuInicio: corCartaoSudokuInicio ?? this.corCartaoSudokuInicio,
      corCartaoSudokuFim: corCartaoSudokuFim ?? this.corCartaoSudokuFim,
      corCartaoVelhaInicio: corCartaoVelhaInicio ?? this.corCartaoVelhaInicio,
      corCartaoVelhaFim: corCartaoVelhaFim ?? this.corCartaoVelhaFim,
      corCartaoMemoriaInicio: corCartaoMemoriaInicio ?? this.corCartaoMemoriaInicio,
      corCartaoMemoriaFim: corCartaoMemoriaFim ?? this.corCartaoMemoriaFim,
      corCartaoTubosInicio: corCartaoTubosInicio ?? this.corCartaoTubosInicio,
      corCartaoTubosFim: corCartaoTubosFim ?? this.corCartaoTubosFim,
      corCartaoBlocosInicio: corCartaoBlocosInicio ?? this.corCartaoBlocosInicio,
      corCartaoBlocosFim: corCartaoBlocosFim ?? this.corCartaoBlocosFim,
      corCartaoLigaCoresInicio: corCartaoLigaCoresInicio ?? this.corCartaoLigaCoresInicio,
      corCartaoLigaCoresFim: corCartaoLigaCoresFim ?? this.corCartaoLigaCoresFim,
      corCartaoCobrinhaInicio: corCartaoCobrinhaInicio ?? this.corCartaoCobrinhaInicio,
      corCartaoCobrinhaFim: corCartaoCobrinhaFim ?? this.corCartaoCobrinhaFim,
      corCartaoEstacionamentoInicio: corCartaoEstacionamentoInicio ?? this.corCartaoEstacionamentoInicio,
      corCartaoEstacionamentoFim: corCartaoEstacionamentoFim ?? this.corCartaoEstacionamentoFim,
      corCartaoParafusosInicio: corCartaoParafusosInicio ?? this.corCartaoParafusosInicio,
      corCartaoParafusosFim: corCartaoParafusosFim ?? this.corCartaoParafusosFim,
      corCartaoHexagonosInicio: corCartaoHexagonosInicio ?? this.corCartaoHexagonosInicio,
      corCartaoHexagonosFim: corCartaoHexagonosFim ?? this.corCartaoHexagonosFim,
      corCartaoLabirintoVelozInicio: corCartaoLabirintoVelozInicio ?? this.corCartaoLabirintoVelozInicio,
      corCartaoLabirintoVelozFim: corCartaoLabirintoVelozFim ?? this.corCartaoLabirintoVelozFim,
      corCartaoPulaDegrausInicio: corCartaoPulaDegrausInicio ?? this.corCartaoPulaDegrausInicio,
      corCartaoPulaDegrausFim: corCartaoPulaDegrausFim ?? this.corCartaoPulaDegrausFim,
      corFundoCobrinha: corFundoCobrinha ?? this.corFundoCobrinha,
      corGradeCobrinha: corGradeCobrinha ?? this.corGradeCobrinha,
      corSombraCobrinha: corSombraCobrinha ?? this.corSombraCobrinha,
      corCabecaCobrinha: corCabecaCobrinha ?? this.corCabecaCobrinha,
      corOlhoCobrinha: corOlhoCobrinha ?? this.corOlhoCobrinha,
      corCartaoQuebraTijolosInicio: corCartaoQuebraTijolosInicio ?? this.corCartaoQuebraTijolosInicio,
      corCartaoQuebraTijolosFim: corCartaoQuebraTijolosFim ?? this.corCartaoQuebraTijolosFim,
      corCartaoEmBreve: corCartaoEmBreve ?? this.corCartaoEmBreve,
      vlDegrau: vlDegrau ?? this.vlDegrau,
      vlBordaNeon: vlBordaNeon ?? this.vlBordaNeon,
      vlBrilho: vlBrilho ?? this.vlBrilho,
      vlRaioCartao: vlRaioCartao ?? this.vlRaioCartao,
      vlRaioBotao: vlRaioBotao ?? this.vlRaioBotao,
      usaNeon: usaNeon ?? this.usaNeon,
    );
  }

  @override
  CoresJogo lerp(ThemeExtension<CoresJogo>? other, double t) {
    if (other is! CoresJogo) {
      return this;
    }

    return CoresJogo(
      corFundo: Color.lerp(corFundo, other.corFundo, t) ?? corFundo,
      corManchaUm: Color.lerp(corManchaUm, other.corManchaUm, t) ?? corManchaUm,
      corManchaDois: Color.lerp(corManchaDois, other.corManchaDois, t) ?? corManchaDois,
      corManchaTres: Color.lerp(corManchaTres, other.corManchaTres, t) ?? corManchaTres,
      corGrade: Color.lerp(corGrade, other.corGrade, t) ?? corGrade,
      corSuperficie: Color.lerp(corSuperficie, other.corSuperficie, t) ?? corSuperficie,
      corSuperficieSecundaria: Color.lerp(corSuperficieSecundaria, other.corSuperficieSecundaria, t) ?? corSuperficieSecundaria,
      corLinha: Color.lerp(corLinha, other.corLinha, t) ?? corLinha,
      corTinta: Color.lerp(corTinta, other.corTinta, t) ?? corTinta,
      corTintaSuave: Color.lerp(corTintaSuave, other.corTintaSuave, t) ?? corTintaSuave,
      corCoral: Color.lerp(corCoral, other.corCoral, t) ?? corCoral,
      corCoralEscuro: Color.lerp(corCoralEscuro, other.corCoralEscuro, t) ?? corCoralEscuro,
      corVioleta: Color.lerp(corVioleta, other.corVioleta, t) ?? corVioleta,
      corVioletaEscuro: Color.lerp(corVioletaEscuro, other.corVioletaEscuro, t) ?? corVioletaEscuro,
      corMenta: Color.lerp(corMenta, other.corMenta, t) ?? corMenta,
      corMentaEscuro: Color.lerp(corMentaEscuro, other.corMentaEscuro, t) ?? corMentaEscuro,
      corSol: Color.lerp(corSol, other.corSol, t) ?? corSol,
      corSolEscuro: Color.lerp(corSolEscuro, other.corSolEscuro, t) ?? corSolEscuro,
      corCeu: Color.lerp(corCeu, other.corCeu, t) ?? corCeu,
      corCeuEscuro: Color.lerp(corCeuEscuro, other.corCeuEscuro, t) ?? corCeuEscuro,
      corRosa: Color.lerp(corRosa, other.corRosa, t) ?? corRosa,
      corRosaEscuro: Color.lerp(corRosaEscuro, other.corRosaEscuro, t) ?? corRosaEscuro,
      corCiano: Color.lerp(corCiano, other.corCiano, t) ?? corCiano,
      corMagenta: Color.lerp(corMagenta, other.corMagenta, t) ?? corMagenta,
      corLima: Color.lerp(corLima, other.corLima, t) ?? corLima,
      corSombraEscura: Color.lerp(corSombraEscura, other.corSombraEscura, t) ?? corSombraEscura,
      corDestaqueTexto: Color.lerp(corDestaqueTexto, other.corDestaqueTexto, t) ?? corDestaqueTexto,
      corHeroInicio: Color.lerp(corHeroInicio, other.corHeroInicio, t) ?? corHeroInicio,
      corHeroFim: Color.lerp(corHeroFim, other.corHeroFim, t) ?? corHeroFim,
      corNavAtivoFundo: Color.lerp(corNavAtivoFundo, other.corNavAtivoFundo, t) ?? corNavAtivoFundo,
      corNavAtivoTexto: Color.lerp(corNavAtivoTexto, other.corNavAtivoTexto, t) ?? corNavAtivoTexto,
      corTextoSobreDestaque: Color.lerp(corTextoSobreDestaque, other.corTextoSobreDestaque, t) ?? corTextoSobreDestaque,
      corFundoDesliza: Color.lerp(corFundoDesliza, other.corFundoDesliza, t) ?? corFundoDesliza,
      corPecaDesliza: Color.lerp(corPecaDesliza, other.corPecaDesliza, t) ?? corPecaDesliza,
      corPecaDeslizaTexto: Color.lerp(corPecaDeslizaTexto, other.corPecaDeslizaTexto, t) ?? corPecaDeslizaTexto,
      corDegrauDesliza: Color.lerp(corDegrauDesliza, other.corDegrauDesliza, t) ?? corDegrauDesliza,
      corPecaDeslizaOkTexto: Color.lerp(corPecaDeslizaOkTexto, other.corPecaDeslizaOkTexto, t) ?? corPecaDeslizaOkTexto,
      corDegrauDeslizaOk: Color.lerp(corDegrauDeslizaOk, other.corDegrauDeslizaOk, t) ?? corDegrauDeslizaOk,
      corArteFundoEscuro: Color.lerp(corArteFundoEscuro, other.corArteFundoEscuro, t) ?? corArteFundoEscuro,
      corCartaoDeslizaInicio: Color.lerp(corCartaoDeslizaInicio, other.corCartaoDeslizaInicio, t) ?? corCartaoDeslizaInicio,
      corCartaoDeslizaFim: Color.lerp(corCartaoDeslizaFim, other.corCartaoDeslizaFim, t) ?? corCartaoDeslizaFim,
      corCartao2048Inicio: Color.lerp(corCartao2048Inicio, other.corCartao2048Inicio, t) ?? corCartao2048Inicio,
      corCartao2048Fim: Color.lerp(corCartao2048Fim, other.corCartao2048Fim, t) ?? corCartao2048Fim,
      corCartaoSudokuInicio: Color.lerp(corCartaoSudokuInicio, other.corCartaoSudokuInicio, t) ?? corCartaoSudokuInicio,
      corCartaoSudokuFim: Color.lerp(corCartaoSudokuFim, other.corCartaoSudokuFim, t) ?? corCartaoSudokuFim,
      corCartaoVelhaInicio: Color.lerp(corCartaoVelhaInicio, other.corCartaoVelhaInicio, t) ?? corCartaoVelhaInicio,
      corCartaoVelhaFim: Color.lerp(corCartaoVelhaFim, other.corCartaoVelhaFim, t) ?? corCartaoVelhaFim,
      corCartaoMemoriaInicio: Color.lerp(corCartaoMemoriaInicio, other.corCartaoMemoriaInicio, t) ?? corCartaoMemoriaInicio,
      corCartaoMemoriaFim: Color.lerp(corCartaoMemoriaFim, other.corCartaoMemoriaFim, t) ?? corCartaoMemoriaFim,
      corCartaoTubosInicio: Color.lerp(corCartaoTubosInicio, other.corCartaoTubosInicio, t) ?? corCartaoTubosInicio,
      corCartaoTubosFim: Color.lerp(corCartaoTubosFim, other.corCartaoTubosFim, t) ?? corCartaoTubosFim,
      corCartaoBlocosInicio: Color.lerp(corCartaoBlocosInicio, other.corCartaoBlocosInicio, t) ?? corCartaoBlocosInicio,
      corCartaoBlocosFim: Color.lerp(corCartaoBlocosFim, other.corCartaoBlocosFim, t) ?? corCartaoBlocosFim,
      corCartaoLigaCoresInicio: Color.lerp(corCartaoLigaCoresInicio, other.corCartaoLigaCoresInicio, t) ?? corCartaoLigaCoresInicio,
      corCartaoLigaCoresFim: Color.lerp(corCartaoLigaCoresFim, other.corCartaoLigaCoresFim, t) ?? corCartaoLigaCoresFim,
      corCartaoCobrinhaInicio: Color.lerp(corCartaoCobrinhaInicio, other.corCartaoCobrinhaInicio, t) ?? corCartaoCobrinhaInicio,
      corCartaoCobrinhaFim: Color.lerp(corCartaoCobrinhaFim, other.corCartaoCobrinhaFim, t) ?? corCartaoCobrinhaFim,
      corCartaoEstacionamentoInicio: Color.lerp(corCartaoEstacionamentoInicio, other.corCartaoEstacionamentoInicio, t) ?? corCartaoEstacionamentoInicio,
      corCartaoEstacionamentoFim: Color.lerp(corCartaoEstacionamentoFim, other.corCartaoEstacionamentoFim, t) ?? corCartaoEstacionamentoFim,
      corCartaoParafusosInicio: Color.lerp(corCartaoParafusosInicio, other.corCartaoParafusosInicio, t) ?? corCartaoParafusosInicio,
      corCartaoParafusosFim: Color.lerp(corCartaoParafusosFim, other.corCartaoParafusosFim, t) ?? corCartaoParafusosFim,
      corCartaoHexagonosInicio: Color.lerp(corCartaoHexagonosInicio, other.corCartaoHexagonosInicio, t) ?? corCartaoHexagonosInicio,
      corCartaoHexagonosFim: Color.lerp(corCartaoHexagonosFim, other.corCartaoHexagonosFim, t) ?? corCartaoHexagonosFim,
      corCartaoLabirintoVelozInicio: Color.lerp(corCartaoLabirintoVelozInicio, other.corCartaoLabirintoVelozInicio, t) ?? corCartaoLabirintoVelozInicio,
      corCartaoLabirintoVelozFim: Color.lerp(corCartaoLabirintoVelozFim, other.corCartaoLabirintoVelozFim, t) ?? corCartaoLabirintoVelozFim,
      corCartaoPulaDegrausInicio: Color.lerp(corCartaoPulaDegrausInicio, other.corCartaoPulaDegrausInicio, t) ?? corCartaoPulaDegrausInicio,
      corCartaoPulaDegrausFim: Color.lerp(corCartaoPulaDegrausFim, other.corCartaoPulaDegrausFim, t) ?? corCartaoPulaDegrausFim,
      corFundoCobrinha: Color.lerp(corFundoCobrinha, other.corFundoCobrinha, t) ?? corFundoCobrinha,
      corGradeCobrinha: Color.lerp(corGradeCobrinha, other.corGradeCobrinha, t) ?? corGradeCobrinha,
      corSombraCobrinha: Color.lerp(corSombraCobrinha, other.corSombraCobrinha, t) ?? corSombraCobrinha,
      corCabecaCobrinha: Color.lerp(corCabecaCobrinha, other.corCabecaCobrinha, t) ?? corCabecaCobrinha,
      corOlhoCobrinha: Color.lerp(corOlhoCobrinha, other.corOlhoCobrinha, t) ?? corOlhoCobrinha,
      corCartaoQuebraTijolosInicio: Color.lerp(corCartaoQuebraTijolosInicio, other.corCartaoQuebraTijolosInicio, t) ?? corCartaoQuebraTijolosInicio,
      corCartaoQuebraTijolosFim: Color.lerp(corCartaoQuebraTijolosFim, other.corCartaoQuebraTijolosFim, t) ?? corCartaoQuebraTijolosFim,
      corCartaoEmBreve: Color.lerp(corCartaoEmBreve, other.corCartaoEmBreve, t) ?? corCartaoEmBreve,
      vlDegrau: vlDegrau + (other.vlDegrau - vlDegrau) * t,
      vlBordaNeon: vlBordaNeon + (other.vlBordaNeon - vlBordaNeon) * t,
      vlBrilho: vlBrilho + (other.vlBrilho - vlBrilho) * t,
      vlRaioCartao: vlRaioCartao + (other.vlRaioCartao - vlRaioCartao) * t,
      vlRaioBotao: vlRaioBotao + (other.vlRaioBotao - vlRaioBotao) * t,
      usaNeon: t < 0.5 ? usaNeon : other.usaNeon,
    );
  }

  Color buscarCorPeca2048(int vlPeca) {
    if (usaNeon) {
      switch (vlPeca) {
        case 2:
          return const Color(0xFF22E6FF);
        case 4:
          return const Color(0xFF7B5CFF);
        case 8:
          return const Color(0xFFA855FF);
        case 16:
          return const Color(0xFFFF5FA8);
        case 32:
          return const Color(0xFFFF3CAC);
        case 64:
          return const Color(0xFFFF6B5B);
        case 128:
          return const Color(0xFFFFBF2E);
        case 256:
          return const Color(0xFFB6FF3C);
        case 512:
          return const Color(0xFF22C993);
        case 1024:
          return const Color(0xFF34AAFF);
        default:
          return const Color(0xFFB6FF3C);
      }
    }

    switch (vlPeca) {
      case 2:
        return const Color(0xFFFFE1A8);
      case 4:
        return const Color(0xFFFFC76B);
      case 8:
        return const Color(0xFFFFA53D);
      case 16:
        return const Color(0xFFFF8A5B);
      case 32:
        return const Color(0xFFFF6B5B);
      case 64:
        return const Color(0xFFFF5FA8);
      case 128:
        return const Color(0xFFB38CFF);
      case 256:
        return const Color(0xFF8B6BFF);
      case 512:
        return const Color(0xFF5FBFFF);
      case 1024:
        return const Color(0xFF34AAFF);
      default:
        return const Color(0xFF22C993);
    }
  }

  Color buscarCorTextoPeca2048(int vlPeca) {
    if (usaNeon) {
      return buscarCorPeca2048(vlPeca);
    }

    if (vlPeca <= 4) {
      return const Color(0xFF8A5A00);
    }

    return corTextoSobreDestaque;
  }

  Color buscarCorCelulaVazia() {
    if (usaNeon) {
      return corFundo;
    }

    return const Color(0xFFF3EEFC);
  }

  Color buscarCorSudokuDestaque() {
    if (usaNeon) {
      return const Color(0xFF1A1640);
    }

    return const Color(0xFFF1ECFF);
  }

  Color buscarCorSudokuConflitoFundo() {
    if (usaNeon) {
      return const Color(0xFF3A0D26);
    }

    return const Color(0xFFFFE8E5);
  }

  Color buscarCorSudokuConflitoTexto() {
    if (usaNeon) {
      return corMagenta;
    }

    return corCoralEscuro;
  }

  Color buscarCorSudokuSelecionadoTexto() {
    if (usaNeon) {
      return corFundo;
    }

    return corTextoSobreDestaque;
  }

  Color buscarCorLiquidoTubos(int cdCor) {
    const List<Color> listaCor = <Color>[
      Color(0xFFFF5F6B),
      Color(0xFF5CD3FF),
      Color(0xFF3DDC97),
      Color(0xFFFFD24D),
      Color(0xFFB45CFF),
      Color(0xFFFF9A4D),
      Color(0xFFFF6BD6),
    ];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorPecaBlocos(int cdCor) {
    const List<Color> listaCor = <Color>[Color(0xFFFFB36B), Color(0xFFFF7A59), Color(0xFF5CD3FF), Color(0xFF3DDC97), Color(0xFFB45CFF), Color(0xFFFFD24D)];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorLigaCores(int cdCor) {
    const List<Color> listaCor = <Color>[
      Color(0xFFFF5F6B),
      Color(0xFF5CD3FF),
      Color(0xFFFFD24D),
      Color(0xFF3DDC97),
      Color(0xFFB45CFF),
      Color(0xFFFF9A4D),
      Color(0xFFFF6BD6),
    ];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorTijolo(int cdCor) {
    const List<Color> listaCor = <Color>[Color(0xFFFF6B5B), Color(0xFFFFB36B), Color(0xFFFFD24D), Color(0xFF3DDC97), Color(0xFF5CD3FF), Color(0xFFB45CFF)];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorCarroEstacionamento(int cdCor) {
    if (cdCor == 0) {
      return corCoral;
    }

    const List<Color> listaCor = <Color>[
      Color(0xFF5CD3FF),
      Color(0xFFFFD24D),
      Color(0xFF3DDC97),
      Color(0xFFB45CFF),
      Color(0xFFFF9A4D),
      Color(0xFF6BA6FF),
    ];

    final int indice = (cdCor - 1).clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorPlacaParafuso(int cdCor) {
    const List<Color> listaCor = <Color>[
      Color(0xFFFF8F6B),
      Color(0xFF5CD3FF),
      Color(0xFF3DDC97),
      Color(0xFFFFD24D),
      Color(0xFFB45CFF),
      Color(0xFFFF6BD6),
    ];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }

  Color buscarCorPecaHexagonos(int cdCor) {
    const List<Color> listaCor = <Color>[
      Color(0xFF5CD3FF),
      Color(0xFFFF7A59),
      Color(0xFF3DDC97),
      Color(0xFFFFD24D),
      Color(0xFFB45CFF),
      Color(0xFFFF6BD6),
    ];

    final int indice = cdCor.clamp(0, listaCor.length - 1);

    return listaCor[indice];
  }
}
