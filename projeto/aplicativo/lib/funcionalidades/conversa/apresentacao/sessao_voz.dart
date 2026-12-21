import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/temas/cores.dart';
import '../dados/central.dart';

class SessaoVoz extends StatefulWidget {
  final Future<String?> Function(String) processar;
  final int idade;
  const SessaoVoz({super.key, required this.processar, required this.idade});
  @override
  State<SessaoVoz> createState() => _SessaoVozState();
}

enum _Fase { pronta, ouvindo, revisao, pensando, falando, pausada }

class _SessaoVozState extends State<SessaoVoz> with WidgetsBindingObserver {
  final voz = FlutterTts();
  final texto = TextEditingController();
  _Fase fase = _Fase.pronta;
  int ciclo = 0;
  String resposta = '';
  bool ativo(int id) => mounted && id == ciclo;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    ciclo++;
    WidgetsBinding.instance.removeObserver(this);
    if (fase == _Fase.falando) interromper();
    texto.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // O ditado do Android usa outra Activity. Ao voltar, só mostramos o rascunho.
    if (state != AppLifecycleState.resumed && fase == _Fase.falando) pausar();
    if (state != AppLifecycleState.resumed && fase == _Fase.pensando) ciclo++;
  }

  Future<void> interromper() async {
    try {
      await voz.stop();
    } catch (_) {
      /* Um motor indisponível não deve reativar a escuta. */
    }
  }

  void pausar() {
    ciclo++;
    if (fase == _Fase.falando) interromper();
    setState(() => fase = texto.text.isEmpty ? _Fase.pausada : _Fase.revisao);
  }

  Future<void> ouvir() async {
    final id = ++ciclo;
    setState(() => fase = _Fase.ouvindo);
    try {
      final r = await const MethodChannel('codice/assistente')
          .invokeMethod<String>('ditar');
      if (!ativo(id)) return;
      texto.text = r?.trim() ?? '';
      setState(() => fase = texto.text.isEmpty ? _Fase.pausada : _Fase.revisao);
    } catch (_) {
      if (ativo(id))
        setState(() {
          resposta = 'Ditado indisponível. Confira o reconhecimento de voz do Android.';
          fase = _Fase.pausada;
        });
    }
  }

  Future<void> enviar() async {
    final pedido = texto.text.trim();
    if (pedido.isEmpty) return;
    if (interpretar(pedido, DateTime.now()) != null) {
      Navigator.pop(context, pedido);
      return;
    }
    final id = ++ciclo;
    FocusScope.of(context).unfocus();
    setState(() => fase = _Fase.pensando);
    try {
      final r = await widget.processar(pedido);
      if (!mounted) return;
      if (!ativo(id)) {
        if (r != null && r.isNotEmpty) {
          resposta = r;
          texto.clear();
        }
        pausar();
        return;
      }
      if (r == null || r.isEmpty) {
        if (r != null) resposta = r;
        setState(() => fase = _Fase.revisao);
        return;
      }
      texto.clear();
      setState(() {
        resposta = r;
        fase = _Fase.falando;
      });
      await voz.awaitSpeakCompletion(true);
      if (await voz.setLanguage('pt-BR') != 1)
        throw StateError('Voz indisponível');
      await voz.setPitch(1.18 - (widget.idade - 8) * .026);
      await voz.setSpeechRate(.44 + (widget.idade - 8) * .006);
      if (!ativo(id)) return;
      final ok = await voz.speak(r).timeout(const Duration(minutes: 3));
      if (!ativo(id)) return;
      if (ok == 1 &&
          ModalRoute.of(context)?.isCurrent == true &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          TickerMode.valuesOf(context).enabled) {
        await ouvir();
      } else {
        pausar();
      }
    } catch (_) {
      if (mounted && fase == _Fase.pensando && !ativo(id)) {
        pausar();
        return;
      }
      if (ativo(id)) {
        pausar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sessão pausada. Confira a voz em português e a conexão.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final (titulo, icone) = switch (fase) {
      _Fase.pronta => ('Conversa por voz', Icons.record_voice_over),
      _Fase.ouvindo => ('Ouvindo', Icons.mic),
      _Fase.revisao => ('Confira o que eu ouvi', Icons.edit_note),
      _Fase.pensando => ('Pensando', Icons.auto_awesome),
      _Fase.falando => ('Falando', Icons.graphic_eq),
      _Fase.pausada => ('Sessão pausada', Icons.pause_circle_outline),
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voz em turnos'),
        actions: [
          if (fase == _Fase.falando)
            IconButton(
              tooltip: 'Pausar voz',
              onPressed: pausar,
              icon: const Icon(Icons.stop_circle_outlined),
            ),
        ],
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 530),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  child: Icon(
                    icone,
                    key: ValueKey(fase),
                    color: Cores.roxo,
                    size: 76,
                  ),
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 18),
                if (fase == _Fase.pronta)
                  const Text(
                    'O Android pode usar a rede para transcrever e ler. Revise cada frase. Depois da leitura, o microfone reabre para o próximo turno. Cancele o ditado para pausar ou feche esta tela para sair.\n\nConsultas locais podem ler suas notas em voz alta. Perguntas livres usam o Ollama configurado.',
                  ),
                if (resposta.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(resposta),
                    ),
                  ),
                const SizedBox(height: 18),
                if (fase == _Fase.pronta || fase == _Fase.pausada)
                  FilledButton(
                    onPressed: ouvir,
                    child: Text(
                      fase == _Fase.pronta
                          ? 'Iniciar conversa'
                          : 'Voltar a ouvir',
                    ),
                  ),
                if (fase == _Fase.revisao) ...[
                  TextField(
                    controller: texto,
                    maxLines: 5,
                    minLines: 2,
                    decoration: const InputDecoration(labelText: 'Transcrição'),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: texto,
                    builder: (_, v, _) => FilledButton(
                      onPressed: v.text.trim().isEmpty ? null : enviar,
                      child: Text(
                        interpretar(v.text, DateTime.now()) != null
                            ? 'Revisar pedido'
                            : 'Enviar e ouvir',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      texto.clear();
                      pausar();
                    },
                    child: const Text('Descartar e pausar'),
                  ),
                ],
                if (fase == _Fase.falando)
                  OutlinedButton(
                    onPressed: pausar,
                    child: const Text('Parar leitura e pausar'),
                  ),
                if (fase == _Fase.pensando) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
