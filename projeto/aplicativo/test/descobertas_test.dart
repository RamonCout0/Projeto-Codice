import 'package:codice_app/funcionalidades/navicity/modelos/ponto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Descoberta usa o raio em metros e preserva coordenadas', () {
    const origem = Ponto(-5.8, -35.2);
    expect(origem.metros(Ponto.ler(origem.toJson())), 0);
    expect(origem.perto(const Ponto(-5.80089, -35.2)), isTrue);
    expect(origem.perto(const Ponto(-5.80091, -35.2)), isFalse);
    expect(origem.metros(const Ponto(-5.8, -35.201)), closeTo(110.6, 0.1));
  });
}
