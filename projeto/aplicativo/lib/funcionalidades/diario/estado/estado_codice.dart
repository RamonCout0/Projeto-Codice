import '../../navi/dominio/convivencia.dart';
import '../dados/repositorio_memorias.dart';
import '../dados/memorias_sqlite.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';

/// Uma pergunta que a NAVI ainda quer fazer: duas memórias se contradizem.
class PerguntaPendente {
  const PerguntaPendente(this.antiga, this.etiqueta);

  /// A memória antiga, que pode ser trocada pela nova.
  final Memoria antiga;
  final String etiqueta;

  String get texto =>
      etiqueta == 'emprego' ? 'Você mudou de emprego?' : 'Isso mudou?';
}

/// O que a NAVI sabe: escrito no Diário e usado na Conversa. As memórias
/// ficam guardadas no aparelho, e a idade da NAVI cresce com elas (como diz
/// a ideia do projeto: a idade é o conhecimento adquirido pela convivência).
class EstadoCodice extends ChangeNotifier {
  EstadoCodice({RepositorioMemorias? repositorio, this.conta})
    : _repositorio = repositorio ?? MemoriasSqlite(conta: conta);
  final String? conta;

  final RepositorioMemorias _repositorio;
  Future<void> _fila = Future.value();
  bool _descartado = false;
  String? erro;
  int revisao = 0;
  Vinculo? _vinculo;
  Vinculo get vinculo => _vinculo ??= Vinculo(_memorias);

  // Ordena leituras e gravações também quando duas telas agem juntas.
  Future<T> _ordenar<T>(Future<T> Function() operacao) {
    final proxima = _fila.then((_) => operacao());
    _fila = proxima.then<void>((_) {}, onError: (Object _) {});
    return proxima;
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  /// A cada quantas memórias a NAVI faz aniversário.
  static const memoriasPorAno = 5;
  static const idadeInicial = 8;
  static const idadeMaxima = 18;

  final List<Memoria> _memorias = [];
  PerguntaPendente? _pergunta;

  List<Memoria> get memorias => List.unmodifiable(_memorias);
  PerguntaPendente? get pergunta => _pergunta;

  int _aprendizados = 0;
  int get aprendizados => _aprendizados;

  int get idade =>
      math.min(idadeMaxima, idadeInicial + _aprendizados ~/ memoriasPorAno);

  static const idadeCidade = 14;
  bool get cidadeLiberada => idade >= idadeCidade;
  int get faltamParaCidade => math.max(
    0,
    (idadeCidade - idadeInicial) * memoriasPorAno - _aprendizados,
  );

  String get fase => !cidadeLiberada
      ? 'criança'
      : idade < idadeMaxima
      ? 'adolescente'
      : 'adulta';

  /// 0 a 1: quanto falta para o próximo aniversário.
  double get progressoIdade => idade >= idadeMaxima
      ? 1
      : (_aprendizados % memoriasPorAno) / memoriasPorAno;

  int get faltamParaCrescer => idade >= idadeMaxima
      ? 0
      : memoriasPorAno - (_aprendizados % memoriasPorAno);

  Future<void> _reler() async {
    final atuais = await _repositorio.listar();
    _vinculo = null;
    _aprendizados = contarAprendizados(atuais);
    _memorias
      ..clear()
      ..addAll(atuais);
    erro = null;
    revisao++;
    _avisar();
  }

  Future<void> limparDiario(int revisaoEsperada) => _ordenar(() async {
    if (_descartado || erro != null || revisao != revisaoEsperada)
      throw StateError(
        'O Diário mudou. Confira os registros e tente novamente.',
      );
    await (_repositorio as MemoriasSqlite).limpar();
    _pergunta = null;
    await _reler();
  });

  Future<List<Memoria>> paraCopia() => _ordenar(() => _repositorio.listar());
  Future<void> importarVazio(List<Memoria> lista) => _ordenar(() async {
    if (_descartado || lista.isEmpty || conta == null)
      throw StateError('Importação indisponível.');
    await (_repositorio as MemoriasSqlite).importarVazio(lista);
    await _reler();
  });

  Future<void> carregar() => _ordenar(() async {
    try {
      await _reler();
    } catch (_) {
      erro = 'Não foi possível abrir o diário neste aparelho. Confira o cofre seguro ou HTTPS na web. Não desinstale o app nem limpe os dados.';
      _avisar();
    }
  });

  Future<List<Memoria>> buscar(String termo) =>
      _ordenar(() => _repositorio.listar(busca: termo));

  Future<Memoria> guardarMemoria(Memoria memoria) => _ordenar(() async {
    final salva = await _repositorio.inserir(memoria);
    await _reler();
    return salva;
  });

  Future<void> editarMemoria(Memoria memoria) => _ordenar(() async {
    await _repositorio.atualizar(memoria);
    if (_pergunta?.antiga.id == memoria.id) _pergunta = null;
    await _reler();
  });

  Future<void> esquecerMemoria(Memoria memoria) => _ordenar(() async {
    await _repositorio.excluir(memoria.id!);
    if (_pergunta?.antiga.id == memoria.id) _pergunta = null;
    await _reler();
  });

  void perguntar(PerguntaPendente pergunta) {
    _pergunta = pergunta;
    notifyListeners();
  }

  void encerrarPergunta() {
    if (_pergunta == null) return;
    _pergunta = null;
    notifyListeners();
  }
}
