# Game Hub

Catálogo de jogos gratuitos desenvolvido em **Flutter + GetX**, consumindo a API pública
[FreeToGame](https://www.freetogame.com/api-doc) por meio de requisições HTTP GET com `GetConnect`.

Atividade avaliativa da unidade curricular de Desenvolvimento Mobile (Flutter).

## Identificação

| | |
|---|---|
| Aluno | Matheus Henrique da Rosa |
| Curso | Análise e Desenvolvimento de Sistemas — UniSENAI/SC, Chapecó |
| Turma | *(preencher)* |
| Repositório | https://github.com/matheushda-rosa/atividade-flutter-game-hub |
| Aplicação publicada | https://matheushda-rosa.github.io/atividade-flutter-game-hub/ |

## Funcionalidades

- Listagem de jogos em grade responsiva, com imagens carregadas da internet
- Tela de detalhes com nova requisição pelo ID do jogo
- Filtro por plataforma (todas, Windows, navegador) via requisição HTTP
- Filtro por categoria (todas, shooter, MMORPG, strategy, racing) via requisição HTTP
- Ordenação por popularidade, ordem alfabética ou lançamento via requisição HTTP
- Busca local pelo nome, sem diferenciar maiúsculas e minúsculas
- Lista de favoritos reativa, sem duplicidade, com persistência local
- Tratamento de carregamento, erros de conexão, listas vazias e imagens indisponíveis
- Pull-to-refresh, tema escuro próprio e layout adaptável a diferentes larguras

## API utilizada

Base: `https://www.freetogame.com/api` — acesso público, sem autenticação e somente leitura.

| Operação | Endpoint | Onde é usada |
|---|---|---|
| Listar jogos | `GET /games` | Tela inicial |
| Detalhes por ID | `GET /game?id=540` | Tela de detalhes |
| Filtrar por categoria | `GET /games?category=shooter` | Filtros |
| Filtrar por plataforma | `GET /games?platform=windows` | Filtros |
| Ordenar | `GET /games?sort-by=alphabetical` | Ordenação |

Os parâmetros são montados em um único método genérico (`GameService.fetchGames`); quando a opção
selecionada é "Todas", o parâmetro correspondente é omitido da URL.

Os dados exibidos são de propriedade da FreeToGame e a origem é creditada com link ativo em todas as
telas do aplicativo.

## Arquitetura

```
lib/
  config/      api_config.dart
  models/      game_model.dart, game_detail_model.dart, json_utils.dart
  services/    game_service.dart, api_exception.dart
  controllers/ game_controller.dart, game_detail_controller.dart, favorite_controller.dart
  components/  game_card.dart, game_thumbnail.dart, filter_sheet.dart, state_views.dart,
               tag_chip.dart, source_link.dart
  screens/     game_list_page.dart, game_detail_page.dart, favorite_page.dart
  theme/       app_theme.dart
  utils/       formatters.dart, url_opener.dart
  main.dart
```

- **Service** — extende `GetConnect`, concentra as chamadas HTTP, valida status e converte JSON em
  objetos Dart pelos construtores `fromJson`. Falhas viram `ApiException` com mensagem amigável.
- **Controllers** — `GetxController` com estado observável (`.obs`, `RxList`, `Rxn`): lista de jogos,
  carregamento, erro, termo de busca, filtros selecionados e favoritos.
- **Telas e componentes** — apenas apresentação, reagindo ao estado por meio de `Obx`.
- **Injeção de dependência** — `Get.put` em `main.dart` e `Get.find` nas telas; o controller da tela
  de detalhes é registrado por rota com `BindingsBuilder`.

## Como executar

Pré-requisitos: Flutter 3.x com suporte a Web habilitado.

```bash
flutter pub get
flutter run -d chrome
```

Para gerar a versão de produção:

```bash
flutter build web --release
```

## Publicação no GitHub Pages

O repositório inclui o workflow `.github/workflows/deploy.yml`, que compila a aplicação e publica o
conteúdo de `build/web` automaticamente a cada push na branch principal. O `--base-href` é definido a
partir do nome do repositório, portanto não precisa ser editado manualmente.

Para habilitar: em **Settings → Pages**, selecionar **Source: GitHub Actions**.

Publicação manual equivalente:

```bash
flutter build web --release --base-href "/nome-do-repositorio/"
```

## Observação sobre CORS

A API FreeToGame envia os cabeçalhos de CORS necessários e aceita chamadas vindas de outras origens,
portanto a versão Web consome a API diretamente, sem proxy.

Um detalhe exigiu atenção durante o desenvolvimento. O `GetConnect` envia `Content-Type:
application/json` em todas as requisições, inclusive nos GET. Esse valor retira a requisição da
categoria "simples" do CORS e faz o navegador disparar um preflight `OPTIONS` antes da chamada real;
como o servidor da FreeToGame não responde a `OPTIONS`, a requisição era bloqueada antes de sair e a
aplicação recebia uma falha sem código de status. Requisições GET não possuem corpo, então esse
cabeçalho era desnecessário: o serviço passa `text/plain`, um dos valores que mantêm a requisição na
categoria simples, e as chamadas seguem direto para a API.

As imagens dos jogos exigiram tratamento separado. O servidor que hospeda as capas não envia
cabeçalhos de CORS, e o Flutter Web com CanvasKit precisa de acesso aos pixels para desenhar na tela,
o que o obriga a requisitar as imagens em modo `anonymous` — modo que falha sem esses cabeçalhos.
Como as capas são públicas e a aplicação apenas as exibe, elas passam por um serviço de repasse de
imagens definido em `ApiConfig.imageProxy`, mantendo o uso de `Image.network` exigido pela atividade.
Deixar essa constante vazia faz a aplicação voltar a carregar as imagens direto da origem.

Caso algum repasse ainda se mostre necessário, existe um ponto único de configuração em
`lib/config/api_config.dart`: preencher a constante `corsProxy` faz todas as chamadas passarem por
ele, sem alterar o restante do código. O valor padrão é vazio. Nenhuma configuração de segurança do
navegador é desativada e nenhuma chave privada é utilizada, já que a API é pública e não exige
autenticação.

## Créditos

Dados fornecidos por [FreeToGame.com](https://www.freetogame.com).
