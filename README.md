# Projeto 20 — App de Meditação com Sonificação (Medita Sonora)

Aplicação de meditação guiada com **sonificação em Hz**: o app Flutter **Medita Sonora** lista sessões, permite criar novas sessões (título, descrição, frequência em Hz, duração), toca um player com timer regressivo e frequência em destaque, conclui a sessão e mostra o histórico. Se a API não responder, o app continua funcionando com sessões de demonstração locais.

> O backend é um **mock**: não gera áudio real; guarda os parâmetros sonoros (`frequenciaHz`, `duracaoMin`, `tipo`) que o app usa para sonificar. As sessões ficam em memória e são persistidas em um arquivo JSON (com seed de 3 sessões).

## Stack

| Camada | Tecnologia | Porta padrão |
| --- | --- | --- |
| Front-end | Flutter 3.16+ / Dart 3 (app mobile; pacote `http`) | — (roda com `flutter run`) |
| Back-end | Node.js 20+ + Express 4 | 3000 |

## Estrutura de pastas

```
projeto-20-app-meditacao-sonificacao/
├── backend/                  # API Node + Express
│   ├── server.js             # entrada HTTP (lê PORT e DATA_FILE)
│   ├── src/                  # app.js, store.js, validacao.js, errors.js, routes/sessoes.js
│   ├── tests/sessoes.test.js # testes de integração (node:test)
│   ├── package.json · package-lock.json
│   ├── Dockerfile
│   └── README.md            # documentação completa da API
├── frontend/                 # App Flutter Medita Sonora
│   ├── lib/                  # main, theme, models/, services/, screens/, utils/, widgets/
│   ├── pubspec.yaml
│   ├── analysis_options.yaml
│   └── README.md            # documentação do app
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Como rodar localmente

### Back-end (porta 3000)

Pré-requisito: Node.js 20+.

```bash
cd backend
npm install
npm start
# API: http://localhost:3000/api/health
```

Desenvolvimento com watch: `npm run dev` · Testes: `npm test` (`node --test`)

### Front-end (Flutter)

Pré-requisitos: Flutter 3.16+ (Dart 3.0+), com emulador Android/iOS ou dispositivo conectado.

```bash
cd frontend
flutter pub get
flutter run
```

A URL do backend é configurável por `--dart-define` (padrão `http://localhost:3000`):

```bash
# Emulador Android (o localhost do emulador aponta para o próprio emulador)
flutter run --dart-define=API_URL=http://10.0.2.2:3000

# Dispositivo físico na mesma rede da máquina
flutter run --dart-define=API_URL=http://192.168.0.10:3000
```

## Como rodar com Docker Compose

```bash
docker compose up --build
```

- Backend: http://localhost:3000

O `docker-compose.yml` sobe apenas o `backend` (build `./backend`, porta `3000:3000`, `PORT=3000`). O **frontend é um app Flutter**, não tem Dockerfile e por isso está comentado no compose — rode-o com `flutter run` na pasta `frontend/`.

## Variáveis de ambiente

| Onde | Variável | Padrão | Descrição |
| --- | --- | --- | --- |
| backend | `PORT` | `3000` | Porta HTTP da API |
| backend | `DATA_FILE` | `data/sessoes.json` | Arquivo JSON de persistência (no container: `/app/data/sessoes.json`) |
| frontend (build/run) | `API_URL` (`--dart-define`) | `http://localhost:3000` | URL base da API usada pelo app |

## Endpoints principais

| Método | Rota | Descrição |
| --- | --- | --- |
| GET | `/api/health` | Health check |
| GET | `/api/sessoes` | Lista sessões (filtro opcional `?tipo=`) |
| POST | `/api/sessoes` | Cria sessão `{ titulo, descricao, duracaoMin, frequenciaHz, tipo }` |
| GET | `/api/sessoes/{id}` | Detalhe da sessão |
| POST | `/api/sessoes/{id}/concluir` | Conclui a sessão (corpo opcional `{ duracaoRealizadaMin }`) |

Contratos completos, exemplos de payload e códigos de erro: [backend/README.md](backend/README.md).

## O que foi testado

- **Back-end (Node/Express):** **testes de integração executados com sucesso — 9/9 OK** (`npm test` / `node --test`, Node.js 24.18.0).
- **Front-end (Flutter):** não analisado nem buildado — `flutter` não está instalado nesta máquina. `flutter pub get`/`flutter run`/`flutter analyze` ficam pendentes de um ambiente com Flutter.
- **Docker Compose:** não executado neste fechamento.
- **Revisão de código:** feita (ver pendência abaixo).

### Pendências conhecidas (achadas na revisão)

- **App envia campos em snake_case, API espera camelCase:** o app envia `frequencia_hz` e `duracao_min` (`frontend/lib/services/api.dart:108-109`), mas `POST /api/sessoes` lê `frequenciaHz` e `duracaoMin` (`backend/src/validacao.js:45,52`). A API aceita a requisição, porém ignora os valores enviados e grava os padrões (432 Hz e 10 min). Na leitura, o app aceita tanto `frequencia_hz`/`duracao_min` quanto `frequenciaHz`/`duracaoMin` (`frontend/lib/models/sessao.dart:44-50`), então a tela mostra 432 Hz/10 min em vez do que foi escolhido. Não corrigido neste fechamento — o código é de outra equipe.
- O app tem fallback offline (sessões de demonstração locais), então continua utilizável sem a API.

## Documentação interna

- [backend/README.md](backend/README.md) — API, variáveis, endpoints, testes
- [frontend/README.md](frontend/README.md) — app Flutter Medita Sonora, telas e contratos
