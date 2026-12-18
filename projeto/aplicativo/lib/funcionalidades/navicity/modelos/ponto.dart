import 'dart:math';

class Ponto {
  final double lat, lon;
  const Ponto(this.lat, this.lon);
  List<double> toJson() => [lat, lon];
  factory Ponto.ler(List p) =>
      Ponto((p.first as num).toDouble(), (p.last as num).toDouble());

  double metros(Ponto outro) {
    const rad = pi / 180;
    final a =
        pow(sin((lat - outro.lat) * rad / 2), 2) +
        cos(lat * rad) *
            cos(outro.lat * rad) *
            pow(sin((lon - outro.lon) * rad / 2), 2);
    return 12742000 * asin(sqrt(a.clamp(0, 1)));
  }

  bool perto(Ponto outro) => metros(outro) <= 100;
}
