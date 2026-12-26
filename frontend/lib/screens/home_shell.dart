import 'package:flutter/material.dart';

import '../models/historico.dart';
import '../models/sessao.dart';
import '../services/api.dart';
import '../theme.dart';
import 'historico_screen.dart';
import 'lista_sessoes_screen.dart';
import 'nova_sessao_screen.dart';
import 'player_sessao_screen.dart';

const List<Sessao> _sessoesMock = <Sessao>[
  Sessao(
    id: 'mock-1',
    titulo: 'Respiração 4-7-8',
    descricao: 'Ciclos lentos de respiração para desacelerar o ritmo cardíaco.',
    frequenciaHz: 432,
    duracaoMin: 10,
  ),
  Sessao(
    id: 'mock-2',
    titulo: 'Raiz e estabilidade',
    descricao: 'Prática de ancoragem com frequência grave para acalmar o corpo.',
    frequenciaHz: 174,
    duracaoMin: 15,
  ),
  Sessao(
    id: 'mock-3',
    titulo: 'Clareza mental',
    descricao: 'Sessão curta para começar o dia com foco e atenção plena.',
    frequenciaHz: 528,
    duracaoMin: 5,
  ),
  Sessao(
    id: 'mock-4',
    titulo: 'Relaxamento noturno',
    descricao: 'Tons suaves e longos para preparar o corpo para o sono.',
    frequenciaHz: 285,
    duracaoMin: 20,
    concluida: true,
    concluidaEm: null,
  ),
];

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<String> _titulosAbas = <String>['Sessões', 'Nova sessão', 'Histórico'];

  final ApiService _api = ApiService();
  int _aba = 0;
  List<Sessao> _sessoes = <Sessao>[];
  List<RegistroHistorico> _registros = <RegistroHistorico>[];
  bool _carregando = true;
  String? _erro;
  bool _usandoMock = false;

  @override
  void initState() {
    super.initState();
    _carregarSessoes();
  }

  void _mostrarMensagem(String texto) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _carregarSessoes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _api.listarSessoes();
      if (!mounted) return;
      setState(() {
        _sessoes = lista;
        _usandoMock = false;
        _erro = null;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (_sessoes.isEmpty) {
          _sessoes = List<Sessao>.from(_sessoesMock);
        }
        _usandoMock = true;
        _erro = e is ApiException ? e.mensagem : 'Falha inesperada ao carregar as sessões.';
        _carregando = false;
      });
    }
  }

  Future<Sessao?> _criarSessao({
    required String titulo,
    required String descricao,
    required double frequenciaHz,
    required int duracaoMin,
  }) async {
    try {
      final nova = await _api.criarSessao(
        titulo: titulo,
        descricao: descricao,
        frequenciaHz: frequenciaHz,
        duracaoMin: duracaoMin,
      );
      if (!mounted) return nova;
      setState(() {
        _sessoes = <Sessao>[nova, ..._sessoes];
      });
      _mostrarMensagem('Sessão "$titulo" criada.');
      return nova;
    } catch (e) {
      final mensagem = e is ApiException ? e.mensagem : 'erro inesperado';
      final local = Sessao(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        titulo: titulo,
        descricao: descricao,
        frequenciaHz: frequenciaHz,
        duracaoMin: duracaoMin,
        criadaEm: DateTime.now(),
      );
      if (!mounted) return local;
      setState(() {
        _sessoes = <Sessao>[local, ..._sessoes];
      });
      _mostrarMensagem(
        'API indisponível ($mensagem). Sessão salva apenas neste dispositivo.',
      );
      return local;
    }
  }

  Future<bool> _concluirSessao(Sessao sessao) async {
    bool sincronizado = true;
    try {
      await _api.concluirSessao(sessao.id);
    } catch (_) {
      sincronizado = false;
    }
    if (!mounted) return sincronizado;

    setState(() {
      _sessoes = _sessoes.map((s) => s.id == sessao.id ? s.concluirLocal() : s).toList();
      final registro = RegistroHistorico(
        id: 'reg-${DateTime.now().millisecondsSinceEpoch}',
        sessaoId: sessao.id,
        titulo: sessao.titulo,
        frequenciaHz: sessao.frequenciaHz,
        duracaoMin: sessao.duracaoMin,
        concluidaEm: DateTime.now(),
        sincronizado: sincronizado && !sessao.id.startsWith('local-'),
      );
      _registros = <RegistroHistorico>[
        registro,
        ..._registros.where((r) => r.sessaoId != sessao.id),
      ];
    });

    _mostrarMensagem(
      sincronizado
          ? 'Sessão "${sessao.titulo}" concluída e registrada!'
          : 'Sem conexão com a API: conclusão de "${sessao.titulo}" registrada apenas neste dispositivo.',
    );
    return sincronizado;
  }

  void _abrirSessao(Sessao sessao) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerSessaoScreen(sessao: sessao, onConcluir: _concluirSessao),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Medita Sonora',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              _titulosAbas[_aba],
              style: const TextStyle(fontSize: 12, color: kTextoSuave, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Atualizar sessões',
            onPressed: _carregando ? null : _carregarSessoes,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _aba,
        children: <Widget>[
          ListaSessoesScreen(
            sessoes: _sessoes,
            carregando: _carregando,
            erro: _erro,
            usandoMock: _usandoMock,
            onAtualizar: _carregarSessoes,
            onAbrir: _abrirSessao,
            onCriarPrimeira: () => setState(() => _aba = 1),
          ),
          NovaSessaoScreen(
            onCriar: _criarSessao,
            onCriada: () => setState(() => _aba = 0),
          ),
          HistoricoScreen(
            sessoes: _sessoes,
            registros: _registros,
            carregando: _carregando,
            erro: _erro,
            usandoMock: _usandoMock,
            onAtualizar: _carregarSessoes,
            onAbrir: _abrirSessao,
            onIrParaSessoes: () => setState(() => _aba = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        backgroundColor: kSuperficie,
        indicatorColor: kPrimaria.withOpacity(0.24),
        surfaceTintColor: Colors.transparent,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'Sessões',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Nova',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_toggle_off_rounded),
            label: 'Histórico',
          ),
        ],
      ),
    );
  }
}
