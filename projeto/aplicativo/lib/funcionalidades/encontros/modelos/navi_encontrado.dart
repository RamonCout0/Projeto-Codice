import 'package:material_ui/material_ui.dart';

/// Um NAVI que o do usuário conheceu na cidade. Tudo aqui vem dos fatos
/// que a NAVICity entrega; nada é escrito à mão.
@immutable
class NaviEncontrado {
  /// Nome que a cidade dá a ele (derivado do id, sem revelar o dono).
  final String nome;

  /// Game master da cidade (como a Iris).
  final bool gm;

  /// 0 a 100, do ponto de vista do NAVI do usuário.
  final int afinidade;

  /// Quantas vezes eles se conheceram ou conversaram.
  final int encontros;

  /// hostil, indiferente ou amistoso.
  final String tom;

  /// "há 12 min", calculado no momento de montar a lista.
  final String quando;
  final String ultimaArea;

  /// O que aconteceu da última vez, em uma frase.
  final String relato;
  final Color cor;

  /// Apelido que o usuário deu; guardado no aparelho.
  final String? apelido;

  const NaviEncontrado({
    required this.nome,
    required this.gm,
    required this.afinidade,
    required this.encontros,
    required this.tom,
    required this.quando,
    required this.ultimaArea,
    required this.relato,
    required this.cor,
    this.apelido,
  });

  String get vinculo {
    if (encontros == 0) return 'Desconhecidos';
    if (afinidade < 45 || encontros < 2) return 'Conhecidos';
    if (afinidade < 65 || encontros < 4) return 'Próximos';
    if (afinidade < 85 || encontros < 8) return 'Amigos';
    return 'Melhores amigos';
  }

  String get impressao => switch (tom) {
    "amistoso" => "Gostei da companhia!",
    "hostil" => "Prefiro manter distância.",
    _ => "Ainda estou conhecendo.",
  };

  String get comoChamar => apelido ?? nome;
}
