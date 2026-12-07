import 'package:flutter/material.dart';

import 'BancoMemorias.dart';
import 'Memoria.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Códice • Persistência',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: MemoriasScreen(banco: BancoMemorias.demonstracao),
    ),
  );
}

class MemoriasScreen extends StatefulWidget {
  const MemoriasScreen({super.key, required this.banco, this.aoAlterar});

  final BancoMemorias banco;
  final VoidCallback? aoAlterar;

  @override
  State<MemoriasScreen> createState() => _MemoriasScreenState();
}

class _MemoriasScreenState extends State<MemoriasScreen> {
  late Future<List<Memoria>> _consulta;
  String _busca = '';
  bool _gravando = false;

  @override
  void initState() {
    super.initState();
    _consulta = widget.banco.listar();
  }

  void _buscar(String termo) {
    setState(() {
      _busca = termo;
      _consulta = widget.banco.listar(busca: termo);
    });
  }

  Future<void> _gravar(Future<void> Function() operacao) async {
    if (_gravando) return;
    final aoAlterar = widget.aoAlterar;
    setState(() => _gravando = true);
    try {
      await operacao();
      aoAlterar?.call();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar a alteração.')),
        );
      }
    } finally {
      if (mounted) {
        _gravando = false;
        _buscar(_busca);
      }
    }
  }

  Future<void> _editar([Memoria? memoria]) async {
    final resultado = await showDialog<Memoria>(
      context: context,
      builder: (_) => _FormularioMemoria(memoria: memoria),
    );
    if (!mounted || resultado == null) return;
    await _gravar(() async {
      if (resultado.id == null) {
        await widget.banco.inserir(resultado);
      } else {
        await widget.banco.atualizar(resultado);
      }
    });
  }

  Future<void> _excluir(Memoria memoria) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir memória?'),
        content: Text(memoria.texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmou != true) return;
    await _gravar(() => widget.banco.excluir(memoria.id!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Memórias da Frost')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _gravando ? null : () => _editar(),
        icon: const Icon(Icons.add),
        label: const Text('Nova memória'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: _buscar,
                decoration: const InputDecoration(
                  labelText: 'Buscar no texto',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            if (_gravando) const LinearProgressIndicator(),
            Expanded(
              child: FutureBuilder<List<Memoria>>(
                future: _consulta,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: TextButton(
                        onPressed: () => _buscar(_busca),
                        child: const Text(
                          'Falha ao carregar. Tentar novamente',
                        ),
                      ),
                    );
                  }
                  final memorias = snapshot.requireData;
                  if (memorias.isEmpty) {
                    return Center(
                      child: Text(
                        _busca.trim().isEmpty
                            ? 'Nenhuma memória guardada.'
                            : 'Nenhuma memória corresponde à busca.',
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: memorias.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final memoria = memorias[index];
                      final data = MaterialLocalizations.of(context)
                          .formatCompactDate(memoria.quando);
                      return ListTile(
                        title: Text(memoria.texto),
                        subtitle: Text(
                          '$data  ·  ${memoria.etiquetas.join(', ')}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar memória',
                              onPressed: _gravando
                                  ? null
                                  : () => _editar(memoria),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Excluir memória',
                              onPressed: _gravando
                                  ? null
                                  : () => _excluir(memoria),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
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
    );
  }
}

class _FormularioMemoria extends StatefulWidget {
  const _FormularioMemoria({this.memoria});

  final Memoria? memoria;

  @override
  State<_FormularioMemoria> createState() => _FormularioMemoriaState();
}

class _FormularioMemoriaState extends State<_FormularioMemoria> {
  final _form = GlobalKey<FormState>();
  late final _texto = TextEditingController(text: widget.memoria?.texto);
  late final _etiquetas = TextEditingController(
    text: widget.memoria?.etiquetas.join(', '),
  );

  @override
  void dispose() {
    _texto.dispose();
    _etiquetas.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (!_form.currentState!.validate()) return;
    final etiquetas = _etiquetas.text
        .split(',')
        .map((valor) => valor.trim())
        .where((valor) => valor.isNotEmpty)
        .toSet();
    Navigator.pop(
      context,
      Memoria(
        _texto.text.trim(),
        etiquetas.isEmpty ? {'geral'} : etiquetas,
        widget.memoria?.quando ?? DateTime.now(),
        id: widget.memoria?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.memoria == null ? 'Nova memória' : 'Editar memória'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _texto,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Texto'),
                validator: (valor) => (valor ?? '').trim().isEmpty
                    ? 'Escreva o texto da memória.'
                    : null,
              ),
              TextFormField(
                controller: _etiquetas,
                decoration: const InputDecoration(
                  labelText: 'Etiquetas separadas por vírgula',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirmar, child: const Text('Salvar')),
      ],
    );
  }
}
