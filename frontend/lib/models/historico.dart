import 'sessao.dart';

/// Registro de uma sessão concluída (pela API ou apenas neste dispositivo).
class RegistroHistorico {
  final String id;
  final String sessaoId;
  final String titulo;
  final double frequenciaHz;
  final int duracaoMin;
  final DateTime? concluidaEm;
  final bool sincronizado;

  const RegistroHistorico({
    required this.id,
    required this.sessaoId,
    required this.titulo,
    required this.frequenciaHz,
    required this.duracaoMin,
    this.concluidaEm,
    this.sincronizado = true,
  });

  factory RegistroHistorico.deSessao(Sessao sessao) {
    return RegistroHistorico(
      id: 'sessao-${sessao.id}',
      sessaoId: sessao.id,
      titulo: sessao.titulo,
      frequenciaHz: sessao.frequenciaHz,
      duracaoMin: sessao.duracaoMin,
      concluidaEm: sessao.concluidaEm,
      sincronizado: !sessao.id.startsWith('local-'),
    );
  }
}

/// Junta os registros locais com as sessões concluídas vindas da API,
/// sem duplicar e ordenando da conclusão mais recente para a mais antiga.
List<RegistroHistorico> montarHistorico(
  List<Sessao> sessoes,
  List<RegistroHistorico> registros,
) {
  final idsRegistrados = registros.map((r) => r.sessaoId).toSet();
  final dasSessoes = sessoes
      .where((s) => s.concluida && !idsRegistrados.contains(s.id))
      .map(RegistroHistorico.deSessao);

  final todos = <RegistroHistorico>[...registros, ...dasSessoes];
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  todos.sort((a, b) {
    final da = a.concluidaEm ?? epoch;
    final db = b.concluidaEm ?? epoch;
    return db.compareTo(da);
  });
  return todos;
}
