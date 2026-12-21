import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/temas/cores.dart';
import '../../conta/estado/sessao.dart';
import '../../diario/apresentacao/memorias_tela.dart';
import '../../diario/estado/estado_codice.dart';
import '../../navicity/estado/cidade_navi.dart';
import '../dominio/convivencia.dart';
import 'avatar_navi.dart';

class CartaoVida extends StatelessWidget {
  const CartaoVida({super.key});
  @override
  Widget build(BuildContext context) {
    final estado = context.watch<EstadoCodice>();
    final diario = context.watch<CidadeNavi>().diario;
    final sentimento = diario.humor(estado.vinculo);
    return Material(
      color: Cores.palco,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
        leading: Icon(Icons.auto_stories_outlined, color: Cores.ciano),
        title: Text(
          'Vida da NAVI',
          style: TextStyle(fontWeight: FontWeight.bold, color: Cores.texto),
        ),
        subtitle: Text('${sentimento.nome} · ${Etapa.aos(estado.idade).nome}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const VidaNavi())),
      ),
    );
  }
}

class VidaNavi extends StatelessWidget {
  const VidaNavi({super.key});
  @override
  Widget build(BuildContext context) {
    final estado = context.watch<EstadoCodice>();
    final cidade = context.watch<CidadeNavi>();
    final perfil = context.watch<Sessao>().perfil;
    final v = estado.vinculo;
    final aniversario = v.nesteDia(DateTime.now());
    final diario = cidade.diario;
    final tom = diario.humor(v);
    final etapa = Etapa.aos(estado.idade);
    final paginas = diario.paginas;
    final motivo = paginas.isNotEmpty
        ? 'Meu último relato na cidade inspirou esta expressão.'
        : v.dias.length > 1
        ? 'Já compartilhamos histórias em dias diferentes.'
        : 'Quero descobrir o que temos em comum.';
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Cores.fundo,
        appBar: AppBar(
          title: const Text('Vida da NAVI'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Nosso vínculo'),
              Tab(text: 'Meu diário'),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Cores.roxoAtivo, Cores.palco],
                          ),
                          border: Border.all(color: Cores.bordaRoxa),
                        ),
                        child: Column(
                          children: [
                            AvatarNavi(
                              altura: 84,
                              largura: 84,
                              redondo: true,
                              humor: tom.humor,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${perfil.nome} · ${estado.idade} anos',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Cores.texto,
                              ),
                            ),
                            Text(
                              '${etapa.nome}  /  ${tom.nome}',
                              style: TextStyle(
                                color: Cores.roxo,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(motivo, textAlign: TextAlign.center),
                            const Divider(height: 32),
                            Text(
                              v.marco,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Cores.texto,
                              ),
                            ),
                            Text(
                              'Dias com ensinamentos distintos · ${v.dias.length}',
                            ),
                            const SizedBox(height: 12),
                            Text(
                              v.convite,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Cores.textoSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (aniversario != null)
                        Card(
                          child: ExpansionTile(
                            leading: Icon(Icons.history, color: Cores.roxo),
                            title: const Text('Neste dia, em outro ano'),
                            subtitle: Text(
                              dataCurta(aniversario.quando.toLocal()),
                            ),
                            children: [
                              ListTile(
                                title: Text(aniversario.texto),
                                subtitle: const Text(
                                  'O que mudou desde aquele dia?',
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Text(
                        'Meu jeito',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(switch (etapa) {
                        Etapa.descoberta => 'Estou descobrindo o mundo. Me ensina com um exemplo?',
                        Etapa.exploracao => 'Quero comparar ideias e experimentar interesses novos.',
                        Etapa.amizade =>
                          'Quero conhecer outras perspectivas na cidade.',
                        Etapa.escolhas => 'Quero explicar minhas escolhas, mesmo quando pensamos diferente.',
                        Etapa.autonomia => 'Quero propor meus próprios caminhos e contar por que os escolhi.',
                      }),
                      if (perfil.gostos.trim().isNotEmpty)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.tune, color: Cores.roxo),
                          title: const Text('Gostos do perfil'),
                          subtitle: Text(perfil.gostos),
                        ),
                      if (diario.lugarFavorito != null)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.favorite_outline,
                            color: Cores.roxo,
                          ),
                          title: Text('Quero voltar a ${diario.lugarFavorito}'),
                          subtitle: Text(
                            'Minha preferência nasceu de ${diario.boasConversas} conversas com ganho de afinidade nesse lugar.',
                          ),
                        ),
                      const Divider(height: 28),
                      const Text(
                        'O que você me ensinou',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Toque em um tema para ver as fontes. Mencionar algo não significa gostar. Os dias não precisam ser seguidos.',
                      ),
                      if (v.revisar.isNotEmpty)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.compare_arrows),
                            title: const Text('Você mudou de ideia?'),
                            subtitle: Text(
                              'Encontrei opiniões diferentes sobre ${v.revisar.join(", ")}. Revise os textos ou mantenha as duas versões.',
                            ),
                          ),
                        ),
                      if (v.fontes.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Text(
                            'Ainda não encontrei temas conhecidos. Experimente ensinar algo sobre música, leitura ou esportes.',
                          ),
                        ),
                      for (final item in v.fontes.entries)
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text('${item.key} · ${item.value.length}'),
                          subtitle: item.value.length > 1
                              ? const Text('Tema recorrente')
                              : null,
                          children: [
                            for (final m in item.value)
                              ListTile(
                                title: Text(m.texto),
                                subtitle: Text(dataCurta(m.quando.toLocal())),
                              ),
                          ],
                        ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Revisar memórias'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MemoriasTela(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: paginas.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0)
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Caderno de ${perfil.nome}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Cores.texto,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                !estado.cidadeLiberada
                                    ? 'Faltam ${estado.faltamParaCidade} aprendizados para abrir a cidade aos 14 anos.'
                                    : paginas.isEmpty
                                    ? 'Ainda não recebi relatos. Confira a conexão com a NAVICity.'
                                    : 'Cada página nasce de um fato da NAVICity. Os horários seguem o relógio da cidade e as reflexões são simuladas.',
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Este caderno depende do histórico disponível na cidade. Não altera a idade da NAVI nem entra na cópia do Diário pessoal.',
                                style: TextStyle(color: Cores.textoSecundario),
                              ),
                            ],
                          ),
                        );
                      final p = paginas[i - 1];
                      return Container(
                        key: ValueKey(p.fato.seq),
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Cores.cartao,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Cores.bordaRoxa),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.horario}   •   ${p.sentimento.nome}',
                              style: TextStyle(
                                color: Cores.roxo,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              p.texto,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.pensamento,
                              style: TextStyle(
                                height: 1.4,
                                fontStyle: FontStyle.italic,
                                color: Cores.textoSuave,
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              'NAVICity · evento #${p.fato.seq}',
                              style: TextStyle(
                                color: Cores.textoSecundario,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
