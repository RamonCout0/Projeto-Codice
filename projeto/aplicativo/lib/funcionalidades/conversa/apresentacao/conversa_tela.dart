import '../../navi/dominio/convivencia.dart';
import '../dados/aprendizado.dart';
import '../../diario/modelos/memoria.dart';
import 'acoes_conversa.dart';
import '../dados/central.dart';
import 'central_tela.dart';
import 'sessao_voz.dart';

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
  String? _destino;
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
  String _instrucoes(List<Memoria> permitidas) {
    final estado = context.read<EstadoCodice>();
    return ConversaGemma.instrucoes(
      context.read<Sessao>().perfil,
      permitidas,
      idade: estado.idade,
      diario: context.read<CidadeNavi>().diario,
      lugares: estado.cidadeLiberada
          ? context.read<CidadeNavi>().lugares
          : const [],
      encontros: estado.cidadeLiberada
          ? context.read<CidadeNavi>().encontros
          : const [],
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

  Future<void> _voz() async {
    if (_campo.text.trim().isNotEmpty) {
      avisar(context, 'Termine ou apague o rascunho antes de iniciar a voz.');
      return;
    }
    final pedido = await Navigator.of(context, rootNavigator: true)
        .push<String>(
          MaterialPageRoute(
            builder: (_) => SessaoVoz(
              idade: context.read<EstadoCodice>().idade,
              processar: (texto) => _processar(texto, voz: true),
            ),
          ),
        );
    if (!mounted || pedido == null) return;
    _campo.text = pedido;
    await _enviar();
  }

  Future<void> _enviar() async {
    final texto = _campo.text.trim();
    if (_respondendo || texto.isEmpty) return;
    final pedido = interpretar(texto, DateTime.now());
    if (pedido != null) {
      FocusScope.of(context).unfocus();
      final aviso = await confirmarPedido(context, pedido, _campo);
      if (mounted && aviso != null) avisar(context, aviso);
      return;
    }
    await _processar(texto);
  }

  Future<String?> _processar(String texto, {bool voz = false}) async {
    if (texto.isEmpty || _respondendo) return null;
    _falando = false;

    final diario = context.read<EstadoCodice>();
    final local = responderLocal(
      texto,
      diario.memorias,
      diario.cidadeLiberada
          ? context.read<CidadeNavi>().diario.paginas.firstOrNull
          : null,
      DateTime.now(),
    );
    if (local != null) {
      if (voz) return local;
      _campo.clear();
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
      return null;
    }
    final estado = context.read<EstadoCodice>();
    final versao = estado.revisao;
    final opcoes = selecionarLembrancas(texto, estado.memorias);
    final enviar = opcoes.toSet();
    final destino = context.read<Ajustes>().enderecoOllama;
    if (_destino != null && destino != _destino) {
      setState(() {
        _mensagens.removeRange(1, _mensagens.length);
        _destino = null;
      });
      avisar(
        context,
        'O servidor mudou. Limpamos a conversa anterior. Revise a mensagem antes de enviar.',
      );
      return null;
    }
    if (opcoes.isNotEmpty || _mensagens.length == 1) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, atualizar) => AlertDialog(
            scrollable: true,
            title: const Text('Contexto da conversa'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ollama · $destino'),
                const SizedBox(height: 12),
                const Text(
                  'A mensagem, o histórico desta conversa, o perfil e a cidade vão para esse endereço. Só continue se confiar nele.',
                ),
                if (opcoes.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text('Quais lembranças incluir nesta resposta?'),
                  ),
                for (final m in opcoes)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(m.texto),
                    subtitle: Text('Diário · ${dataCurta(m.quando.toLocal())}'),
                    value: enviar.contains(m),
                    onChanged: (v) => atualizar(() {
                      if (v == true) {
                        enviar.add(m);
                      } else {
                        enviar.remove(m);
                      }
                    }),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Enviar'),
              ),
            ],
          ),
        ),
      );
      if (!mounted ||
          ok != true ||
          estado.revisao != versao ||
          context.read<Ajustes>().enderecoOllama != destino)
        return null;
    }
    _campo.clear();
    _destino = destino;
    final gemma = _gemma();
    final instrucoes = _instrucoes(enviar.toList());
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
        if (!mounted) return null;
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
      _mensagens.removeLast();
      if (!voz) _campo.text = texto;
      _humor = Humor.confusa;
      if (mounted) avisar(context, '$erro', icone: Ic.wifiOff);
    }
    if (mounted) {
      setState(() {
        _respondendo = false;
        _falando = false;
      });
    }
    return mounted && _mensagens.contains(resposta) ? resposta.texto : null;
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
              if (!_respondendo && _mensagens.length > 1)
                Positioned(
                  left: 8,
                  top: 4,
                  child: IconButton(
                    tooltip: 'Limpar conversa deste aparelho',
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: () async {
                      final limpar = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Limpar a conversa?'),
                          content: const Text(
                            'O Diário permanece intacto. Isso não apaga dados já enviados ao servidor.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Limpar'),
                            ),
                          ],
                        ),
                      );
                      if (mounted && limpar == true && !_respondendo)
                        setState(() {
                          _mensagens.removeRange(1, _mensagens.length);
                          _humor = Humor.esperando;
                        });
                    },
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
          }, iniciarVoz: _voz),
        CampoMensagem(
          controle: _campo,
          habilitado: !_respondendo,
          aoEnviar: _enviar,
        ),
      ],
    );
  }
}
