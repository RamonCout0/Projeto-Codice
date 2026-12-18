import 'acoes_conversa.dart';
import '../dados/assistente_local.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:codice_app/funcionalidades/conta/estado/sessao.dart';
import 'package:provider/provider.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:codice_app/funcionalidades/navicity/estado/cidade_navi.dart';
import 'package:codice_app/funcionalidades/configuracoes/estado/ajustes.dart';
import 'package:codice_app/funcionalidades/navi/modelos/humor.dart';
import 'package:codice_app/funcionalidades/conversa/modelos/mensagem.dart';
import 'package:codice_app/funcionalidades/conversa/dados/conversa_gemma.dart';
import 'package:codice_app/core/temas/cores.dart';
import 'package:codice_app/core/temas/estilos.dart';
import 'package:codice_app/funcionalidades/conversa/apresentacao/partes_conversa.dart';
import 'package:codice_app/funcionalidades/navi/apresentacao/avatar_navi.dart';
import 'package:codice_app/core/widgets/basicos.dart';
import 'package:codice_app/core/widgets/cabecalhos.dart';
import 'package:codice_app/core/widgets/icones.dart';

class ConversaTela extends StatefulWidget {
  const ConversaTela({super.key});

  @override
  State<ConversaTela> createState() => _ConversaTelaState();
}

class _ConversaTelaState extends State<ConversaTela> {
  final _mensagens = [
    Mensagem.daNavi(
      'oi! me conta alguma coisa. eu aprendo com você. digite /ajuda para consultar o diário.',
    ),
  ];
  final _campo = TextEditingController();
  final _rolagem = ScrollController();
  bool _respondendo = false;
  bool _falando = false;
  Humor _humor = Humor.esperando;

