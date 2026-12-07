import 'dart:convert';

class Memoria {
  const Memoria(this.texto, this.etiquetas, this.quando, {this.id});

  final int? id;
  final String texto;
  final Set<String> etiquetas;
  final DateTime quando;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'texto': texto,
    'etiquetas': jsonEncode(etiquetas.toList()),
    'criada_em': quando.millisecondsSinceEpoch,
  };

  factory Memoria.fromMap(Map<String, Object?> dados) => Memoria(
    dados['texto'] as String,
    Set<String>.from(jsonDecode(dados['etiquetas'] as String) as List),
    DateTime.fromMillisecondsSinceEpoch(dados['criada_em'] as int),
    id: dados['id'] as int,
  );
}
