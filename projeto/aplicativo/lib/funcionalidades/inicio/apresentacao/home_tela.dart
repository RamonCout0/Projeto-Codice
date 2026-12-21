import '../../navi/apresentacao/vida_navi.dart';
import '../../conversa/dados/aprendizado.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:codice_app/app/navegacao_abas.dart';
import 'package:codice_app/app/rotas.dart';
import 'package:codice_app/funcionalidades/diario/estado/estado_codice.dart';
import 'package:codice_app/funcionalidades/conta/estado/sessao.dart';
import 'package:codice_app/core/temas/cores.dart';
import 'package:codice_app/core/temas/estilos.dart';
import 'package:codice_app/funcionalidades/inicio/apresentacao/palco_navi.dart';
import 'package:codice_app/funcionalidades/inicio/apresentacao/partes_home.dart';
import 'package:codice_app/core/widgets/basicos.dart';
import 'package:codice_app/core/widgets/cabecalhos.dart';
import 'package:codice_app/core/widgets/icones.dart';

class HomeTela extends StatelessWidget {
  const HomeTela({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Estilos.margem,
        0,
        Estilos.margem,
        Estilos.margem,
      ),
      children: [
        const CabecalhoAba('Home'),
        const SizedBox(height: 8),
        const _Identidade(),
        const SizedBox(height: 18),
        const PalcoNavi(),
        const SizedBox(height: 18),
        const CartaoNovidade(),
        const SizedBox(height: 14),
        const CartaoVida(),
        const SizedBox(height: 14),
        Material(
          color: Cores.roxoFundo,
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            leading: Icon(Icons.auto_awesome_outlined, color: Cores.roxo),
            title: Text(
              'Pergunta do dia',
              style: TextStyle(
                color: Cores.roxoClaro,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              curiosidade(
                context.watch<EstadoCodice>().memorias,
                DateTime.now(),
              ),
              style: TextStyle(color: Cores.textoSuave),
            ),
            trailing: Icon(Icons.edit_outlined, color: Cores.roxo),
            onTap: () => context.read<NavegacaoAbas>().irPara(2),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            AcaoRapida(
              Ic.escrever,
              'escrever',
              onTap: () => context.read<NavegacaoAbas>().irPara(2),
            ),
            const SizedBox(width: 10),
            AcaoRapida(
              Ic.conversa,
              'conversar',
              onTap: () => context.read<NavegacaoAbas>().irPara(1),
            ),
            const SizedBox(width: 10),
            AcaoRapida(
              Ic.cidade,
              'cidade',
              onTap: () => context.read<NavegacaoAbas>().irPara(3),
            ),
            const SizedBox(width: 10),
            AcaoRapida(
              Ic.pessoas,
              'encontros',
              onTap: () => context.read<NavegacaoAbas>().irPara(4),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const PainelCrescimento(),
      ],
    );
  }
}

/// Saudação, nome e elemento do NAVI; tocar no nome abre a personalidade.
class _Identidade extends StatelessWidget {
  const _Identidade();

  static String _saudacao() {
    final hora = DateTime.now().hour;
    if (hora < 5) return 'Boa madrugada';
    if (hora < 12) return 'Bom dia';
    if (hora < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<Sessao>().perfil;
    final elemento = perfil.elemento;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _saudacao(),
          style: Estilos.legenda.copyWith(
            fontSize: 13,
            color: Cores.textoSecundario,
          ),
        ),
        const SizedBox(height: 2),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Navigator.of(
            context,
            rootNavigator: true,
          ).pushNamed(Rotas.perfil),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    perfil.nome,
                    style: Estilos.titulo.copyWith(fontSize: 30),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                IconeCodice(Ic.editar, size: 16, color: Cores.textoFraco),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pilula(
              elemento.titulo,
              icone: elemento.icone,
              cor: elemento.cor,
              fundo: elemento.cor.withValues(alpha: 0.12),
              borda: elemento.cor.withValues(alpha: 0.4),
            ),
            Pilula(
              '${context.watch<EstadoCodice>().idade} anos · ${context.watch<EstadoCodice>().fase}',
              icone: Ic.bolo,
              cor: Cores.textoSuave,
              fundo: Cores.cartao,
              borda: Cores.borda,
            ),
            Pilula(
              '3D',
              icone: Ic.cubo,
              onTap: () => Navigator.of(
                context,
                rootNavigator: true,
              ).pushNamed(Rotas.importar),
            ),
          ],
        ),
      ],
    );
  }
}
