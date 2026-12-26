import 'package:flutter/material.dart';

import '../models/sessao.dart';
import '../services/api.dart';
import '../theme.dart';

class NovaSessaoScreen extends StatefulWidget {
  final CriarSessaoCallback onCriar;
  final VoidCallback? onCriada;

  const NovaSessaoScreen({super.key, required this.onCriar, this.onCriada});

  @override
  State<NovaSessaoScreen> createState() => _NovaSessaoScreenState();
}

class _NovaSessaoScreenState extends State<NovaSessaoScreen> {
  static const List<int> _presetsFrequencia = <int>[174, 285, 396, 432, 528];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();

  double _frequencia = 432;
  int _duracao = 10;
  bool _enviando = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _enviando = true);

    Sessao? criada;
    try {
      criada = await widget.onCriar(
        titulo: _tituloController.text.trim(),
        descricao: _descricaoController.text.trim(),
        frequenciaHz: _frequencia,
        duracaoMin: _duracao,
      );
    } catch (_) {
      criada = null;
    }

    if (!mounted) return;
    setState(() => _enviando = false);

    if (criada != null) {
      form.reset();
      _tituloController.clear();
      _descricaoController.clear();
      setState(() {
        _frequencia = 432;
        _duracao = 10;
      });
      final callback = widget.onCriada;
      if (callback != null) callback();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível criar a sessão. Tente novamente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Crie sua sessão',
              style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Escolha o tema, a duração e a frequência de sonificação. Você poderá ouvir e concluir a sessão em seguida.',
              style: tema.textTheme.bodyMedium?.copyWith(color: kTextoSuave, height: 1.45),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _tituloController,
              maxLength: 60,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título da sessão',
                hintText: 'Ex.: Respiração profunda',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().length < 3) {
                  return 'Informe um título com pelo menos 3 caracteres.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descricaoController,
              maxLength: 200,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descrição (opcional)',
                hintText: 'Ex.: Prática para acalmar a mente antes de dormir.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kSuperficie,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLinha),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.graphic_eq_rounded, color: kSecundaria, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Frequência de sonificação',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: kSecundaria.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kSecundaria.withOpacity(0.4)),
                        ),
                        child: Text(
                          '${_frequencia.round()} Hz',
                          style: const TextStyle(
                            color: kSecundaria,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Slider(
                    value: _frequencia.clamp(100.0, 600.0).toDouble(),
                    min: 100,
                    max: 600,
                    divisions: 500,
                    label: '${_frequencia.round()} Hz',
                    semanticFormatterCallback: (v) => '${v.round()} hertz',
                    onChanged: (v) => setState(() => _frequencia = v.roundToDouble()),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final preset in _presetsFrequencia)
                        ChoiceChip(
                          label: Text('$preset Hz'),
                          selected: _frequencia.round() == preset,
                          selectedColor: kPrimaria.withOpacity(0.32),
                          onSelected: (_) => setState(() => _frequencia = preset.toDouble()),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Frequências mais graves (174–396 Hz) tendem a acalmar; 432–528 Hz são associadas a foco e clareza.',
                    style: tema.textTheme.bodySmall?.copyWith(color: kTextoSuave, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kSuperficie,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLinha),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.timer_outlined, color: kSecundaria, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Duração da sessão',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: kSecundaria.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kSecundaria.withOpacity(0.4)),
                        ),
                        child: Text(
                          '$_duracao min',
                          style: const TextStyle(
                            color: kSecundaria,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Slider(
                    value: _duracao.clamp(1, 60).toDouble(),
                    min: 1,
                    max: 60,
                    divisions: 59,
                    label: '$_duracao min',
                    semanticFormatterCallback: (v) => '${v.round()} minutos',
                    onChanged: (v) => setState(() => _duracao = v.round()),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sessões curtas (5 min) funcionam bem para pausas; 20 a 30 min favorecem práticas mais profundas.',
                    style: tema.textTheme.bodySmall?.copyWith(color: kTextoSuave, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _enviando ? null : _enviar,
              icon: _enviando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_enviando ? 'Criando sessão…' : 'Criar sessão'),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kPrimaria.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kPrimaria.withOpacity(0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.lightbulb_outline_rounded, color: kPrimaria, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'A sonificação combina a sua respiração com um tom na frequência escolhida. Use fones de ouvido em volume confortável e sente-se em uma posição estável.',
                      style: tema.textTheme.bodySmall?.copyWith(color: kTexto, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
