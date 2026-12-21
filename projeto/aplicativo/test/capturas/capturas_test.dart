import 'package:codice_app/funcionalidades/diario/dados/repositorio_memorias.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
// Gera capturas de tela do app em PNG, para conferir o visual sem celular.
//   CAPTURAS=1 flutter test --update-goldens test/capturas/capturas_test.dart
// As imagens saem em test/capturas/saida/ (fora do Git). Sem CAPTURAS=1 o
// teste é ignorado, para não atrasar a suíte normal.
import 'dart:convert';
import 'dart:io';

import 'package:codice_app/app/raiz.dart';
import 'package:codice_app/funcionalidades/navicity/estado/cidade_navi.dart';
import 'package:codice_app/funcionalidades/configuracoes/estado/ajustes.dart';
import 'package:codice_app/funcionalidades/navicity/dados/api_navicity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object corpo, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(corpo)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Future<void> _carregarFontes() async {
  final raiz = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/ferramentas/flutter';
  final pasta = '$raiz/bin/cache/artifacts/material_fonts';
  Future<void> carregar(String familia, List<String> arquivos) async {
    final loader = FontLoader(familia);
    for (final a in arquivos) {
      final f = File('$pasta/$a');
      if (f.existsSync()) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await loader.load();
  }

  await carregar('Roboto', [
    'Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf',
  ]);
  await carregar('MaterialIcons', ['MaterialIcons-Regular.otf']);
  // Inter: o motor lê o peso de dentro de cada arquivo de fonte.
  final inter = Directory('assets/fontes')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.ttf'))
      .toList();
  final loader = FontLoader('Inter');
  for (final f in inter) {
    loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
  }
  await loader.load();
}

CidadeNavi _cidadeFalsa() {
  const situacao = {
    'id': 7,
    'apelido': 'Karo',
    'area': 'Praça dos Bipes',
    'estado': 'ocioso',
    'agora_s': 7200,
    'areas': [
      {'id': 0, 'nome': 'Praça dos Bipes', 'tipo': 'praca', 'presentes': 3, 'voce': true},
      {'id': 1, 'nome': 'Biblioteca Velha', 'tipo': 'biblioteca', 'presentes': 1, 'voce': false},
      {'id': 2, 'nome': 'Café da Esquina', 'tipo': 'cafe', 'presentes': 0, 'voce': false},
    ],
  };
  return CidadeNavi(
    intervalo: const Duration(hours: 1),
    fabrica: (conta) => ApiNavicity(
      'http://localhost:8080',
      conta: conta,
      cliente: MockClient((pedido) async {
        if (pedido.method == 'POST') return _json(situacao, 201);
        if (pedido.url.path == '/cidade') return _json(situacao);
        return _json({
          'cursor': 5,
          'agora_s': 7200,
          'fatos': [
            {'seq': 1, 'quando_s': 100, 'tipo': 'entrou', 'importancia': 'normal', 'area': 'Praça dos Bipes'},
            {'seq': 2, 'quando_s': 600, 'tipo': 'conheceu', 'importancia': 'marcante', 'area': 'Praça dos Bipes', 'outro': 'Zeta', 'lado': 'origem', 'afinidade': 61, 'tom': 'indiferente'},
            {'seq': 3, 'quando_s': 1500, 'tipo': 'conversou', 'importancia': 'normal', 'area': 'Praça dos Bipes', 'outro': 'Zeta', 'lado': 'origem', 'afinidade': 66, 'delta': 5},
            {'seq': 4, 'quando_s': 3000, 'tipo': 'conheceu', 'importancia': 'marcante', 'area': 'Biblioteca Velha', 'outro': 'Iris', 'outro_gm': true, 'lado': 'alvo', 'afinidade': 72, 'tom': 'amistoso'},
            {'seq': 5, 'quando_s': 6900, 'tipo': 'conversou', 'importancia': 'normal', 'area': 'Biblioteca Velha', 'outro': 'Iris', 'outro_gm': true, 'lado': 'alvo', 'afinidade': 76, 'delta': 4},
          ],
        });
      }),
    ),
  );
}

