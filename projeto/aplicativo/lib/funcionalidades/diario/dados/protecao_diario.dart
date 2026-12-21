import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../../../core/seguranca/cofre.dart';
import '../modelos/memoria.dart';

/// O cofre guarda a chave, o banco guarda somente o verificador e os pacotes.
class ProtecaoDiario {
  static final _aes = AesGcm.with256bits();
  final SecretKey _chave;
  final String _espaco;
  ProtecaoDiario._(this._chave, this._espaco);

  static Future<ProtecaoDiario> abrir(
    String? conta, {
    required bool novo,
  }) async {
    if (!Cofre.podePersistirSegredos)
      throw StateError('O Diário precisa de um contexto seguro.');
    const cofre = Cofre();
    final id = base64Url.encode(
      (await Sha256().hash(utf8.encode(jsonEncode(['diario', conta])))).bytes,
    );
    final nome = 'diario.v1.$id';
    var valor = await cofre.read(key: nome);
    if (valor == null && novo) {
      final criada = base64Encode(
        await (await _aes.newSecretKey()).extractBytes(),
      );
      await cofre.write(key: nome, value: criada);
      valor = await cofre.read(key: nome);
      if (valor != criada)
        throw StateError('Não foi possível confirmar a chave.');
    }
    if (valor == null) throw StateError('Chave local indisponível.');
    return ProtecaoDiario._(SecretKey(base64Decode(valor)), id);
  }

  Future<String> selar(String conteudo, String tipo) async {
    final caixa = await _aes.encrypt(
      utf8.encode(conteudo),
      secretKey: _chave,
      aad: utf8.encode('$_espaco/$tipo'),
    );
    return base64Encode(caixa.concatenation());
  }

  Future<String> ler(String pacote, String tipo) async {
    final caixa = SecretBox.fromConcatenation(
      base64Decode(pacote),
      nonceLength: 12,
      macLength: 16,
    );
    return utf8.decode(
      await _aes.decrypt(
        caixa,
        secretKey: _chave,
        aad: utf8.encode('$_espaco/$tipo'),
      ),
    );
  }

  Future<Map<String, Object>> gravar(Memoria m) async => {
    'texto': await selar(jsonEncode(m.toMap()..remove('id')), 'registro'),
    'etiquetas': '',
    'busca': '',
    'criada_em': 0,
  };
  Future<Memoria> abrirRegistro(Map<String, Object?> linha) async {
    final dados = jsonDecode(
      await ler(linha['texto'] as String, 'registro'),
    ) as Map<String, dynamic>;
    return Memoria.fromMap({...dados, 'id': linha['id']});
  }
}
