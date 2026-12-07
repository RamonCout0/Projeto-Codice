import 'dart:convert';

import '../dados/ajustes_legados_web.dart'
    if (dart.library.io) '../dados/ajustes_legados_io.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Aparência do app: segue o aparelho, ou fixa o tema claro ou o noturno.
enum ModoTema { sistema, claro, escuro }

/// Preferências locais de aparência e conversa.
class Ajustes extends ChangeNotifier {
  /// Endereço do Ollama no PC. Dá para fixar na hora de rodar:
  /// flutter run --dart-define=OLLAMA_URL=http://192.168.0.10:11434
  /// Sem isso: na web o Ollama está no próprio PC (localhost); no Android,
  /// 10.0.2.2 é o PC visto de dentro do emulador.
  static const _enderecoFixo = String.fromEnvironment('OLLAMA_URL');
  static final enderecoPadrao = _enderecoFixo.isNotEmpty
      ? _enderecoFixo
      : kIsWeb
      ? 'http://localhost:11434'
      : 'http://10.0.2.2:11434';
  static const modeloPadrao = 'gemma3:1b';

  String enderecoOllama = enderecoPadrao;
  String modelo = modeloPadrao;

  /// O noturno é a cara do app, então é o padrão.
  ModoTema modoTema = ModoTema.escuro;

  static const _chave = 'codice.ajustes';
  Future<void>? _inicio;
  Future<void> _gravacao = Future.value();

  Future<void> carregar() => _inicio ??= _carregar();

  Future<void> _carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final atual = prefs.getString(_chave);
      final texto = atual ?? await lerAjustesAntigos();
      if (texto == null) return;
      final j = jsonDecode(texto) as Map<String, dynamic>;
      enderecoOllama = j['enderecoOllama'] as String? ?? enderecoOllama;
      modelo = j['modelo'] as String? ?? modelo;
      modoTema =
          ModoTema.values.where((m) => m.name == j['modoTema']).firstOrNull ??
          modoTema;
      if (atual == null) await prefs.setString(_chave, texto);
      notifyListeners();
    } catch (_) {
      // Uma instalação antiga pode ainda não ter um arquivo de preferências.
    }
  }

  Future<void> alterar(VoidCallback mudanca) async {
    await carregar();
    mudanca();
    notifyListeners();
    final texto = jsonEncode({
      'enderecoOllama': enderecoOllama,
      'modelo': modelo,
      'modoTema': modoTema.name,
    });
    final escrita = _gravacao.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(_chave, texto))
        throw StateError('Não consegui salvar os ajustes.');
    });
    _gravacao = escrita.then<void>((_) {}, onError: (Object _) {});
    return escrita;
  }
}
