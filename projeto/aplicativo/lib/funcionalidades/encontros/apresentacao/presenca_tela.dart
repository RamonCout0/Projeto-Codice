import '../dados/navides.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../dados/presenca.dart';

class PresencaTela extends StatefulWidget {
  const PresencaTela({super.key});
  @override
  State<PresencaTela> createState() => _PresencaTelaState();
}

class _PresencaTelaState extends State<PresencaTela> {
  final _presenca = Presenca();
  StreamSubscription<Map>? _assinatura;
  Timer? _limite;
  String? _meuCodigo;
  final _encontrados = <String>{};
  String? _aviso;
  bool _tocando = false;
  Future<void> _saudar(String outro) async {
    final meu = _meuCodigo;
    if (meu == null || _tocando) return;
    final gesto = saudacao(meu, outro);
    setState(() {
      _tocando = true;
      _aviso = 'Navidês · ${gesto.texto}';
    });
    try {
      for (final pausa in gesto.pausas) {
        await Future<void>.delayed(Duration(milliseconds: pausa));
        if (!mounted ||
            _meuCodigo != meu ||
            ModalRoute.of(context)?.isCurrent != true)
          return;
        await SystemSound.play(SystemSoundType.click);
      }
    } finally {
      if (mounted) setState(() => _tocando = false);
    }
  }

  bool _pedindo = false;

  Future<void> _iniciar() async {
    setState(() {
      _pedindo = true;
      _aviso = null;
    });
    try {
      final aceita = await _presenca.pedirPermissao();
      if (!mounted) return;
      if (!aceita) {
        setState(
          () => _aviso =
              'Permita dispositivos próximos nas configurações do Android.',
        );
        return;
      }
      _encontrados.clear();
      _assinatura = _presenca.observar().listen(
        (evento) {
          if (!mounted) return;
          setState(() {
            if (evento['meuCodigo'] case String meu) _meuCodigo = meu;
            if (evento['encontrado'] case String outro) _encontrados.add(outro);
          });
        },
        onError: (Object erro) {
          if (mounted)
            setState(
              () => _aviso = erro is PlatformException
                  ? erro.message
                  : 'Falha ao buscar aparelhos.',
            );
        },
        onDone: _encerrar,
      );
      _limite = Timer(const Duration(seconds: 60), _encerrar);
    } on PlatformException catch (e) {
      if (mounted)
        setState(() => _aviso = e.message ?? 'O Bluetooth está indisponível.');
    } finally {
      if (mounted) setState(() => _pedindo = false);
    }
  }

  void _encerrar() {
    _limite?.cancel();
    final anterior = _assinatura;
    _assinatura = null;
    anterior?.cancel();
    if (mounted) setState(() => _meuCodigo = null);
  }

  @override
  void dispose() {
    _limite?.cancel();
    _assinatura?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NAVIs por perto')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Encontro presencial',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Abra esta tela em dois celulares Android. Durante um minuto, cada aparelho anuncia um código temporário por Bluetooth.',
        ),
        const SizedBox(height: 18),
        if (_meuCodigo != null)
          ListTile(
            leading: const Icon(Icons.sensors),
            title: const Text('Seu código nesta busca'),
            subtitle: SelectableText(_meuCodigo!),
          ),
        FilledButton.icon(
          onPressed: _pedindo
              ? null
              : _assinatura == null
              ? _iniciar
              : _encerrar,
          icon: Icon(
            _assinatura == null ? Icons.bluetooth_searching : Icons.stop,
          ),
          label: Text(
            _assinatura == null ? 'Buscar NAVIs por perto' : 'Encerrar busca',
          ),
        ),
        if (_aviso != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(_aviso!, semanticsLabel: _aviso),
          ),
        for (final codigo in _encontrados)
          ListTile(
            leading: const Icon(Icons.bluetooth_connected),
            title: Text('NAVI $codigo'),
            subtitle: Text(
              _meuCodigo == null
                  ? 'Detectado nesta busca'
                  : 'Ouvir saudação em Navidês',
            ),
            onTap: _meuCodigo == null || _tocando
                ? null
                : () => _saudar(codigo),
          ),
        if (_assinatura != null && _encontrados.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Aguardando outro NAVI próximo…'),
          ),
      ],
    ),
  );
}
