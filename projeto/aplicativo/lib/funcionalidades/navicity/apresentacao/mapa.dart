import 'package:provider/provider.dart';

import '../../conta/estado/sessao.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:codice_app/core/seguranca/cofre.dart';

import '../modelos/ponto.dart';
import '../modelos/lugar.dart';

class Mapa extends StatefulWidget {
  final List<Lugar> lugares;
  const Mapa(this.lugares, {super.key});
  @override
  State<Mapa> createState() => _MapaState();
}

class _MapaState extends State<Mapa> with WidgetsBindingObserver {
  static const canal = MethodChannel('codice/mapa');
  static const cofre = Cofre();
  late final String chave = context.read<Sessao>().espaco == null
      ? 'mapa.v1'
      : 'mapa.v1.${context.read<Sessao>().espaco}';
  Map<String, Ponto> pontos = {};
  Set<String> visitas = {};
  Ponto? aqui;
  String aviso = 'Abrindo mapa…';
  bool ocupado = true;
  bool sensores = false;
  final leituras = <String, String>{};
  final escutas = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    carregar();
  }

  Future<void> carregar() async {
    try {
      final dados = jsonDecode(await cofre.read(key: chave) ?? '{}') as Map;
      pontos = {
        for (final e in (dados['pontos'] as Map? ?? {}).entries)
          e.key: Ponto.ler(e.value),
      };
      visitas = Set<String>.from(dados['visitas'] ?? []);
      ocupado = false;
      aviso = 'Marque um lugar e volte depois para descobri-lo.';
    } catch (_) {
      aviso = 'Não consegui abrir o cofre. Reabra o mapa.';
    }
    if (mounted) setState(() {});
  }

  Future<void> executar(String id, {bool apagar = false}) async {
    if (ocupado) return;
    setState(() {
      ocupado = true;
      aviso = apagar ? 'Apagando…' : 'Procurando sinal de GPS…';
    });
    try {
      final novos = {...pontos};
      final vistos = {...visitas};
      if (apagar) {
        novos.remove(id);
        vistos.remove(id);
        aviso = 'Marcação removida.';
      } else {
        final coords = await canal.invokeListMethod<double>('posicao');
        if (!mounted) return;
        aqui = Ponto.ler(coords!);
        if (id.isEmpty) {
          final antes = vistos.length;
          for (final e in pontos.entries) {
            if (aqui!.perto(e.value)) vistos.add(e.key);
          }
          aviso = vistos.length > antes
              ? 'Você descobriu ${vistos.length - antes} lugar(es)!'
              : 'Nenhum lugar novo a até 100 m.';
        } else {
          novos[id] = aqui!;
          aviso = 'Marcado! Use Explorar quando voltar.';
        }
      }
      await cofre.write(
        key: chave,
        value: jsonEncode({'pontos': novos, 'visitas': vistos.toList()}),
      );
      pontos = novos;
      visitas = vistos;
    } on PlatformException catch (e) {
      aviso = e.message ?? 'GPS indisponível.';
    } catch (_) {
      aviso = 'Não foi possível atualizar o mapa.';
    } finally {
      if (mounted)
        setState(() {
          ocupado = false;
        });
    }
  }

  void ouvir<T>(String nome, Stream<T> fluxo, String Function(T) valor) {
    void mostrar(String s) {
      if (mounted && sensores) setState(() => leituras[nome] = s);
    }

    leituras[nome] = 'Sem leitura';
    escutas.add(
      fluxo.listen(
        (e) => mostrar(valor(e)),
        onError: (Object _) => mostrar('Indisponível'),
        cancelOnError: true,
      ),
    );
  }

  void alternar(bool ativo) {
    sensores = ativo;
    for (final s in escutas) {
      s.cancel();
    }
    escutas.clear();
    if (!ativo) return;
    const intervalo = Duration(milliseconds: 500);
    ouvir(
      'Pressão',
      barometerEventStream(samplingPeriod: intervalo),
      (e) => '${e.pressure.toStringAsFixed(1)} hPa',
    );
    ouvir(
      'Giro vertical (Z)',
      gyroscopeEventStream(samplingPeriod: intervalo),
      (e) => '${e.z.toStringAsFixed(2)} rad/s',
    );
    ouvir(
      'Campo magnético (X)',
      magnetometerEventStream(samplingPeriod: intervalo),
      (e) => '${e.x.toStringAsFixed(1)} µT',
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      setState(() => alternar(false));
      canal.invokeMethod<void>('cancelar');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    alternar(false);
    canal.invokeMethod<void>('cancelar');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mapa de descobertas')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${visitas.length} descobertas',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const Text(
          'Marcar associa sua posição atual a um lugar da NAVICity. A posição fica no cofre deste aparelho, no espaço deste perfil. Explorar verifica uma vez o raio de 100 m.',
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: ocupado || pontos.isEmpty ? null : () => executar(''),
          child: const Text('Explorar agora'),
        ),
        Text(aviso),
        for (final l in widget.lugares) linha(l),
        if (widget.lugares.isEmpty)
          const Text('Conecte a NAVICity para carregar os lugares.'),
        const Divider(),
        SwitchListTile(
          title: const Text('Sensores ao vivo'),
          subtitle: const Text('Leituras temporárias, conforme o aparelho.'),
          value: sensores,
          onChanged: (v) => setState(() => alternar(v)),
        ),
        if (sensores)
          for (final e in leituras.entries)
            ListTile(title: Text(e.key), trailing: Text(e.value)),
      ],
    ),
  );
  Widget linha(Lugar l) {
    final id = l.id.toString();
    final p = pontos[id];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l.nome),
      subtitle: Text(
        p == null
            ? 'Sem marcação'
            : '${visitas.contains(id) ? "Descoberto" : "A descobrir"}${aqui == null ? "" : " · ~${aqui!.metros(p).round()} m na última leitura"}',
      ),
      trailing: p == null
          ? TextButton(
              onPressed: ocupado ? null : () => executar(id),
              child: const Text('Marcar'),
            )
          : IconButton(
              tooltip: 'Apagar marcação e descoberta',
              onPressed: ocupado ? null : () => executar(id, apagar: true),
              icon: const Icon(Icons.delete_outline),
            ),
    );
  }
}
