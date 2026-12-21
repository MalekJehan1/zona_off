#!/usr/bin/env python3
"""Checa o padrão de código do Zona Off nas linhas Dart ADICIONADAS.

Só olha o que a tarefa escreveu (Regra 1): linhas novas do diff e arquivos novos não rastreados.
Cada achado traz a regra do cartão (.claude/skills/sdd-zona/padrao.md) e o trecho.

Uso:
  checar_padrao.py                         # working tree + staged contra HEAD, mais arquivos novos
  checar_padrao.py --base sprint-65        # tudo que mudou desde sprint-65 (commits + working tree)
  checar_padrao.py --base A --alvo B       # diff entre dois commits, sem checkout (revisar branch alheia)
  checar_padrao.py --json

Configuração em scripts/checar.json (ao lado deste arquivo):
  {"desligar": ["R5"], "r2_min_argumentos": 2, "extras": [{"id": "P1", "regex": "WillPopScope", "msg": "use PopScope", "arquivos": "lib/"}]}

Saída: código 0 sem achados, 1 com achados, 2 erro de uso.
"""

import argparse
import json
import os
import re
import subprocess
import sys

DIR_SKILL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TIPOS_DECL = (
    r"(?:Future<.*?>+\??|FutureOr<.*?>+\??|Stream<.*?>+\??|void|bool\??|int\??|double\??|String\??|num\??|dynamic|"
    r"Widget\??|Decimal\??|[A-Z]\w*(?:<.*?>+)?\??)"
)
RE_DECL_METODO = re.compile(
    r"^(?P<ind>\s*)(?:@override\s+)?(?:static\s+)?(?:external\s+)?" + TIPOS_DECL + r"\s+(?P<get>get\s+)?(?P<nome>_?[a-zA-Z]\w*)\s*(?:<[^>]*>)?\s*(?P<resto>\(.*|=>.*|\{.*)?$"
)
PALAVRAS_NAO_TIPO = {"return", "final", "var", "const", "await", "throw", "new", "case", "else", "late", "yield", "if", "for", "while", "switch", "assert", "import", "export", "part"}
METODOS_ISENTOS = {
    "build", "initState", "dispose", "didChangeDependencies", "didUpdateWidget", "createState", "toJson", "fromJson",
    "toString", "copyWith", "main", "onInit", "onClose", "onReady", "noSuchMethod", "hashCode", "deactivate", "activate",
    "reassemble", "debugFillProperties", "shouldRepaint", "paint", "shouldReclip", "getClip", "createElement",
}
PREFIXOS_ISENTOS_R5 = ("get", "set", "build", "handle", "onChanged")

PARAMS_DOUBLE = (
    "width|height|fontSize|size|elevation|radius|spacing|runSpacing|letterSpacing|wordSpacing|thickness|indent|endIndent|"
    "strokeWidth|blurRadius|spreadRadius|iconSize|minWidth|minHeight|maxWidth|maxHeight|opacity|top|bottom|left|right|"
    "horizontal|vertical|splashRadius|toolbarHeight|leadingWidth|titleSpacing|heightFactor|widthFactor|scale|aspectRatio|"
    "childAspectRatio|crossAxisSpacing|mainAxisSpacing|itemExtent|cacheExtent|borderWidth|dashWidth|gap"
)
RE_R7_NOMEADO = re.compile(r"\b(" + PARAMS_DOUBLE + r")\s*:\s*-?\d+\s*(?=,|\)|$)")
RE_R7_CHAMADA = re.compile(r"\b(EdgeInsets(?:Directional)?\.(?:all|symmetric|only|fromLTRB|fromSTEB)|BorderRadius\.circular|Radius\.circular|SizedBox(?:\.square)?|Size|Offset)\(([^()]*)\)")
RE_INT = re.compile(r"(?<![\w.])-?\d+(?![\w.])")
RE_R7_DECL = re.compile(r"\bdouble\??\s+_?\w+\s*=\s*-?\d+\s*[;,)]")
RE_R7_PONTO = re.compile(r"(?<![\w.)\]])\.\d+")

RE_R2_CHAMADA = re.compile(r"\b([A-Z]\w*(?:\.\w+)?)\(([^()]*)\)")
RE_NOMEADO = re.compile(r"(?:^|,)\s*[a-z_]\w*\s*:(?!:)")
ISENTOS_R2 = {"EdgeInsets.fromLTRB", "EdgeInsetsDirectional.fromSTEB", "Duration", "Color.fromRGBO", "Color.fromARGB"}

