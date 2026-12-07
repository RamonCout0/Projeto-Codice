import 'dart:convert';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';

abstract interface class RepositorioMemorias {
  Future<List<Memoria>> listar({String busca = ''});
  Future<Memoria> inserir(Memoria memoria);
  Future<void> atualizar(Memoria memoria);
  Future<void> excluir(int id);
}

const chaveMemoriasAntigas = 'codice.memorias';

List<Memoria> lerMemoriasAntigas(String? origem) {
  if (origem == null) return [];
  final lista = jsonDecode(origem) as List;
  return lista
      .map(
        (dado) =>
            Memoria.fromJson(dado) ??
            (throw const FormatException('Formato de memória desconhecido.')),
      )
      .toList();
}
