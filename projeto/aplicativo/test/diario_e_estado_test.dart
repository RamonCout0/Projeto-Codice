import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:codice_app/funcionalidades/navicity/estado/cidade_navi.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:codice_app/funcionalidades/diario/dominio/leitura_diario.dart';
import 'package:codice_app/funcionalidades/diario/dados/memorias_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>FlutterSecureStorage.setMockInitialValues({}));
  late MemoriasSqlite repositorio;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repositorio = MemoriasSqlite(
      fabrica: databaseFactoryFfiNoIsolate,
      caminho: inMemoryDatabasePath,
    );
  });
  tearDown(() => repositorio.fechar());

  test('reconhece Bia no início da palavra e ignora sabia', () {
    final leitura = LeituraDiario();
    expect(leitura.detectar('Eu sabia disso'), isNot(contains('Bia')));
    expect(leitura.detectar('Bia estudou hoje'), containsAll(['Bia', 'prova']));
    expect(leitura.contarPalavras('  uma  nova\nmemória  '), 3);
  });

  test(
    'a NAVI começa sem memórias, com 8 anos e cresce com o diário',
    () async {
      final estado = EstadoCodice(repositorio: repositorio);
      expect(estado.memorias, isEmpty);
      expect(estado.idade, 8);
      expect(estado.cidadeLiberada, isFalse);
      expect(estado.faltamParaCidade, 30);
      expect(estado.fase, 'criança');
      await estado.guardarMemoria(Memoria('Só uma anotação local',{'geral'},DateTime(2026)));
      expect(estado.aprendizados,0);
      expect(estado.faltamParaCrescer, EstadoCodice.memoriasPorAno);

      for (var i = 0; i < EstadoCodice.memoriasPorAno; i++) {
        await estado.guardarMemoria(
          Memoria('memória $i', {'pessoal'}, DateTime(2026, 11, 1)),
        );
      }
      await estado.guardarMemoria(
        Memoria(' MEMÓRIA   0! ', {'outra','pessoal'}, DateTime(2026, 11, 3)),
      );
      expect(estado.memorias.length, 7);
      expect(estado.aprendizados, 5);
      expect(estado.idade, 9);
      expect(estado.progressoIdade, 0);

      for (var i = 0; i < EstadoCodice.memoriasPorAno * 20; i++) {
        await estado.guardarMemoria(
          Memoria('mais $i', {'pessoal'}, DateTime(2026, 11, 2)),
        );
      }
      expect(estado.idade, EstadoCodice.idadeMaxima); // trava aos 18
      expect(estado.cidadeLiberada, isTrue);
      expect(estado.faltamParaCidade, 0);
      expect(estado.fase, 'adulta');
      expect(estado.faltamParaCrescer, 0);
      estado.dispose();
    },
  );

  test('as memórias sobrevivem a fechar o app', () async {
    final a = EstadoCodice(repositorio: repositorio);
    await a.guardarMemoria(
      Memoria('Tenho prova sexta.', {'prova'}, DateTime(2026, 11, 3)),
    );

    final b = EstadoCodice(repositorio: repositorio);
    await b.carregar();
    expect(b.memorias.single.texto, 'Tenho prova sexta.');
    expect(b.memorias.single.etiquetas, {'prova'});
    a.dispose();
    b.dispose();
  });

  test('esquecer a memória antiga encerra a pergunta pendente', () async {
    final estado = EstadoCodice(repositorio: repositorio);
    final antiga = Memoria('Trabalho na livraria.', {
      'emprego',
    }, DateTime(2026, 9, 1));
    final salva = await estado.guardarMemoria(antiga);
    estado.perguntar(PerguntaPendente(salva, 'emprego'));
    expect(estado.pergunta?.texto, 'Você mudou de emprego?');
    await estado.esquecerMemoria(salva);
    expect(estado.pergunta, isNull);
    estado.dispose();
  });

  test('apelidos só valem se não forem vazios e ficam guardados', () async {
    final cidade = CidadeNavi();
    var avisos = 0;
    cidade.addListener(() => avisos++);
    await cidade.alterarApelido('Zeta', ' ');
    expect(avisos, 0);
    await cidade.alterarApelido('Zeta', ' Faísca ');
    expect(avisos, 1);
    cidade.dispose();
  });
}
