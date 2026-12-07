import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class LembreteDiario extends StatefulWidget {
  const LembreteDiario({super.key});
  @override
  State<LembreteDiario> createState() => _LembreteDiarioState();
}

class _LembreteDiarioState extends State<LembreteDiario> {
  static const _canal = MethodChannel('codice/lembrete');
  int? _minutos;
  bool _ocupado = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final valor = await _canal.invokeMethod<int>('horario');
      if (mounted)
        setState(() {
          _minutos = valor ?? -1;
          _erro = null;
        });
    } catch (_) {
      if (mounted)
        setState(() => _erro = 'Toque para tentar carregar o horário.');
    }
  }

  Future<void> _configurar(int minutos) async {
    setState(() => _ocupado = true);
    try {
      final ok = await _canal.invokeMethod<bool>('configurar', minutos);
      if (!mounted) return;
      if (ok == true) {
        setState(() => _minutos = minutos);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Autorize as notificações do Códice no Android.'),
          ),
        );
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não consegui atualizar o lembrete.')),
        );
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _escolher() async {
    final minutos = (_minutos ?? -1) < 0 ? 20 * 60 : _minutos!;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (mounted && hora != null)
      await _configurar(hora.hour * 60 + hora.minute);
  }

  @override
  Widget build(BuildContext context) {
    final valor = _minutos;
    final ligado = valor != null && valor >= 0;
    final horario = ligado
        ? TimeOfDay(hour: valor ~/ 60, minute: valor % 60).format(context)
        : null;
    return ListTile(
      leading: const Icon(Icons.notifications_outlined),
      title: const Text('Lembrete do Diário'),
      subtitle: Text(
        _erro ??
            (ligado
                ? 'Todos os dias, por volta de $horario'
                : 'Escolher um horário para escrever'),
      ),
      onTap: _ocupado
          ? null
          : _erro != null
          ? _carregar
          : _escolher,
      trailing: ligado
          ? IconButton(
              tooltip: 'Desativar lembrete',
              icon: const Icon(Icons.notifications_off_outlined),
              onPressed: _ocupado ? null : () => _configurar(-1),
            )
          : null,
    );
  }
}
