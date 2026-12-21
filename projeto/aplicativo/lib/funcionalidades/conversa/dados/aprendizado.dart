import '../../navi/dominio/assuntos.dart';
import '../../diario/modelos/memoria.dart';

/// As palavras em comum têm prioridade. Desempates privilegiam fatos recentes.
List<Memoria> selecionarLembrancas(
  String pergunta,
  Iterable<Memoria> registros,
) {
  Set<String> palavras(String texto) => texto
      .toLowerCase()
      .split(RegExp(r'[^a-zà-ÿ0-9]+'))
      .where(
        (s) =>
            s.length >= 3 &&
            !const {
              'uma',
              'que',
              'para',
              'você',
              'com',
              'meu',
              'minha',
              'como',
              'sobre',
              'pessoal',
            }.contains(s),
      )
      .toSet();
  final termos = palavras(pergunta);
  final temas = assuntos(pergunta);
  final candidatos = [
    for (final m in registros)
      if (m.pessoal)
        (
          m,
          10 * palavras(m.busca).intersection(termos).length +
              assuntos(m.busca).intersection(temas).length,
        ),
  ];
  candidatos.sort((a, b) {
    final porTema = b.$2.compareTo(a.$2);
    return porTema != 0 ? porTema : b.$1.quando.compareTo(a.$1.quando);
  });
  final vistas = <String>{};
  return [
    for (final (m, pontos) in candidatos)
      if ((pontos > 0 ||
              m.etiquetas.any(
                const {'hobby', 'valores', 'orientação', 'elogio'}.contains,
              )) &&
          vistas.add(m.texto.trim().toLowerCase()))
        m,
  ].take(6).toList();
}

String curiosidade(Iterable<Memoria> registros, DateTime hoje) {
  final ensinamentos = registros.where((m) => m.pessoal);
  final temas = ensinamentos.expand((m) => m.etiquetas).toSet();
  final perguntas = [
    if (temas.contains('hobby'))
      'O que você mais gosta de sentir quando pratica seu hobby?',
    if (temas.contains('valores'))
      'Qual dos seus valores te ajudou a tomar uma decisão recente?',
    if (temas.contains('prova')) 'O que ficou mais fácil depois de estudar?',
    'O que te fez sorrir hoje?',
    'Qual hábito seu você gostaria que eu aprendesse?',
    'Tem uma lembrança de infância que você quer me contar?',
    'Como você costuma demonstrar carinho?',
    'Qual lugar faz você se sentir em casa?',
    'Que conselho você daria para alguém começando algo novo?',
  ];
  return perguntas[(DateTime.utc(
                hoje.year,
                hoje.month,
                hoje.day,
              ).millisecondsSinceEpoch ~/
              86400000 +
          ensinamentos.length) %
      perguntas.length];
}
