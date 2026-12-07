import 'package:material_ui/material_ui.dart';
import '../funcionalidades/diario/apresentacao/memorias_tela.dart';
import '../funcionalidades/diario/apresentacao/revisitar_memoria.dart';
import '../funcionalidades/encontros/apresentacao/presenca_tela.dart';
import 'package:codice_app/funcionalidades/navicity/modelos/lugar.dart';
import 'package:codice_app/funcionalidades/encontros/modelos/navi_encontrado.dart';
import 'package:codice_app/app/app_shell.dart';
import 'package:codice_app/funcionalidades/conta/apresentacao/boas_vindas_tela.dart';
import 'package:codice_app/funcionalidades/navicity/apresentacao/cidade_tela.dart';
import 'package:codice_app/funcionalidades/navicity/apresentacao/lugar_tela.dart';
import 'package:codice_app/funcionalidades/configuracoes/apresentacao/configuracoes_tela.dart';
import 'package:codice_app/funcionalidades/conversa/apresentacao/conversa_tela.dart';
import 'package:codice_app/funcionalidades/diario/apresentacao/diario_tela.dart';
import 'package:codice_app/funcionalidades/encontros/apresentacao/apelido_tela.dart';
import 'package:codice_app/funcionalidades/encontros/apresentacao/detalhe_navi_tela.dart';
import 'package:codice_app/funcionalidades/encontros/apresentacao/encontros_tela.dart';
import 'package:codice_app/funcionalidades/inicio/apresentacao/home_tela.dart';
import 'package:codice_app/funcionalidades/navi/apresentacao/importar_navi_tela.dart';
import 'package:codice_app/funcionalidades/navicity/apresentacao/iris_config_tela.dart';
import 'package:codice_app/funcionalidades/navi/apresentacao/perfil_navi_tela.dart';
import 'package:codice_app/funcionalidades/conta/apresentacao/sessao_segura_tela.dart';

abstract final class Rotas {
  // Pilha raiz.
  static const inicio = '/';
  static const app = '/app';
  static const configuracoes = '/configuracoes';
  static const importar = '/importar';
  static const sessao = '/sessao';
  static const perfil = '/perfil';
  static const iris = '/iris';

  // Raízes das abas e telas empilhadas dentro delas.
  static const navi = '/navi';
  static const conversa = '/conversa';
  static const diario = '/diario';
  static const memorias = '/diario/memorias';
  static const revisitar = '/diario/revisitar';
  static const cidade = '/cidade';
  static const lugar = '/cidade/lugar';
  static const encontros = '/encontros';
  static const presenca = '/encontros/presenca';
  static const naviEncontrado = '/encontros/navi';
  static const apelido = '/encontros/apelido';

  static final Map<String, WidgetBuilder> mapa = {
    inicio: (_) => const BoasVindasTela(),
    app: (_) => const AppShell(),
    configuracoes: (_) => const ConfiguracoesTela(),
    importar: (_) => const ImportarNaviTela(),
    iris: (_) => const IrisConfigTela(),
    // arguments: true = logo depois de criar a conta (segue para o app).
    perfil: (c) => PerfilNaviTela(
      criando: ModalRoute.of(c)?.settings.arguments == true,
    ),
    // arguments: true abre no modo "criar conta".
    sessao: (c) => SessaoSeguraTela(
      criarConta: ModalRoute.of(c)?.settings.arguments == true,
    ),
  };

  /// Usado pelo MaterialApp e pelo Navigator de cada aba: é aqui que os
  /// arguments viram parâmetros das telas.
  static Route<dynamic>? gerar(RouteSettings settings) {
    final args = settings.arguments;
    final Widget? tela = switch (settings.name) {
      navi => const HomeTela(),
      conversa => const ConversaTela(),
      diario => const DiarioTela(),
      memorias => const MemoriasTela(),
      revisitar => const RevisitarMemoria(),
      cidade => const CidadeTela(),
      lugar => LugarTela(lugar: args as Lugar),
      encontros => const EncontrosTela(),
      presenca => const PresencaTela(),
      naviEncontrado => DetalheNaviTela(navi: args as NaviEncontrado),
      _ => null,
    };
    if (tela != null) {
      return MaterialPageRoute<void>(settings: settings, builder: (_) => tela);
    }
    // Tipada como <String>: quem chama recebe o apelido de volta no pop.
    if (settings.name == apelido) {
      return MaterialPageRoute<String>(
        settings: settings,
        builder: (_) => ApelidoTela(apelidoAtual: args as String),
      );
    }
    return null;
  }
}
