/** Erro de aplicação convertido em resposta JSON `{ "erro": "...", "detalhes"?: [...] }`. */
export class ErroApi extends Error {
  constructor(mensagem, status = 400, detalhes = undefined) {
    super(mensagem);
    this.name = 'ErroApi';
    this.status = status;
    this.detalhes = detalhes;
  }
}
