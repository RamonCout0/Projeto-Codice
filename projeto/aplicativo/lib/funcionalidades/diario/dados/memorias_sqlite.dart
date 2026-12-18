import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../modelos/memoria.dart';
import 'fabrica_nativa.dart' if (dart.library.js_interop) 'fabrica_web.dart';
import 'repositorio_memorias.dart';

class MemoriasSqlite implements RepositorioMemorias {
  MemoriasSqlite({DatabaseFactory? fabrica, this.caminho, this.conta})
    : _injetada = fabrica;

  final DatabaseFactory? _injetada;
  DatabaseFactory get _fabrica => _injetada ?? fabricaDoDiario;
  final String? caminho, conta;
  Future<Database>? _abertura;

  Future<Database> get _banco async {
    final tentativa = _abertura ??= _abrir();
    try {
      return await tentativa;
    } catch (_) {
      if (identical(_abertura, tentativa)) _abertura = null;
      rethrow;
    }
  }

  Future<Database> _abrir() async {
    final arquivo =
        caminho ??
        path.join(
          await _fabrica.getDatabasesPath(),
          conta == null
              ? 'codice_memorias.db'
              : 'codice_${base64Url.encode(utf8.encode(conta!))}.db',
        );
    final db = await _fabrica.openDatabase(
      arquivo,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE memorias (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'texto TEXT NOT NULL, etiquetas TEXT NOT NULL, criada_em INTEGER NOT NULL, busca TEXT NOT NULL)',
          );
          await db.execute('CREATE TABLE migracoes (origem TEXT PRIMARY KEY)');
        },
        onUpgrade: (db, anterior, _) async {
          if (anterior < 2) {
            await db.execute(
              "ALTER TABLE memorias ADD COLUMN busca TEXT NOT NULL DEFAULT ''",
            );
            for (final linha in await db.query('memorias')) {
              final memoria = Memoria.fromMap(linha);
              await db.update(
                'memorias',
                {'busca': memoria.busca},
                where: 'id = ?',
                whereArgs: [memoria.id],
              );
            }
            await db.execute(
              'CREATE TABLE migracoes (origem TEXT PRIMARY KEY)',
            );
          }
        },
      ),
    );
    try {
      if (conta != null) return db;
      await db.transaction((txn) async {
        if ((await txn.query(
          'migracoes',
          where: 'origem = ?',
          whereArgs: [chaveMemoriasAntigas],
        )).isNotEmpty)
          return;
        final prefs = await SharedPreferences.getInstance();
        final antigas = lerMemoriasAntigas(
          prefs.getString(chaveMemoriasAntigas),
        );
        if (antigas.isNotEmpty) {
          // Duas instalações anteriores podiam conter a mesma lembrança.
          final existentes = <String, int>{};
          for (final linha in await txn.query('memorias')) {
            existentes.update(
              _assinatura(Memoria.fromMap(linha)),
              (n) => n + 1,
              ifAbsent: () => 1,
            );
          }
          for (final memoria in antigas.reversed) {
            final chave = _assinatura(memoria);
            final repeticoes = existentes[chave] ?? 0;
            if (repeticoes > 0) {
              existentes[chave] = repeticoes - 1;
            } else {
              await txn.insert('memorias', memoria.toMap()..remove('id'));
            }
          }
        }
        await txn.insert('migracoes', {'origem': chaveMemoriasAntigas});
      });
      return db;
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  String _assinatura(Memoria m) => jsonEncode([
    m.quando.millisecondsSinceEpoch,
    m.texto,
    m.etiquetas.toList()..sort(),
  ]);

  @override
  Future<List<Memoria>> listar({String busca = ''}) async {
    final termo = busca.trim().toLowerCase();
    final linhas = await (await _banco).query(
      'memorias',
      where: termo.isEmpty ? null : 'instr(busca, ?) > 0',
      whereArgs: termo.isEmpty ? null : [termo],
      orderBy: 'criada_em DESC, id DESC',
    );
    return linhas.map(Memoria.fromMap).toList();
  }

  @override
  Future<Memoria> inserir(Memoria memoria) async => memoria.comId(
    await (await _banco).insert('memorias', memoria.toMap()..remove('id')),
  );

  @override
  Future<void> atualizar(Memoria memoria) async {
    final n = await (await _banco).update(
      'memorias',
      memoria.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [memoria.id],
    );
    if (n == 0) throw StateError('A memória já foi removida.');
  }

  @override
  Future<void> excluir(int id) async {
    await (await _banco).delete('memorias', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> importarVazio(List<Memoria> registros) async {
    final db = await _banco;
    await db.transaction((txn) async {
      if ((await txn.query('memorias', columns: ['id'], limit: 1)).isNotEmpty) {
        throw StateError('O Diário precisa estar vazio.');
      }
      final lote = txn.batch();
      for (final item in registros.reversed) {
        lote.insert('memorias', item.toMap()..remove('id'));
      }
      await lote.commit(noResult: true);
    });
  }

  Future<void> fechar() async {
    final db = await _abertura;
    _abertura = null;
    await db?.close();
  }
}
