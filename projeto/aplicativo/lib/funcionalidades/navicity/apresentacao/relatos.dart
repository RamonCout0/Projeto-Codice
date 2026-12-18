import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/temas/cores.dart';
import '../../conta/estado/sessao.dart';
import '../../diario/apresentacao/dialogos_diario.dart';
import '../../diario/dominio/leitura_diario.dart';
import '../../diario/estado/estado_codice.dart';
import '../../diario/modelos/memoria.dart';
import '../dados/narracao.dart';
import '../estado/cidade_navi.dart';

class Relatos extends StatelessWidget {
  const Relatos({super.key});
  @override
  Widget build(BuildContext context) {
    final cidade = context.watch<CidadeNavi>();
    final nome = context.watch<Sessao>().perfil.nome;
    final fatos = cidade.fatos.reversed.toList();
    return Scaffold(
      appBar: AppBar(title: Text('Histórias de $nome')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: fatos.length + 1,
          separatorBuilder: (_, i) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            if (i == 0)
              return Text(
                'Acontecimentos recentes da cidade. Deixe um elogio ou uma orientação com suas próprias palavras.',
                style: TextStyle(color: Cores.textoSuave, height: 1.45),
              );
            final f = fatos[i - 1];
            final relato = narrar(f, nome);
            final social = f.outro?.isNotEmpty == true;
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Cores.cartao,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Cores.linha),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        social ? Icons.forum_outlined : Icons.place_outlined,
                        color: social ? Cores.roxo : Cores.ciano,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${f.area} · ${cidade.quando(f.quandoSegundos)}',
                          style: TextStyle(color: Cores.textoSecundario),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    relato,
                    style: TextStyle(
                      color: Cores.texto,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  if (social)
                    Wrap(
                      children: [
                        for (final tipo in ['Elogiar', 'Orientar'])
                          TextButton(
                            onPressed: () => _responder(context, relato, tipo),
                            child: Text(tipo),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _responder(
    BuildContext context,
    String relato,
    String tipo,
  ) async {
    final form = GlobalKey<FormState>();
    String texto = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(tipo),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(relato),
              const SizedBox(height: 16),
              TextFormField(
                autofocus: true,
                maxLines: 5,
                minLines: 2,
                maxLength: 600,
                decoration: const InputDecoration(
                  labelText: 'O que você gostaria de ensinar?',
                  helperText: 'Só sua resposta vai para o Diário.',
                  helperMaxLines: 2,
                ),
                onChanged: (v) => texto = v.trim(),
                validator: (v) => LeituraDiario().contarPalavras(v ?? '') < 5
                    ? 'Escreva pelo menos cinco palavras.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Revisar'),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    final tags = {tipo == 'Elogiar' ? 'elogio' : 'orientação', 'valores'};
    if (await confirmarGuardar(context, texto, tags) != true ||
        !context.mounted)
      return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<EstadoCodice>().guardarMemoria(
        Memoria(texto, tags, DateTime.now()),
      );
      if (messenger.mounted)
        messenger.showSnackBar(
          const SnackBar(content: Text('Resposta guardada no Diário.')),
        );
    } catch (_) {
      if (messenger.mounted)
        messenger.showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar a resposta.')),
        );
    }
  }
}
