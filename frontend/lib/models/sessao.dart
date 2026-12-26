double? _paraDouble(dynamic valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  return double.tryParse(valor.toString().replaceAll(',', '.'));
}

int? _paraInt(dynamic valor) {
  if (valor == null) return null;
  if (valor is int) return valor;
  if (valor is num) return valor.round();
  final texto = valor.toString();
  return int.tryParse(texto) ?? double.tryParse(texto)?.round();
}

DateTime? _paraData(dynamic valor) {
  if (valor == null) return null;
  if (valor is DateTime) return valor;
  return DateTime.tryParse(valor.toString());
}

class Sessao {
  final String id;
  final String titulo;
  final String descricao;
  final double frequenciaHz;
  final int duracaoMin;
  final bool concluida;
  final DateTime? criadaEm;
  final DateTime? concluidaEm;

  const Sessao({
    required this.id,
    required this.titulo,
    this.descricao = '',
    this.frequenciaHz = 432,
    this.duracaoMin = 10,
    this.concluida = false,
    this.criadaEm,
    this.concluidaEm,
  });

  factory Sessao.fromJson(Map<String, dynamic> json) {
    final freq = _paraDouble(
      json['frequencia_hz'] ?? json['frequencia'] ?? json['frequenciaHz'] ?? json['frequency_hz'],
    );
    final dur = _paraInt(
      json['duracao_min'] ??
          json['duracao_minutos'] ??
          json['duracao'] ??
          json['duracaoMin'] ??
          json['duration_min'],
    );
    final concluidaEm = _paraData(
      json['concluida_em'] ?? json['concluidaEm'] ?? json['finalizada_em'],
    );
    final bool concluida =
        json['concluida'] == true || concluidaEm != null || json['status'] == 'concluida';

    return Sessao(
      id: '${json['id'] ?? json['_id'] ?? ''}',
      titulo: (json['titulo'] ?? json['nome'] ?? json['title'] ?? 'Sessão sem título').toString(),
      descricao: (json['descricao'] ?? json['description'] ?? '').toString(),
      frequenciaHz: (freq == null || freq <= 0) ? 432 : freq,
      duracaoMin: (dur == null || dur <= 0) ? 10 : dur,
      concluida: concluida,
      criadaEm: _paraData(json['criado_em'] ?? json['created_at'] ?? json['criadaEm']),
      concluidaEm: concluidaEm,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'titulo': titulo,
      'descricao': descricao,
      'frequencia_hz': double.parse(frequenciaHz.toStringAsFixed(1)),
      'duracao_min': duracaoMin,
    };
  }

  Sessao concluirLocal() {
    return Sessao(
      id: id,
      titulo: titulo,
      descricao: descricao,
      frequenciaHz: frequenciaHz,
      duracaoMin: duracaoMin,
      concluida: true,
      criadaEm: criadaEm,
      concluidaEm: DateTime.now(),
    );
  }
}
