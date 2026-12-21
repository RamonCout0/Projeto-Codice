import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/integracoes.dart';

import 'package:flutter/foundation.dart';

import '../dados/central.dart';

Future<String?> confirmarPedido(
  BuildContext context,
  Pedido pedido,
  TextEditingController campo,
) async {
  if (pedido.acao == 'aviso') return pedido.texto;
  final pausa = pedido.acao == 'pausa';
  final id = pausa ? 'timer' : pedido.acao;
  final acao = atalhos[id]!;
  final prefs = context.read<Integracoes>();
  bool permitido() =>
      prefs.pronto && !prefs.salvando && !prefs.ocultos.contains(id);
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android)
    return 'Este atalho precisa do Android. O pedido ficou neste aparelho.';
  if (!permitido())
    return 'Atalho indisponível. Confira Privacidade e conta → Atalhos do celular.';
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      icon: Icon(acao.$2),
      title: Text(pausa ? 'Quer fazer uma pausa?' : acao.$1),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pausa
                ? 'Que tal descansar por 5 minutos?'
                : pedido.resumo.isEmpty
                ? acao.$3
                : pedido.resumo,
          ),
          if (id == 'agenda')
            const Text('Duração inicial de 1 hora. Ajuste no calendário.'),
          const SizedBox(height: 12),
          const Text(
            'Pedido interpretado no aparelho. Confira os dados no Android antes de concluir.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(id == 'bateria' ? 'Consultar' : 'Abrir no Android'),
        ),
      ],
    ),
  );
  if (!context.mounted || confirmar != true) return null;
  if (!permitido()) return 'A preferência mudou. Revise os atalhos.';
  final d = pedido.quando;
  if (d != null && !d.isAfter(DateTime.now()))
    return 'Esse horário já passou. Escolha outro.';
  try {
    final r = await const MethodChannel('codice/assistente')
        .invokeMethod<String>(id == 'foco' ? 'timer' : id, {
          'texto': pausa ? '5' : pedido.texto,
          if (id == 'agenda') 'inicio': d!.millisecondsSinceEpoch,
          if (id == 'alarme') ...{'hora': d!.hour, 'minuto': d.minute},
        });
    if (!context.mounted) return null;
    if (id == 'contato') {
      if (r != null && r.isNotEmpty) campo.text = r;
      return null;
    }
    campo.clear();
    return id == 'bateria' ? r ?? 'Carga indisponível.' : null;
  } catch (_) {
    return 'Não consegui abrir esse recurso. Confira os aplicativos instalados.';
  }
}
