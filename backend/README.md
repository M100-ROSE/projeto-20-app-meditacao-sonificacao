# Backend — App de Meditação e Sonificação (mock)

API em **Node.js + Express** (porta padrão `3000`) para meditação guiada com áudio mock.
As sessões são mantidas em memória e persistidas em JSON (`DATA_FILE`, padrão `data/sessoes.json`).
Não há geração de áudio real: o backend guarda os parâmetros sonoros (`frequenciaHz`, `duracaoMin`, `tipo`) que o frontend usa para sonificar.

## Variáveis de ambiente

| Variável    | Padrão              | Descrição                    |
|-------------|---------------------|------------------------------|
| `PORT`      | `3000`              | Porta HTTP                   |
| `DATA_FILE` | `data/sessoes.json` | Arquivo JSON de persistência |

## Como executar

```bash
npm install
npm start           # ou: npm run dev (watch)
# ou
docker build -t meditacao-sonificacao-backend . && docker run -p 3000:3000 meditacao-sonificacao-backend
```

## Endpoints

### `GET /api/health`
→ `200` `{ "status": "ok", "servico": "app-meditacao-sonificacao", "versao": "1.0.0", "totalSessoes": 3, "timestamp": "..." }`

### `GET /api/sessoes`
Query opcional `?tipo=sono` (comparação sem acentos/maiúsculas).
→ `200` `{ "total": 3, "sessoes": [Sessao, ...] }` (mais recentes primeiro)

### `POST /api/sessoes`
Corpo:
```json
{ "titulo": "Meditação da manhã", "duracaoMin": 12, "frequenciaHz": 528, "tipo": "foco" }
```
- `titulo`: obrigatório, até 100 caracteres.
- `duracaoMin`: inteiro entre `1` e `180` (padrão `10`).
- `frequenciaHz`: número entre `20` e `1000` (padrão `432`).
- `tipo`: texto livre de até 40 caracteres (padrão `respiracao`); normalizado para minúsculas sem acento. Sugestões: `respiracao`, `body_scan`, `foco`, `sono`, `gratidao`, `mantra`.
- `descricao`: opcional, até 300 caracteres.

→ `201` `Sessao` com `status: "pendente"`.

### `GET /api/sessoes/{id}`
→ `200` `Sessao` · `404` `{ "erro": "sessão '...' não encontrada" }`

### `POST /api/sessoes/{id}/concluir`
Corpo opcional: `{ "duracaoRealizadaMin": 7 }` (inteiro entre `1` e `duracaoMin` da sessão; padrão = `duracaoMin`).
→ `200` `Sessao` com `status: "concluida"`, `concluidaEm` e `duracaoRealizadaMin` preenchidos.
→ `404` sessão inexistente · `409` `{ "erro": "sessão '...' já foi concluída" }` se já concluída.

### Modelo `Sessao`
```json
{
  "id": "uuid",
  "titulo": "Meditação da manhã",
  "descricao": "",
  "tipo": "foco",
  "duracaoMin": 12,
  "frequenciaHz": 528,
  "status": "pendente",
  "criadaEm": "2026-01-01T12:00:00.000Z",
  "concluidaEm": null,
  "duracaoRealizadaMin": null
}
```

Erros seguem `{ "erro": "mensagem" }` (e `detalhes: [{ "campo", "mensagem" }]` em validação) com `400`, `404`, `409`, `413` ou `500`. CORS liberado.

## Estrutura

```
server.js                 # entrada HTTP (lê PORT e DATA_FILE)
src/app.js                # createApp: middlewares, /api/health, tratamento de erros
src/store.js              # repositório JSON com lock de arquivo atômico, seed e limite
src/validacao.js          # validação/normalização de payloads
src/errors.js             # ErroApi
src/routes/sessoes.js     # rotas /api/sessoes
tests/sessoes.test.js     # testes de integração com node:test
```

## Testes

```bash
npm test      # node --test
```

9 testes de integração sobem o app em porta efêmera e cobrem health, CRUD, conclusão, validações, 404/409, persistência JSON, filtro/ordenação e seed.
