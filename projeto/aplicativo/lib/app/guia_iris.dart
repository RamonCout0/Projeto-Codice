import 'package:material_ui/material_ui.dart';

import '../core/temas/cores.dart';
import '../funcionalidades/navi/apresentacao/foto_navi.dart';
import '../funcionalidades/navi/modelos/humor.dart';
import '../funcionalidades/navi/modelos/perfil_navi.dart';

void abrirGuia(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute(builder: (_) => const GuiaIris()));

class GuiaIris extends StatefulWidget {
  const GuiaIris({super.key});
  @override
  State<GuiaIris> createState() => _GuiaState();
}

class _GuiaState extends State<GuiaIris> {
  int indice = 0;
  static const passos = [
    (
      'PRIMEIROS PASSOS',
      'Oi, eu sou a Iris!',
      'Vou acompanhar vocês desde os 8 anos. Para começar sem uma conta, abra “já tenho um códice” e escolha “entrar sem conta”. No menu, escolha a personalidade da sua NAVI.',
      'Quem você gostaria de ter ao seu lado?',
      Humor.feliz,
    ),
    (
      '8 ANOS  •  DIÁRIO',
      'O que você quer ensinar?',
      'Escreva cinco palavras ou mais. Marque “Ensinar à NAVI” ao salvar algo pessoal. A cada cinco textos pessoais distintos, ela cresce um ano. As outras notas continuam disponíveis só no Diário e nas consultas locais.',
      'Experimente escrever “Eu jogo basquete aos sábados com amigos”.',
      Humor.lendo,
    ),
    (
      'CONVERSA  •  PRIVACIDADE',
      'Você escolhe o que compartilhar',
      'Use /lembrar basquete ou /agenda sem rede. Na conversa livre, o Ollama recebe mensagens, perfil, contexto da cidade e lembranças pessoais. Confira o endereço em Configurações.',
      'No Android, dite um rascunho e revise antes de enviar. O marcador salva no Diário e o alto-falante lê a última resposta.',
      Humor.curiosa,
    ),
    (
      '14 ANOS  •  NAVICITY',
      'Hora de conhecer a cidade',
      'Com 30 aprendizados pessoais, Cidade e Encontros abrem. A cidade precisa do servidor. Veja os relatos e conheça quem cruzou o caminho da sua NAVI.',
      'No Android, compare os códigos antes de confirmar um encontro. O GPS só é consultado quando você pede.',
      Humor.feliz,
    ),
    (
      '18 ANOS  •  VIDA ADULTA',
      'Ainda temos muito para viver',
      'Aos 50 aprendizados, a idade chega ao limite. Continue registrando histórias. Se apagar ou desmarcar aprendizados, a idade pode diminuir e as abas voltam a acompanhar a fase.',
      'O menu sempre tem uma cópia deste guia. Até a próxima!',
      Humor.feliz,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final p = passos[indice];
    final ultimo = indice == passos.length - 1;
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(title: const Text('Guia da Iris')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              child: Row(
                children: [
                  for (int i = 0; i < passos.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i <= indice ? Cores.ciano : Cores.trilho,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(indice),
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 510),
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 350),
                      tween: Tween(begin: 0, end: 1),
                      builder: (_, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - v)),
                          child: child,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: FotoNavi(
                              cor: Elemento.cyber.cor,
                              gm: true,
                              tamanho: 136,
                              redonda: true,
                              humor: p.$5,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            p.$1,
                            style: TextStyle(
                              color: Cores.ciano,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            p.$2,
                            style: TextStyle(
                              color: Cores.texto,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            p.$3,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: Cores.textoSuave,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Cores.roxoFundo,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              p.$4,
                              style: TextStyle(
                                color: Cores.roxoClaro,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 14,
                children: [
                  TextButton(
                    onPressed: indice == 0
                        ? null
                        : () => setState(() => indice--),
                    child: const Text('Voltar'),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (ultimo) {
                        Navigator.pop(context);
                      } else {
                        setState(() => indice++);
                      }
                    },
                    child: Text(
                      ultimo ? 'Concluir' : 'Avançar  ${indice + 1}/5',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
