import 'package:flutter/material.dart';

import '../models/sessao.dart';
import '../services/api.dart';
import '../theme.dart';
import '../widgets/estado_widget.dart';
import '../widgets/sessao_card.dart';

class ListaSessoesScreen extends StatelessWidget {
  final List<Sessao> sessoes;
  final bool carregando;
  final String? erro;
  final bool usandoMock;
  final Future<void> Function() onAtualizar;
  final void Function(Sessao) onAbrir;
  final VoidCallback onCriarPrimeira;

  const ListaSessoesScreen({
    super.key,
    required this.sessoes,
    required this.carregando,
    required this.erro,
    required this.usandoMock,
    required this.onAtualizar,
    required this.onAbrir,
    required this.onCriarPrimeira,
  });

  @override
  Widget build(BuildContext context) {
    final concluidas = sessoes.where((s) => s.concluida).length;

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
                  'API indisponível (${erro ?? 'sem resposta'}). Exibindo dados locais; criar e concluir sessões continua funcionando neste dispositivo.',
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${sessoes.length} ${sessoes.length == 1 ? 'sessão' : 'sessões'} · $concluidas ${concluidas == 1 ? 'concluída' : 'concluídas'}',
                  style: const TextStyle(color: kTextoSuave, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              if (carregando && sessoes.isNotEmpty)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: kSecundaria),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (carregando && sessoes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 90),
              child: Center(
                child: Column(
                  children: <Widget>[
                    CircularProgressIndicator(color: kSecundaria),
                    SizedBox(height: 16),
                    Text('Carregando sessões…', style: TextStyle(color: kTextoSuave)),
                  ],
                ),
              ),
            )
          else if (sessoes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: EstadoMensagem(
                icone: erro != null ? Icons.cloud_off_rounded : Icons.spa_outlined,
                titulo: erro != null
                    ? 'Não foi possível carregar as sessões'
                    : 'Nenhuma sessão ainda',
                mensagem: erro != null
                    ? '$erro Verifique se o backend está rodando em ${ApiService.baseUrl}.'
                    : 'Crie sua primeira sessão de meditação guiada com sonificação em Hz.',
                rotuloAcao: erro != null ? 'Tentar novamente' : 'Criar primeira sessão',
                onAcao: erro != null
                    ? () {
                        onAtualizar();
                      }
                    : onCriarPrimeira,
              ),
            )
          else
            for (final s in sessoes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SessaoCard(sessao: s, onAbrir: () => onAbrir(s)),
              ),
        ],
      ),
    );
  }
}
