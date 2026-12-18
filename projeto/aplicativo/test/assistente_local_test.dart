import 'package:flutter_test/flutter_test.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:codice_app/funcionalidades/diario/dominio/leitura_diario.dart';
import 'package:codice_app/funcionalidades/conversa/dados/assistente_local.dart';
import 'package:codice_app/funcionalidades/encontros/dados/navides.dart';

void main() {
  test('Agenda filtra pela etiqueta e a busca aceita maiúsculas', () {
    final m = [
      Memoria(
        'Consulta sexta',
        LeituraDiario().detectar('Consulta sexta'),
        DateTime(2026),
      ),
      Memoria('Prova segunda', {'prova'}, DateTime(2025)),
    ];
    expect(consultarDiario('/agenda', m), contains('sexta'));
    expect(consultarDiario('/agenda', m), isNot(contains('segunda')));
    expect(consultarDiario('/lembrar PROVA', m), contains('segunda'));
    expect(consultarDiario('oi', m), isNull);
  });
  test('Navidês é igual nos dois aparelhos', () {
    expect(saudacao('01', 'FE'), saudacao('FE', '01'));
  });
}