RE_R4_IF = re.compile(r"^\s*(?:\}\s*)?(?:else\s+)?if\s*\(.*\)\s*[^\s{].*;\s*$")
RE_R4_ELSE = re.compile(r"^\s*(?:\}\s*)?else\s+(?!if\b)[^\s{].*;\s*$")

RE_R8_BL = re.compile(r"\b(?:bool\??|final|var|late)\s+(?:bool\??\s+)?(_?bl[A-Z]\w*)")
RE_R8_IS = re.compile(r"\bbool\??\s+(?:get\s+)?(_?is[A-Z]\w*)")
RE_R8_PLURAL = re.compile(r"\b(?:List<.*?>+\??|final|var|late)\s+(?:List<.*?>+\??\s+)?(_?lista[A-Z]\w*?[^us]s)\b(?=\s*[=;,)])")
RE_R8_REPETE = re.compile(r"\b(_?(?:vlValor|dsDescricao|nmNome|qtQuantidade|nrNumero|cdCodigo|dtData)\w*)\b")

RE_R10_INLINE = re.compile(r"\bon[A-Z]\w*\s*:\s*(?:\([^)]*\)|\w+)\s*(?:async\s*)?\{(?!\s*\})")
RE_R13_REF = re.compile(r"\b(on[A-Z]\w*)\s*:\s*(?!null\b|true\b|false\b)(_?[a-zA-Z]\w*(?:\.\w+)*)\s*[,)]?\s*$")
RE_ARG_NOMEADO = re.compile(r"^\s*([a-z_]\w*)\s*:")

RE_R15_VAR = re.compile(r"^\s*var\s+\w+\s*=")
RE_R15_FINAL = re.compile(r"^\s*final\s+(_?[a-z]\w*)\s*=\s*(?=\S)(?!\d|-\d|'|\"|<|\[|\{|[A-Z]\w*[.(]|const\b|true\b|false\b|null\b|\()")

RE_R17_ARROW = re.compile(r"\bbool\s+get\s+_?\w+\s*=>\s*!?[\w.]+\s*(?:==|!=)\s*[\w.'\"-]+\s*;")
RE_R17_RETURN = re.compile(r"^\s*return\s+!?[\w.]+\s*(?:==|!=)\s*[\w.'\"-]+\s*;\s*$")

RE_STRING = re.compile(r"'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\"")
RE_COMENTARIO = re.compile(r"//.*$")


def rodar_git(args, cwd):
    resultado = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if resultado.returncode != 0:
        erro = (resultado.stderr or "").strip()
        raise RuntimeError(erro or f"git {' '.join(args)} falhou")
    return resultado.stdout or ""


def limpar_linha(linha):
    # Troca o conteúdo de strings por vazio e corta comentário, para regex não casar dentro de texto
    sem_string = RE_STRING.sub("''", linha)
    return RE_COMENTARIO.sub("", sem_string).rstrip()


def obter_linhas_adicionadas(raiz, base, alvo):
    args_diff = ["diff", "-U0", "--no-color", "--no-ext-diff"]
    if base and alvo:
        args_diff += [base, alvo]
    elif base:
        args_diff += [base]
    else:
        args_diff += ["HEAD"]
    args_diff += ["--", "*.dart"]
    saida = rodar_git(args_diff, raiz)

    mapa_adicionada = {}
    arquivo_atual = None
    for linha in saida.splitlines():
        if linha.startswith("+++ "):
            caminho = linha[4:]
            arquivo_atual = None if caminho == "/dev/null" else caminho[2:] if caminho.startswith("b/") else caminho
            if arquivo_atual:
                mapa_adicionada.setdefault(arquivo_atual, set())
            continue
        if linha.startswith("@@") and arquivo_atual:
            encontrado = re.search(r"\+(\d+)(?:,(\d+))?", linha)
            inicio = int(encontrado.group(1))
            qt_linha = int(encontrado.group(2)) if encontrado.group(2) is not None else 1
            mapa_adicionada[arquivo_atual].update(range(inicio, inicio + qt_linha))

    if not alvo:
        for caminho in rodar_git(["ls-files", "--others", "--exclude-standard", "--", "*.dart"], raiz).splitlines():
            mapa_adicionada[caminho] = None  # None = arquivo inteiro é novo

    return {caminho: linhas for caminho, linhas in mapa_adicionada.items() if not re.search(r"\.(g|freezed|mocks)\.dart$", caminho)}