void main() {
  final ligado = Platform.environment['CAPTURAS'] == '1';
  final claro = Platform.environment['CAPTURAS_TEMA'] == 'claro';
  final sufixo = claro ? 'claro' : 'noturno';

  testWidgets('capturas das telas', (t) async {
    await _carregarFontes();
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});

    Future<void> tirar(String nome) async {
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('saida/${nome}_$sufixo.png'));
    }

    await t.pumpWidget(RaizCodice(cidade: _cidadeFalsa(), criarDiario: () => EstadoCodice(repositorio: _DiarioDemo())));
    await t.pumpAndSettle();
    if (claro) {
      // Liga o tema claro como a pessoa faria: pelo ajuste.
      final ctx = t.element(find.byType(MaterialApp));
      final ajustes = Provider.of<Ajustes>(ctx, listen: false);
      await ajustes.alterar(() => ajustes.modoTema = ModoTema.claro);
      await t.pumpAndSettle();
    }
    await tirar('01_boas_vindas');
    await t.tap(find.text('Conhecer o Códice com Iris'));
    await tirar('iris_inicio');
    await t.tap(find.byTooltip('Mapa de missões'));
    await tirar('iris_mapa');
    await t.scrollUntilVisible(find.text('Missão de foco'), 200,
        scrollable: find.byType(Scrollable).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Missão de foco'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Agenda'));
    await t.pumpAndSettle();
    await t.tap(find.text('Agenda'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Simular pedido'));
    await tirar('iris_comandos');
    await t.tap(find.byTooltip('Mapa de missões'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Acelere o tempo'), 220,
        scrollable: find.byType(Scrollable).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Acelere o tempo'));
    await t.pumpAndSettle();
    final slider = find.byType(Slider);
    await t.ensureVisible(slider);
    await t.pumpAndSettle();
    await t.dragFrom(t.getRect(slider).centerLeft + const Offset(25, 0),
        Offset((t.getSize(slider).width - 48) * .7, 0));
    await tirar('iris_simulador');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();

    await t.tap(find.text('criar meu NAVI'));
    await t.pumpAndSettle();
    await tirar('02_cadastro');
    await t.tap(find.text('entrar sem conta'));
    await t.pumpAndSettle();
    await tirar('03_home');

    await t.dragFrom(const Offset(175, 510), const Offset(0, -390));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Vida da NAVI'));
    await t.pumpAndSettle();
    await t.tap(find.text('Vida da NAVI'));
    await t.pumpAndSettle();
    expect(find.text('Nosso vínculo'), findsOneWidget);
    await tirar('vinculo');
    await t.tap(find.text('Meu diário'));
    await t.pumpAndSettle();
    expect(find.text('Caderno de Frost'), findsOneWidget);
    await tirar('caderno');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();

    for (final (aba, arq) in [
      ('Conversa', '04_conversa'),
      ('Diário', '05_diario'),
      ('Cidade', '06_cidade'),
      ('Encontros', '07_encontros'),
    ]) {
      await t.tap(find.text(aba).last);
      if (aba == 'Diário') {
        await t.pumpAndSettle();
        expect(find.textContaining('Não foi possível abrir o diário'), findsNothing);
        await t.enterText(find.byType(EditableText).first,
            'Eu jogo basquete aos sábados com meus amigos.');
        t.testTextInput.hide();
      }
      await tirar(arq);
      if (aba == 'Conversa') {
        await t.tap(find.byTooltip('Voz em turnos'));
        await tirar('voz_turnos');
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
    }
    await t.tap(find.text('Zeta'));
    await tirar('08_detalhe_navi');
    await t.tap(find.byTooltip('voltar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cidade').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Praça dos Bipes').first);
    await tirar('09_lugar');
    await t.tap(find.byTooltip('voltar'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('abrir menu').first);
    await tirar('10_menu');
    await t.tap(find.text('Privacidade e conta'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Apagar Diário local'));
    await tirar('privacidade');
    await t.tap(find.text('Apagar Diário local'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    expect(find.text('Apagar o Diário deste aparelho?'), findsOneWidget);
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(find.text('Apagar Diário local'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('abrir menu').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Configurações'));
    await tirar('11_configuracoes');
    await t.tap(find.byTooltip('voltar'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('abrir menu').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Personalidade'));
    await tirar('12_personalidade');
    await t.tap(find.byTooltip('voltar'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('abrir menu').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Iris · GM'));
    await tirar('13_iris');
  }, skip: !ligado);
}

// Dados fictícios. A idade é calculada pela mesma regra usada no aplicativo.
class _DiarioDemo extends Fake implements RepositorioMemorias {
  @override
  Future<List<Memoria>> listar({String busca = ''}) async => [
    for (var dia = 30; dia > 0; dia--)
      Memoria('No dia $dia de junho aprendi uma música nova.',
          {'pessoal', 'música'}, DateTime(2026, 6, dia), id: dia),
  ].where((m) => m.busca.contains(busca.toLowerCase())).toList();
}
