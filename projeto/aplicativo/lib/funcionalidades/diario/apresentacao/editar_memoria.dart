import 'package:material_ui/material_ui.dart';

import '../modelos/memoria.dart';
import '../dominio/leitura_diario.dart';

class EditarMemoria extends StatefulWidget {
  const EditarMemoria({super.key, required this.memoria});
  final Memoria memoria;
  @override
  State<EditarMemoria> createState() => _EditarMemoriaState();
}

class _EditarMemoriaState extends State<EditarMemoria> {
  late bool pessoal = widget.memoria.pessoal;
  final _form = GlobalKey<FormState>();
  late final _texto = TextEditingController(text: widget.memoria.texto);
  late final _etiquetas = TextEditingController(
    text: widget.memoria.etiquetas
        .where((e) => e.toLowerCase() != 'pessoal')
        .join(', '),
  );

  @override
  void dispose() {
    _texto.dispose();
    _etiquetas.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_form.currentState!.validate()) return;
    final tags = _etiquetas.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    tags.removeWhere((e) => e.toLowerCase() == 'pessoal');
    if (pessoal) tags.add('pessoal');
    Navigator.pop(
      context,
      Memoria(
        _texto.text.trim(),
        tags.isEmpty ? {'geral'} : tags,
        widget.memoria.quando,
        id: widget.memoria.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar memória'),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _texto,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Texto da memória'),
              validator: (v) => LeituraDiario().contarPalavras(v ?? '') < 5
                  ? 'Escreva pelo menos cinco palavras.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _etiquetas,
              decoration: const InputDecoration(
                labelText: 'Etiquetas',
                helperText: 'Separe por vírgulas.',
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ensinar à NAVI'),
              subtitle: const Text(
                'Inclui no crescimento e permite selecionar esta memória para a IA. Desmarcar pode reduzir a idade.',
              ),
              value: pessoal,
              onChanged: (v) => setState(() => pessoal = v ?? false),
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
      FilledButton(onPressed: _salvar, child: const Text('Salvar')),
    ],
  );
}
