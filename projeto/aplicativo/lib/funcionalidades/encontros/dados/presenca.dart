import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Presenca {
  static bool get disponivel =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static const _canal = MethodChannel('codice/presenca');
  static const _eventos = EventChannel('codice/presenca/eventos');

  Future<bool> pedirPermissao() async =>
      await _canal.invokeMethod<bool>('pedirPermissao') ?? false;
  Stream<Map> observar() => _eventos.receiveBroadcastStream().cast<Map>();
}
