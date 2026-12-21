import 'package:provider/provider.dart';
import 'package:codice_app/funcionalidades/conversa/apresentacao/central_tela.dart';
import 'package:codice_app/app/integracoes.dart';
import 'package:codice_app/funcionalidades/conversa/apresentacao/sessao_voz.dart';
import 'package:codice_app/funcionalidades/conversa/dados/central.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('cancelar e ocultar impedem o envio ao Android', (t) async {
    final prefs = Integracoes()..pronto = true;
    final campo = TextEditingController(text: 'modo foco');
    addTearDown(campo.dispose);
    final chamadas = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('codice/assistente'),
      (c) async {
        chamadas.add(c);
        return null;
      },
    );
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: prefs,
        child: MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    confirmarPedido(ctx, const Pedido('foco', '25'), campo),
                child: const Text('Testar'),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> tocar(String s) async {
      await t.tap(find.text(s));
      await t.pumpAndSettle();
    }

    await tocar('Testar');
    await tocar('Cancelar');
    expect(chamadas, isEmpty);
    expect(campo.text, 'modo foco');
    prefs.ocultos.add('foco');
    await tocar('Testar');
    expect(find.text('Abrir no Android'), findsNothing);
    expect(chamadas, isEmpty);
    prefs.ocultos.clear();
    await tocar('Testar');
    await tocar('Abrir no Android');
    expect(chamadas.single.method, 'timer');
    expect(chamadas.single.arguments['texto'], '25');
    expect(campo.text, isEmpty);
  });

  final agora = DateTime(2026, 12, 31, 13, 15);
  Pedido? ler(String s) => interpretar(s, agora);
  test('meia hora, meia-noite e dois horários incompatíveis', () {
    expect(
      ler('me acorde às sete e meia')?.quando,
      DateTime(2027, 1, 1, 7, 30),
    );
    expect(ler('me acorde à meia-noite')?.quando, DateTime(2027, 1, 1));
    expect(
      ler('agende almoço amanhã ao meio-dia')?.quando,
      DateTime(2027, 1, 1, 12),
    );
    expect(ler('agende aula amanhã às 10h e às 11h')?.acao, 'aviso');
  });
  test('14 atalhos com pedidos distintos', () {
    final casos = {
      'agende treino amanhã às 16h': 'agenda',
      'me acorde às 7': 'alarme',
      'temporizador de duas horas': 'timer',
      'modo foco': 'foco',
      'como chegar em Natal': 'rota',
      'escolher contato': 'contato',
      'ligar para (84) 99999-9999': 'ligar',
      'preparar sms Oi!': 'sms',
      'preparar e-mail Olá': 'email',
      'compartilhar nota Olá': 'nota',
      'abrir https://example.org': 'navegar',
      'abra a câmera': 'camera',
      'ajustar som': 'som',
      'como está a bateria?': 'bateria',
    };
    expect(casos.values.toSet(), atalhos.keys.toSet());
    casos.forEach((s, id) => expect(ler(s)?.acao, id, reason: s));
    expect(ler('preparar sms Oi!')?.texto, 'Oi!');
    expect(ler('timer de duas horas')?.texto, '120');
    expect(ler('NAVI, estou muito cansado hoje.')?.acao, 'pausa');
  });
  test('datas locais na virada do ano e horas por extenso', () {
    final p = ler('NAVI, amanhã tenho prova de matemática às 14:30.')!;
    expect(p.texto, 'prova de matemática');
    expect(p.quando, DateTime(2027, 1, 1, 14, 30));
    expect(ler('me acorde amanhã às sete')?.quando, DateTime(2027, 1, 1, 7));
    expect(
      ler('me acorde às três da tarde')?.quando,
      DateTime(2026, 12, 31, 15),
    );
    expect(ler('agende aula para hoje às 18h30')?.texto, 'aula');
  });
  test('evita agendar no dia errado, valores inválidos e ações por menção', () {
    for (final s in [
      'me acorde amanhã às 18h',
      'me acorde hoje às 7h',
      'me acorde às 24:00',
      'agende almoço às 14h',
      'agende treino amanhã às 19:70',
      'timer de 0 minutos',
      'timer de -1 minuto',
      'timer de 1441 minutos',
      'ligar para *123#',
      'abrir https://usuario@exemplo.org',
      'me lembre disso',
    ]) {
      expect(ler(s)?.acao, 'aviso', reason: s);
    }
    expect(ler('Não me acorde às 7h'), isNull);
    expect(ler('Como funciona um alarme?'), isNull);
  });
  test('resumo semanal conta dias locais, exclui notas e não usa registros futuros', () {
    Memoria m(int dia, {bool pessoal = true}) => Memoria(
      'Estudar piano',
      pessoal ? {'pessoal'} : {},
      DateTime(2026, 12, dia),
    );
    final lista = [m(24), m(25), m(25), m(26, pessoal: false), m(32)];
    expect(rotina(lista, agora), contains('Ainda não'));
    lista.add(m(31));
    expect(
      responderLocal('Como foi minha semana?', lista, null, agora),
      contains('música em 2 dias'),
    );
    expect(
      responderLocal(
        'NAVI, o que você fez enquanto eu estava fora?',
        [],
        null,
        agora,
      ),
      contains('Ainda não'),
    );
  });
  testWidgets(
    'voz exige revisão, lê a resposta e pausa ao cancelar o turno seguinte',
    (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final bus = t.binding.defaultBinaryMessenger;
      var chamadas = 0, envios = 0, leituras = 0;
      bus.setMockMethodCallHandler(const MethodChannel('codice/assistente'), (
        c,
      ) async {
        expect(c.method, 'ditar');
        return ++chamadas == 1 ? 'minha agenda' : null;
      });
      bus.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
        c,
      ) async {
        if (c.method == 'speak') leituras++;
        return 1;
      });
      await t.pumpWidget(
        MaterialApp(
          home: SessaoVoz(
            idade: 10,
            processar: (s) async {
              envios++;
              return 'Resposta';
            },
          ),
        ),
      );
      await t.tap(find.text('Iniciar conversa'));
      await t.pumpAndSettle();
      expect(envios, 0);
      await t.tap(find.text('Enviar e ouvir'));
      await t.pumpAndSettle();
      expect(envios, 1);
      expect(leituras, 1);
      expect(chamadas, 2);
      expect(find.text('Sessão pausada'), findsOneWidget);
    },
  );

  testWidgets(
    'sem motor pt-BR a resposta continua na tela e o microfone não reabre',
    (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final bus = t.binding.defaultBinaryMessenger;
      int escutas = 0, leituras = 0;
      bus.setMockMethodCallHandler(const MethodChannel('codice/assistente'), (
        c,
      ) async {
        escutas++;
        return 'minha agenda';
      });
      bus.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
        c,
      ) async {
        if (c.method == 'speak') leituras++;
        return c.method == 'setLanguage' ? 0 : 1;
      });
      await t.pumpWidget(
        MaterialApp(
          home: SessaoVoz(idade: 14, processar: (_) async => 'Conteúdo local'),
        ),
      );
      await t.tap(find.text('Iniciar conversa'));
      await t.pumpAndSettle();
      await t.tap(find.text('Enviar e ouvir'));
      await t.pumpAndSettle();
      expect(escutas, 1);
      expect(leituras, 0);
      expect(find.text('Sessão pausada'), findsOneWidget);
      expect(find.byType(SelectableText), findsOneWidget);
    },
  );
}