  // O Gemma escreve mais rápido do que alguém fala. O texto que chega vai
  // para uma fila e aparece em ritmo de fala, para a boca acompanhar.
  static const _porLetra = Duration(milliseconds: 40); // ~25 letras/s
  static final _emoji = RegExp(
    r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}] ?',
    unicode: true,
  );
  String _fila = '';
  int _pausa = 0;
  Timer? _relogio;

  ConversaGemma _gemma() {
    final ajustes = context.read<Ajustes>();
    return ConversaGemma(
      endereco: ajustes.enderecoOllama,
      modelo: ajustes.modelo,
    );
  }

  /// Personalidade (elemento, traços, gostos), a vida do NAVI no app e o
  /// que o diário ensinou.
  String _instrucoes() {
    final estado = context.read<EstadoCodice>();
    return ConversaGemma.instrucoes(
      context.read<Sessao>().perfil,
      estado.memorias,
      idade: estado.idade,
      lugares: context.read<CidadeNavi>().lugares,
      encontros: context.read<CidadeNavi>().encontros,
    );
  }

  @override
  void dispose() {
    _relogio?.cancel();
    _campo.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  /// Mostra a fila letra a letra em [resposta]. Termina quando a fila
  /// esvazia e [acabou] retorna true.
  Future<void> _falarAos(Mensagem resposta, bool Function() acabou) {
    final pronto = Completer<void>();
    _relogio?.cancel();
    _relogio = Timer.periodic(_porLetra, (relogio) {
      if (!mounted) {
        relogio.cancel();
        if (!pronto.isCompleted) pronto.complete();
        return;
      }
      if (_pausa > 0) {
        _pausa--;
        return;
      }
      if (_fila.isEmpty) {
        if (acabou()) {
          relogio.cancel();
          if (!pronto.isCompleted) pronto.complete();
        }
        return;
      }
      // Uma letra (duas unidades quando for um par substituto).
      final tamanho =
          _fila.length > 1 && (_fila.codeUnitAt(0) & 0xFC00) == 0xD800 ? 2 : 1;
      final letra = _fila.substring(0, tamanho);
      _fila = _fila.substring(tamanho);
      // Respira um pouco na pontuação, como quem fala.
      _pausa = switch (letra) {
        '.' || '!' || '?' => 7,
        ',' || ';' || ':' => 3,
        _ => 0,
      };
      setState(() {
        resposta.texto += letra;
        _falando = true;
        _humor = Humor.esperando;
      });
      _rolarParaOFim();
    });
    return pronto.future;
  }

  void _rolarParaOFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rolagem.hasClients) {
        _rolagem.animateTo(
          _rolagem.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviar() async {
    final texto = _campo.text.trim();
    if (texto.isEmpty || _respondendo) return;
    _campo.clear();
    _falando = false;

    final local = consultarDiario(texto, context.read<EstadoCodice>().memorias);
    if (local != null) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Consulta local'),
          content: SingleChildScrollView(child: SelectableText(local)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
      return;
    }
    final gemma = _gemma();
    final instrucoes = _instrucoes();
    final historico = [..._mensagens, Mensagem.daPessoa(texto)];
    final resposta = Mensagem.daNavi('');

    setState(() {
      _mensagens
        ..add(historico.last)
        ..add(resposta);
      _respondendo = true;
      _humor = Humor.pensando;
    });
    _rolarParaOFim();

    _fila = '';
    var recebeuTudo = false;
    final falando = _falarAos(resposta, () => recebeuTudo);
    try {
      await for (final pedaco in gemma.responder(instrucoes, historico)) {
        if (!mounted) return;
        // O gemma3:1b às vezes ignora o "sem emojis" do prompt.
        final limpo = pedaco.replaceAll(_emoji, '');
        // O começo da resposta costuma vir com espaços ou quebra de linha.
        _fila += resposta.texto.isEmpty && _fila.isEmpty
            ? limpo.trimLeft()
            : limpo;
      }
      recebeuTudo = true;
      await falando;
      resposta.texto = resposta.texto.trim();
      _humor = resposta.texto.endsWith('?') ? Humor.curiosa : Humor.feliz;
    } on ErroGemma catch (erro) {
      _relogio?.cancel();
      _fila = '';
      _mensagens.remove(resposta);
      _humor = Humor.confusa;
      if (mounted) avisar(context, '$erro', icone: Ic.wifiOff);
    }
    if (mounted) {
      setState(() {
        _respondendo = false;
        _falando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final modelo = context.watch<Ajustes>().modelo;
    final cor = context.watch<Sessao>().perfil.elemento.cor;
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: CabecalhoAba('Conversa com o NAVI'),
        ),
        // A NAVI em 3D, mexendo a boca enquanto a resposta chega.
        SizedBox(
          height: MediaQuery.viewInsetsOf(context).bottom > 0
              ? 0
              : MediaQuery.sizeOf(context).height < 620
              ? 100
              : 170,
          child: Stack(
            children: [
              // Brilho na cor do elemento, atrás dela.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.2),
                      radius: 0.7,
                      colors: [cor.withValues(alpha: 0.16), Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: AvatarNavi(
                  enquadramento: Enquadramento.busto,
                  humor: _humor,
                  falando: _falando,
                ),
              ),
              // O busto some aos poucos em vez de terminar num corte reto.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 46,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Cores.fundo.withValues(alpha: 0), Cores.fundo],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 4,
                child: Pilula(
                  modelo,
                  icone: Ic.chip,
                  cor: Cores.verde,
                  fundo: Cores.verdeFundo,
                  borda: null,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: _rolagem,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            itemCount: _mensagens.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final m = _mensagens[i];
              if (!m.daNavi) return BalaoUsuario(m.texto);
              return BalaoNavi(m.texto.isEmpty ? '...' : m.texto);
            },
          ),
        ),
        if (_respondendo && _mensagens.last.texto.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '${context.watch<Sessao>().perfil.nome} está pensando...',
              style: Estilos.legenda,
            ),
          ),
        if (!_respondendo)
          AcoesConversa(_campo, _mensagens.lastWhere((m) => m.daNavi).texto, (
            v,
          ) {
            if (mounted) setState(() => _falando = v);
          }),
        CampoMensagem(
          controle: _campo,
          habilitado: !_respondendo,
          aoEnviar: _enviar,
        ),
      ],
    );
  }
}
