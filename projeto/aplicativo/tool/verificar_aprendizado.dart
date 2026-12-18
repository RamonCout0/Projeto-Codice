// Execute com dart tool/verificar_aprendizado.dart. Sem rede, plugins ou credenciais.
import '../lib/funcionalidades/conversa/dados/assistente_local.dart';
import '../lib/funcionalidades/conversa/dados/aprendizado.dart';
import '../lib/funcionalidades/diario/modelos/memoria.dart';
import '../lib/funcionalidades/diario/dominio/leitura_diario.dart';
import '../lib/funcionalidades/encontros/dados/navides.dart';
import '../lib/funcionalidades/navicity/modelos/ponto.dart';

void main() {
  int total = 0;
  void verificar(bool ok, String caso) {
    if (!ok) throw StateError(caso);
    total++;
  }

  final dia = DateTime(2026, 12, 18);
  final local = Memoria('Meu segredo sobre basquete', {'hobby'}, dia);
  final jogo = Memoria('Eu jogo basquete no sábado', {'pessoal', 'hobby'}, dia);
  final repetida = Memoria('Eu jogo BASQUETE no sábado!', {'Pessoal'}, dia);
  final agenda = Memoria(
    'Consulta na sexta',
    LeituraDiario().detectar('Consulta na sexta'),
    dia,
  );
  final lista = [local, jogo, repetida, agenda];
  verificar(contarAprendizados([local, agenda]) == 0, 'notas locais');
  verificar(contarAprendizados(lista) == 1, 'normalização');
  verificar(
    contarAprendizados([Memoria.fromMap(jogo.comId(1).toMap())]) == 1,
    'persistência',
  );
  verificar(
    contarAprendizados([Memoria.fromMap(local.comId(2).toMap())]) == 0,
    'nota reaberta',
  );
  verificar(
    selecionarLembrancas('basquete', lista).every((m) => m.pessoal),
    'consentimento',
  );
  verificar(selecionarLembrancas('basquete', [local]).isEmpty, 'isolamento');
  final muitos = [
    for (int i = 0; i < 50; i++)
      Memoria('Aprendi algo diferente $i', {
        'pessoal',
        'valores',
      }, dia.add(Duration(days: i))),
    jogo,
  ];
  verificar(
    selecionarLembrancas('basquete', muitos).length == 6,
    'teto de contexto',
  );
  verificar(
    selecionarLembrancas('basquete', muitos).first == jogo,
    'relevância acima da data',
  );
  verificar(contarAprendizados(muitos) == 51, 'limite da vida adulta');
  verificar(consultarDiario('/agenda', lista)!.contains('sexta'), 'agenda');
  verificar(
    !consultarDiario('/aprendi', lista)!.contains('segredo'),
    'revisão',
  );
  verificar(
    consultarDiario('/lembrar BASQUETE', lista)!.contains('segredo'),
    'consulta local',
  );
  verificar(consultarDiario('/pergunta', [])!.isNotEmpty, 'início vazio');
  verificar(curiosidade(lista, dia) == curiosidade(lista, dia), 'estabilidade');
  verificar(consultarDiario('Olá', lista) == null, 'conversa livre');
  verificar(saudacao('01', 'FE') == saudacao('FE', '01'), 'simetria');
  const p = Ponto(-5.8, -35.2);
  verificar(p.perto(const Ponto(-5.80089, -35.2)), 'GPS até 100 m');
  verificar(!p.perto(const Ponto(-5.80091, -35.2)), 'GPS além de 100 m');
  print('$total verificações aprovadas.');
}
