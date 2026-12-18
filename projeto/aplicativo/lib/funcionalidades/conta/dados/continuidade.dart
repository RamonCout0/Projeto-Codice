import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/seguranca/cofre.dart';
import '../../diario/estado/estado_codice.dart';
import '../../navicity/dados/api_navicity.dart';
import '../estado/sessao.dart';
import 'api_codice.dart';
import 'copia.dart';

class Continuidade {
  final Sessao sessao;
  final EstadoCodice diario;
  final String dono;
  final String conta;
  final cofre = const Cofre();
  Continuidade(this.sessao, this.diario)
    : dono = sessao.usuario!,
      conta = sessao.cidadeId;
  String get origem => Uri.parse(enderecoNavicity).origin;
  String get semente => 'navicity.semente.$conta.$origem';
  String get id => 'navicity.id.$conta.$origem';
  String get apelidos => 'cidade.apelidos.$conta';
  void conferir() {
    if (sessao.usuario != dono ||
        sessao.espaco != diario.conta ||
        diario.conta == null)
      throw const FalhaApi('Entre novamente na sua conta.');
  }

  Future<void> salvar(String chave, int versao) async {
    conferir();
    final lista = await diario.paraCopia();
    if (lista.isEmpty)
      throw const FalhaApi('O Diário está vazio. Nenhuma cópia foi alterada.');
    final dados = <String, String>{'origem': origem};
    final segredo = await cofre.read(key: semente);
    final numero = await cofre.read(key: id);
    if (segredo != null && numero != null) {
      dados['semente'] = segredo;
      dados['id'] = numero;
    }
    final nomes = (await SharedPreferences.getInstance()).getString(apelidos);
    if (nomes != null) dados['apelidos'] = nomes;
    final pacote = await Copia(lista, dados).cifrar(chave, dono, versao + 1);
    conferir();
    await sessao.api.continuidade(pacote: pacote, versao: versao);
  }

  Future<void> restaurar(Copia copia) async {
    conferir();
    if ((await diario.paraCopia()).isNotEmpty)
      throw const FalhaApi('A restauração exige um Diário vazio.');
    final dados = copia.cidade;
    final prefs = await SharedPreferences.getInstance();
    final antigos = prefs.getString(apelidos);
    final anterior = await cofre.read(key: semente);
    final numero = await cofre.read(key: id);
    final temChave = dados.containsKey('semente');
    if (temChave &&
        (origem != dados['origem'] ||
            !Cofre.podePersistirSegredos ||
            base64Decode(dados['semente']!).length != 32 ||
            int.tryParse(dados['id'] ?? '') == null)) {
      throw const FalhaApi(
        'Use o mesmo servidor da cidade e um contexto seguro.',
      );
    }
    if (temChave && anterior != null && anterior != dados['semente'])
      throw const FalhaApi(
        'Já há outra identidade da cidade neste aparelho. Restauração cancelada.',
      );
    conferir();
    try {
      if (temChave) {
        await cofre.write(key: semente, value: dados['semente']);
        await cofre.write(key: id, value: dados['id']);
      }
      if (dados['apelidos'] != null &&
          !await prefs.setString(apelidos, dados['apelidos']!))
        throw const FalhaApi('Falha ao recuperar apelidos.');
      conferir();
      await diario.importarVazio(copia.memorias);
    } catch (_) {
      if (temChave) {
        await cofre.write(key: semente, value: anterior);
        await cofre.write(key: id, value: numero);
      }
      if (antigos == null) {
        await prefs.remove(apelidos);
      } else {
        await prefs.setString(apelidos, antigos);
      }
      rethrow;
    }
  }
}
