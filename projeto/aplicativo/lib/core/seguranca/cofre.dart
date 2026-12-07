import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'contexto_nativo.dart' if (dart.library.js_interop) 'contexto_web.dart';

class Cofre {
  const Cofre([this._seguro = const FlutterSecureStorage()]);
  final FlutterSecureStorage _seguro;

  static bool get podePersistirSegredos => permiteCofre;
  static final _sessaoDaAba = <String, String>{};
  static String _antiga(String key) => 'cofre.$key';

  Future<String?> read({required String key}) async {
    if (!kIsWeb) return _seguro.read(key: key);
    if (!permiteCofre) return _sessaoDaAba[key];
    final atual = await _seguro.read(key: key);
    final prefs = await SharedPreferences.getInstance();
    final legado = prefs.getString(_antiga(key));
    if (legado == null) return atual;
    if (atual == null) await _seguro.write(key: key, value: legado);
    await prefs.remove(_antiga(key));
    return atual ?? legado;
  }

  Future<void> write({required String key, required String? value}) async {
    if (value == null) return delete(key: key);
    if (kIsWeb && !permiteCofre) {
      _sessaoDaAba[key] = value;
      return;
    }
    await _seguro.write(key: key, value: value);
    if (kIsWeb)
      await (await SharedPreferences.getInstance()).remove(_antiga(key));
  }

  Future<void> delete({required String key}) async {
    if (kIsWeb) {
      _sessaoDaAba.remove(key);
      await (await SharedPreferences.getInstance()).remove(_antiga(key));
    }
    if (permiteCofre) await _seguro.delete(key: key);
  }
}
