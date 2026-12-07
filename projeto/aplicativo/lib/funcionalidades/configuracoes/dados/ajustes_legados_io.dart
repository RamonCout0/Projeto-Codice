import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String?> lerAjustesAntigos() async {
  final pasta = await getApplicationDocumentsDirectory();
  final arquivo = File('${pasta.path}/ajustes.json');
  return await arquivo.exists() ? await arquivo.readAsString() : null;
}
