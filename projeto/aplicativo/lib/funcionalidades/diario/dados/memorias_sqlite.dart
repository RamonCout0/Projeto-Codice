import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../modelos/memoria.dart';
import 'fabrica_nativa.dart' if (dart.library.js_interop) 'fabrica_web.dart';
import 'repositorio_memorias.dart';
import 'protecao_diario.dart';

class MemoriasSqlite implements RepositorioMemorias {
  MemoriasSqlite({DatabaseFactory? fabrica, this.caminho, this.conta})
    : _injetada = fabrica;

  final DatabaseFactory? _injetada;
  DatabaseFactory get _fabrica => _injetada ?? fabricaDoDiario;
  final String? caminho, conta;
  Future<Database>? _abertura;
  late ProtecaoDiario _protecao;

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
        version: 3,
        onConfigure: (db) async {
          await db.rawQuery('PRAGMA secure_delete=ON');
        },
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE memorias (id INTEGER PRIMARY KEY AUTOINCREMENT, texto TEXT NOT NULL, etiquetas TEXT NOT NULL, criada_em INTEGER NOT NULL, busca TEXT NOT NULL)',
          );
          await db.execute('CREATE TABLE migracoes (origem TEXT PRIMARY KEY)');
          await _migrar(db);
        },
        onUpgrade: (db, anterior, _) async {
          if (anterior < 2) {
            await db.execute(
              "ALTER TABLE memorias ADD COLUMN busca TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'CREATE TABLE migracoes (origem TEXT PRIMARY KEY)',
            );
          }
          await _migrar(db);
        },
      ),
    );
    try {
      _protecao = await ProtecaoDiario.abrir(conta, novo: false);
      final controle = (await db.query('protecao')).single['teste'] as String;
      if (await _protecao.ler(controle, 'controle') != 'diario-v3')
        throw StateError('Diário incompatível.');
      if (conta == null) {
        final prefs = await SharedPreferences.getInstance();
        await db.transaction((txn) async {
          final feito = await txn.query(
            'migracoes',
            where: 'origem = ?',
            whereArgs: [chaveMemoriasAntigas],
          );
          if (feito.isNotEmpty) return;
          final antigas = lerMemoriasAntigas(
            prefs.getString(chaveMemoriasAntigas),
          );
          if (antigas.isNotEmpty) {
            final existentes = <String, int>{};
            for (final linha in await txn.query('memorias')) {
              existentes.update(
                _assinatura(await _protecao.abrirRegistro(linha)),
                (n) => n + 1,
                ifAbsent: () => 1,
              );
            }
            for (final m in antigas.reversed) {
              final chave = _assinatura(m);
              final n = existentes[chave] ?? 0;
              if (n > 0) {
                existentes[chave] = n - 1;
              } else {
                await txn.insert('memorias', await _protecao.gravar(m));
              }
            }
          }
          await txn.insert('migracoes', {'origem': chaveMemoriasAntigas});
        });
        if (prefs.containsKey(chaveMemoriasAntigas))
          await prefs.remove(chaveMemoriasAntigas);
      }
      return db;
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  // onCreate e onUpgrade já executam dentro de uma transação do sqflite.
  Future<void> _migrar(Database db) async {
    final protecao = await ProtecaoDiario.abrir(conta, novo: true);
    await db.execute('CREATE TABLE protecao (teste TEXT NOT NULL)');
    await db.insert('protecao', {
      'teste': await protecao.selar('diario-v3', 'controle'),
    });
    for (final linha in await db.query('memorias')) {
      final m = Memoria.fromMap(linha);
      await db.update(
        'memorias',
        await protecao.gravar(m),
        where: 'id = ?',
        whereArgs: [m.id],
      );
    }
  }

  Future<void> limpar() async {
    await (await _banco).delete('memorias');
  }

  String _assinatura(Memoria m) => jsonEncode([
    m.quando.millisecondsSinceEpoch,
    m.texto,
    m.etiquetas.toList()..sort(),
  ]);

  @override
  Future<List<Memoria>> listar({String busca = ''}) async {
    final termo = busca.trim().toLowerCase();
    final linhas = await (await _banco).query('memorias');
    final lista = <Memoria>[];
    for (final linha in linhas) {
      final m = await _protecao.abrirRegistro(linha);
      if (m.busca.contains(termo)) lista.add(m);
    }
    lista.sort((a, b) {
      final d = b.quando.compareTo(a.quando);
      return d == 0 ? b.id!.compareTo(a.id!) : d;
    });
    return lista;
  }

  @override
  Future<Memoria> inserir(Memoria memoria) async {
    final db = await _banco;
    return memoria.comId(
      await db.insert('memorias', await _protecao.gravar(memoria)),
    );
  }

  @override
  Future<void> atualizar(Memoria memoria) async {
    final n = await (await _banco).update(
      'memorias',
      await _protecao.gravar(memoria),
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
        lote.insert('memorias', await _protecao.gravar(item));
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
