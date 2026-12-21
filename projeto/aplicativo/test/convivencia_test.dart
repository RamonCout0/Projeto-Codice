import 'package:codice_app/funcionalidades/navi/dominio/convivencia.dart';
import 'package:codice_app/funcionalidades/navi/modelos/perfil_navi.dart';
import 'package:codice_app/funcionalidades/conversa/dados/aprendizado.dart';
import 'package:codice_app/funcionalidades/conversa/dados/conversa_gemma.dart';
import 'package:codice_app/funcionalidades/diario/modelos/memoria.dart';
import 'package:codice_app/funcionalidades/navicity/dados/api_navicity.dart';
import 'package:flutter_test/flutter_test.dart';

Memoria registro(String texto, int dia, {bool pessoal = true}) =>
    Memoria(texto, {if (pessoal) 'pessoal'}, DateTime(2026, 1, dia));
FatoDaCidade evento(
  int seq, {
  int delta = 1,
  String tipo = 'conversou',
  String? lado,
}) => FatoDaCidade(
  seq: seq,
  quandoSegundos: 86400 + 60 * seq,
  tipo: tipo,
  area: 'Biblioteca',
  outro: 'Luna',
  importancia: 'normal',
  delta: delta,
  lado: lado,
);

void main() {
  test('Neste dia respeita data, origem, remoção e ano anterior', () {
    final antiga = registro('Aquela tarde em família foi incrível', 3);
    final privada = registro(
      'Nota privada sem autorização de uso',
      3,
      pessoal: false,
    );
    final v = Vinculo([antiga, privada]);
    expect(v.nesteDia(DateTime(2027, 1, 3)), antiga);
    expect(v.nesteDia(DateTime(2026, 1, 3)), isNull);
    expect(v.nesteDia(DateTime(2027, 1, 4)), isNull);
    expect(Vinculo([privada]).nesteDia(DateTime(2027, 1, 3)), isNull);
  });
  test('Limites das cinco etapas', () {
    expect(
      [for (int i = 8; i <= 18; i++) Etapa.aos(i)],
      [
        ...List.filled(3, Etapa.descoberta),
        ...List.filled(3, Etapa.exploracao),
        ...List.filled(2, Etapa.amizade),
        ...List.filled(2, Etapa.escolhas),
        Etapa.autonomia,
      ],
    );
  });
  test('Relaciona instrumentos à música sem revelar anotações comuns', () {
    final a = registro('Eu toco violão aos sábados', 1);
    final b = registro('Minha música secreta fica aqui', 3, pessoal: false);
    final c = registro('Eu toco piano às sextas', 2);
    expect(selecionarLembrancas('Música', [a, b, c]), [c, a]);
    final v = Vinculo([a, b, c, a]);
    expect(v.dias.length, 2);
    expect(v.recorrentes, ['música']);
    expect(v.fontes['música'], [c, a]);
    expect(Vinculo([a]).recorrentes, isEmpty);
    expect(
      ConversaGemma.instrucoes(PerfilNavi.padrao, [b]),
      isNot(contains('secreta')),
    );
  });
  test(
    'Mudança explícita sugere revisão só com as duas fontes autorizadas',
    () {
      final a = registro('Eu gosto de tocar violão', 1);
      final b = registro('Eu não gosto mais de tocar violão', 2);
      expect(Vinculo([b, a]).revisar, contains('tocar violao'));
      expect(
        ConversaGemma.instrucoes(PerfilNavi.padrao, [a, b]),
        contains('Pergunte qual vale hoje'),
      );
      expect(
        ConversaGemma.instrucoes(PerfilNavi.padrao, [a]),
        isNot(contains('Pergunte qual vale hoje')),
      );
    },
  );
  test(
    'Relatos únicos, cronologia, preferência, reação e relógio simulado',
    () {
      final d = DiarioNavi([
        evento(1),
        evento(1),
        evento(3, delta: -1),
        evento(2),
        evento(4, tipo: 'desconhecido'),
      ]);
      expect(d.paginas.length, 3);
      expect(d.paginas.first.horario, 'Dia 2 · 00:03');
      expect(d.humor(Vinculo([])), Sentimento.reflexao);
      expect(d.boasConversas, 2);
      expect(d.lugarFavorito, 'Biblioteca');
      expect(DiarioNavi([evento(1), evento(1)]).lugarFavorito, isNull);
      for (final idade in [13, 14]) {
        final prompt = ConversaGemma.instrucoes(
          PerfilNavi.padrao,
          [],
          idade: idade,
          diario: d,
        );
        expect(
          prompt,
          idade == 14 ? contains('Biblioteca') : isNot(contains('Biblioteca')),
        );
      }
    },
  );
  test('Preserva a direção da recusa', () {
    expect(
      PaginaNavi.de(evento(1, tipo: 'recusou', lado: 'alvo'))!.texto,
      startsWith('Preferi'),
    );
    expect(
      PaginaNavi.de(evento(2, tipo: 'recusou', lado: 'origem'))!.texto,
      startsWith('Luna'),
    );
  });
}
