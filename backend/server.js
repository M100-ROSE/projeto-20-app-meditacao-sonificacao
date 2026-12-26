import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { createApp } from './src/app.js';

const DIR_ATUAL = path.dirname(fileURLToPath(import.meta.url));

const porta = Number.parseInt(process.env.PORT ?? '3000', 10) || 3000;
const dataFile = process.env.DATA_FILE ?? path.join(DIR_ATUAL, 'data', 'sessoes.json');

const app = createApp({ dataFile });

const servidor = app.listen(porta, '0.0.0.0', () => {
  console.log(`app-meditacao-sonificacao backend ouvindo em http://0.0.0.0:${porta} (dados: ${dataFile})`);
});

function encerrar(sinal) {
  console.log(`${sinal} recebido, encerrando servidor...`);
  servidor.close(() => process.exit(0));
}

process.on('SIGINT', () => encerrar('SIGINT'));
process.on('SIGTERM', () => encerrar('SIGTERM'));
