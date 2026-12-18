import 'plataforma.dart' if (dart.library.io) 'plataforma_io.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class Bloqueio extends StatefulWidget {
  const Bloqueio({required this.child, super.key});
  final Widget child;
  static EstadoBloqueio de(BuildContext context) =>
      context.findAncestorStateOfType<EstadoBloqueio>()!;
  @override
  EstadoBloqueio createState() => EstadoBloqueio();
}

class EstadoBloqueio extends State<Bloqueio> with WidgetsBindingObserver {
  static const canal = MethodChannel('codice/protecao');
  bool ativo = false,
      suportado = false,
      fechado = false,
      ocupado = false,
      pronto = false;
  bool primeiraAbertura = true;
  String? aviso;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (androidNativo) {
      carregar();
    } else {
      pronto = true;
    }
  }

  Future<void> carregar() async {
    try {
      final dados = await canal.invokeMapMethod<String, bool>('estado');
      if (dados == null) throw StateError('estado');
      if (!mounted) return;
      setState(() {
        suportado = dados['suportado'] == true;
        ativo = fechado = dados['ativa'] == true;
        primeiraAbertura = ativo;
        pronto = true;
        aviso = null;
      });
    } catch (_) {
      if (mounted)
        setState(() => aviso = 'Não foi possível verificar o bloqueio.');
    }
  }

  Future<bool> autenticar(String acao) async {
    if (ocupado) return false;
    setState(() {
      ocupado = true;
      aviso = null;
    });
    try {
      final ok = await canal.invokeMethod<bool>(acao);
      if (!mounted || ok != true) return false;
      setState(() {
        primeiraAbertura = false;
        if (acao != 'abrir') ativo = acao == 'ativar';
        fechado =
            ativo &&
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused;
      });
      return true;
    } catch (_) {
      if (mounted)
        setState(
          () => aviso =
              'Confira o bloqueio de tela nas configurações do Android.',
        );
      return false;
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  void trancar() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => fechado = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (ativo &&
        (state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden))
      trancar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oculto = !pronto || fechado;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: oculto,
          child: ExcludeFocus(
            excluding: oculto,
            child: TickerMode(
              enabled: !oculto,
              child: pronto && !(primeiraAbertura && fechado)
                  ? widget.child
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        if (oculto)
          Material(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 62,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Códice',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        aviso ??
                            (pronto
                                ? 'Use a proteção do aparelho para continuar.'
                                : 'Verificando proteção…'),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (pronto)
                        FilledButton(
                          onPressed: ocupado ? null : () => autenticar('abrir'),
                          child: const Text('Desbloquear'),
                        )
                      else if (aviso != null)
                        TextButton(
                          onPressed: carregar,
                          child: const Text('Tentar novamente'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
