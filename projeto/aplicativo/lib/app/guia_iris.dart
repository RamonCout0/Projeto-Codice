import '../funcionalidades/conversa/dados/central.dart';

import 'package:material_ui/material_ui.dart';

import '../core/temas/cores.dart';
import '../funcionalidades/navi/apresentacao/foto_navi.dart';
import '../funcionalidades/navi/modelos/humor.dart';
import '../funcionalidades/navi/modelos/perfil_navi.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'integracoes.dart';
import 'missoes_iris.dart';

Future<void> abrirGuia(
  BuildContext context, {
  ValueChanged<Destino>? abrir,
  int faltam = 0,
}) async {
  final destino = await Navigator.of(context, rootNavigator: true)
      .push<Destino>(
        MaterialPageRoute(
          builder: (_) => GuiaIris(noApp: abrir != null, faltam: faltam),
        ),
      );
  if (destino != null) abrir?.call(destino);
}

class GuiaIris extends StatefulWidget {
  final bool noApp;
  final int faltam;
  const GuiaIris({super.key, this.noApp = false, this.faltam = 0});
  @override
  State<GuiaIris> createState() => _GuiaState();
}

class _GuiaState extends State<GuiaIris> {
  static const chave = 'iris.missoes.v1';
  SharedPreferences? prefs;
  bool carregando = true, finalizado = false;
  int i = 0;
  int? resposta;
  final feitas = <int>{};
  final scroll = ScrollController();
  Duration get tempo => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 420);

  @override
  void initState() {
    super.initState();
    ler();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> ler() async {
    try {
      prefs = await SharedPreferences.getInstance();
      final dados = prefs!.getStringList(chave);
      if (dados != null && dados.isNotEmpty) {
        final indices = dados
            .map(int.tryParse)
            .whereType<int>()
            .where((n) => n >= 0 && n < missoes.length);
        i = indices.firstOrNull ?? 0;
        feitas.addAll(indices.skip(1));
        finalizado = feitas.length == missoes.length && dados.last == 'fim';
      }
    } catch (_) {
      prefs = null;
    }
    if (mounted) setState(() => carregando = false);
  }

  Future<void> salvar() async {
    try {
      if (await prefs?.setStringList(chave, [
            '$i',
            for (final n in feitas) '$n',
            if (finalizado) 'fim',
          ]) ==
          true)
        return;
    } catch (_) {
      /* O treino continua mesmo sem armazenamento. */
    }
    if (mounted) setState(() => prefs = null);
  }

  void ir(int n) {
    setState(() {
      i = n;
      resposta = null;
      finalizado = false;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    salvar();
  }

  Future<void> mapa() async {
    final n = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .82,
        child: ListView(
          children: [
            ListTile(
              title: Text(
                'Mapa de missões  ·  ${feitas.length}/${missoes.length}',
              ),
              trailing: CloseButton(),
            ),
            for (int j = 0; j < missoes.length; j++)
              ListTile(
                selected: j == i && !finalizado,
                leading: feitas.contains(j)
                    ? Icon(
                        Icons.check_circle,
                        color: Cores.verde,
                        semanticLabel: 'Concluída',
                      )
                    : Text('${j + 1}'.padLeft(2, '0')),
                title: Text(missoes[j].titulo),
                subtitle: Text(missoes[j].caminho),
                onTap: () => Navigator.pop(ctx, j),
              ),
          ],
        ),
      ),
    );
    if (mounted && n != null) ir(n);
  }

  @override
  Widget build(BuildContext context) {
    final m = missoes[i];
    final ok = feitas.contains(i);
    final destino = m.destino;
    final bloqueado =
        widget.faltam > 0 &&
        (destino == Destino.cidade || destino == Destino.encontros);
    final total = missoes.length;
    final completo = feitas.length == total;
    final cor = ok ? Cores.verde : Cores.roxo;
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        title: const Text('Guia da Iris'),
        actions: [
          IconButton(
            tooltip: 'Mapa de missões',
            onPressed: carregando ? null : mapa,
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: SingleChildScrollView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'TREINO  /  ${feitas.length} DE $total MISSÕES',
                          style: TextStyle(
                            color: Cores.roxo,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TweenAnimationBuilder<double>(
                          duration: tempo,
                          tween: Tween(begin: 0, end: feitas.length / total),
                          builder: (_, v, _) => LinearProgressIndicator(
                            value: v,
                            color: Cores.ciano,
                            backgroundColor: Cores.trilho,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        if (prefs == null)
                          const Text(
                            'Progresso disponível apenas nesta sessão.',
                          ),
                        const SizedBox(height: 16),
                        TweenAnimationBuilder<double>(
                          key: ValueKey((i, finalizado)),
                          duration: tempo,
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0, end: 1),
                          builder: (_, v, child) => Opacity(
                            opacity: v,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - v)),
                              child: child,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: Cores.bordaRoxa),
                              gradient: RadialGradient(
                                center: const Alignment(0, -.7),
                                radius: .93,
                                colors: [Cores.roxoAtivo, Cores.palco],
                              ),
                            ),
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    TweenAnimationBuilder<double>(
                                      duration: tempo,
                                      tween: Tween(
                                        begin: 0,
                                        end: finalizado ? 1 : (i + 1) / total,
                                      ),
                                      builder: (_, v, _) => Transform.rotate(
                                        angle: 6.28 * v,
                                        child: SizedBox.square(
                                          dimension: 122,
                                          child: CircularProgressIndicator(
                                            value: .76,
                                            strokeWidth: 2,
                                            color: cor,
                                            backgroundColor: Cores.trilho,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TickerMode(
                                      enabled: tempo != Duration.zero,
                                      child: FotoNavi(
                                        cor: Elemento.cyber.cor,
                                        gm: true,
                                        tamanho: 108,
                                        redonda: true,
                                        humor: ok
                                            ? Humor.feliz
                                            : resposta == null
                                            ? Humor.curiosa
                                            : Humor.lendo,
                                      ),
                                    ),
                                    if (ok)
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Icon(
                                          Icons.verified,
                                          color: Cores.verde,
                                          size: 32,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  finalizado
                                      ? '12 / 12  •  TREINO CONCLUÍDO'
                                      : '${i + 1}  /  ${m.caminho}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Cores.roxo,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    finalizado
                                        ? 'Conquista • Guia da NAVI'
                                        : m.titulo,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      color: Cores.texto,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  finalizado
                                      ? 'Você completou todas as missões! Que tal começar pela pergunta do dia? O mapa fica disponível para rever qualquer etapa.'
                                      : m.historia,
                                  style: TextStyle(
                                    color: Cores.textoSuave,
                                    height: 1.48,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (finalizado) ...[
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Sair do treino'),
                          ),
                          TextButton(
                            onPressed: mapa,
                            child: const Text('Rever missões'),
                          ),
                          TextButton(
                            onPressed: () async {
                              final sim = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Reiniciar o treino?'),
                                  content: const Text(
                                    'Só as conquistas do guia serão apagadas. Seu Diário permanece igual.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancelar'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Reiniciar'),
                                    ),
                                  ],
                                ),
                              );
                              if (mounted && sim == true) {
                                feitas.clear();
                                ir(0);
                              }
                            },
                            child: const Text('Jogar de novo'),
                          ),
                        ] else ...[
                          if (i == 6) const _Laboratorio(),
                          if (i == 6)
                            ExpansionTile(
                              title: Text(
                                'Explorar os ${atalhos.length} atalhos',
                              ),
                              children: [
                                for (final a in atalhos.values)
                                  ListTile(
                                    leading: Icon(a.$2),
                                    title: Text(a.$1),
                                    subtitle: Text(a.$3),
                                  ),
                              ],
                            ),
                          if (i == 7) ...[
                            for (final item in const [
                              (
                                Icons.lock_outline,
                                'Cópia protegida',
                                'Para restaurar, use a mesma conta e a chave guardada separadamente.',
                              ),
                              (
                                Icons.file_download_outlined,
                                'Arquivo JSON',
                                'Qualquer pessoa com o arquivo pode ler suas notas. Escolha um local privado.',
                              ),
                              (
                                Icons.delete_outline,
                                'Apagar no aparelho',
                                'A idade volta aos 8 anos. A cópia do servidor permanece até você excluí-la separadamente.',
                              ),
                            ])
                              ExpansionTile(
                                leading: Icon(item.$1, color: Cores.roxo),
                                title: Text(item.$2),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Text(item.$3),
                                  ),
                                ],
                              ),
                          ],
                          if (i == 8) const _Simulador(),
                          Text(
                            m.desafio,
                            style: TextStyle(
                              color: Cores.texto,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          for (int j = 0; j < m.escolhas.length; j++)
                            Padding(
                              padding: const EdgeInsets.only(top: 9),
                              child: Material(
                                color: ok && j == m.correta
                                    ? Cores.verdeFundo
                                    : resposta == j
                                    ? Cores.roxoAtivo
                                    : Cores.cartao,
                                borderRadius: BorderRadius.circular(16),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  leading: Icon(
                                    ok && j == m.correta
                                        ? Icons.check_circle
                                        : resposta == j
                                        ? Icons.refresh
                                        : Icons.radio_button_unchecked,
                                    color: cor,
                                  ),
                                  title: Text(
                                    m.escolhas[j],
                                    style: TextStyle(color: Cores.texto),
                                  ),
                                  onTap: ok
                                      ? null
                                      : () {
                                          setState(() {
                                            resposta = j;
                                            if (j == m.correta) feitas.add(i);
                                          });
                                          if (j == m.correta) salvar();
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                                if (!mounted ||
                                                    !scroll.hasClients)
                                                  return;
                                                final y = scroll
                                                    .position
                                                    .maxScrollExtent;
                                                if (tempo == Duration.zero) {
                                                  scroll.jumpTo(y);
                                                } else {
                                                  scroll.animateTo(
                                                    y,
                                                    duration: tempo,
                                                    curve: Curves.easeOut,
                                                  );
                                                }
                                              });
                                        },
                                ),
                              ),
                            ),
                          if (ok || resposta != null)
                            TweenAnimationBuilder<double>(
                              key: ValueKey(ok),
                              duration: tempo,
                              tween: Tween(begin: 0, end: 1),
                              builder: (_, v, child) =>
                                  Opacity(opacity: v, child: child),
                              child: Semantics(
                                liveRegion: true,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  child: Text(
                                    '${ok ? "✓ Missão cumprida!" : "Tente de novo."} ${m.dica}',
                                    style: TextStyle(
                                      color: Cores.textoSuave,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (ok) ...[
                            FilledButton.icon(
                              icon: Icon(
                                completo
                                    ? Icons.emoji_events_outlined
                                    : Icons.arrow_forward,
                              ),
                              label: Text(
                                completo ? 'Ver conquista' : 'Próxima missão',
                              ),
                              onPressed: () {
                                if (completo) {
                                  setState(() => finalizado = true);
                                  scroll.jumpTo(0);
                                  salvar();
                                  return;
                                }
                                var n = (i + 1) % total;
                                while (feitas.contains(n)) {
                                  n = (n + 1) % total;
                                }
                                ir(n);
                              },
                            ),
                            if (widget.noApp && destino != null)
                              if (bloqueado)
                                Text(
                                  'Seu Diário ainda precisa de ${widget.faltam} aprendizado(s) para liberar esta aba.',
                                )
                              else
                                OutlinedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, destino),
                                  child: Text(
                                    'Abrir ${switch (destino) {
                                      Destino.inicio => "Home",
                                      Destino.perfil => "Personalidade",
                                      Destino.diario => "Diário",
                                      Destino.conversa => "Conversa",
                                      Destino.cidade => "Cidade",
                                      Destino.encontros => "Encontros",
                                      Destino.privacidade => "Privacidade e conta",
                                    }}',
                                  ),
                                ),
                          ],
                          TextButton.icon(
                            onPressed: mapa,
                            icon: const Icon(Icons.map_outlined),
                            label: const Text('Escolher missão'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _Simulador extends StatefulWidget {
  const _Simulador();
  @override
  State<_Simulador> createState() => _SimuladorState();
}

class _SimuladorState extends State<_Simulador> {
  int n = 0;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$n aprendizados  •  ${8 + n ~/ 5} anos',
        style: TextStyle(color: Cores.roxo, fontWeight: FontWeight.bold),
      ),
      Slider(
        value: n.toDouble(),
        max: 50,
        divisions: 50,
        semanticFormatterCallback: (v) => '${v.toInt()} aprendizados',
        onChanged: (v) => setState(() => n = v.round()),
      ),
      Text(
        n == 50
            ? 'Vida adulta'
            : n >= 30
            ? 'Cidade e Encontros liberados'
            : 'Faltam ${30 - n} para a cidade',
      ),
      const SizedBox(height: 20),
    ],
  );
}

class _Laboratorio extends StatefulWidget {
  const _Laboratorio();
  @override
  State<_Laboratorio> createState() => _LaboratorioState();
}

class _LaboratorioState extends State<_Laboratorio> {
  static const exemplos = {
    'Estudo': 'Modo foco',
    'Agenda': 'Agende treino amanhã às 16h',
    'Alarme': 'Me acorde às sete',
    'Pausa': 'Timer de 10 minutos',
  };
  final campo = TextEditingController(text: exemplos['Estudo']);
  String? resultado;
  @override
  void dispose() {
    campo.dispose();
    super.dispose();
  }

  void simular() {
    final pedido = interpretar(campo.text, DateTime.now());
    setState(() {
      resultado = pedido == null
          ? 'Experimente um dos exemplos acima.'
          : pedido.acao == 'aviso'
          ? pedido.texto
          : pedido.acao == 'pausa'
          ? 'Pausa de 5 minutos'
          : [
              atalhos[pedido.acao]!.$1,
              if (pedido.resumo.isNotEmpty) pedido.resumo,
              'Aguardaria sua confirmação.',
            ].join('\n');
    });
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Cores.bordaRoxa),
      color: Cores.cartao,
    ),
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.science_outlined, color: Cores.ciano),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Laboratório da Iris',
                style: TextStyle(
                  color: Cores.roxo,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('Teste um comando. Nada será enviado ou agendado.'),
        Wrap(
          spacing: 6,
          children: [
            for (final e in exemplos.entries)
              ActionChip(
                label: Text(e.key),
                onPressed: () {
                  campo.text = e.value;
                  simular();
                },
              ),
          ],
        ),
        TextField(
          controller: campo,
          maxLines: 2,
          minLines: 1,
          onChanged: (_) => setState(() => resultado = null),
          decoration: const InputDecoration(labelText: 'Seu pedido'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.play_arrow),
          onPressed: simular,
          label: const Text('Simular pedido'),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: resultado == null
              ? const SizedBox.shrink()
              : Semantics(
                  key: ValueKey(resultado),
                  liveRegion: true,
                  child: Text(
                    resultado!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Cores.roxo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),
      ],
    ),
  );
}
