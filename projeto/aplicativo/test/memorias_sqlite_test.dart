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
}
