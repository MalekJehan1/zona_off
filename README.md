<p align="center">
  <img src="assets/icone/icone_zona_off.png" alt="Zona Off" width="120" />
</p>

<h1 align="center">Zona Off 🎮</h1>

<p align="center">
  <b>15 minijogos para celular que funcionam 100% sem internet.</b><br/>
  Sem cadastro e sem conexão: abriu, jogou.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Riverpod-00B4AB" alt="Riverpod" />
  <img src="https://img.shields.io/badge/Flame-FF5722" alt="Flame" />
  <img src="https://img.shields.io/badge/plataformas-Android%20%7C%20iOS-3DDC84" alt="Android | iOS" />
  <img src="https://img.shields.io/badge/testes-103%20passando-brightgreen" alt="103 testes" />
</p>

---

## ✨ Destaques

- 📴 **Totalmente offline**: tudo roda no aparelho, inclusive a geração de fases
- 🎨 **Dois visuais completos**:
  - **Modo claro "Brinquedo"**: colorido, com botões que afundam ao toque
  - **Modo escuro "Neon"**: contornos brilhantes sobre fundo escuro
- ⏯️ **Retomar partida**: saiu no meio? O jogo fica salvo e aparece com o selo **CONTINUAR**
- 🏆 **Recordes por jogo**, salvos localmente
- 📅 **Desafio do dia**: um jogo em destaque diferente a cada dia
- 🔊 **Sons e vibração** em cada jogada, com opção de desligar nos ajustes
- 🗂️ **Hub com filtros** por categoria e miniaturas animadas de cada jogo

## 🕹️ Jogos

| | Jogo | Como funciona | Categoria |
|---|---|---|---|
| 🔢 | **Desliza Números** | Resolva o 4×4 no menor número de movimentos | Números |
| 🧩 | **2048** | Combine peças até chegar em 2048 | Números |
| 📐 | **Sudoku** | Três dificuldades, sempre com solução única | Lógica |
| 🧪 | **Tubos de Cor** | Separe as cores em cada tubo | Lógica |
| 🧱 | **Blocos** | Encaixe peças para limpar linhas e colunas | Lógica |
| 🌈 | **Liga Cores** | Ligue pontos iguais sem cruzar os caminhos | Lógica |
| 🚗 | **Estacionamento** | Libere a saída no trânsito | Lógica |
| 🔩 | **Parafusos** | Solte as peças na ordem certa | Lógica |
| 🔷 | **Hexágonos** | Combine peças numa grade hexagonal | Lógica |
| ❌ | **Jogo da Velha** | Desafie a CPU ou jogue em 2 pessoas | Clássicos |
| 🧠 | **Memória** | Encontre os 8 pares com menos jogadas | Clássicos |
| 🐍 | **Cobrinha** | Cresça sem bater nas paredes | Ação |
| 🌀 | **Labirinto Veloz** | Encontre a saída antes do tempo acabar | Ação |
| 🏓 | **Quebra-Tijolos** | Rebata a bola e limpe a parede | Ação |
| 🦊 | **Pula-Degraus** | Suba o máximo que conseguir sem cair | Ação |

As fases dos jogos de lógica são **geradas no próprio aparelho** e verificadas para sempre terem solução:
- busca em largura (BFS) no Estacionamento e no Labirinto;
- resolvedor por máscara de bits no Parafusos;
- labirintos gerados por busca em profundidade;
- Sudoku sempre com solução única.

## 🛠️ Stack

| Área | Tecnologia |
|---|---|
| App | **Flutter** + **Dart** |
| Estado | **Riverpod** (um `Notifier` por jogo) |
| Navegação | **go_router** |
| Persistência | **shared_preferences** (recordes, partidas salvas e ajustes) |
| Jogos de ação | **Flame** (Quebra-Tijolos, Labirinto Veloz, Pula-Degraus) |
| Áudio | **flame_audio**, com efeitos `.wav` próprios |
| Ícone e splash | `flutter_launcher_icons` + `flutter_native_splash` (claro e escuro) |

## 🏗️ Arquitetura

Cada jogo segue o mesmo padrão: a **regra do jogo fica separada da tela**. Isso deixa a lógica testável sem depender de interface.

```
lib/
├── app.dart
├── hub/                    # Tela inicial: lista, filtros, desafio do dia, miniaturas
├── catalogo/               # Catálogo único com os dados de cada jogo
├── ajustes/                # Tema, sons e vibração
├── core/
│   ├── componentes/        # Botões, cabeçalho, diálogo de resultado, D-pad, bandeja de peças
│   ├── persistencia/       # Recordes, partida salva e ajustes
│   ├── som/                # Serviço de áudio
│   ├── tema/               # Temas "Brinquedo" (claro) e "Neon" (escuro)
│   └── rotas/
└── jogos/
    └── <jogo>/
        ├── <jogo>_regras.dart     # Lógica pura (gerador, validação, vitória)
        ├── <jogo>_estado.dart     # Estado imutável da partida
        ├── <jogo>_notifier.dart   # Riverpod: liga regras, som e persistência
        ├── <jogo>_page.dart       # Tela
        └── widgets/
```

Para adicionar um jogo novo, basta criar essa pasta e registrar o jogo em `catalogo/catalogo_jogos.dart`. O Hub, os recordes e o "continuar partida" passam a funcionar para ele sem mais nenhuma mudança.

## 🚀 Como rodar

Pré-requisitos: [Flutter](https://docs.flutter.dev/get-started/install) com Dart 3.11+ e um emulador ou celular Android/iOS.

```bash
git clone https://github.com/MalekJehan1/zona_off.git
cd zona_off
flutter pub get
flutter run
```

Para gerar o APK:

```bash
flutter build apk --release
```

## 🧪 Testes

```bash
flutter analyze
flutter test        # 103 testes: regras, geradores, persistência e widgets
```

## 📐 Desenvolvimento orientado a specs

Cada funcionalidade nasceu de uma **pesquisa** e de uma **spec** aprovadas antes de qualquer código. Todas estão em [`docs/specs/`](docs/specs/), e o andamento do projeto fica em [`docs/specs/ESTADO.md`](docs/specs/ESTADO.md).

Os estudos de estilo visual (Brinquedo, Neon, Madeira e Minimal) estão em [`docs/previas/`](docs/previas/).

## 🗺️ Próximos passos

- [ ] Validação final em aparelhos reais
- [ ] Publicação na Google Play Store

## 📄 Licenças

- **Fontes** (Fredoka, Nunito, Inter e Chakra Petch): SIL Open Font License, com os arquivos de licença em `assets/fonts/`.
- **Sons e ícone**: criados para o projeto; veja `assets/sons/LICENCA.txt` e `assets/icone/LICENCA.txt`.

---

<p align="center">Feito por <a href="https://github.com/MalekJehan1">Malek Jehani</a> 💙</p>
