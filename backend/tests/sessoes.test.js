import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';

import { createApp } from '../src/app.js';

async function iniciarServidor(opcoes = {}) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'meditacao-'));
  const dataFile = path.join(dir, 'sessoes.json');
  const app = createApp({ dataFile, seed: false, ...opcoes });
  const servidor = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const { port } = servidor.address();
  return {
    base: `http://127.0.0.1:${port}`,
    dataFile,
    async encerrar() {
      await new Promise((resolve) => servidor.close(resolve));
      fs.rmSync(dir, { recursive: true, force: true });
    },
  };
}

async function requisitar(base, metodo, caminho, corpo) {
  const opcoes = { method: metodo, headers: {} };
  if (corpo !== undefined) {
    opcoes.headers['content-type'] = 'application/json';
    opcoes.body = typeof corpo === 'string' ? corpo : JSON.stringify(corpo);
  }
  const resposta = await fetch(base + caminho, opcoes);
  let json = null;
  try {
    json = await resposta.json();
  } catch {
    json = null;
  }
  return { status: resposta.status, corpo: json };
}

const SESSAO_VALIDA = { titulo: 'Meditação da manhã', duracaoMin: 12, frequenciaHz: 528, tipo: 'foco' };

test('GET /api/health responde ok', async () => {
  const servidor = await iniciarServidor();
  try {
    const { status, corpo } = await requisitar(servidor.base, 'GET', '/api/health');
    assert.equal(status, 200);
    assert.equal(corpo.status, 'ok');
    assert.equal(corpo.servico, 'app-meditacao-sonificacao');
    assert.equal(corpo.totalSessoes, 0);
  } finally {
    await servidor.encerrar();
  }
});

test('fluxo completo: criar, listar, obter e concluir sessão', async () => {
  const servidor = await iniciarServidor();
  try {
    const criada = await requisitar(servidor.base, 'POST', '/api/sessoes', SESSAO_VALIDA);
    assert.equal(criada.status, 201);
    assert.equal(criada.corpo.titulo, 'Meditação da manhã');
    assert.equal(criada.corpo.status, 'pendente');
    assert.equal(criada.corpo.duracaoMin, 12);
    assert.equal(criada.corpo.frequenciaHz, 528);
    assert.equal(criada.corpo.tipo, 'foco');
    assert.equal(criada.corpo.concluidaEm, null);
    assert.equal(criada.corpo.duracaoRealizadaMin, null);
    assert.ok(criada.corpo.id);
    assert.ok(criada.corpo.criadaEm);

    const listagem = await requisitar(servidor.base, 'GET', '/api/sessoes');
    assert.equal(listagem.status, 200);
    assert.equal(listagem.corpo.total, 1);
    assert.equal(listagem.corpo.sessoes[0].id, criada.corpo.id);

    const obtida = await requisitar(servidor.base, 'GET', `/api/sessoes/${criada.corpo.id}`);
    assert.equal(obtida.status, 200);
    assert.equal(obtida.corpo.id, criada.corpo.id);

    const concluida = await requisitar(servidor.base, 'POST', `/api/sessoes/${criada.corpo.id}/concluir`);
    assert.equal(concluida.status, 200);
    assert.equal(concluida.corpo.status, 'concluida');
    assert.equal(concluida.corpo.duracaoRealizadaMin, 12);
    assert.ok(concluida.corpo.concluidaEm);

    const novamente = await requisitar(servidor.base, 'POST', `/api/sessoes/${criada.corpo.id}/concluir`);
    assert.equal(novamente.status, 409);
    assert.match(novamente.corpo.erro, /já foi concluída/);
  } finally {
    await servidor.encerrar();
  }
});

test('concluir aceita duracaoRealizadaMin customizada e valida o limite', async () => {
  const servidor = await iniciarServidor();
  try {
    const criada = await requisitar(servidor.base, 'POST', '/api/sessoes', SESSAO_VALIDA);

    const invalida = await requisitar(servidor.base, 'POST', `/api/sessoes/${criada.corpo.id}/concluir`, {
      duracaoRealizadaMin: 99,
    });
    assert.equal(invalida.status, 400);
    assert.equal(invalida.corpo.detalhes[0].campo, 'duracaoRealizadaMin');

    const valida = await requisitar(servidor.base, 'POST', `/api/sessoes/${criada.corpo.id}/concluir`, {
      duracaoRealizadaMin: 7,
    });
    assert.equal(valida.status, 200);
    assert.equal(valida.corpo.duracaoRealizadaMin, 7);
  } finally {
    await servidor.encerrar();
  }
});

test('POST /api/sessoes aplica padrões e normaliza o tipo', async () => {
  const servidor = await iniciarServidor();
  try {
    const criada = await requisitar(servidor.base, 'POST', '/api/sessoes', { titulo: 'Só título', tipo: 'Respiração' });
    assert.equal(criada.status, 201);
    assert.equal(criada.corpo.tipo, 'respiracao');
    assert.equal(criada.corpo.duracaoMin, 10);
    assert.equal(criada.corpo.frequenciaHz, 432);
  } finally {
    await servidor.encerrar();
  }
});

