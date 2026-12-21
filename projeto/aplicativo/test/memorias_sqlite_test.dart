import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'dart:convert';
import 'dart:io';

import 'package:codice_app/funcionalidades/diario/dados/memorias_sqlite.dart';
import 'package:codice_app/funcionalidades/diario/dados/repositorio_memorias.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  test('atualiza a versão 1 e importa o diário antigo uma única vez', () async {
    final pasta = await Directory.systemTemp.createTemp('codice-teste-');
    final arquivo = '${pasta.path}/codice_memorias.db';
    final fabrica = databaseFactoryFfiNoIsolate;
    final antiga = Memoria('Estudei com Ana hoje à tarde', {
      'ESCOLA',
    }, DateTime(2026, 8, 1));
    final outra = Memoria('Vi 100% da coleção de ÁGATAS', {
      'Pedras',
    }, DateTime(2026, 8, 2));
    final v1 = await fabrica.openDatabase(
      arquivo,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE memorias (id INTEGER PRIMARY KEY AUTOINCREMENT, texto TEXT NOT NULL, etiquetas TEXT NOT NULL, criada_em INTEGER NOT NULL)',
          );
          await db.insert('memorias', antiga.toMap()..remove('busca'));
        },
      ),
    );
    await v1.close();
    var repo = MemoriasSqlite(fabrica: fabrica, caminho: arquivo);
    addTearDown(() async {
      await repo.fechar();
      await pasta.delete(recursive: true);
    });
    SharedPreferences.setMockInitialValues({
      chaveMemoriasAntigas: 'arquivo incompleto',
    });
    await expectLater(repo.listar(), throwsFormatException);
    SharedPreferences.setMockInitialValues({
      chaveMemoriasAntigas: jsonEncode([outra.toJson(), antiga.toJson()]),
    });
    final lista = await repo.listar();
    expect(lista.map((m) => m.texto), [outra.texto, antiga.texto]);
    expect((await repo.listar(busca: 'áGATas')).single.id, lista.first.id);
    expect((await repo.listar(busca: 'escola')).single.id, lista.last.id);
    expect((await repo.listar(busca: '%')).single.id, lista.first.id);
    final estado = EstadoCodice(repositorio: repo);
    final salvas = await Future.wait([
      estado.guardarMemoria(antiga),
      estado.guardarMemoria(outra),
    ]);
    expect(estado.memorias, hasLength(4));
    expect(salvas.first.id, isNot(salvas.last.id));
    await estado.editarMemoria(
      Memoria(
        'Passei a tarde na biblioteca',
        {'livros'},
        outra.quando,
        id: lista.first.id,
      ),
    );
    expect((await repo.listar(busca: 'livros')).single.id, lista.first.id);
    await estado.esquecerMemoria(lista.last);
    await repo.fechar();
    repo = MemoriasSqlite(fabrica: fabrica, caminho: arquivo);
    expect(await repo.listar(), hasLength(3));
    expect((await repo.listar()).any((m) => m.id == lista.last.id), isFalse);
    expect(
      (await repo.listar(busca: 'biblioteca')).single.texto,
      'Passei a tarde na biblioteca',
    );
    estado.dispose();
  });

  test('protege dados e busca, separa contas, recusa chave perdida e exclusão desatualizada', () async {
    final pasta = await Directory.systemTemp.createTemp('diarios-');
    final arquivo = '${pasta.path}/a.db';
    final fabrica = databaseFactoryFfiNoIsolate;
    MemoriasSqlite abrir(String conta) =>
        MemoriasSqlite(fabrica: fabrica, caminho: arquivo, conta: conta);
    final repo = abrir('https://um.test/ana');
    final estado = EstadoCodice(repositorio: repo);
    addTearDown(() async {
      estado.dispose();
      await repo.fechar();
      await pasta.delete(recursive: true);
    });
    await estado.guardarMemoria(
      Memoria('Eu gosto de tocar piano', {
        'pessoal',
        'privada',
      }, DateTime(2025)),
    );
    final versao = estado.revisao;
    await estado.guardarMemoria(
      Memoria('Um texto que fica privado', {}, DateTime(2026)),
    );
    await expectLater(estado.limparDiario(versao), throwsStateError);
    expect(estado.memorias.length, 2);
    await repo.fechar();
    final db = await fabrica.openDatabase(arquivo);
    final dados = await db.query('memorias');
    expect(dados.toString(), isNot(contains('tocar piano')));
    expect(dados.toString(), isNot(contains('privada')));
    expect(dados.first['busca'], '');
    expect(dados.first['criada_em'], 0);
    await db.close();
    await expectLater(
      abrir('https://dois.test/ana').listar(),
      throwsStateError,
    );
    expect((await repo.listar(busca: 'PIANO')).length, 1);
    await estado.limparDiario(estado.revisao);
    expect(estado.memorias, isEmpty);
    expect(estado.vinculo.fontes, isEmpty);
    await repo.fechar();
    FlutterSecureStorage.setMockInitialValues({});
    await expectLater(repo.listar(), throwsStateError);
  });

  test('migra v2 sem perder ID e rejeita alteração do pacote', () async {
    final pasta = await Directory.systemTemp.createTemp('banco-v2-');
    final arquivo = '${pasta.path}/teste.db';
    final fabrica = databaseFactoryFfiNoIsolate;
    final anterior = await fabrica.openDatabase(
      arquivo,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE memorias (id INTEGER PRIMARY KEY AUTOINCREMENT, texto TEXT NOT NULL, etiquetas TEXT NOT NULL, criada_em INTEGER NOT NULL, busca TEXT NOT NULL)',
          );
          await db.execute('CREATE TABLE migracoes (origem TEXT PRIMARY KEY)');
          await db.insert(
            'memorias',
            Memoria(
              'Aula de teclado aos domingos',
              {'pessoal'},
              DateTime(2026),
              id: 71,
            ).toMap(),
          );
        },
      ),
    );
    await anterior.close();
    final repo = MemoriasSqlite(
      fabrica: fabrica,
      caminho: arquivo,
      conta: 'teste',
    );
    addTearDown(() async {
      await repo.fechar();
      await pasta.delete(recursive: true);
    });
    expect((await repo.listar(busca: 'teclado')).single.id, 71);
    await repo.fechar();
    final db = await fabrica.openDatabase(arquivo);
    expect(await db.getVersion(), 3);
    final pacote = (await db.query('memorias')).single['texto'] as String;
    await db.update('memorias', {
      'texto': (pacote.startsWith('A') ? 'B' : 'A') + pacote.substring(1),
    });
    await db.close();
    await expectLater(repo.listar(), throwsA(isA<Exception>()));
  });
}
