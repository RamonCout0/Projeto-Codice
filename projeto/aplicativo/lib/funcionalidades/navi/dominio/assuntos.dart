String normalizar(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll(RegExp('[í]'), 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll(RegExp('[úü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ')
    .trim();

const _assuntos = {
  'música':
      'musica musicas piano violao guitarra cantar canto bateria violino coral',
  'esporte':
      'esporte esportes basquete futebol volei natacao corrida treino academia',
  'leitura': 'leitura ler livros livro biblioteca romance poesia',
  'tecnologia':
      'tecnologia programacao programar flutter codigo robotica computador',
  'arte': 'arte teatro cinema atuar desenho desenhar pintura fotografia',
  'estudos': 'estudos estudar faculdade escola prova curso aula',
  'culinária': 'culinaria cozinhar cozinha receita receitas',
  'natureza': 'natureza plantas jardim trilha praia arvores',
  'valores':
      'valores respeito honestidade empatia generosidade amizade solidariedade',
};
final _indice = {
  for (final item in _assuntos.entries)
    for (final termo in item.value.split(' ')) termo: item.key,
};
Set<String> assuntos(String texto) =>
    normalizar(texto)
        .split(' ')
        .map((p) => _indice[p])
        .whereType<String>()
        .toSet();
