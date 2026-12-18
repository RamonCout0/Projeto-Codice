import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:codice_app/app/abas.dart';
import 'package:codice_app/app/navegacao_abas.dart';
import 'package:codice_app/funcionalidades/navicity/estado/cidade_navi.dart';
import 'package:codice_app/funcionalidades/conta/estado/sessao.dart';
import 'package:codice_app/app/rotas.dart';
import 'package:codice_app/core/widgets/ambiente.dart';
import 'package:codice_app/app/menu.dart';
import 'package:codice_app/app/navegacao_inferior.dart';

/// Estrutura com as abas. Cada aba tem seu próprio Navigator, e o
/// IndexedStack mantém todos vivos: a pilha de cada aba é preservada.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  final _navegadores = [for (final _ in abas) GlobalKey<NavigatorState>()];

  int get _aba => context.read<NavegacaoAbas>().aba;

  NavigatorState? get _navegadorAtual => _navegadores[_aba].currentState;

  bool? _liberada;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final liberada = context.watch<EstadoCodice>().cidadeLiberada;
    if (_liberada == liberada) return;
    _liberada = liberada;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || liberada != _liberada) return;
      final cidade = context.read<CidadeNavi>();
      if (!liberada) {
        cidade.desconectar();
        return;
      }
      final sessao = context.read<Sessao>();
      cidade.conectar(sessao.perfil, conta: sessao.usuario ?? 'local');
    });
  }

  Widget _convite() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Text(
            'A cidade abre aos 14 anos',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Memórias pessoais que faltam para explorar a NAVICity e conhecer outros NAVIs: ${context.watch<EstadoCodice>().faltamParaCidade}.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                _trocarAba(abas.indexWhere((a) => a.rota == Rotas.diario)),
            child: const Text('Escrever no diário'),
          ),
        ],
      ),
    ),
  );

  void _trocarAba(int indice) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (indice == _aba) {
      // Tocar de novo na aba aberta volta para a raiz dela.
      _navegadorAtual?.popUntil((rota) => rota.isFirst);
    } else {
      context.read<NavegacaoAbas>().irPara(indice);
    }
  }

  /// Botão voltar do Android: fecha o menu → volta dentro da aba →
  /// vai para a aba Navi → fecha o app.
  void _voltar() {
    final scaffold = _scaffold.currentState;
    if (scaffold?.isDrawerOpen ?? false) {
      scaffold!.closeDrawer();
    } else if (_navegadorAtual?.canPop() ?? false) {
      _navegadorAtual!.maybePop();
    } else if (_aba != 0) {
      _trocarAba(0);
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final aba = context.watch<NavegacaoAbas>().aba;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar();
      },
      child: Scaffold(
        key: _scaffold,
        drawer: const MenuLateral(),
        body: Stack(
          children: [
            const Positioned.fill(child: FundoAmbiente()),
            SafeArea(
              bottom: false,
              child: IndexedStack(
                index: aba,
                children: [
                  for (var i = 0; i < abas.length; i++)
                    if (_liberada != true &&
                        const {
                          Rotas.cidade,
                          Rotas.encontros,
                        }.contains(abas[i].rota))
                      _convite()
                    else
                      Navigator(
                        key: _navegadores[i],
                        onGenerateInitialRoutes: (_, _) => [
                          Rotas.gerar(RouteSettings(name: abas[i].rota))!,
                        ],
                        onGenerateRoute: Rotas.gerar,
                      ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: NavegacaoInferior(selecionada: aba, aoSelecionar: _trocarAba),
        ),
      ),
    );
  }
}
