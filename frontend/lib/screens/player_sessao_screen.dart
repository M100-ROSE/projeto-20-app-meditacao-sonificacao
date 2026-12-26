import 'dart:async';

import 'package:flutter/material.dart';

import '../models/sessao.dart';
import '../services/api.dart';
import '../theme.dart';
import '../utils/formato.dart';
import '../widgets/estado_widget.dart';

class PlayerSessaoScreen extends StatefulWidget {
  final Sessao sessao;
  final ConcluirSessaoCallback onConcluir;

  const PlayerSessaoScreen({super.key, required this.sessao, required this.onConcluir});

  @override
  State<PlayerSessaoScreen> createState() => _PlayerSessaoScreenState();
}

class _PlayerSessaoScreenState extends State<PlayerSessaoScreen> {
  Timer? _timer;
  late int _totalSegundos;
  late int _restantes;
  bool _rodando = true;
  bool _concluindo = false;
  bool _concluida = false;
  double _pulso = 1.0;
  String? _statusConclusao;

  @override
  void initState() {
    super.initState();
    _totalSegundos = widget.sessao.duracaoMin * 60;
    _restantes = _totalSegundos;
    _iniciarTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _iniciarTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_rodando || _concluida || _concluindo) return;
      final acabou = _restantes <= 1;
      setState(() {
        _restantes = acabou ? 0 : _restantes - 1;
        _pulso = _pulso > 1.0 ? 1.0 : 1.06;
        if (acabou) _rodando = false;
      });
      if (acabou) _finalizar();
    });
  }

  void _alternar() {
    if (_concluida || _concluindo || _restantes == 0) return;
    setState(() => _rodando = !_rodando);
  }

  void _reiniciar() {
    if (_concluida || _concluindo) return;
    setState(() {
      _restantes = _totalSegundos;
      _rodando = true;
      _pulso = 1.0;
    });
    _iniciarTimer();
  }

  Future<void> _finalizar() async {
    if (_concluindo || _concluida) return;
    _timer?.cancel();
    setState(() {
      _concluindo = true;
      _rodando = false;
    });

    bool sincronizado = false;
    try {
      sincronizado = await widget.onConcluir(widget.sessao);
    } catch (_) {
      sincronizado = false;
    }

    if (!mounted) return;
    setState(() {
      _concluindo = false;
      _concluida = true;
      _statusConclusao = sincronizado
          ? 'Conclusão sincronizada com o servidor.'
          : 'Sem conexão com a API: conclusão registrada apenas neste dispositivo.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sessao = widget.sessao;
    final progresso = _totalSegundos == 0 ? 0.0 : 1 - (_restantes / _totalSegundos);
    final progressoSeguro = progresso.clamp(0.0, 1.0).toDouble();
    final ativo = _rodando && !_concluida && !_concluindo;

    return Scaffold(
      appBar: AppBar(
        title: Text(sessao.titulo, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (sessao.concluida && !_concluida) ...<Widget>[
                const BannerAviso(
                  texto: 'Esta sessão já foi concluída anteriormente. Você pode ouvir novamente quando quiser.',
                  cor: kSucesso,
                  icone: Icons.verified_rounded,
                ),
                const SizedBox(height: 14),
              ],
              if (sessao.descricao.isNotEmpty) ...<Widget>[
                Text(
                  sessao.descricao,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium?.copyWith(color: kTextoSuave, height: 1.45),
                ),
                const SizedBox(height: 18),
              ],
              Center(
                child: AnimatedScale(
                  scale: ativo ? _pulso : 1.0,
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                  child: SizedBox(
                    width: 250,
                    height: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: progressoSeguro,
                            strokeWidth: 10,
                            backgroundColor: kSuperficieAlta,
                            color: kSecundaria,
                          ),
                        ),
                        Container(
                          width: 194,
                          height: 194,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                kPrimaria.withOpacity(0.38),
                                kSecundaria.withOpacity(0.16),
                              ],
                            ),
                            border: Border.all(color: kPrimaria.withOpacity(0.45)),
                          ),
                          child: Icon(
                            _concluida
                                ? Icons.check_circle_rounded
                                : (_rodando
                                    ? Icons.graphic_eq_rounded
                                    : Icons.pause_circle_outline_rounded),
                            size: 66,
                            color: kTexto,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Semantics(
                liveRegion: true,
                label: 'Tempo restante ${formatarTempo(_restantes)}',
                child: ExcludeSemantics(
                  child: Text(
                    formatarTempo(_restantes),
                    textAlign: TextAlign.center,
                    style: tema.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Frequência de sonificação: ${formatarFrequencia(sessao.frequenciaHz)} · ${sessao.duracaoMin} min',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kSecundaria, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Text(
                _concluida
                    ? 'Sessão concluída.'
                    : _concluindo
                        ? 'Registrando conclusão…'
                        : _rodando
                            ? 'Sessão em andamento. Respire no ritmo do pulso.'
                            : 'Sessão pausada — retome quando quiser.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(color: kTextoSuave, height: 1.4),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _concluida || _concluindo ? null : _reiniciar,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Reiniciar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _concluida || _concluindo || _restantes == 0 ? null : _alternar,
                      icon: Icon(_rodando ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      label: Text(_rodando ? 'Pausar' : 'Retomar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _concluida || _concluindo ? null : _finalizar,
                  style: FilledButton.styleFrom(
                    backgroundColor: kSucesso,
                    foregroundColor: const Color(0xFF06231A),
                  ),
                  icon: _concluindo
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF06231A)),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(_concluindo ? 'Concluindo…' : 'Concluir sessão'),
                ),
              ),
              if (_concluida) ...<Widget>[
                const SizedBox(height: 14),
                BannerAviso(
                  texto: _statusConclusao ?? 'Sessão concluída!',
                  cor: kSucesso,
                  icone: Icons.check_circle_rounded,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Voltar para as sessões'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
