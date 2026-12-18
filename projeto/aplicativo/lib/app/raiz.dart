import 'integracoes.dart';

import 'package:material_ui/material_ui.dart';
import 'package:codice_app/app/navegacao_abas.dart';
import 'package:codice_app/funcionalidades/navicity/estado/cidade_navi.dart';
import 'package:codice_app/funcionalidades/conta/estado/sessao.dart';
import 'package:provider/provider.dart';
import 'package:codice_app/app/codice_app.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:codice_app/funcionalidades/configuracoes/estado/ajustes.dart';
import 'package:codice_app/funcionalidades/navi/dados/visualizador/arquivos_navi.dart';

/// Estado global do app, disponível em todas as telas pelo Provider.
class RaizCodice extends StatelessWidget {
  /// Os testes passam uma cidade com servidor simulado.
  final CidadeNavi? cidade;

  final EstadoCodice Function()? criarDiario;
  const RaizCodice({super.key, this.cidade, this.criarDiario});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Sessao()),
        ChangeNotifierProvider(create: (_) => Integracoes()..carregar()),
        ChangeNotifierProxyProvider<Sessao, EstadoCodice>(
          create: (_) => (criarDiario?.call() ?? EstadoCodice())..carregar(),
          update: (_, sessao, anterior) {
            final conta = sessao.espaco;
            if (anterior != null && anterior.conta == conta) return anterior;
            return EstadoCodice(conta: conta)..carregar();
          },
        ),
        ChangeNotifierProvider(create: (_) => cidade ?? CidadeNavi()),
        ChangeNotifierProvider(create: (_) => NavegacaoAbas()),
        ChangeNotifierProvider(create: (_) => Ajustes()..carregar()),
        ChangeNotifierProvider(create: (_) => ArquivosNavi()..carregar()),
      ],
      child: const CodiceApp(),
    );
  }
}
