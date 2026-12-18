import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import '../core/temas/cores.dart';

const atalhos = <String, (String, IconData, String)>{
  'agenda': (
    'Criar evento',
    Icons.event_outlined,
    'O rascunho vira título no calendário.',
  ),
  'alarme': ('Abrir alarme', Icons.alarm, 'Confira o horário no relógio.'),
  'timer': (
    'Temporizador',
    Icons.timer_outlined,
    'Digite os minutos no rascunho, de 1 a 1440.',
  ),
  'foco': (
    'Foco de 25 minutos',
    Icons.school_outlined,
    'Abre o temporizador para uma sessão de estudo.',
  ),
  'rota': (
    'Buscar no mapa',
    Icons.map_outlined,
    'Procura o endereço informado no rascunho.',
  ),
  'contato': (
    'Escolher telefone',
    Icons.contacts_outlined,
    'Escolha um telefone para preencher um rascunho vazio.',
  ),
  'ligar': (
    'Abrir discador',
    Icons.phone_outlined,
    'Confira o número antes de ligar.',
  ),
  'sms': (
    'Preparar SMS',
    Icons.sms_outlined,
    'Escolha o destinatário no aplicativo de mensagens.',
  ),
  'email': (
    'Preparar e-mail',
    Icons.email_outlined,
    'Abra o texto no aplicativo de e-mail.',
  ),
  'nota': (
    'Compartilhar nota',
    Icons.share_outlined,
    'Escolha o aplicativo que receberá o texto.',
  ),
  'navegar': (
    'Abrir link HTTPS',
    Icons.open_in_browser,
    'Digite um link completo no rascunho.',
  ),
  'camera': (
    'Abrir câmera',
    Icons.camera_alt_outlined,
    'O Códice não recebe as imagens.',
  ),
  'som': (
    'Ajustes de som',
    Icons.volume_up_outlined,
    'Ajuste o volume no Android.',
  ),
  'bateria': (
    'Consultar bateria',
    Icons.battery_charging_full,
    'Exibe a carga atual sem registrar um histórico.',
  ),
};

class Integracoes extends ChangeNotifier {
  static const chave = 'codice.atalhos.ocultos.v1';
  final ocultos = <String>{};
  bool pronto = false;
  bool salvando = false;
  Future<void> carregar() async {
    try {
      ocultos.addAll(
        (await SharedPreferences.getInstance()).getStringList(chave) ?? [],
      );
    } catch (_) {
      ocultos.addAll(atalhos.keys);
    }
    pronto = true;
    notifyListeners();
  }

  Future<bool> alternar(String id, bool permitir) async {
    if (salvando) return false;
    salvando = true;
    notifyListeners();
    final novos = {...ocultos};
    if (permitir) {
      novos.remove(id);
    } else {
      novos.add(id);
    }
    try {
      if (!await (await SharedPreferences.getInstance()).setStringList(
        chave,
        novos.toList(),
      ))
        return false;
      ocultos
        ..clear()
        ..addAll(novos);
      return true;
    } catch (_) {
      return false;
    } finally {
      salvando = false;
      notifyListeners();
    }
  }
}

class PainelIntegracoes extends StatelessWidget {
  const PainelIntegracoes({super.key});
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<Integracoes>();
    return Scaffold(
      appBar: AppBar(title: const Text('Atalhos do celular')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Na sua Conversa',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Escolha os atalhos deste aparelho. Cada ação começa por um toque seu. Ocultar um atalho não revoga as permissões do Android.',
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Permissões do Android'),
              onPressed: () async {
                try {
                  await const MethodChannel('codice/assistente')
                      .invokeMethod<void>('permissoes');
                } catch (_) {
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Abra as configurações do Android.'),
                      ),
                    );
                }
              },
            ),
            if (!prefs.pronto)
              const LinearProgressIndicator()
            else
              for (final e in atalhos.entries)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(e.value.$2, color: Cores.roxo),
                  title: Text(e.value.$1),
                  subtitle: Text(e.value.$3),
                  value: !prefs.ocultos.contains(e.key),
                  onChanged: prefs.salvando
                      ? null
                      : (v) async {
                          final ok = await prefs.alternar(e.key, v);
                          if (!ok && context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Não foi possível salvar o ajuste.',
                                ),
                              ),
                            );
                        },
                ),
          ],
        ),
      ),
    );
  }
}