test('POST /api/sessoes rejeita dados inválidos com 400 e detalhes', async () => {
  const servidor = await iniciarServidor();
  try {
    const semTitulo = await requisitar(servidor.base, 'POST', '/api/sessoes', { duracaoMin: 10 });
    assert.equal(semTitulo.status, 400);
    assert.equal(semTitulo.corpo.detalhes[0].campo, 'titulo');

    const variados = await requisitar(servidor.base, 'POST', '/api/sessoes', {
      titulo: 'x',
      duracaoMin: 0,
      frequenciaHz: 5000,
    });
    assert.equal(variados.status, 400);
    assert.deepEqual(
      variados.corpo.detalhes.map((erro) => erro.campo).sort(),
      ['duracaoMin', 'frequenciaHz'],
    );

    const duracaoQuebrada = await requisitar(servidor.base, 'POST', '/api/sessoes', { titulo: 'x', duracaoMin: 2.5 });
    assert.equal(duracaoQuebrada.status, 400);

    const jsonMalformado = await requisitar(servidor.base, 'POST', '/api/sessoes', '{"titulo": ');
    assert.equal(jsonMalformado.status, 400);
    assert.match(jsonMalformado.corpo.erro, /JSON malformado/);
  } finally {
    await servidor.encerrar();
  }
});

test('sessão inexistente retorna 404 em GET e em concluir', async () => {
  const servidor = await iniciarServidor();
  try {
    const obter = await requisitar(servidor.base, 'GET', '/api/sessoes/nao-existe');
    assert.equal(obter.status, 404);
    assert.match(obter.corpo.erro, /não encontrada/);

    const concluir = await requisitar(servidor.base, 'POST', '/api/sessoes/nao-existe/concluir');
    assert.equal(concluir.status, 404);

    const rotaInexistente = await requisitar(servidor.base, 'GET', '/api/rota-inexistente');
    assert.equal(rotaInexistente.status, 404);
    assert.match(rotaInexistente.corpo.erro, /rota não encontrada/);
  } finally {
    await servidor.encerrar();
  }
});

test('sessões persistem em JSON e são recarregadas por outra instância', async () => {
  const servidor = await iniciarServidor();
  try {
    await requisitar(servidor.base, 'POST', '/api/sessoes', SESSAO_VALIDA);
    assert.ok(fs.existsSync(servidor.dataFile));

    const salvo = JSON.parse(fs.readFileSync(servidor.dataFile, 'utf8'));
    assert.equal(salvo.length, 1);
    assert.equal(salvo[0].titulo, 'Meditação da manhã');

    const outroApp = createApp({ dataFile: servidor.dataFile, seed: false });
    const outroServidor = await new Promise((resolve) => {
      const s = outroApp.listen(0, '127.0.0.1', () => resolve(s));
    });
    try {
      const { port } = outroServidor.address();
      const listagem = await requisitar(`http://127.0.0.1:${port}`, 'GET', '/api/sessoes');
      assert.equal(listagem.corpo.total, 1);
      assert.equal(listagem.corpo.sessoes[0].titulo, 'Meditação da manhã');
    } finally {
      await new Promise((resolve) => outroServidor.close(resolve));
    }
  } finally {
    await servidor.encerrar();
  }
});

test('filtro por tipo e ordenação (mais recentes primeiro)', async () => {
  const servidor = await iniciarServidor();
  try {
    await requisitar(servidor.base, 'POST', '/api/sessoes', { ...SESSAO_VALIDA, titulo: 'Primeira', tipo: 'sono' });
    await requisitar(servidor.base, 'POST', '/api/sessoes', { ...SESSAO_VALIDA, titulo: 'Segunda', tipo: 'foco' });
    await requisitar(servidor.base, 'POST', '/api/sessoes', { ...SESSAO_VALIDA, titulo: 'Terceira', tipo: 'sono' });

    const todas = await requisitar(servidor.base, 'GET', '/api/sessoes');
    assert.deepEqual(todas.corpo.sessoes.map((s) => s.titulo), ['Terceira', 'Segunda', 'Primeira']);

    const sono = await requisitar(servidor.base, 'GET', '/api/sessoes?tipo=SONO');
    assert.equal(sono.corpo.total, 2);
    assert.deepEqual(sono.corpo.sessoes.map((s) => s.titulo), ['Terceira', 'Primeira']);
  } finally {
    await servidor.encerrar();
  }
});

test('seed cria três sessões de exemplo quando o arquivo está vazio', async () => {
  const servidor = await iniciarServidor({ seed: true });
  try {
    const listagem = await requisitar(servidor.base, 'GET', '/api/sessoes');
    assert.equal(listagem.corpo.total, 3);
    assert.ok(listagem.corpo.sessoes.every((s) => s.status === 'pendente'));
  } finally {
    await servidor.encerrar();
  }
});
