---
tipo: spec
tamanho: M
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 680f484
pesquisa: -
---

# Ícone e Splash (v4, Etapa 5)

## 1. Objetivo

Substituir o ícone e a tela de abertura padrão do Flutter pela identidade própria do **Zona Off** no Android e no iOS. O ícone exibe uma grade 2×2 colorida no estilo Brinquedo (sobre fundo violeta `#7B5CFF`) e a tela de abertura acompanha o tema do sistema (`#FFF8F1` no claro e `#0B0920` no escuro) com o emblema centralizado.

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Arte original própria do ícone em `assets/icone/icone_zona_off.png` (1024×1024, sem texto, grade 2×2 com símbolos coloridos de minijogos sobre fundo violeta `#7B5CFF` no estilo Brinquedo) | inspeção visual |
| R-02 | Arte do logo de splash em `assets/icone/logo_splash.png` (fundo transparente ou recortado limpo, mesmo emblema 2×2) e versão Android 12+ (`icon_background_color` claro/escuro) | inspeção visual |
| R-03 | Dev dependencies `flutter_launcher_icons` e `flutter_native_splash` declaradas em `pubspec.yaml` com configurações próprias (Z4) | `pubspec.yaml` + `flutter analyze` |
| R-04 | Ícones nativos gerados para Android (legado + adaptive icon `#7B5CFF`) e iOS (todos os tamanhos em `AppIcon.appiconset`, sem canal alpha no ícone principal da App Store) | listagem de arquivos + build/aparelho |
| R-05 | Splash nativo gerado para Android (incluindo `android_12`) e iOS acompanhando claro (`#FFF8F1`) e escuro (`#0B0920`) | inspeção dos XMLs/plists + aparelho |
| R-06 | Zero impacto em código Dart de jogos, zero rede (Z7), `checar_padrao.py`, `flutter analyze` e `flutter test` limpos | comandos |

## 3. Fora de escopo

- Animação de splash em Flutter (Lottie/Rive).
- Troca de `applicationId` / bundle identifier, build de release ou assinatura (Etapa 6).
- Mudanças nos 15 jogos já implementados.

## 4. Decisões

- **Conceito:** grade 2×2 colorida representando os minijogos (sem texto) — escolhido pelo dono em diálogo.
- **Estilo do ícone:** Brinquedo vibrante sobre fundo violeta `#7B5CFF` — escolhido pelo dono em diálogo.
- **Splash:** acompanha o tema do sistema (`#FFF8F1` no claro e `#0B0920` no escuro) com o logo centralizado — escolhido pelo dono em diálogo.
- **Ferramentas (Z4):** `dev_dependencies` `flutter_launcher_icons` e `flutter_native_splash` — escolhido pelo dono em diálogo.

## 5. Persistência

Nenhuma mudança de persistência.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `assets/icone/icone_zona_off.png` | criar | ícone mestre 1024×1024 sem texto | paleta `CoresJogo.claro` |
| `assets/icone/icone_foreground.png` | criar | camada frontal com margem segura para adaptive icon Android | `icone_zona_off.png` |
| `assets/icone/LICENCA.txt` | criar | registro de origem própria da arte | `assets/sons/LICENCA.txt` |
| `pubspec.yaml` | editar | adicionar `flutter_launcher_icons` e `flutter_native_splash` em `dev_dependencies` e seções de configuração | configuração oficial |
| `android/app/src/main/res/**` | gerar | mipmaps, adaptive icon e drawables de splash (claro/escuro + Android 12) | geradores |
| `ios/Runner/Assets.xcassets/**` + `LaunchScreen.storyboard` | gerar | `AppIcon.appiconset` e `LaunchImage.imageset` claro/escuro | geradores |

Regras invioláveis tocadas: Z4 (registro explícito de `flutter_launcher_icons` e `flutter_native_splash`), Z7 (100% offline).

## 7. Execução

- Entrega: ícone e splash próprios aplicados em Android e iOS.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] `checar_padrao.py` sem achado (ou zero `.dart` alterado)
  - [x] `flutter test` (103 testes passando)
- Teste manual (o dono marca):
  - [ ] ícone na tela inicial do Android/iOS (claro e escuro, sem corte no ícone adaptativo) — R-01, R-04
  - [ ] abertura fria do app em modo claro (`#FFF8F1`) e escuro (`#0B0920`) conferindo logo centralizado e transição suave para o Hub — R-02, R-05

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Corte circular no adaptive icon Android** → gerar `icone_foreground.png` com margem de respiro (área central ~66%) e fundo sólido `#7B5CFF`.
- **Canal alpha no ícone iOS (1024×1024)** → configurar `remove_alpha_ios: true` no `flutter_launcher_icons`.
