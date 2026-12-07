import 'dart:async';
import '../../../app/rotas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../estado/estado_codice.dart';
import '../modelos/memoria.dart';
import 'editar_memoria.dart';

class MemoriasTela extends StatefulWidget {
  const MemoriasTela({super.key});
  @override
  State<MemoriasTela> createState() => _MemoriasTelaState();
}

class _MemoriasTelaState extends State<MemoriasTela> {
  final _campo = TextEditingController();
  Timer? _pausa;
  late Future<List<Memoria>> _consulta;
  int _revisao = -1;
  bool _ocupada = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final estado = context.watch<EstadoCodice>();
    if (_revisao != estado.revisao) {
      _revisao = estado.revisao;
      _consulta = estado.buscar(_campo.text);
    }
  }

  void _buscar() {
    _pausa?.cancel();
    setState(
      () => _consulta = context.read<EstadoCodice>().buscar(_campo.text),
    );
  }

  @override
  void dispose() {
    _pausa?.cancel();
    _campo.dispose();
    super.dispose();
  }

  Future<void> _alterar(Memoria memoria, {required bool excluir}) async {
    if (_ocupada) return;
    setState(() => _ocupada = true);
    final estado = context.read<EstadoCodice>();
    try {
      if (excluir) {
        final confirmou = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Esquecer esta memória?'),
            content: Text(
              memoria.texto,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
        if (confirmou == true) await estado.esquecerMemoria(memoria);
      } else {
        final alterada = await showDialog<Memoria>(
          context: context,
          builder: (_) => EditarMemoria(memoria: memoria),
        );
        if (alterada != null) await estado.editarMemoria(alterada);
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não consegui atualizar a memória. Tente novamente.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _ocupada = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memórias da NAVI'),
        actions: [
          IconButton(
            tooltip: 'Revisitar memórias',
            icon: const Icon(Icons.auto_stories_outlined),
            onPressed: () => Navigator.of(context).pushNamed(Rotas.revisitar),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _campo,
                    decoration: InputDecoration(
                      labelText: 'Buscar por texto ou etiqueta',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _campo.clear();
                          _buscar();
                        },
                      ),
                    ),
                    onChanged: (_) {
                      _pausa?.cancel();
                      _pausa = Timer(
                        const Duration(milliseconds: 240),
                        _buscar,
                      );
                    },
                    onSubmitted: (_) => _buscar(),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<Memoria>>(
                    future: _consulta,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: TextButton.icon(
                            onPressed: _buscar,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Abrir o diário novamente'),
                          ),
                        );
                      }
                      final memorias = snapshot.requireData;
                      if (memorias.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _campo.text.trim().isEmpty
                                  ? 'Suas memórias aparecem aqui depois que você confirma um registro no Diário.'
                                  : 'Nenhuma memória corresponde à busca.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: memorias.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final m = memorias[i];
                          return Card(
                            key: ValueKey(m.id),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 6, 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          MaterialLocalizations.of(
                                            context,
                                          ).formatMediumDate(m.quando),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        SelectableText(m.texto),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          children: [
                                            for (final tag in m.etiquetas)
                                              Text(
                                                '#$tag',
                                                style: TextStyle(
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    enabled: !_ocupada,
                                    tooltip: 'Opções da memória',
                                    onSelected: (v) =>
                                        _alterar(m, excluir: v == 'excluir'),
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'editar',
                                        child: Text('Editar'),
                                      ),
                                      PopupMenuItem(
                                        value: 'excluir',
                                        child: Text('Excluir'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
