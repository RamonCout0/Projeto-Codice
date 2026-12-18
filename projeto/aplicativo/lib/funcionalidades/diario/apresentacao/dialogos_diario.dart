import 'package:material_ui/material_ui.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:codice_app/core/temas/cores.dart';
import 'package:codice_app/core/widgets/icones.dart';

/// "Posso guardar isso?" — nada vira memória sem confirmação.
Future<bool?> confirmarGuardar(
  BuildContext context,
  String texto,
  Set<String> etiquetas,
) {
  bool pessoal = etiquetas.any((e) => e.toLowerCase() == 'pessoal');
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, atualizar) => AlertDialog(
        scrollable: true,
        title: const Text('Posso guardar isso?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('«$texto»', maxLines: 4, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            Text(
              etiquetas.isEmpty
                  ? 'sem etiqueta — vai como "geral".'
                  : 'etiquetas: ${etiquetas.join(', ')}',
              style: TextStyle(color: Cores.roxoClaro, fontSize: 12),
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ensinar à NAVI'),
              subtitle: const Text(
                'É algo sobre mim. Pode contar para a idade e entrar no contexto enviado ao Ollama. Sem marcar, fica só no Diário.',
              ),
              value: pessoal,
              onChanged: (v) => atualizar(() => pessoal = v ?? false),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ainda não'),
          ),
          FilledButton(
            onPressed: () {
              etiquetas.removeWhere((e) => e.toLowerCase() == 'pessoal');
              if (pessoal) etiquetas.add('pessoal');
              Navigator.pop(ctx, true);
            },
            child: const Text('pode guardar'),
          ),
        ],
      ),
    ),
  );
}

/// Pergunta da contradição: true = mudou (substitui a antiga).
Future<bool?> perguntarContradicao(BuildContext context, Memoria antiga) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Cores.ambarFundo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Cores.ambarBorda),
      ),
      icon: IconeCodice(Ic.coracao, color: Cores.ambar),
      title: Text(
        '«${antiga.etiquetas.contains('emprego') ? 'Você mudou de emprego?' : 'Isso mudou?'}»',
      ),
      content: Text(
        'antes você me contou: «${antiga.texto}»\n\n'
        'dois fatos que eu guardo se contradizem.',
        style: TextStyle(color: Cores.ambarTexto, fontSize: 13),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Cores.ambar),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('não, é o mesmo'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Cores.ambar,
            foregroundColor: Cores.sobreAmbar,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('sim, mudei'),
        ),
      ],
    ),
  );
}

Future<String?> pedirNovaEtiqueta(BuildContext context) async {
  // O controller não é descartado aqui: o diálogo ainda usa o campo
  // durante a animação de saída.
  final campo = TextEditingController();
  final nome = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('nova etiqueta'),
      content: TextField(
        controller: campo,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'ex: família'),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, campo.text),
          child: const Text('adicionar'),
        ),
      ],
    ),
  );
  return nome?.trim();
}
