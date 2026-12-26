# Medita Sonora — Front-end Flutter

App mobile (Flutter + Dart) de meditação guiada com sonificação em Hz.

## Funcionalidades

- **Sessões**: lista de sessões (`GET /api/sessoes`) com pull-to-refresh, estados de carregamento, erro e vazio.
- **Nova sessão**: formulário com título, descrição, frequência (Hz) e duração; envia `POST /api/sessoes`.
- **Player**: timer regressivo, frequência em destaque com animação de pulso, controles de pausar/retomar/reiniciar e botão **Concluir sessão** (`POST /api/sessoes/:id/concluir`).
- **Histórico**: sessões concluídas (vindas da API e registros locais desta execução), com indicador de sincronização.
- **Fallback offline**: se a API não responder, o app usa sessões de demonstração e continua permitindo criar/concluir sessões localmente (avisos exibidos na interface).

## Requisitos

- Flutter 3.16+ (Dart 3.0+). O pacote `http` é a única dependência externa.

## Como rodar

```bash
cd frontend
flutter pub get
flutter run
```

A URL do backend é configurável por `--dart-define` (padrão `http://localhost:3000`):

```bash
# Emulador Android (localhost do aparelho aponta para o próprio emulador)
flutter run --dart-define=API_URL=http://10.0.2.2:3000

# Dispositivo físico na mesma rede da máquina
flutter run --dart-define=API_URL=http://192.168.0.10:3000
```

## Contratos de API assumidos

| Método | Rota | Corpo | Resposta esperada |
| ------ | ---- | ----- | ----------------- |
| GET | `/api/sessoes` | — | Lista de sessões (ou `{ "sessoes": [...] }`) |
| POST | `/api/sessoes` | `{ titulo, descricao, frequencia_hz, duracao_min }` | Sessão criada (direto ou em `sessao`) |
| POST | `/api/sessoes/:id/concluir` | `{}` | Qualquer 2xx |

Campos de sessão aceitos na leitura: `id`, `titulo`, `descricao`, `frequencia_hz`, `duracao_min`, `concluida`/`concluida_em`, `criado_em`.

O histórico não tem endpoint próprio no escopo: é derivado das sessões concluídas retornadas por `GET /api/sessoes` + registros locais das conclusões feitas no app.

## Estrutura

```
lib/
  main.dart                     # entrada do app
  theme.dart                    # tema escuro (cores e estilos)
  models/
    sessao.dart                 # modelo Sessao + fromJson
    historico.dart              # RegistroHistorico + montagem do histórico
  services/
    api.dart                    # ApiService (http), ApiException e typedefs
  screens/
    home_shell.dart             # navegação inferior + estado compartilhado
    lista_sessoes_screen.dart   # lista de sessões
    nova_sessao_screen.dart     # formulário de criação
    player_sessao_screen.dart   # player com timer/frequência e concluir
    historico_screen.dart       # histórico de sessões concluídas
  utils/
    formato.dart                # Hz, tempo mm:ss, data/hora
  widgets/
    sessao_card.dart            # card de sessão
    estado_widget.dart          # estados vazios/erro e banners de aviso
```
