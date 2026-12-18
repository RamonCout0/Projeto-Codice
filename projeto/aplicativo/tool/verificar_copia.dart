import 'dart:convert';

import '../lib/funcionalidades/conta/dados/copia.dart';
import '../lib/funcionalidades/diario/modelos/memoria.dart';

Future<void> main() async {
  final chave = Copia.gerarChave();
  final m = Memoria('Meus amigos do basquete 🏀', {
    'pessoal',
    'hobby',
  }, DateTime.now());
  final copia = Copia(
    [m, m, Memoria('Lembrete local', {}, DateTime.now())],
    {'apelidos': '{}'},
  );
  final pacote = await copia.cifrar(chave, 'ana', 1);
  final volta = await Copia.abrir(pacote, chave, 'ana', 1);
  if (volta.memorias.length != 3 ||
      volta.memorias.first.texto != m.texto ||
      volta.memorias.first.quando != m.quando ||
      contarAprendizados(volta.memorias) != 1 ||
      volta.cidade['apelidos'] != '{}')
    throw StateError('Restauração divergente');
  if (await copia.cifrar(chave, 'ana', 1) == pacote)
    throw StateError('Nonce repetido');
  final modificado = base64Decode(pacote);
  modificado[20] ^= 1;
  for (final (p, c, u, v) in [
    (pacote, Copia.gerarChave(), 'ana', 1),
    (pacote, chave, 'outra', 1),
    (pacote, chave, 'ana', 2),
    (base64Encode(modificado), chave, 'ana', 1),
  ]) {
    try {
      await Copia.abrir(p, c, u, v);
    } catch (_) {
      continue;
    }
    throw StateError('Pacote inválido aceito');
  }
  print(
    'Restauração, aleatoriedade, chave, titular, versão e adulteração verificados.',
  );
}
