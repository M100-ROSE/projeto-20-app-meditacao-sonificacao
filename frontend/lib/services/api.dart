import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/sessao.dart';

typedef CriarSessaoCallback = Future<Sessao?> Function({
  required String titulo,
  required String descricao,
  required double frequenciaHz,
  required int duracaoMin,
});

typedef ConcluirSessaoCallback = Future<bool> Function(Sessao sessao);

class ApiException implements Exception {
  final String mensagem;

  ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

class ApiService {
  /// Configurável em tempo de build/execução:
  /// flutter run --dart-define=API_URL=http://10.0.2.2:3000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3000',
  );

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _requisicao(
    String caminho, {
    String metodo = 'GET',
    Map<String, dynamic>? corpo,
  }) async {
    final uri = Uri.parse('$baseUrl$caminho');
    final cabecalhos = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };

    late http.Response resposta;
    try {
      if (metodo == 'POST') {
        resposta = await _client
            .post(uri, headers: cabecalhos, body: jsonEncode(corpo ?? <String, dynamic>{}))
            .timeout(const Duration(seconds: 15));
      } else {
        resposta = await _client
            .get(uri, headers: cabecalhos)
            .timeout(const Duration(seconds: 12));
      }
    } catch (_) {
      throw ApiException('Não foi possível conectar à API ($baseUrl).');
    }

    dynamic dados;
    final texto = utf8.decode(resposta.bodyBytes);
    if (texto.trim().isNotEmpty) {
      try {
        dados = jsonDecode(texto);
      } catch (_) {
        dados = null;
      }
    }

    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      String? mensagemApi;
      if (dados is Map) {
        mensagemApi = (dados['erro'] ?? dados['message'] ?? dados['error'])?.toString();
      }
      throw ApiException(mensagemApi ?? 'A API respondeu com erro ${resposta.statusCode}.');
    }

    if (dados is Map<String, dynamic>) return dados;
    if (dados is List) return <String, dynamic>{'itens': dados};
    return <String, dynamic>{};
  }

  Future<List<Sessao>> listarSessoes() async {
    final dados = await _requisicao('/api/sessoes');
    final lista = dados['itens'] ?? dados['sessoes'] ?? dados['data'];
    if (lista is! List) return <Sessao>[];
    return lista
        .whereType<Map<String, dynamic>>()
        .map(Sessao.fromJson)
        .toList(growable: false);
  }

  Future<Sessao> criarSessao({
    required String titulo,
    String descricao = '',
    required double frequenciaHz,
    required int duracaoMin,
  }) async {
    final dados = await _requisicao(
      '/api/sessoes',
      metodo: 'POST',
      corpo: <String, dynamic>{
        'titulo': titulo,
        'descricao': descricao,
        'frequencia_hz': double.parse(frequenciaHz.toStringAsFixed(1)),
        'duracao_min': duracaoMin,
      },
    );

    final bruto = dados['sessao'] ?? dados['item'] ?? (dados.isEmpty ? null : dados);
    final mapa = bruto is Map<String, dynamic> ? bruto : <String, dynamic>{};
    return Sessao.fromJson(<String, dynamic>{
      'titulo': titulo,
      'descricao': descricao,
      'frequencia_hz': frequenciaHz,
      'duracao_min': duracaoMin,
      ...mapa,
      if (mapa['id'] == null && mapa['_id'] == null)
        'id': 'local-${DateTime.now().millisecondsSinceEpoch}',
    });
  }

  Future<void> concluirSessao(String id) async {
    await _requisicao(
      '/api/sessoes/${Uri.encodeComponent(id)}/concluir',
      metodo: 'POST',
      corpo: <String, dynamic>{},
    );
  }
}
