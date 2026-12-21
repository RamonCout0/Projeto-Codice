import 'package:codice_app/app/guia_iris.dart';
import 'package:codice_app/app/missoes_iris.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Treino completo, retomada e reinício', (t) async {
    SharedPreferences.setMockInitialValues({'outra': 'intacta'});
    Future<void> iniciar() async {
      await t.pumpWidget(
        const MaterialApp(home: GuiaIris(noApp: true, faltam: 30)),
      );
      await t.pumpAndSettle();
    }

    Future<void> tocar(String texto) async {
      final alvo = find.text(texto);
      await t.ensureVisible(alvo);
      await t.pumpAndSettle();
      await t.tap(alvo);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }

    await iniciar();
    await tocar(missoes.first.escolhas.last);
    expect(find.textContaining('Tente de novo'), findsOneWidget);
    for (final m in missoes) {
      expect(find.text(m.titulo), findsOneWidget);
      if (m == missoes[2]) {
        await t.pumpWidget(const SizedBox());
        await iniciar();
        expect(find.text(m.titulo), findsOneWidget);
      }
      if (m == missoes[8]) {
        await t.ensureVisible(find.byType(Slider));
        await t.drag(find.byType(Slider), const Offset(900, 0));
        await t.pumpAndSettle();
        expect(find.text('Vida adulta'), findsOneWidget);
      }
      await tocar(m.escolhas[m.correta]);
      if (m == missoes[9]) expect(find.text('Abrir Cidade'), findsNothing);
      await tocar(m == missoes.last ? 'Ver conquista' : 'Próxima missão');
    }
    await tocar('Jogar de novo');
    await tocar('Reiniciar');
    expect(find.text(missoes.first.titulo), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('outra'),
      'intacta',
    );
  });
  testWidgets('Mapa compacto, texto maior e movimento reduzido', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: const GuiaIris(),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Mapa de missões'));
    await t.pumpAndSettle();
    await t.tap(find.text(missoes[1].titulo));
    await t.pumpAndSettle();
    expect(find.text(missoes[1].desafio), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('proteção em paisagem com fonte ampliada e sem animações', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      'iris.missoes.v1': <String>['7'],
    });
    await t.binding.setSurfaceSize(const Size(568, 320));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(1.6),
            disableAnimations: true,
          ),
          child: w!,
        ),
        home: const GuiaIris(),
      ),
    );
    await t.pumpAndSettle();
    for (final nome in [
      'Cópia protegida',
      'Arquivo JSON',
      'Apagar no aparelho',
    ]) {
      final botao = find.text(nome);
      await t.ensureVisible(botao);
      await t.pumpAndSettle();
      await t.tap(botao);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });
}
