import cors from 'cors';
import express from 'express';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { ErroApi } from './errors.js';
import { criarRotasSessoes } from './routes/sessoes.js';
import { Store } from './store.js';

const DIR_ATUAL = path.dirname(fileURLToPath(import.meta.url));
const DATA_FILE_PADRAO = path.join(DIR_ATUAL, '..', 'data', 'sessoes.json');

/**
 * Monta a aplicação Express. Em testes, passe `dataFile`, `seed`, `maxSessoes` ou `store`.
 */
export function createApp(options = {}) {
  const app = express();
  const store =
    options.store ??
    new Store({
      dataFile: options.dataFile ?? process.env.DATA_FILE ?? DATA_FILE_PADRAO,
      seed: options.seed ?? true,
      maxSessoes: options.maxSessoes,
    });

  app.locals.store = store;
  app.disable('x-powered-by');
  app.use(cors());
  app.use(express.json({ limit: '100kb' }));

  // GET /api/health
  app.get('/api/health', (req, res) => {
    res.json({
      status: 'ok',
      servico: 'app-meditacao-sonificacao',
      versao: '1.0.0',
      totalSessoes: store.listar().length,
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/sessoes', criarRotasSessoes(store));

  // 404 JSON para rotas inexistentes
  app.use((req, res) => {
    res.status(404).json({ erro: 'rota não encontrada' });
  });

  // Tratamento centralizado de erros
  // eslint-disable-next-line no-unused-vars
  app.use((erro, req, res, next) => {
    if (res.headersSent) {
      return next(erro);
    }
    if (erro instanceof ErroApi) {
      const corpo = { erro: erro.message };
      if (erro.detalhes) {
        corpo.detalhes = erro.detalhes;
      }
      return res.status(erro.status).json(corpo);
    }
    if (erro?.type === 'entity.parse.failed') {
      return res.status(400).json({ erro: 'corpo da requisição inválido (JSON malformado)' });
    }
    if (erro?.type === 'entity.too.large') {
      return res.status(413).json({ erro: 'corpo da requisição muito grande' });
    }
    console.error('[erro interno]', erro?.message ?? erro);
    return res.status(500).json({ erro: 'erro interno do servidor' });
  });

  return app;
}
