import { Router } from 'express';

import { ErroApi } from '../errors.js';
import { normalizarTipo, validarConclusaoSessao, validarCriacaoSessao } from '../validacao.js';

/** Cria o router montado em `/api/sessoes`. */
export function criarRotasSessoes(store) {
  const router = Router();

  // GET /api/sessoes?tipo=
  router.get('/', (req, res) => {
    const tipoBruto = typeof req.query.tipo === 'string' ? req.query.tipo.trim() : '';
    const tipo = tipoBruto ? normalizarTipo(tipoBruto) : undefined;
    const sessoes = store.listar({ tipo });
    res.json({ total: sessoes.length, sessoes });
  });

  // POST /api/sessoes
  router.post('/', (req, res) => {
    const dados = validarCriacaoSessao(req.body);
    const sessao = store.criar(dados);
    res.status(201).json(sessao);
  });

  // GET /api/sessoes/:id
  router.get('/:id', (req, res) => {
    const sessao = store.buscar(req.params.id);
    if (!sessao) {
      throw new ErroApi(`sessão '${req.params.id}' não encontrada`, 404);
    }
    res.json(sessao);
  });

  // POST /api/sessoes/:id/concluir
  router.post('/:id/concluir', (req, res) => {
    const sessao = store.buscar(req.params.id);
    if (!sessao) {
      throw new ErroApi(`sessão '${req.params.id}' não encontrada`, 404);
    }
    const { duracaoRealizadaMin } = validarConclusaoSessao(req.body, sessao.duracaoMin);
    const concluida = store.concluir(sessao.id, duracaoRealizadaMin);
    res.json(concluida);
  });

  return router;
}
