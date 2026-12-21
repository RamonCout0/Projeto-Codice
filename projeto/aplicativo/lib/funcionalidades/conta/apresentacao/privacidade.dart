import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import '../../../app/integracoes.dart';
import '../../../app/plataforma.dart'
    if (dart.library.io) '../../../app/plataforma_io.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/bloqueio.dart';
import '../../../core/temas/cores.dart';
import '../../diario/dados/memorias_sqlite.dart';
import '../../diario/estado/estado_codice.dart';
import '../dados/api_codice.dart';
import '../dados/copia.dart';
import '../dados/continuidade.dart';
import '../estado/sessao.dart';

class Privacidade extends StatefulWidget {
  const Privacidade({super.key});
  @override
  State<Privacidade> createState() => _PrivacidadeState();
}

class _PrivacidadeState extends State<Privacidade> {
  bool ocupado = false;
  String? retorno;
  Future<bool> confirmar(String titulo, String texto, String acao) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: Text(titulo),
          content: Text(texto),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(acao),
            ),
          ],
        ),
      ) ==
      true;

  Future<String?> chave({bool gerar = false}) async {
    final nova = gerar ? Copia.gerarChave() : null;
    String valor = '';
    bool mostrar = false;
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (c) => StatefulBuilder(
        builder: (c, atualizar) => AlertDialog(
          scrollable: true,
          title: Text(gerar ? 'Guarde sua chave' : 'Chave de recuperação'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (nova != null) ...[
                const Text(
                  'Guarde esta chave em um gerenciador de senhas. Sem ela, o login sozinho não abre a cópia. A chave não será exibida de novo.',
                ),
                const SizedBox(height: 16),
                SelectableText(
                  nova,
                  style: TextStyle(
                    color: Cores.roxo,
                    fontFamily: 'monospace',
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 12),
              ] else
                const Text(
                  'Use a chave de 43 caracteres que você guardou ao criar a cópia.',
                ),
              TextField(
                autocorrect: false,
                enableSuggestions: false,
                obscureText: !mostrar,
                onChanged: (s) => atualizar(() => valor = s.trim()),
                decoration: InputDecoration(
                  labelText: gerar ? 'Confirme a chave' : 'Sua chave',
                  suffixIcon: IconButton(
                    tooltip: 'Mostrar ou ocultar',
                    icon: Icon(
                      mostrar ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => atualizar(() => mostrar = !mostrar),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: valor.length == 43 && (nova == null || valor == nova)
                  ? () => Navigator.pop(c, valor)
                  : null,
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> executar(Future<String?> Function() tarefa) async {
    if (ocupado) return;
    setState(() {
      ocupado = true;
      retorno = null;
    });
    try {
      retorno = await tarefa();
    } on SessaoExpirada {
      retorno = 'Sessão expirada. Saia e entre novamente.';
    } on FalhaApi catch (e) {
      retorno = e.mensagem;
    } on StateError catch (e) {
      retorno = e.message;
    } catch (_) {
      retorno = 'A operação não terminou. Confira a conexão e tente novamente.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<String?> copiar(bool restaurar) async {
    final s = context.read<Sessao>();
    final diario = context.read<EstadoCodice>();
    final servico = Continuidade(s, diario);
    final dados = await s.api.continuidade();
    final versao = dados['versao'] as int;
    if (!mounted) return null;
    final semCopia = versao == 0 || dados['removida'] == true;
    if (semCopia && restaurar)
      return 'Ainda não há cópia nesta conta. Crie uma no celular antigo.';
    final segredo = await chave(gerar: semCopia);
    if (segredo == null || !mounted) return null;
    Copia? anterior;
    if (!semCopia) {
      try {
        anterior = await Copia.abrir(
          dados['pacote'] as String,
          segredo,
          s.usuario!,
          versao,
        );
      } catch (_) {
        return 'Chave incorreta ou cópia inválida. Nada foi alterado.';
      }
    }
    if (!mounted) return null;
    final instante = DateTime.tryParse(dados['data']?.toString() ?? '')
        ?.toLocal();
    final calendario = MaterialLocalizations.of(context);
    final data = instante == null
        ? 'sem data'
        : '${calendario.formatMediumDate(instante)} às ${calendario.formatTimeOfDay(TimeOfDay.fromDateTime(instante), alwaysUse24HourFormat: true)}';
    final resumo = anterior == null
        ? ''
        : 'Cópia de $data com ${anterior.memorias.length} registros. ';
    if (restaurar) {
      if (!await confirmar(
        'Restaurar o Diário?',
        '${resumo}A idade será recalculada e a identidade da cidade será recuperada se disponível.',
        'Restaurar',
      ))
        return null;
      await servico.restaurar(anterior!);
      return 'Diário restaurado. Verifique o progresso na Home.';
    }
    if (!await confirmar(
      'Salvar na conta de ${s.usuario}?',
      '${resumo}Enviar ${diario.memorias.length} registros, inclusive notas locais, apelidos e identidade da cidade quando disponível? A cópia é criptografada e substitui a anterior.',
      'Salvar cópia',
    ))
      return null;
    await servico.salvar(segredo, versao);
    return 'Cópia ${versao + 1} salva. Guarde a chave separadamente.';
  }

  Future<String?> exportar() async {
    final diario = context.read<EstadoCodice>();
    if (!await confirmar(
          'Exportar um arquivo legível?',
          'O JSON contém todas as notas deste Diário, inclusive textos privados, etiquetas e datas. Qualquer pessoa com o arquivo poderá lê-lo. Guarde em local protegido. Para trocar de aparelho, use a cópia protegida.',
          'Escolher destino',
        ) ||
        !mounted)
      return null;
    final lista = await diario.paraCopia();
    if (!mounted || !identical(context.read<EstadoCodice>(), diario))
      return null;
    final destino = await FilePicker.saveFile(
      fileName: 'diario-codice.json',
      mimeType: 'application/json',
      bytes: utf8.encode(
        jsonEncode({
          'formato': 1,
          'diario': [
            for (final m in lista)
              {...m.toJson(), 'quando': m.quando.toUtc().toIso8601String()},
          ],
        }),
      ),
    );
    return destino == null
        ? 'Exportação cancelada.'
        : 'Arquivo gerado com ${lista.length} registros. Confira o destino escolhido.';
  }

  Future<String?> excluirLocal() async {
    final diario = context.read<EstadoCodice>();
    final revisao = diario.revisao;
    if (!await confirmar(
          'Apagar o Diário deste aparelho?',
          'Excluir definitivamente ${diario.memorias.length} registros do Diário atual? A idade volta aos 8 anos e as abas sociais serão bloqueadas. A conta, a cópia no servidor, a conversa e outros Diários permanecem.',
          'Apagar registros',
        ) ||
        !mounted ||
        !identical(context.read<EstadoCodice>(), diario))
      return null;
    await diario.limparDiario(revisao);
    return 'Diário local apagado.';
  }

  Future<String?> excluirRemota() async {
    final sessao = context.read<Sessao>();
    final dono = sessao.espaco;
    final dados = await sessao.api.continuidade();
    if (!mounted || sessao.espaco != dono) return null;
    if (dados['pacote'] == null) return 'Não há cópia protegida nesta conta.';
    if (!await confirmar(
          'Excluir a cópia de ${sessao.usuario}?',
          'A versão ${dados["versao"]} será removida do servidor. Nem a chave poderá recuperá-la. O Diário do aparelho e o perfil permanecem.',
          'Excluir cópia',
        ) ||
        !mounted ||
        sessao.espaco != dono)
      return null;
    await sessao.api.excluirCopia(dados['versao'] as int);
    return 'Cópia excluída do servidor.';
  }

  Future<String?> importar() async {
    final diario = context.read<EstadoCodice>();
    final lista = await MemoriasSqlite().listar();
    if (!mounted) return null;
    if (lista.isEmpty) return 'Não há registros no Diário sem conta.';
    if (!await confirmar(
      'Importar Diário anterior?',
      'Copiar os ${lista.length} registros do modo sem conta para esta conta? Faça isso apenas se o diário antigo for seu. Os originais continuarão acessíveis no modo sem conta.',
      'Copiar registros',
    ))
      return null;
    await diario.importarVazio(lista);
    return 'Registros importados. Crie uma cópia protegida para levar ao novo aparelho.';
  }

  @override
  Widget build(BuildContext context) {
    final b = Bloqueio.de(context);
    final s = context.watch<Sessao>();
    final diario = context.watch<EstadoCodice>();
    final vazio = diario.memorias.isEmpty;
    return PopScope(
      canPop: !ocupado,
      child: Scaffold(
        appBar: AppBar(title: const Text('Privacidade e conta')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Cores.roxoFundo,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, color: Cores.roxo, size: 36),
                    const SizedBox(height: 12),
                    Text(
                      s.usuario ?? 'Neste aparelho',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Cores.texto,
                      ),
                    ),
                    Text(
                      '${diario.memorias.length} registros · ${diario.aprendizados} aprendizados',
                      style: TextStyle(color: Cores.textoSuave),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (androidNativo)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.tune, color: Cores.roxo),
                  title: const Text('Atalhos do celular'),
                  subtitle: const Text('Aplicativos e permissões do Android'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: ocupado
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PainelIntegracoes(),
                          ),
                        ),
                ),
              if (b.suportado) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Bloquear ao sair do app'),
                  subtitle: const Text(
                    'Use digital ou rosto compatível, ou a credencial da tela do Android. Qualquer pessoa cadastrada no aparelho poderá abrir.',
                  ),
                  value: b.ativo,
                  onChanged: ocupado
                      ? null
                      : (v) => executar(
                          () async =>
                              await b.autenticar(v ? 'ativar' : 'desativar')
                              ? 'Proteção atualizada.'
                              : b.aviso ?? 'Ação cancelada.',
                        ),
                ),
                if (b.ativo)
                  OutlinedButton.icon(
                    onPressed: ocupado ? null : b.trancar,
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Bloquear agora'),
                  ),
              ] else
                const Text(
                  'O bloqueio do aplicativo requer Android 11 ou mais recente.',
                ),
              const Divider(height: 32),
              Text(
                'Trocar de celular',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (s.usuario == null)
                const Text(
                  'Entre ou crie uma conta pela tela inicial. Depois, volte aqui para importar o Diário sem conta e salvar uma cópia.',
                )
              else ...[
                const Text(
                  '1. No celular antigo, salve a cópia e guarde a chave.\n2. No novo, entre na mesma conta e restaure antes de escrever.\n3. Confira os registros antes de apagar o aparelho antigo.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'O login recupera o perfil. A cópia manual inclui o Diário e o acesso à mesma cidade se o servidor ainda conservar seus dados. Conversas, GPS, biometria e arquivos 3D ficam de fora.',
                ),
                const SizedBox(height: 16),
                if (vazio) ...[
                  FilledButton.icon(
                    onPressed: ocupado
                        ? null
                        : () => executar(() => copiar(true)),
                    icon: const Icon(Icons.cloud_download_outlined),
                    label: const Text('Restaurar cópia'),
                  ),
                  TextButton(
                    onPressed: ocupado ? null : () => executar(importar),
                    child: const Text('Importar Diário sem conta'),
                  ),
                ] else ...[
                  FilledButton.icon(
                    onPressed: ocupado
                        ? null
                        : () => executar(() => copiar(false)),
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Salvar cópia protegida'),
                  ),
                  const Text(
                    'A restauração só é oferecida com o Diário vazio, para evitar sobrescrever registros.',
                  ),
                ],
              ],
              const Divider(height: 32),
              Text(
                'Seus registros',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (diario.erro != null) Text(diario.erro!),
              if (!vazio && diario.erro == null) ...[
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Exportar Diário em JSON'),
                  subtitle: const Text('Arquivo legível, sem criptografia'),
                  onTap: ocupado ? null : () => executar(exportar),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Apagar Diário local'),
                  onTap: ocupado ? null : () => executar(excluirLocal),
                ),
              ],
              if (s.usuario != null)
                ListTile(
                  leading: const Icon(Icons.cloud_off_outlined),
                  title: const Text('Excluir cópia do servidor'),
                  onTap: ocupado ? null : () => executar(excluirRemota),
                ),
              if (vazio && s.usuario == null)
                const Text(
                  'Após guardar registros, você poderá exportar ou apagar o Diário aqui.',
                ),
              if (ocupado) const LinearProgressIndicator(),
              if (retorno != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      retorno!,
                      style: TextStyle(
                        color: Cores.roxoClaro,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