def ler_arquivo(raiz, caminho, alvo):
    if alvo:
        try:
            return rodar_git(["show", f"{alvo}:{caminho}"], raiz).splitlines()
        except RuntimeError:
            return []
    caminho_completo = os.path.join(raiz, caminho)
    if not os.path.exists(caminho_completo):
        return []
    with open(caminho_completo, encoding="utf-8", errors="replace") as arquivo:
        return arquivo.read().splitlines()


def obter_indentacao(linha):
    return len(linha) - len(linha.lstrip(" "))


def verificar_e_declaracao_metodo(linha_limpa):
    encontrado = RE_DECL_METODO.match(linha_limpa)
    if not encontrado:
        return None

    primeira_palavra = linha_limpa.strip().split()[0] if linha_limpa.strip() else ""
    if primeira_palavra in PALAVRAS_NAO_TIPO or primeira_palavra.startswith("@") and primeira_palavra != "@override":
        return None

    resto = encontrado.group("resto") or ""
    if encontrado.group("get"):
        if not (resto.startswith("=>") or resto.startswith("{") or resto == ""):
            return None
    elif not resto.startswith("("):
        return None

    if resto.startswith("(") and not re.search(r"\)\s*(async\*?|sync\*)?\s*(\{|=>)|\($|,$|\(\{$|\)\s*$", resto):
        return None

    return encontrado


