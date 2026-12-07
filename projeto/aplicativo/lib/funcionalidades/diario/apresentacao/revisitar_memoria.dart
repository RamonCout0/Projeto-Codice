import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../estado/estado_codice.dart';

class RevisitarMemoria extends StatefulWidget {
  const RevisitarMemoria({super.key});
  @override
  State<RevisitarMemoria> createState() => _RevisitarMemoriaState();
}

class _RevisitarMemoriaState extends State<RevisitarMemoria>
    with WidgetsBindingObserver {
  final _sorteio = Random();
  final _relogio = Stopwatch()..start();
  FlutterTts? _voz;
  StreamSubscription<UserAccelerometerEvent>? _sensor;
  Duration? _ultimoGesto;
  int _indice = 0;
  bool _lendo = false;
  int _leitura = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _outra() {
    final quantidade = context.read<EstadoCodice>().memorias.length;
    if (quantidade < 2) return;
    _silenciar();
    setState(
      () => _indice =
          (_indice + 1 + _sorteio.nextInt(quantidade - 1)) % quantidade,
    );
  }

  void _gestos(bool ativar) {
    _sensor?.cancel();
    _sensor = null;
    if (ativar) {
      _sensor =
          userAccelerometerEventStream(
            samplingPeriod: SensorInterval.gameInterval,
          ).listen(
            (e) {
              if (!mounted || (e.x * e.x + e.y * e.y + e.z * e.z) < 150) return;
              final agora = _relogio.elapsed;
              if (_ultimoGesto != null &&
                  agora - _ultimoGesto! < const Duration(milliseconds: 1100))
                return;
              _ultimoGesto = agora;
              _outra();
            },
            onError: (Object _) {
              if (!mounted) return;
              _gestos(false);
              _aviso(
                'O sensor de movimento está indisponível. Use o botão para sortear.',
              );
            },
            cancelOnError: true,
          );
    }
    if (mounted) setState(() {});
  }

  void _aviso(String mensagem) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(mensagem)));

  Future<void> _silenciar() async {
    _leitura++;
    if (mounted && _lendo) setState(() => _lendo = false);
    try {
      await _voz?.stop();
    } catch (_) {
      /* A voz pode ter sido desativada pelo sistema. */
    }
  }

  Future<void> _ouvir(String texto) async {
    if (_lendo) {
      await _silenciar();
      return;
    }
    final chamada = ++_leitura;
    setState(() => _lendo = true);
    try {
      final voz = _voz ??= FlutterTts();
      await voz.setLanguage('pt-BR');
      await voz.awaitSpeakCompletion(true);
      if (!mounted || chamada != _leitura) return;
      final resultado = await voz.speak(texto);
      if (resultado == 0 && mounted && chamada == _leitura)
        _aviso('A voz não está disponível neste dispositivo.');
    } catch (_) {
      if (mounted && chamada == _leitura)
        _aviso('Não consegui iniciar a leitura em voz alta.');
    } finally {
      if (mounted && chamada == _leitura) setState(() => _lendo = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado != AppLifecycleState.resumed) {
      _gestos(false);
      _silenciar();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sensor?.cancel();
    _leitura++;
    final voz = _voz;
    if (voz != null)
      unawaited(voz.stop().then<void>((_) {}, onError: (Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memorias = context.watch<EstadoCodice>().memorias;
    if (memorias.isEmpty)
      return Scaffold(
        appBar: AppBar(title: const Text('Revisitar memórias')),
        body: const Center(
          child: Text('Guarde uma memória no Diário para começar.'),
        ),
      );
    final m = memorias[_indice % memorias.length];
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Revisitar memórias')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.auto_stories_outlined,
                          size: 34,
                          color: tema.colorScheme.primary,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(m.quando),
                          style: tema.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          m.texto,
                          style: tema.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 20),
                        Text(m.etiquetas.map((tag) => '#$tag').join('  ')),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _ouvir(m.texto),
                  icon: Icon(_lendo ? Icons.stop : Icons.volume_up_outlined),
                  label: Text(_lendo ? 'Parar leitura' : 'Ouvir memória'),
                ),
                OutlinedButton.icon(
                  onPressed: memorias.length < 2 ? null : _outra,
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Sortear outra memória'),
                ),
                if (!kIsWeb &&
                    defaultTargetPlatform == TargetPlatform.android &&
                    memorias.length > 1)
                  SwitchListTile(
                    value: _sensor != null,
                    onChanged: _gestos,
                    title: const Text('Agitar para sortear'),
                    subtitle: const Text(
                      'Ative o gesto enquanto esta tela estiver aberta.',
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
