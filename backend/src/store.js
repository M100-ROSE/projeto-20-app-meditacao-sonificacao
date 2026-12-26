import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

import { ErroApi } from './errors.js';

const SEMENTES = [
  {
    titulo: 'Respiração 4-7-8',
    descricao: 'Inspire em 4 segundos, segure por 7 e solte o ar em 8. Ideal para acalmar antes de dormir.',
    tipo: 'respiracao',
    duracaoMin: 8,
    frequenciaHz: 432,
  },
  {
    titulo: 'Escaneamento corporal',
    descricao: 'Passeie a atenção pelo corpo dos pés à cabeça, soltando as tensões aos poucos.',
    tipo: 'body_scan',
    duracaoMin: 15,
    frequenciaHz: 528,
  },
  {
    titulo: 'Sono profundo',
    descricao: 'Som grave e constante para embalar o sono.',
    tipo: 'sono',
    duracaoMin: 20,
    frequenciaHz: 174,
  },
];

/**
 * Repositório de sessões de meditação: memória + arquivo JSON local.
 * As sessões são mantidas em ordem de criação; a listagem devolve as mais recentes primeiro.
 */
export class Store {
  constructor({ dataFile, seed = true, maxSessoes = 500 } = {}) {
    if (!dataFile) {
      throw new Error('Store requer dataFile');
    }
    this.dataFile = dataFile;
    this.seed = seed;
    this.maxSessoes = Math.max(1, maxSessoes);
    this.sessoes = [];
    this.carregar();
    if (this.seed && this.sessoes.length === 0) {
      this._semear();
    }
  }

  carregar() {
    try {
      const dados = JSON.parse(fs.readFileSync(this.dataFile, 'utf8'));
      if (Array.isArray(dados)) {
        this.sessoes = dados.filter((item) => item && typeof item === 'object' && typeof item.id === 'string');
      }
    } catch {
      this.sessoes = [];
    }
  }

  salvar() {
    fs.mkdirSync(path.dirname(this.dataFile), { recursive: true });
    const temporario = `${this.dataFile}.tmp`;
    fs.writeFileSync(temporario, JSON.stringify(this.sessoes, null, 2), 'utf8');
    fs.renameSync(temporario, this.dataFile);
  }

  _semear() {
    const agora = Date.now();
    this.sessoes = SEMENTES.map((semente, indice) => ({
      id: crypto.randomUUID(),
      ...semente,
      status: 'pendente',
      criadaEm: new Date(agora + indice).toISOString(),
      concluidaEm: null,
      duracaoRealizadaMin: null,
    }));
    try {
      this.salvar();
    } catch {
      // Sem permissão de escrita: segue apenas em memória.
    }
  }

  listar({ tipo } = {}) {
    let lista = [...this.sessoes].reverse();
    if (tipo) {
      lista = lista.filter((sessao) => sessao.tipo === tipo);
    }
    return lista.map((sessao) => structuredClone(sessao));
  }

  buscar(id) {
    const sessao = this.sessoes.find((item) => item.id === id);
    return sessao ? structuredClone(sessao) : null;
  }

  criar(dados) {
    const sessao = {
      id: crypto.randomUUID(),
      titulo: dados.titulo,
      descricao: dados.descricao ?? '',
      tipo: dados.tipo,
      duracaoMin: dados.duracaoMin,
      frequenciaHz: dados.frequenciaHz,
      status: 'pendente',
      criadaEm: new Date().toISOString(),
      concluidaEm: null,
      duracaoRealizadaMin: null,
    };

    this.sessoes.push(sessao);
    if (this.sessoes.length > this.maxSessoes) {
      this.sessoes = this.sessoes.slice(-this.maxSessoes);
    }

    try {
      this.salvar();
    } catch (erro) {
      this.sessoes = this.sessoes.filter((item) => item.id !== sessao.id);
      throw new ErroApi(`não foi possível salvar a sessão: ${erro.message}`, 500);
    }
    return structuredClone(sessao);
  }

  /** Marca a sessão como concluída. Lança ErroApi 404/409 quando aplicável. */
  concluir(id, duracaoRealizadaMin) {
    const sessao = this.sessoes.find((item) => item.id === id);
    if (!sessao) {
      throw new ErroApi(`sessão '${id}' não encontrada`, 404);
    }
    if (sessao.status === 'concluida') {
      throw new ErroApi(`sessão '${id}' já foi concluída`, 409);
    }

    const anterior = { ...sessao };
    sessao.status = 'concluida';
    sessao.concluidaEm = new Date().toISOString();
    sessao.duracaoRealizadaMin = duracaoRealizadaMin;

    try {
      this.salvar();
    } catch (erro) {
      Object.assign(sessao, anterior);
      throw new ErroApi(`não foi possível salvar a conclusão: ${erro.message}`, 500);
    }
    return structuredClone(sessao);
  }
}