def checar_arquivo(caminho, linhas, adicionadas, config):
    achados = []
    desligadas = set(config.get("desligar", []))
    eh_logica = bool(re.search(r"(controller|service|_helper|_store)\.dart$|/service/|/controller/", caminho))
    limpas = [limpar_linha(linha) for linha in linhas]
    total = len(linhas)
    numeros = range(1, total + 1) if adicionadas is None else sorted(n for n in adicionadas if 1 <= n <= total)
    conjunto = set(numeros)

    def registrar(regra, numero, mensagem):
        if regra in desligadas:
            return

        achados.append({"arquivo": caminho, "linha": numero, "regra": regra, "msg": mensagem, "trecho": linhas[numero - 1].strip()[:140]})

    def obter_proxima_nao_vazia(indice):
        for proximo in range(indice + 1, total):
            if limpas[proximo].strip():
                return proximo
        return None

    for numero in numeros:
        indice = numero - 1
        linha = limpas[indice]
        if not linha.strip():
            continue

        # R2 — chamada de construtor numa linha com argumento nomeado e sem vírgula final
        for chamada in RE_R2_CHAMADA.finditer(linha):
            nome, argumentos = chamada.group(1), chamada.group(2)
            if nome in ISENTOS_R2 or not argumentos.strip():
                continue

            qt_argumento = len([parte for parte in argumentos.split(",") if parte.strip()])
            if qt_argumento < config.get("r2_min_argumentos", 1):
                continue

            prefixo = linha[:chamada.start()]
            eh_contexto_widget = re.search(r"(^\s*(return\s+)?|[:\[,(]\s*|=>\s*)(const\s+)?$", prefixo)
            eh_instrucao_solta = re.match(r"^\s*(const\s+)?$", prefixo) and linha.rstrip().endswith(";")
            if not eh_contexto_widget or eh_instrucao_solta:
                continue

            if RE_NOMEADO.search(argumentos) and not argumentos.rstrip().endswith(","):
                registrar("R2", numero, f"`{nome}(…)` tem argumento nomeado sem vírgula final; quebre um por linha com vírgula")
                break

        # R2 — último argumento nomeado de chamada multilinha sem vírgula
        proximo = obter_proxima_nao_vazia(indice)
        if RE_ARG_NOMEADO.match(linha) and proximo is not None and re.match(r"^\s*\)", limpas[proximo]):
            if not re.search(r"[,({\[]\s*$", linha):
                registrar("R2", numero, "último argumento nomeado sem vírgula final")

        # R3 — guarda seguida de instrução colada
        if re.match(r"^\s*\}\s*$", linha) and proximo == indice + 1:
            seguinte = limpas[proximo]
            if obter_indentacao(seguinte) == obter_indentacao(linha) and not re.match(r"^\s*(\}|\)|\]|else\b|,|catch\b|finally\b|on\s)", seguinte):
                abertura = None
                for anterior in range(indice - 1, -1, -1):
                    if limpas[anterior].strip() and obter_indentacao(limpas[anterior]) == obter_indentacao(linha):
                        abertura = anterior
                        break
                if abertura is not None and re.match(r"^\s*(\}\s*else\s+)?if\s*\(", limpas[abertura]):
                    corpo = "\n".join(limpas[abertura + 1:indice])
                    if re.search(r"\b(return|continue|break|throw)\b", corpo):
                        registrar("R3", numero + 1, "falta linha vazia depois do bloco de guarda")

        # R3 — atribuição de várias linhas colada na instrução seguinte
        if re.match(r"^\s*[)\]}]+;\s*$", linha) and proximo == indice + 1:
            seguinte = limpas[proximo]
            if obter_indentacao(seguinte) == obter_indentacao(linha) and not re.match(r"^\s*[})\]]", seguinte):
                for anterior in range(indice - 1, -1, -1):
                    if limpas[anterior].strip() and obter_indentacao(limpas[anterior]) == obter_indentacao(linha):
                        if re.search(r"(?<![=!<>])=(?![=>])", limpas[anterior]) and not re.match(r"^\s*return\b", limpas[anterior]):
                            registrar("R3", numero + 1, "falta linha vazia depois da atribuição de várias linhas")
                        break

        # R4
        if RE_R4_IF.match(linha) or RE_R4_ELSE.match(linha):
            registrar("R4", numero, "`if`/`else` sem chaves")

        # R5 e R9 — declarações de método
        declaracao = verificar_e_declaracao_metodo(linha)
        if declaracao and obter_indentacao(linha) <= 4:
            nome = declaracao.group("nome")
            nome_sem_privado = nome.lstrip("_")
            resto = declaracao.group("resto") or ""

            anterior_nao_vazia = next((limpas[i] for i in range(indice - 1, -1, -1) if limpas[i].strip()), "")
            eh_override = "@override" in linha or anterior_nao_vazia.strip() == "@override"
            if not eh_override and not declaracao.group("get") and nome_sem_privado not in METODOS_ISENTOS and not nome_sem_privado.startswith(PREFIXOS_ISENTOS_R5):
                primeira = re.match(r"[a-z]+", nome_sem_privado)
                verbo = primeira.group(0) if primeira else nome_sem_privado
                if not verbo.endswith(("ar", "er", "ir", "or")):
                    registrar("R5", numero, f"`{nome}` não começa com verbo em português no infinitivo (`{verbo}`)")

            if eh_logica and ("=>" in resto or (declaracao.group("get") and resto.startswith("=>"))):
                registrar("R9", numero, f"arrow function em controller/service (`{nome}`); use corpo com {{}}")

        # R7
        for encontrado in RE_R7_NOMEADO.finditer(linha):
            registrar("R7", numero, f"`{encontrado.group(1)}:` com literal inteiro; use ponto decimal (ex.: 10.0)")
        for encontrado in RE_R7_CHAMADA.finditer(linha):
            if RE_INT.search(encontrado.group(2)):
                registrar("R7", numero, f"`{encontrado.group(1)}(…)` com literal inteiro; use ponto decimal")
        if RE_R7_DECL.search(linha):
            registrar("R7", numero, "`double` inicializado com literal inteiro")
        if RE_R7_PONTO.search(linha):
            registrar("R7", numero, "literal começando com ponto; escreva 0.6, não .6")

        # R8
        for encontrado in RE_R8_BL.finditer(linha):
            registrar("R8", numero, f"`{encontrado.group(1)}`: booleano novo não usa prefixo `bl`")
        for encontrado in RE_R8_IS.finditer(linha):
            registrar("R8", numero, f"`{encontrado.group(1)}`: booleano novo não usa `is`; use esta/possui/tem/infinitivo")
        for encontrado in RE_R8_PLURAL.finditer(linha):
            registrar("R8", numero, f"`{encontrado.group(1)}`: `lista` + substantivo no singular (confira)")
        for encontrado in RE_R8_REPETE.finditer(linha):
            registrar("R8", numero, f"`{encontrado.group(1)}`: sufixo repete o prefixo")

        # R10
        if RE_R10_INLINE.search(linha):
            registrar("R10", numero, "callback com corpo inline; extraia para método da classe e chame por lambda")

        # R13 — referência direta
        referencia = RE_R13_REF.search(linha)
        eh_repasse_de_campo = referencia and re.fullmatch(r"[a-z]\w*", referencia.group(2) or "")
        if referencia and not eh_repasse_de_campo and not re.search(r"\(.*\)\s*=>", linha):
            registrar("R13", numero, f"`{referencia.group(1)}` recebe referência direta; use lambda `(_) => {referencia.group(2)}()`")

        # R13 — callback não é o primeiro argumento
        argumento = RE_ARG_NOMEADO.match(linha)
        isentos_r13 = set(config.get("r13_isentos", []))
        if argumento and argumento.group(1) not in isentos_r13 and argumento.group(1).startswith("on") and argumento.group(1)[2:3].isupper():
            indentacao = obter_indentacao(linha)
            for anterior in range(indice - 1, -1, -1):
                texto_anterior = limpas[anterior]
                if not texto_anterior.strip():
                    continue
                indentacao_anterior = obter_indentacao(texto_anterior)
                if indentacao_anterior < indentacao:
                    break
                if indentacao_anterior == indentacao:
                    nome_anterior = RE_ARG_NOMEADO.match(texto_anterior)
                    if nome_anterior and not (nome_anterior.group(1).startswith("on") or nome_anterior.group(1) == "key"):
                        registrar("R13", numero, f"`{argumento.group(1)}` deveria ser o primeiro argumento da chamada")
                        break
                    if not nome_anterior:
                        break

        # R12 — Key? key primeiro, em construtor de uma linha
        construtor = re.search(r"\b[A-Z]\w*\(\{\s*([^}]*)\}", linha)
        if construtor and re.search(r"\b(Key\?\s+key|super\.key)\b", construtor.group(1)):
            if not re.match(r"\s*(Key\?\s+key|super\.key|this\.key)\b", construtor.group(1)):
                registrar("R12", numero, "`Key? key`/`super.key` deve ser o primeiro parâmetro")

        # R15
        if RE_R15_VAR.match(linha):
            registrar("R15", numero, "`var`; declare o tipo explícito")
        elif RE_R15_FINAL.match(linha):
            registrar("R15", numero, "`final` sem tipo e valor de tipo não óbvio; declare o tipo (confira)")

        # R17
        if RE_R17_ARROW.search(linha):
            registrar("R17", numero, "getter booleano que só embrulha um ==; teste o campo no lugar da decisão")
        if re.search(r"\bbool\s+get\s+_?\w+\s*\{\s*$", linha):
            corpo = [limpas[i] for i in range(indice + 1, min(indice + 4, total)) if limpas[i].strip()]
            if len(corpo) >= 2 and RE_R17_RETURN.match(corpo[0]) and corpo[1].strip() == "}":
                registrar("R17", numero, "getter booleano que só embrulha um ==; teste o campo no lugar da decisão")

        # Extras do perfil
        for extra in config.get("extras", []):
            if extra.get("arquivos") and not re.search(extra["arquivos"], caminho):
                continue
            alvo_regex = linhas[indice] if extra.get("linha_crua") else linha
            if re.search(extra["regex"], alvo_regex):
                registrar(extra["id"], numero, extra["msg"])

    # R12 — construtor multilinha
    for indice, linha in enumerate(limpas):
        if re.search(r"\b[A-Z]\w*\(\{\s*$", linha):
            proximo = obter_proxima_nao_vazia(indice)
            fim = next((i for i in range(indice, min(indice + 40, total)) if "})" in limpas[i] or re.match(r"^\s*\}\)?", limpas[i])), None)
            if proximo is None or fim is None:
                continue

            bloco = "\n".join(limpas[indice + 1:fim + 1])
            tem_key = re.search(r"\b(Key\?\s+key|super\.key)\b", bloco)
            if tem_key and not re.match(r"^\s*(Key\?\s+key|super\.key|this\.key)\b", limpas[proximo]):
                if conjunto & set(range(indice + 1, fim + 2)) or adicionadas is None:
                    registrar("R12", indice + 1, "`Key? key`/`super.key` deve ser o primeiro parâmetro")

    # R11 — build() por último em cada classe
    profundidade = 0
    classe_atual = None
    for indice, linha in enumerate(limpas):
        if profundidade == 0 and re.match(r"^(abstract\s+|final\s+|base\s+|sealed\s+)*(class|mixin)\s+\w+", linha):
            classe_atual = {"metodos": []}
        if classe_atual is not None and profundidade == 1:
            declaracao = verificar_e_declaracao_metodo(linha)
            if declaracao and not declaracao.group("get"):
                classe_atual["metodos"].append((declaracao.group("nome"), indice + 1))
        profundidade += linha.count("{") - linha.count("}")
        if classe_atual is not None and profundidade <= 0:
            nomes = [nome for nome, _ in classe_atual["metodos"]]
            if "build" in nomes and nomes[-1] != "build":
                posicao = nomes.index("build")
                depois = classe_atual["metodos"][posicao + 1:]
                linha_build = classe_atual["metodos"][posicao][1]
                if adicionadas is None or linha_build in conjunto or any(n in conjunto for _, n in depois):
                    registrar("R11", depois[0][1], f"`{depois[0][0]}` vem depois do `build()`; `build()` deve ser o último")
            classe_atual = None
            profundidade = 0

    return achados


