import 'aprendizado.dart';
import '../../diario/modelos/memoria.dart';

/// Consulta explícita ao diário. O resultado não entra no histórico da IA.
String? consultarDiario(String entrada, List<Memoria> memorias) {
  final comando = entrada.trim().toLowerCase();
  if (comando == '/pergunta') return curiosidade(memorias, DateTime.now());
  if (comando == '/aprendi') {
    final pessoais = memorias.where((m) => m.pessoal);
    return [
      '${contarAprendizados(pessoais)} aprendizados pessoais distintos. Veja ou altere a etiqueta pessoal no Diário.',
      for (final m in pessoais.take(5)) '• ${m.texto}',
    ].join('\n');
  }
  if (comando == '/ajuda')
    return 'Experimente “como foi minha semana?”, “o que você fez enquanto eu estava fora?”, “modo foco”, “me acorde às 7h” ou “agende treino amanhã às 15h”. Use /rotina para ver temas frequentes, /pergunta para uma curiosidade, /aprendi para revisar o que ensinou, /agenda para listar compromissos ou /lembrar seguido de um assunto.';
  final agenda = comando == '/agenda';
  if (!agenda && comando != '/lembrar' && !comando.startsWith('/lembrar '))
    return null;
  final termo = agenda ? 'compromisso' : comando.substring(8).trim();
  if (termo.isEmpty) return 'Qual assunto? Experimente /lembrar prova.';
  final lista =
      memorias
          .where(
            (m) => agenda
                ? m.etiquetas.any((e) => e.toLowerCase() == termo)
                : m.busca.contains(termo),
          )
          .toList()
        ..sort((a, b) => b.quando.compareTo(a.quando));
  if (lista.isEmpty)
    return agenda
        ? 'Não encontrei registros com a etiqueta compromisso.'
        : 'Ainda não encontrei esse assunto no diário.';
  return [
    'Registros recentes do diário (data de escrita)',
    for (final m in lista.take(5))
      '• ${m.quando.day}/${m.quando.month}/${m.quando.year} — ${m.texto}',
  ].join('\n');
}
