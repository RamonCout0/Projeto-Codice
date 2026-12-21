import '../../navicity/estado/cidade_navi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../diario/estado/estado_codice.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:codice_app/funcionalidades/conta/estado/sessao.dart';
import 'package:codice_app/core/temas/cores.dart';
import 'package:codice_app/core/temas/efeitos.dart';
import 'package:codice_app/funcionalidades/navi/apresentacao/avatar_navi.dart';

/// O palco da NAVI: fundo escuro com uma aura na cor do elemento atrás dela,
/// ela de pé, e um brilho no chão que liga os pés ao palco.
class PalcoNavi extends StatefulWidget {
  const PalcoNavi({super.key});

  @override
  State<PalcoNavi> createState() => _PalcoState();
}

class _PalcoState extends State<PalcoNavi> {
  int forma = 18;
  static const chave = 'navi.formaAdulta';
  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final n = (await SharedPreferences.getInstance()).getInt(chave);
      if (mounted && const [8, 14, 18].contains(n)) setState(() => forma = n!);
    } catch (_) {
      /* A forma padrão continua disponível. */
    }
  }

  Future<void> _mudar(int n) async {
    setState(() => forma = n);
    try {
      if (await (await SharedPreferences.getInstance()).setInt(chave, n))
        return;
    } catch (_) {}
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A escala mudou só nesta sessão.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<EstadoCodice>();
    final idade = estado.idade;
    final humor = context.watch<CidadeNavi>().diario.humor(estado.vinculo);
    final cor = context.watch<Sessao>().perfil.elemento.cor;
    return Container(
      height: 380,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Color.lerp(Cores.bordaRoxa, cor, 0.35)!),
        boxShadow: Efeitos.brilho(cor, forca: 0.14, desfoque: 40),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(Cores.palco, cor, 0.1)!, Cores.palco],
        ),
      ),
      child: Stack(
        children: [
          // Aura: um círculo suave de luz do elemento atrás do corpo.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.15),
                  radius: 0.75,
                  colors: [
                    cor.withValues(alpha: 0.24),
                    cor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          // Brilho no chão: um círculo de luz achatado, com bordas suaves.
          Positioned(
            left: 0,
            right: 0,
            bottom: 6,
            child: Center(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(1, 0.16, 1),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        cor.withValues(alpha: 0.5),
                        cor.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: 20,
            bottom: 14,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              scale: 0.72 + ((idade == 18 ? forma : idade) - 8) * 0.028,
              alignment: Alignment.bottomCenter,
              child: AvatarNavi(
                humor: humor.humor,
                enquadramento: Enquadramento.corpo,
                alinhamento: Alignment.bottomCenter,
              ),
            ),
          ),
          if (idade == 18)
            Positioned(
              right: 8,
              top: 8,
              child: PopupMenuButton<int>(
                tooltip: 'Escala da NAVI na Home',
                initialValue: forma,
                onSelected: _mudar,
                icon: const Icon(Icons.zoom_out_map),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 8, child: Text('Escala da infância')),
                  PopupMenuItem(
                    value: 14,
                    child: Text('Escala da adolescência'),
                  ),
                  PopupMenuItem(value: 18, child: Text('Escala adulta')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
