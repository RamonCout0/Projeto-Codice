import 'dart:convert';

class Memoria {
  const Memoria(this.texto, this.etiquetas, this.quando, {this.id});

  bool get pessoal => etiquetas.any((e) => e.trim().toLowerCase() == 'pessoal');
  final int? id;
  final String texto;
  final Set<String> etiquetas;
  final DateTime quando;

  Memoria comId(int novoId) => Memoria(texto, etiquetas, quando, id: novoId);

  String get busca => [texto, ...etiquetas].join('\n').toLowerCase();

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'texto': texto,
    'etiquetas': jsonEncode(etiquetas.toList()),
    'criada_em': quando.millisecondsSinceEpoch,
    'busca': busca,
  };

  factory Memoria.fromMap(Map<String, Object?> linha) => Memoria(
    linha['texto'] as String,
    Set<String>.from(jsonDecode(linha['etiquetas'] as String) as List),
    DateTime.fromMillisecondsSinceEpoch(linha['criada_em'] as int),
    id: linha['id'] as int,
  );

  Map<String, Object> toJson() => {
    if (id != null) 'id': id!,
    'texto': texto,
    'etiquetas': etiquetas.toList(),
    'quando': quando.toIso8601String(),
  };

  static Memoria? fromJson(Object? dados) {
    if (dados case {
      'texto': String texto,
      'etiquetas': List tags,
      'quando': String data,
    }) {
      final quando = DateTime.tryParse(data);
      if (quando != null && tags.every((v) => v is String)) {
        return Memoria(
          texto,
          Set<String>.from(tags),
          quando,
          id: dados['id'] as int?,
        );
      }
    }
    return null;
  }
}

// A mesma lembrança pode ser guardada várias vezes sem acelerar a idade.
int contarAprendizados(Iterable<Memoria> registros) {
  final separador = RegExp(r'[^a-z0-9à-öø-ÿ]+');
  final distintos = registros
      .where((m) => m.pessoal)
      .map((m) => m.texto.toLowerCase().replaceAll(separador, ' ').trim())
      .where((s) => s.isNotEmpty)
      .toSet();
  return distintos.length;
}
