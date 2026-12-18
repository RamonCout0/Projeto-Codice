// Usa uma API local temporária e registros fictícios. Não toca nas contas reais.
import 'dart:convert';
import 'dart:io';

import '../lib/funcionalidades/conta/dados/copia.dart';
import '../lib/funcionalidades/diario/modelos/memoria.dart';

Future<void> main() async {
  final pasta = await Directory.systemTemp.createTemp('codice-teste-');
  final cliente = HttpClient();
  Process? servidor;
  try {
    final processo = await Process.start(
      'node',
      ['../servicos/contas/servidor.mjs'],
      environment: {
        'PATH': Platform.environment['PATH'] ?? '',
        'CODICE_DADOS': pasta.path,
        'PORT': '0',
        'CODICE_HOST': '127.0.0.1',
      },
      includeParentEnvironment: false,
    );
    servidor = processo;
    final linha = await processo.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 10));
    final porta = int.parse(linha.split(':').last);
    Future<Map> chamar(
      String metodo,
      String rota, {
      String? token,
      Map? dados,
    }) async {
      final req = await cliente.openUrl(
        metodo,
        Uri.parse('http://127.0.0.1:$porta$rota'),
      );
      if (token != null) req.headers.set('Authorization', 'Bearer $token');
      if (dados != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(dados));
      }
      final resposta = await req.close();
      final corpo =
          jsonDecode(await resposta.transform(utf8.decoder).join()) as Map;
      if (resposta.statusCode >= 300)
        throw StateError('Falha em $rota: ${resposta.statusCode}');
      return corpo;
    }

    const credenciais = {'usuario': 'demo', 'senha': 'apenas-teste-local'};
    final antigo = await chamar('POST', '/auth/registro', dados: credenciais);
    final registros = List.generate(
      50,
      (i) => Memoria('Aprendizado pessoal número $i', {
        'pessoal',
      }, DateTime.utc(2026, 1, 1, i)),
    );
    final chave = Copia.gerarChave();
    final pacote = await Copia(registros, {}).cifrar(chave, 'demo', 1);
    await chamar(
      'PUT',
      '/continuidade',
      token: antigo['access_token'],
      dados: {'pacote': pacote, 'versao': 0},
    );
    final novo = await chamar('POST', '/auth/login', dados: credenciais);
    final dados = await chamar(
      'GET',
      '/continuidade',
      token: novo['access_token'],
    );
    final copia = await Copia.abrir(
      dados['pacote'],
      chave,
      'demo',
      dados['versao'],
    );
    if (contarAprendizados(copia.memorias) != 50 ||
        copia.memorias.last.texto != registros.last.texto)
      throw StateError('Histórico divergente');
    print('Cadastro → cópia → novo login → recuperação de 50 ensinamentos: OK');
  } finally {
    cliente.close(force: true);
    servidor?.kill();
    await servidor?.exitCode;
    await pasta.delete(recursive: true);
  }
}
