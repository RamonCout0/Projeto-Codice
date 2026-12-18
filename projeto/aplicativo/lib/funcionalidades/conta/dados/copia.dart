import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../diario/modelos/memoria.dart';

/// Pacote v1. A chave aleatória é entregue ao dono e não vai para a API.
class Copia {
  final List<Memoria> memorias;
  final Map<String, String> cidade;
  const Copia(this.memorias, this.cidade);
  static final _aes = AesGcm.with256bits();

  static String gerarChave() {
    final rng = Random.secure();
    return base64Url
        .encode(List.generate(32, (_) => rng.nextInt(256)))
        .replaceAll('=', '');
  }

  static SecretKey _chave(String codigo) {
    final bytes = base64Url.decode(base64Url.normalize(codigo.trim()));
    if (bytes.length != 32) throw const FormatException();
    return SecretKey(bytes);
  }

  static List<int> _vinculo(String usuario, int versao) =>
      utf8.encode(jsonEncode(['codice-v1', usuario, versao]));
  Future<String> cifrar(String codigo, String usuario, int versao) async {
    if (memorias.isEmpty) throw StateError('Diário vazio.');
    final dados = utf8.encode(
      jsonEncode({
        'formato': 1,
        'cidade': cidade,
        'diario': [
          for (final m in memorias)
            {...m.toJson(), 'quando': m.quando.toUtc().toIso8601String()},
        ],
      }),
    );
    final box = await _aes.encrypt(
      dados,
      secretKey: _chave(codigo),
      aad: _vinculo(usuario, versao),
    );
    final pacote = base64Encode(box.concatenation());
    if (pacote.length > 4100000)
      throw StateError('A cópia excede o limite de armazenamento.');
    return pacote;
  }

  static Future<Copia> abrir(
    String pacote,
    String codigo,
    String usuario,
    int versao,
  ) async {
    final box = SecretBox.fromConcatenation(
      base64Decode(pacote),
      nonceLength: 12,
      macLength: 16,
    );
    final bytes = await _aes.decrypt(
      box,
      secretKey: _chave(codigo),
      aad: _vinculo(usuario, versao),
    );
    final dados = jsonDecode(utf8.decode(bytes)) as Map;
    if (dados['formato'] != 1) throw const FormatException();
    final lista = <Memoria>[];
    for (final linha in dados['diario'] as List) {
      final m = Memoria.fromJson(linha);
      if (m == null) throw const FormatException();
      lista.add(Memoria(m.texto, m.etiquetas, m.quando.toLocal()));
    }
    if (lista.isEmpty) throw const FormatException();
    return Copia(lista, Map<String, String>.from(dados['cidade'] as Map));
  }
}
