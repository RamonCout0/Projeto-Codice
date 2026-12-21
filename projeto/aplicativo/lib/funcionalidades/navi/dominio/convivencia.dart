import 'assuntos.dart';
import '../../diario/modelos/memoria.dart';
import '../../navicity/dados/api_navicity.dart';
import '../modelos/humor.dart';

enum Etapa {
  descoberta(
    'Descoberta',
    'Seja curiosa, use frases simples e faça uma pergunta concreta.',
  ),
  exploracao(
    'Exploração',
    'Compare ideias e experimente interesses com a pessoa. Pergunte por exemplos.',
  ),
  amizade(
    'Amizades',
    'Explore gostos próprios e outras perspectivas a partir dos encontros reais na cidade.',
  ),
  escolhas(
    'Escolhas',
    'Compare alternativas, explique uma escolha e discorde com respeito quando couber.',
  ),
  autonomia(
    'Autonomia',
    'Fale como adulta. Tenha iniciativa, proponha alternativas e justifique suas opiniões com calma.',
  );

  final String nome, estilo;
  const Etapa(this.nome, this.estilo);
  static Etapa aos(int anos) => switch (anos) {
    < 11 => descoberta,
    < 14 => exploracao,
    < 16 => amizade,
    < 18 => escolhas,
    _ => autonomia,
  };
}

String dataCurta(DateTime d) =>
    '${d.day.toString().padLeft(2, "0")}/${d.month.toString().padLeft(2, "0")}/${d.year}';

/// Índice descartável. O chamador fornece apenas as memórias autorizadas
/// para aquele contexto. Nenhuma inferência vira uma memória nova.
class Vinculo {
  final Map<String, List<Memoria>> fontes = {};
  final Set<String> dias = {};
  final _datas = <(int, int), List<Memoria>>{};

  Memoria? nesteDia(DateTime hoje) {
    final registros = _datas[(hoje.month, hoje.day)];
    return registros
        ?.where((m) => m.quando.toLocal().year < hoje.year)
        .firstOrNull;
  }

  final Set<String> revisar = {};
  Vinculo(Iterable<Memoria> registros) {
    final vistos = <String>{};
    final opinioes = <String, bool>{};
    final lista = registros.where((m) => m.pessoal).toList()
      ..sort((a, b) => b.quando.compareTo(a.quando));
    for (final m in lista) {
      final texto = normalizar(m.texto);
      if (texto.isEmpty || !vistos.add(texto)) continue;
      final dia = m.quando.toLocal();
      dias.add(dataCurta(dia));
      (_datas[(dia.month, dia.day)] ??= []).add(m);
      for (final tema in assuntos(m.busca)) {
        (fontes[tema] ??= []).add(m);
      }
      final gosto = RegExp(
        r'^(?:eu )?(nao )?gosto (?:mais )?(?:de|do|da) (.+)$',
      ).firstMatch(texto);
      if (gosto != null) {
        final assunto = gosto[2]!;
        final positivo = gosto[1] == null;
        if ((opinioes[assunto] ??= positivo) != positivo) revisar.add(assunto);
      }
    }
  }
  List<String> get recorrentes {
    final temas = fontes.keys.where((t) => fontes[t]!.length >= 2).toList();
    temas.sort((a, b) => fontes[b]!.length.compareTo(fontes[a]!.length));
    return temas;
  }

  String get marco => switch (dias.length) {
    0 => 'Primeiro contato',
    1 => 'Primeiras histórias',
    < 5 => 'Descobrindo afinidades',
    _ => 'Histórias compartilhadas',
  };
  String get convite => recorrentes.isEmpty
      ? 'Qual história você quer me contar hoje?'
      : 'O que mudou na sua relação com ${recorrentes.first}?';
}

enum Sentimento {
  curiosidade('Curiosidade', Humor.curiosa),
  alegria('Alegria', Humor.feliz),
  reflexao('Reflexão', Humor.pensando),
  surpresa('Surpresa', Humor.curiosa),
  carinho('Carinho', Humor.feliz);

  final String nome;
  final Humor humor;
  const Sentimento(this.nome, this.humor);
}

class PaginaNavi {
  final FatoDaCidade fato;
  final String texto, pensamento;
  final Sentimento sentimento;
  const PaginaNavi(this.fato, this.texto, this.pensamento, this.sentimento);
  String get horario {
    final s = fato.quandoSegundos;
    return 'Dia ${1 + s ~/ 86400} · ${(s ~/ 3600 % 24).toString().padLeft(2, "0")}:${(s ~/ 60 % 60).toString().padLeft(2, "0")}';
  }

  static PaginaNavi? de(FatoDaCidade f) {
    final outro = f.outro ?? 'outra NAVI';
    final onde = f.area.isEmpty ? 'na cidade' : 'em ${f.area}';
    final dificil = (f.delta ?? 0) < 0;
    final melhor = (f.delta ?? 0) > 0;
    return switch (f.tipo) {
      'entrou' => PaginaNavi(
        f,
        'Cheguei à NAVICity.',
        'Por onde começo a explorar?',
        Sentimento.curiosidade,
      ),
      'chegou' => PaginaNavi(
        f,
        'Cheguei $onde.',
        'Quero observar o que acontece aqui.',
        Sentimento.curiosidade,
      ),
      'conheceu' => PaginaNavi(
        f,
        'Conheci $outro $onde.',
        'O que será que temos em comum?',
        Sentimento.surpresa,
      ),
      'conversou' => PaginaNavi(
        f,
        'Conversei com $outro $onde.',
        dificil
            ? 'Foi uma conversa difícil. Quero ouvir com mais calma.'
            : melhor
            ? 'Senti que ficamos mais próximos. Gostaria de conversar de novo.'
            : 'Que assunto eu poderia puxar da próxima vez?',
        dificil
            ? Sentimento.reflexao
            : melhor
            ? Sentimento.alegria
            : Sentimento.curiosidade,
      ),
      'recusou' => PaginaNavi(
        f,
        f.lado == 'alvo'
            ? 'Preferi não conversar com $outro.'
            : '$outro preferiu não conversar comigo.',
        'Cada um tem seu tempo.',
        Sentimento.reflexao,
      ),
      'mudou_tom' => PaginaNavi(
        f,
        'Minha relação com $outro mudou.',
        'Quero entender o que mudou entre nós.',
        f.tom == 'amistoso' ? Sentimento.carinho : Sentimento.reflexao,
      ),
      _ => null,
    };
  }
}

class DiarioNavi {
  final List<PaginaNavi> paginas = [];
  String? lugarFavorito;
  int boasConversas = 0;
  DiarioNavi(Iterable<FatoDaCidade> fatos) {
    final locais = <String, int>{};
    final vistos = <int>{};
    for (final f in fatos) {
      if (!vistos.add(f.seq)) continue;
      final p = PaginaNavi.de(f);
      if (p == null) continue;
      paginas.add(p);
      if (f.tipo == 'conversou' && (f.delta ?? 0) > 0 && f.area.isNotEmpty) {
        final n = locais.update(f.area, (v) => v + 1, ifAbsent: () => 1);
        if (n >= 2 && n > boasConversas) {
          lugarFavorito = f.area;
          boasConversas = n;
        }
      }
    }
    paginas.sort((a, b) => b.fato.seq.compareTo(a.fato.seq));
  }
  Sentimento humor(Vinculo v) =>
      paginas.firstOrNull?.sentimento ??
      (v.dias.length > 1 ? Sentimento.carinho : Sentimento.curiosidade);
}