def obter_nome_projeto(raiz):
    # Nome do repositório remoto (sobrevive a worktree e clone com outro nome); senão, nome da pasta
    try:
        url_origem = rodar_git(["remote", "get-url", "origin"], raiz).strip()
    except RuntimeError:
        url_origem = ""
    nome = os.path.basename(url_origem.rstrip("/")) if url_origem else os.path.basename(raiz)
    return nome[:-4] if nome.endswith(".git") else nome


def carregar_config(projeto):
    caminho = os.path.join(os.path.dirname(os.path.abspath(__file__)), "checar.json")
    if not os.path.exists(caminho):
        return {}
    with open(caminho, encoding="utf-8") as arquivo:
        return json.load(arquivo)


def main():
    parser = argparse.ArgumentParser(description="Checa o padrão do Zona Off nas linhas Dart adicionadas.")
    parser.add_argument("--projeto", help="nome do perfil (padrão: nome da raiz do git)")
    parser.add_argument("--base", help="ref de comparação (padrão: HEAD)")
    parser.add_argument("--alvo", help="ref alvo; sem ele, compara com o working tree")
    parser.add_argument("--json", action="store_true", help="saída em JSON")
    parser.add_argument("--incluir-testes", action="store_true", help="checa também test/ (ignorado por padrão)")
    args = parser.parse_args()

    try:
        raiz = rodar_git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
    except RuntimeError as erro:
        print(f"erro: {erro}", file=sys.stderr)
        return 2

    projeto = args.projeto or obter_nome_projeto(raiz)
    config = carregar_config(projeto)

    try:
        mapa = obter_linhas_adicionadas(raiz, args.base, args.alvo)
    except RuntimeError as erro:
        print(f"erro: {erro}", file=sys.stderr)
        return 2

    achados = []
    ignorar = config.get("ignorar_caminhos", [] if args.incluir_testes else ["^test/"])
    for caminho, adicionadas in sorted(mapa.items()):
        if adicionadas is not None and not adicionadas:
            continue
        if any(re.search(padrao, caminho) for padrao in ignorar):
            continue
        achados += checar_arquivo(caminho, ler_arquivo(raiz, caminho, args.alvo), adicionadas, config)

    if args.json:
        print(json.dumps({"projeto": projeto, "achados": achados}, ensure_ascii=False, indent=2))
        return 1 if achados else 0

    if not achados:
        print(f"ok: nenhum achado de padrão em {len(mapa)} arquivo(s) Dart alterado(s) [{projeto}]")
        return 0

    arquivo_anterior = None
    for achado in sorted(achados, key=lambda a: (a["arquivo"], a["linha"])):
        if achado["arquivo"] != arquivo_anterior:
            print(f"\n{achado['arquivo']}")
            arquivo_anterior = achado["arquivo"]
        print(f"  {achado['linha']:>5}  [{achado['regra']}] {achado['msg']}\n         {achado['trecho']}")

    contagem = {}
    for achado in achados:
        contagem[achado["regra"]] = contagem.get(achado["regra"], 0) + 1
    resumo = ", ".join(f"{regra}: {qt}" for regra, qt in sorted(contagem.items()))
    print(f"\n{len(achados)} achado(s) [{projeto}] — {resumo}")
    print("Corrija cada um ou justifique o falso positivo. Itens marcados (confira) são heurísticos.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
