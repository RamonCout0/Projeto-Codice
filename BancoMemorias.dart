import 'package:sqflite/sqflite.dart';

import 'Memoria.dart';

class BancoMemorias {
  BancoMemorias._(this._arquivo, {this.carregarExemplo = false});

  static final diario = BancoMemorias._(
    'codice_memorias.db',
    carregarExemplo: true,
  );
  static final demonstracao = BancoMemorias._('codice_memorias_demo.db');

  final String _arquivo;
  final bool carregarExemplo;
  Future<Database>? _abertura;

  Future<Database> get _banco async {
    final abertura = _abertura ??= _abrir();
    try {
      return await abertura;
    } catch (_) {
      if (identical(_abertura, abertura)) _abertura = null;
      rethrow;
    }
  }

  Future<Database> _abrir() async {
    return openDatabase(
      '${await getDatabasesPath()}/$_arquivo',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE memorias (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            texto TEXT NOT NULL,
            etiquetas TEXT NOT NULL,
            criada_em INTEGER NOT NULL
          )
        ''');
        if (carregarExemplo) {
          final exemplo = Memoria('Trabalho na livraria do centro.', {
            'emprego',
          }, DateTime(2026, 9, 1));
          await db.insert('memorias', exemplo.toMap());
        }
      },
    );
  }

  Future<int> inserir(Memoria memoria) async =>
      (await _banco).insert('memorias', memoria.toMap());

  Future<List<Memoria>> listar({String busca = ''}) async {
    final termo = busca.trim();
    final linhas = await (await _banco).query(
      'memorias',
      where: termo.isEmpty ? null : 'instr(lower(texto), lower(?)) > 0',
      whereArgs: termo.isEmpty ? null : [termo],
      orderBy: 'criada_em DESC, id DESC',
    );
    return linhas.map(Memoria.fromMap).toList();
  }

  Future<void> atualizar(Memoria memoria) async {
    final dados = memoria.toMap()..remove('id');
    final alteradas = await (await _banco).update(
      'memorias',
      dados,
      where: 'id = ?',
      whereArgs: [memoria.id!],
    );
    if (alteradas == 0) throw StateError('Memória não encontrada.');
  }

  Future<void> excluir(int id) async {
    await (await _banco).delete('memorias', where: 'id = ?', whereArgs: [id]);
  }
}
