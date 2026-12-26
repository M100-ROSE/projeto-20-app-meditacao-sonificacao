import 'package:flutter/material.dart';

import '../models/historico.dart';
import '../models/sessao.dart';
import '../theme.dart';
import '../utils/formato.dart';
import '../widgets/estado_widget.dart';

class HistoricoScreen extends StatelessWidget {
  final List<Sessao> sessoes;
  final List<RegistroHistorico> registros;
  final bool carregando;
  final String? erro;
  final bool usandoMock;
  final Future<void> Function() onAtualizar;
  final void Function(Sessao) onAbrir;
  final VoidCallback onIrParaSessoes;

  const HistoricoScreen({
    super.key,
    required this.sessoes,
    required this.registros,
    required this.carregando,
    required this.erro,
    required this.usandoMock,
    required this.onAtualizar,
    required this.onAbrir,
    required this.onIrParaSessoes,
  });

  Sessao? _encontrarSessao(String id) {
    for (final s in sessoes) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final itens = montarHistorico(sessoes, registros);

    return RefreshIndicator(
      onRefresh: onAtualizar,
      color: kSecundaria,
      backgroundColor: kSuperficie,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: <Widget>[
          if (usandoMock) ...<Widget>[
            BannerAviso(
              texto:
                  'API indisponível (${erro ?? 'sem resposta'}). O histórico mostra os registros disponíveis neste dispositivo.',
            ),
            const SizedBox(height: 14),
          ] else if (erro != null) ...<Widget>[
            BannerAviso(
              texto: 'Não foi possível sincronizar com a API ($erro). Exibindo os registros disponíveis.',
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${itens.length} ${itens.length == 1 ? 'sessão concluída' : 'sessões concluídas'}',
                  style: const TextStyle(color: kTextoSuave, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              if (carregando && itens.isNotEmpty)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: kSecundaria),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (carregando && itens.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 90),
              child: Center(
                child: Column(
                  children: <Widget>[
                    CircularProgressIndicator(color: kSecundaria),
                    SizedBox(height: 16),
                    Text('Carregando histórico…', style: TextStyle(color: kTextoSuave)),
                  ],
                ),
              ),
            )
          else if (itens.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: EstadoMensagem(
                icone: Icons.history_rounded,
                titulo: 'Nenhuma sessão concluída ainda',
                mensagem:
                    'Quando você concluir uma sessão no player, ela aparecerá aqui com a data, a frequência e a duração.',
                rotuloAcao: 'Ver sessões',
                onAcao: onIrParaSessoes,
              ),
            )
          else
            for (final item in itens)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HistoricoCard(
                  item: item,
                  onAbrir: () {
                    final sessao = _encontrarSessao(item.sessaoId);
                    if (sessao != null) onAbrir(sessao);
                  },
                ),
              ),
        ],
      ),
    );
  }
}

class _HistoricoCard extends StatelessWidget {
  final RegistroHistorico item;
  final VoidCallback onAbrir;

  const _HistoricoCard({required this.item, required this.onAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corSelo = item.sincronizado ? kSucesso : kAlerta;
    final textoSelo = item.sincronizado ? 'Sincronizada' : 'Somente local';

    return Card(
      color: kSuperficie,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: kLinha),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAbrir,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: kSucesso.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: kSucesso, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.titulo,
                          style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatarDataHora(item.concluidaEm),
                          style: tema.textTheme.bodySmall?.copyWith(color: kTextoSuave),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: corSelo.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: corSelo.withOpacity(0.4)),
                    ),
                    child: Text(
                      textoSelo,
                      style: TextStyle(color: corSelo, fontSize: 10.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(Icons.graphic_eq_rounded, size: 15, color: kSecundaria),
                  const SizedBox(width: 5),
                  Text(
                    formatarFrequencia(item.frequenciaHz),
                    style: const TextStyle(fontSize: 12, color: kTextoSuave, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 14),
                  const Icon(Icons.timer_outlined, size: 15, color: kSecundaria),
                  const SizedBox(width: 5),
                  Text(
                    '${item.duracaoMin} min',
                    style: const TextStyle(fontSize: 12, color: kTextoSuave, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  const Text(
                    'Abrir',
                    style: TextStyle(color: kSecundaria, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: kSecundaria, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
