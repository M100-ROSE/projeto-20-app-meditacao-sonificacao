import { ErroApi } from './errors.js';

const DURACAO_MIN_PADRAO = 10;
const DURACAO_MIN_MIN = 1;
const DURACAO_MIN_MAX = 180;
const FREQUENCIA_PADRAO = 432;
const FREQUENCIA_MIN = 20;
const FREQUENCIA_MAX = 1000;
const TIPO_PADRAO = 'respiracao';
const TITULO_MAX = 100;
const TIPO_MAX = 40;
const DESCRICAO_MAX = 300;

/** Remove acentos, espaços extras e converte para minúsculas. */
export function normalizarTipo(valor) {
  return String(valor)
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .trim()
    .toLowerCase();
}

function objeto(corpo) {
  return corpo !== null && typeof corpo === 'object' && !Array.isArray(corpo);
}

/** Valida o corpo de POST /api/sessoes e devolve os dados normalizados. */
export function validarCriacaoSessao(corpo) {
  if (!objeto(corpo)) {
    throw new ErroApi('corpo da requisição deve ser um objeto JSON');
  }

  const erros = [];

  let titulo = '';
  if (typeof corpo.titulo !== 'string' || !corpo.titulo.trim()) {
    erros.push({ campo: 'titulo', mensagem: 'titulo é obrigatório' });
  } else {
    titulo = corpo.titulo.trim().replace(/\s+/g, ' ');
    if ([...titulo].length > TITULO_MAX) {
      erros.push({ campo: 'titulo', mensagem: `titulo deve ter no máximo ${TITULO_MAX} caracteres` });
    }
  }

  let duracaoMin = corpo.duracaoMin ?? DURACAO_MIN_PADRAO;
  if (typeof duracaoMin !== 'number' || !Number.isFinite(duracaoMin) || !Number.isInteger(duracaoMin)) {
    erros.push({ campo: 'duracaoMin', mensagem: 'duracaoMin deve ser um número inteiro (minutos)' });
  } else if (duracaoMin < DURACAO_MIN_MIN || duracaoMin > DURACAO_MIN_MAX) {
    erros.push({ campo: 'duracaoMin', mensagem: `duracaoMin deve estar entre ${DURACAO_MIN_MIN} e ${DURACAO_MIN_MAX} minutos` });
  }

  let frequenciaHz = corpo.frequenciaHz ?? FREQUENCIA_PADRAO;
  if (typeof frequenciaHz !== 'number' || !Number.isFinite(frequenciaHz)) {
    erros.push({ campo: 'frequenciaHz', mensagem: 'frequenciaHz deve ser um número (Hz)' });
  } else if (frequenciaHz < FREQUENCIA_MIN || frequenciaHz > FREQUENCIA_MAX) {
    erros.push({ campo: 'frequenciaHz', mensagem: `frequenciaHz deve estar entre ${FREQUENCIA_MIN} e ${FREQUENCIA_MAX} Hz` });
  }

  let tipo = TIPO_PADRAO;
  if (corpo.tipo !== undefined && corpo.tipo !== null && corpo.tipo !== '') {
    if (typeof corpo.tipo !== 'string') {
      erros.push({ campo: 'tipo', mensagem: 'tipo deve ser um texto' });
    } else {
      tipo = normalizarTipo(corpo.tipo);
      if (!tipo) {
        erros.push({ campo: 'tipo', mensagem: 'tipo não pode ser vazio' });
      } else if ([...tipo].length > TIPO_MAX) {
        erros.push({ campo: 'tipo', mensagem: `tipo deve ter no máximo ${TIPO_MAX} caracteres` });
      }
    }
  }

  let descricao = corpo.descricao ?? '';
  if (typeof descricao !== 'string') {
    erros.push({ campo: 'descricao', mensagem: 'descricao deve ser um texto' });
  } else {
    descricao = descricao.trim();
    if ([...descricao].length > DESCRICAO_MAX) {
      erros.push({ campo: 'descricao', mensagem: `descricao deve ter no máximo ${DESCRICAO_MAX} caracteres` });
    }
  }

  if (erros.length > 0) {
    throw new ErroApi(`dados inválidos: ${erros.map((erro) => erro.campo).join(', ')}`, 400, erros);
  }

  return { titulo, descricao, tipo, duracaoMin, frequenciaHz };
}

/** Valida o corpo (opcional) de POST /api/sessoes/:id/concluir. */
export function validarConclusaoSessao(corpo, duracaoMinSessao) {
  const padrao = { duracaoRealizadaMin: duracaoMinSessao };
  if (corpo === undefined || corpo === null) {
    return padrao;
  }
  if (!objeto(corpo)) {
    throw new ErroApi('corpo da requisição deve ser um objeto JSON');
  }

  const valor = corpo.duracaoRealizadaMin;
  if (valor === undefined || valor === null) {
    return padrao;
  }
  if (typeof valor !== 'number' || !Number.isInteger(valor) || valor < 1 || valor > duracaoMinSessao) {
    const mensagem = `duracaoRealizadaMin deve ser um número inteiro entre 1 e ${duracaoMinSessao}`;
    throw new ErroApi(mensagem, 400, [{ campo: 'duracaoRealizadaMin', mensagem }]);
  }
  return { duracaoRealizadaMin: valor };
}
