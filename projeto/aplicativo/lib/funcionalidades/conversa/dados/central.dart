import '../../diario/modelos/memoria.dart';
import '../../navi/dominio/assuntos.dart';
import '../../navi/dominio/convivencia.dart';
import 'assistente_local.dart';

class Pedido {
  final String acao, texto;
  final DateTime? quando;
  const Pedido(this.acao, [this.texto = '', this.quando]);
  const Pedido.aviso(String mensagem) : this('aviso', mensagem);
  String get resumo {
    final d = quando;
    if (d != null) {
      final hora =
          '${d.hour.toString().padLeft(2, "0")}:${d.minute.toString().padLeft(2, "0")}';
      return acao == 'alarme'
          ? 'Próxima ocorrência de $hora. Confira o dia no relógio.'
          : '$texto\n${dataCurta(d)} às $hora';
    }
    if (acao == 'timer' || acao == 'foco') return '$texto minutos';
    return texto;
  }
}

const _numeros = [
  'zero',
  'uma',
  'duas',
  'tres',
  'quatro',
  'cinco',
  'seis',
  'sete',
  'oito',
  'nove',
  'dez',
  'onze',
  'doze',
  'treze',
  'quatorze',
  'quinze',
  'dezesseis',
  'dezessete',
  'dezoito',
  'dezenove',
  'vinte',
  'vinte e uma',
  'vinte e duas',
  'vinte e tres',
];
int _numero(String entrada) {
  final s = normalizar(entrada);
  if (s == 'um') return 1;
  if (s == 'dois') return 2;
  return int.tryParse(s) ?? _numeros.indexOf(s);
}

/// Interpretação determinística. Só o texto submetido pela pessoa chega aqui.
Pedido? interpretar(String entrada, DateTime agora) {
  final original = entrada
      .trim()
      .replaceFirst(RegExp(r'^navi[,!]?\s+', caseSensitive: false), '')
      .trim();
  final s = original.replaceFirst(RegExp(r'[?!.]+$'), '').trim();
  final n = normalizar(s);
  final simples = <String, String>{
    'abrir camera': 'camera',
    'abra a camera': 'camera',
    'quanto tenho de bateria': 'bateria',
    'qual a minha bateria': 'bateria',
    'como esta a bateria': 'bateria',
    'ver bateria': 'bateria',
    'abrir ajustes de som': 'som',
    'ajustar som': 'som',
    'escolher contato': 'contato',
    'modo foco': 'foco',
    'iniciar foco': 'foco',
    'quero estudar': 'foco',
    'estou muito cansado hoje': 'pausa',
    'estou muito cansada hoje': 'pausa',
  };
  final acao = simples[n];
  if (acao != null) return Pedido(acao, acao == 'foco' ? '25' : '');
  for (final item in const {
    'buscar no mapa ': 'rota',
    'como chegar em ': 'rota',
    'como chegar a ': 'rota',
    'ligar para ': 'ligar',
    'ligue para ': 'ligar',
    'preparar sms ': 'sms',
    'preparar e-mail ': 'email',
    'compartilhar nota ': 'nota',
    'abrir https://': 'navegar',
  }.entries) {
    if (!s.toLowerCase().startsWith(item.key)) continue;
    final valor = original
        .substring(item.value == 'navegar' ? 6 : item.key.length)
        .trim();
    if (item.value == 'ligar' &&
        !RegExp(r'^\+?[0-9 ()-]{3,25}$').hasMatch(valor))
      return const Pedido.aviso('Use “ligar para” seguido do número com DDD.');
    if (item.value == 'navegar') {
      final url = Uri.tryParse(valor);
      if (url == null ||
          url.scheme != 'https' ||
          url.host.isEmpty ||
          url.userInfo.isNotEmpty ||
          valor.contains(' '))
        return const Pedido.aviso('Confira o endereço HTTPS.');
    }
    return Pedido(item.value, valor);
  }
  final timer = RegExp(
    r'^(?:inicie |iniciar |coloque )?(?:um )?(?:temporizador|timer|pausa)(?: de| por| para)? (.+) (minutos?|min|horas?)$',
  ).firstMatch(n);
  if (timer != null) {
    if (RegExp(r'[-−+.,]').hasMatch(s))
      return const Pedido.aviso('Use minutos inteiros e positivos.');
    final minutos =
        _numero(timer[1]!) * (timer[2]!.startsWith('hora') ? 60 : 1);
    return minutos >= 1 && minutos <= 1440
        ? Pedido('timer', '$minutos')
        : const Pedido.aviso(
            'Use de 1 a 1440 minutos. Exemplo: timer de 20 minutos.',
          );
  }
  if (RegExp(r'^(timer|temporizador)\b').hasMatch(n))
    return const Pedido.aviso('Informe a duração, como “timer de 10 minutos”.');
  final alarme = RegExp(
    r'^(?:me acorde|acorde me|me desperte|alarme|crie um alarme)(?: para)?\b',
  ).hasMatch(n);
  final evento = RegExp(
    r'^(?:agende |marque |agendar |amanha tenho |hoje tenho )',
  ).hasMatch(n);
  if (!alarme && !evento) {
    if (RegExp(
      r'^(?:me lembre|me lembra|criar alarme|definir alarme|abrir http|agendar|agende|preparar sms|preparar e mail|ligar para|buscar no mapa|compartilhar nota)\b',
    ).hasMatch(n)) {
      return const Pedido.aviso(
        'Pedido incompleto ou formato não reconhecido. Digite /ajuda para ver exemplos.',
      );
    }
    return null;
  }
  const orientacao = Pedido.aviso(
    'Confira o dia e a hora. Tente “me acorde às 7h” ou “agende reunião amanhã às 14:30”.',
  );
  // Meio-dia e meia-noite não exigem a forma "às 12h".
  final horario = s
      .replaceFirst(
        RegExp(r'\s+(?:ao |às? |a )?meio[- ]dia$', caseSensitive: false),
        ' às 12h',
      )
      .replaceFirst(
        RegExp(r'\s+(?:às? |a )?meia[- ]noite$', caseSensitive: false),
        ' às 00h',
      )
      .replaceFirst(
        RegExp(
          r' e meia(?= da (?:tarde|noite|manhã)$|$)',
          caseSensitive: false,
        ),
        ':30',
      );
  final partes = RegExp(
    r'^(.+?)\s+[aà]s?\s+(\d{1,2}|[a-zêã]+(?: e (?:uma|duas|três))?)(?:(?:h|:)(\d{2})?| horas?)?(?: (da manhã|da tarde|da noite))?$',
    caseSensitive: false,
  ).firstMatch(horario);
  if (partes == null || s.endsWith(':')) return orientacao;
  var hora = _numero(partes[2]!);
  final minuto = int.tryParse(partes[3] ?? '0') ?? 0;
  if (hora < 0 || hora > 23 || minuto > 59) return orientacao;
  if (partes[4] != null) {
    if (hora < 1 || hora > 12) return orientacao;
    hora = hora % 12 + (normalizar(partes[4]!) == 'da manha' ? 0 : 12);
  }
  final prefixo = partes[1]!;
  if (RegExp(
    r'\b(?:às|as)\s+|\b\d{1,2}(?:h\d{0,2}|:\d\d)\b|\b\d{1,2}/\d{1,2}',
    caseSensitive: false,
  ).hasMatch(prefixo))
    return orientacao;
  final base = normalizar(prefixo);
  final amanha = RegExp(r'\bamanha\b').hasMatch(base);
  final hoje = RegExp(r'\bhoje\b').hasMatch(base);
  if (amanha && hoje) return orientacao;
  final proximo = DateTime(agora.year, agora.month, agora.day, hora, minuto);
  final dia = DateTime(agora.year, agora.month, agora.day + 1, hora, minuto);
  if (alarme) {
    if (!RegExp(
      r'^(?:me acorde|acorde me|me desperte|alarme|crie um alarme)(?: para)?(?: hoje| amanha)?$',
    ).hasMatch(base))
      return orientacao;
    final instante = proximo.isAfter(agora) ? proximo : dia;
    if ((amanha && instante != dia) || (hoje && instante == dia))
      return const Pedido.aviso(
        'O relógio abre a próxima ocorrência desse horário. Use o calendário para escolher uma data diferente.',
      );
    return Pedido('alarme', 'NAVI', instante);
  }
  if (!hoje && !amanha) return orientacao;
  final titulo = prefixo
      .replaceFirst(
        RegExp(
          r'^(?:agende|agendar|marque|(?:amanhã|amanha|hoje) tenho)\s+',
          caseSensitive: false,
        ),
        '',
      )
      .replaceFirst(
        RegExp(r'\s+(?:para )?(?:amanhã|amanha|hoje)$', caseSensitive: false),
        '',
      )
      .trim();
  final instante = amanha ? dia : proximo;
  if (titulo.isEmpty ||
      !instante.isAfter(agora) ||
      RegExp(
        r'\b(?:hoje|amanha|ontem|depois|segunda|terca|quarta|quinta|sexta|sabado|domingo)\b',
      ).hasMatch(normalizar(titulo)))
    return orientacao;
  return Pedido('agenda', titulo, instante);
}

