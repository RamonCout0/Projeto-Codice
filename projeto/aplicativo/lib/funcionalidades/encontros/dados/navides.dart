// O mesmo par ouve o mesmo sinal, sem guardar os códigos temporários.
({String texto, List<int> pausas}) saudacao(String a, String b) {
  final soma = [...a.codeUnits, ...b.codeUnits].fold<int>(0, (s, c) => s + c);
  return switch (soma % 3) {
    0 => (texto: 'Oi! Que bom encontrar você.', pausas: const [0, 160]),
    1 => (texto: 'Vamos explorar a cidade?', pausas: const [0, 320, 120]),
    _ => (texto: 'Até o próximo encontro!', pausas: const [0, 120, 320]),
  };
}
