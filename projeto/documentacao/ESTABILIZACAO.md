# Estabilização do Códice • marco v0.1.0

[Guia do usuário](../../.github/README.md) · [Arquitetura](arquitetura-e-referencias.md) · [Pendências](ROTEIRO.md)

Este marco identifica o encerramento da rodada de estabilização na `main_atualizada`. A versão do pacote Flutter permanece `1.0.0+1`. O marco é documental, sem publicação em loja ou distribuição de uma versão de produção.

## Antes de atualizar uma instalação com dados

1. Confira a conta e a origem do serviço. Salve uma cópia protegida ainda na versão anterior e conserve a chave separadamente. No modo visitante, importe primeiro os registros para sua conta em um aparelho de confiança.
2. Preserve as pastas dos serviços, inclusive o segredo de sessão e a configuração da Iris. Atualize a API de contas antes de usar exclusão remota. Mantenha apenas um processo gravando em cada pasta.
3. Atualize o aplicativo sem limpar os dados. Abra o Diário, confira a quantidade, procure uma etiqueta e reabra o app. Teste primeiro numa instalação de demonstração. Na web mantenha a origem e use um contexto seguro.
4. Verifique a cidade antes e depois de uma parada normal. A primeira instalação desta versão não consegue reconstruir a simulação que existia somente na memória do servidor antigo.

A migração para SQLite v3 ocorre na abertura de cada Diário. Evite instalar uma versão antiga sobre o banco migrado. Se o cofre estiver indisponível, preserve a instalação original. Para recuperar em outro aparelho, use a conta e a chave da cópia protegida. O arquivo JSON é legível e não serve para restauração no app.

## Evidências desta rodada

| Área | Resultado observado |
| --- | --- |
| Flutter | Análise de `lib`, `test` e `tool` sem apontamentos. 62 testes passaram com a NAVICity temporária. O teste de capturas passou em execução separada. |
| Diário | Migração v1 e v2, busca, reabertura, chave ausente, pacote adulterado, separação por origem e proteção contra exclusão após mudança do conteúdo. Os testes usam SQLite real e cofre simulado. |
| Conta | 13 testes Node passaram, incluindo cadastros concorrentes e exclusão com controle de versão. A troca simulada recuperou 50 ensinamentos após novo login. |
| Cidade | Suíte Go aprovada. O teste de restauração comparou a continuidade da simulação. Em duas execuções do binário com a mesma pasta, o relógio avançou de 100 para 200 segundos simulados e o histórico anterior foi preservado. |
| Interface | Missão 8 em paisagem com fonte ampliada, cancelamento da exclusão e pausa da voz sem mecanismo pt-BR. A voz foi simulada. |
| Compilação | APK de depuração com assinatura verificada e versão web JavaScript compilada. A verificação preliminar de WebAssembly apontou incompatibilidades, inclusive no plugin de voz. |

## Critérios ainda abertos

- **Dois Androids físicos** • Atualizar sobre uma instalação anterior, confirmar biometria e troca de aparelho, negar permissões, testar sensores ausentes, GPS impreciso, Bluetooth e reencontro. Não havia aparelhos conectados ao ADB.
- **Voz e acessibilidade** • Validar áudio, teclado, rotação, TalkBack, contraste e retorno de aplicativos externos no hardware. Repetir com internet indisponível.
- **Operação** • Testar o volume Docker no ambiente de destino, recuperação de backup dos serviços, HTTPS, armazenamento seguro no navegador e assinatura de produção. A compilação web não valida a migração no navegador.
- **Limites** • A proteção cobre o conteúdo das linhas do Diário. Estrutura, contagem e identificadores continuam visíveis. Excluir a cópia ativa não exclui a conta, arquivos já exportados, mensagens enviadas ou cópias operacionais anteriores.

A equipe pode corrigir regressões desses fluxos sem iniciar o próximo escopo. Novas funcionalidades continuam no roteiro.