String rotina(Iterable<Memoria> lista, DateTime hoje) {
  final inicio = DateTime(hoje.year, hoje.month, hoje.day - 6);
  final dias = <String, Set<String>>{};
  for (final m in lista) {
    final data = m.quando.toLocal();
    if (!m.pessoal || data.isBefore(inicio) || data.isAfter(hoje)) continue;
    for (final t in assuntos(m.busca)) {
      (dias[t] ??= {}).add(dataCurta(data));
    }
  }
  final temas = dias.keys.where((t) => dias[t]!.length >= 2).toList()
    ..sort((a, b) => dias[b]!.length.compareTo(dias[a]!.length));
  if (temas.isEmpty)
    return 'Ainda não encontrei um tema pessoal em dois dias diferentes nos últimos sete dias.';
  return [
    'Assuntos ensinados nos últimos sete dias',
    for (final t in temas) '• $t em ${dias[t]!.length} dias',
    'Essas são datas de escrita. Você decide se representam uma rotina.',
    temas.contains('estudos')
        ? 'Quer experimentar uma sessão de 25 minutos? Digite “modo foco”.'
        : 'Que tal escrever sobre ${temas.first} hoje?',
  ].join('\n');
}

String? responderLocal(
  String texto,
  List<Memoria> memorias,
  PaginaNavi? pagina,
  DateTime agora,
) {
  final n = normalizar(texto).replaceFirst(RegExp(r'^navi '), '');
  if (const {
    'rotina',
    'semana',
    'minha rotina',
    'como foi minha semana',
    'resumo da semana',
  }.contains(n))
    return rotina(memorias, agora);
  if (const {
    'o que voce fez enquanto eu estava fora',
    'o que voce fez hoje',
    'conte sua ultima historia',
  }.contains(n)) {
    return pagina == null
        ? 'Ainda não tenho relatos da cidade disponíveis.'
        : 'Último relato disponível · ${pagina.horario}\n${pagina.texto} ${pagina.pensamento}';
  }
  if (n == 'minha agenda' || n == 'quais sao meus compromissos')
    return consultarDiario('/agenda', memorias);
  if (n == 'o que voce aprendeu') return consultarDiario('/aprendi', memorias);
  return consultarDiario(texto, memorias);
}
