import '../../../app/integracoes.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/navegacao_abas.dart';
import '../../diario/apresentacao/dialogos_diario.dart';
import '../../diario/dominio/leitura_diario.dart';
import '../../diario/estado/estado_codice.dart';
import '../../diario/modelos/memoria.dart';

class AcoesConversa extends StatefulWidget {
  const AcoesConversa(
    this.campo,
    this.resposta,
    this.falando, {
    required this.iniciarVoz,
    super.key,
  });
  final VoidCallback iniciarVoz;
  final TextEditingController campo;
  final String resposta;
  final ValueChanged<bool> falando;
  @override
  State<AcoesConversa> createState() => _AcoesState();
}

class _AcoesState extends State<AcoesConversa> with WidgetsBindingObserver {
  static const canal = MethodChannel('codice/assistente');
  final voz = FlutterTts();
  bool lendo = false, ocupado = false;
  int geracao = 0;
  late final abas = context.read<NavegacaoAbas>();
  bool get android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    abas.addListener(parar);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado != AppLifecycleState.resumed) parar();
  }

  void parar() {
    if (!lendo) return;
    geracao++;
    voz.stop();
    if (mounted) {
      setState(() => lendo = false);
      widget.falando(false);
    }
  }

  @override
  void dispose() {
    abas.removeListener(parar);
    WidgetsBinding.instance.removeObserver(this);
    if (lendo) voz.stop();
    super.dispose();
  }

  void aviso(String texto) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> ler() async {
    if (lendo) {
      parar();
      return;
    }
    final turno = ++geracao;
    final idade = context.read<EstadoCodice>().idade;
    setState(() => lendo = true);
    try {
      await voz.awaitSpeakCompletion(true);
      await voz.setLanguage('pt-BR');
      await voz.setPitch(1.18 - (idade - 8) * 0.026);
      await voz.setSpeechRate(0.44 + (idade - 8) * 0.006);
      if (!mounted || turno != geracao) return;
      widget.falando(true);
      if (await voz.speak(widget.resposta) != 1 && turno == geracao)
        aviso('Verifique a voz em português no aparelho.');
    } catch (_) {
      aviso('Não consegui iniciar a voz em português.');
    } finally {
      if (mounted && turno == geracao) {
        setState(() => lendo = false);
        widget.falando(false);
      }
    }
  }

  Future<void> agir(String acao) async {
    if (ocupado) return;
    parar();
    final texto = widget.campo.text.trim();
    setState(() => ocupado = true);
    try {
      if (acao == 'ensinar') {
        final leitura = LeituraDiario();
        if (leitura.contarPalavras(texto) < 5) {
          aviso('Escreva ou dite pelo menos cinco palavras.');
          return;
        }
        final tags = leitura.detectar(texto);
        if (await confirmarGuardar(context, texto, tags) != true || !mounted)
          return;
        await context.read<EstadoCodice>().guardarMemoria(
          Memoria(texto, tags.isEmpty ? {'geral'} : tags, DateTime.now()),
        );
        if (mounted && widget.campo.text.trim() == texto) widget.campo.clear();
        aviso('Registro salvo no Diário.');
        return;
      }
      if (acao == 'contato' && texto.isNotEmpty) {
        aviso('Esvazie o rascunho antes de escolher um telefone.');
        return;
      }
      if (acao == 'navegar') {
        final link = Uri.tryParse(texto);
        if (link == null ||
            link.scheme != 'https' ||
            link.host.isEmpty ||
            link.userInfo.isNotEmpty) {
          aviso('Digite um endereço completo que comece com https://');
          return;
        }
      }
      final minutos = int.tryParse(texto) ?? 0;
      if (acao == 'timer' && (minutos < 1 || minutos > 1440)) {
        aviso('Digite a duração no rascunho em minutos, de 1 a 1440.');
        return;
      }
      if (acao == 'ligar' && !RegExp(r'^\+?[0-9 ()-]{3,25}$').hasMatch(texto)) {
        aviso('Digite somente um número de telefone no rascunho.');
        return;
      }
      if (const {'nota', 'rota', 'sms', 'email'}.contains(acao) &&
          texto.isEmpty) {
        aviso('Preencha o rascunho antes de abrir o aplicativo.');
        return;
      }
      if (acao == 'ditar') {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Ditar em português'),
            content: const Text(
              'O reconhecimento do Android pode usar a internet. Revise a transcrição antes de enviar ou guardar.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Falar'),
              ),
            ],
          ),
        );
        if (ok != true || !mounted) return;
      }
      final r = await canal.invokeMethod<String>(
        acao == 'foco' ? 'timer' : acao,
        {
          'texto': acao == 'foco'
              ? '25'
              : const {
                  'bateria',
                  'camera',
                  'som',
                  'ditar',
                  'contato',
                }.contains(acao)
              ? ''
              : texto,
        },
      );
      if (acao == 'bateria') {
        aviso(r ?? 'Carga indisponível');
        return;
      }
      if (mounted && r != null && r.trim().isNotEmpty) {
        final novo = '${widget.campo.text} $r'.trim();
        widget.campo.value = TextEditingValue(
          text: novo,
          selection: TextSelection.collapsed(offset: novo.length),
        );
      }
    } catch (_) {
      aviso(
        'Ação indisponível. Confira os aplicativos instalados ou tente de novo.',
      );
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (android)
        IconButton(
          tooltip: 'Voz em turnos',
          icon: const Icon(Icons.graphic_eq),
          onPressed: ocupado
              ? null
              : () {
                  parar();
                  widget.iniciarVoz();
                },
        ),
      if (android)
        IconButton(
          tooltip: 'Ditar em português',
          icon: const Icon(Icons.mic),
          onPressed: ocupado ? null : () => agir('ditar'),
        ),
      IconButton(
        tooltip: 'Guardar rascunho no Diário',
        icon: const Icon(Icons.bookmark_add_outlined),
        onPressed: ocupado ? null : () => agir('ensinar'),
      ),
      IconButton(
        tooltip: lendo ? 'Parar leitura' : 'Ouvir última resposta',
        icon: Icon(lendo ? Icons.stop : Icons.volume_up),
        onPressed: ocupado ? null : ler,
      ),
      if (android &&
          context.watch<Integracoes>().pronto &&
          context.watch<Integracoes>().ocultos.length < atalhos.length)
        PopupMenuButton<String>(
          enabled: !ocupado,
          onSelected: agir,
          tooltip: 'Usar rascunho no Android',
          itemBuilder: (_) => [
            for (final e in atalhos.entries)
              if (!context.read<Integracoes>().ocultos.contains(e.key))
                PopupMenuItem(
                  value: e.key,
                  child: Row(
                    children: [
                      Icon(e.value.$2, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(e.value.$1)),
                    ],
                  ),
                ),
          ],
        ),
    ],
  );
}
