import 'package:flutter/material.dart';

import '../models/sessao.dart';
import '../theme.dart';
import '../utils/formato.dart';

class SessaoCard extends StatelessWidget {
  final Sessao sessao;
  final VoidCallback onAbrir;

  const SessaoCard({super.key, required this.sessao, required this.onAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(colors: <Color>[kPrimaria, kSecundaria]),
                    ),
                    child: const Icon(Icons.self_improvement_rounded, color: Color(0xFF0A0C17)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          sessao.titulo,
                          style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (sessao.descricao.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            sessao.descricao,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: kTextoSuave,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (sessao.concluida) ...<Widget>[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: kSucesso.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: kSucesso.withOpacity(0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.check_circle_rounded, size: 13, color: kSucesso),
                          SizedBox(width: 4),
                          Text(
                            'Concluída',
                            style: TextStyle(
                              color: kSucesso,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  _ChipInfo(
                    icone: Icons.graphic_eq_rounded,
                    texto: formatarFrequencia(sessao.frequenciaHz),
                  ),
                  const SizedBox(width: 8),
                  _ChipInfo(icone: Icons.timer_outlined, texto: '${sessao.duracaoMin} min'),
                  const Spacer(),
                  Text(
                    sessao.concluida ? 'Ouvir' : 'Iniciar',
                    style: const TextStyle(
                      color: kSecundaria,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: kSecundaria, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _ChipInfo({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: kSuperficieAlta,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: kLinha),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icone, size: 14, color: kSecundaria),
          const SizedBox(width: 5),
          Text(
            texto,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kTexto),
          ),
        ],
      ),
    );
  }
}
