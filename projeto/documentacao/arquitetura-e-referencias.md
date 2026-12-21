# Do material de Mobile ao Códice

A referência da equipe foi *Desenvolvimento para Dispositivos Móveis com Flutter* (Gracon Lima, IFRN-CNAT, 2026, 410 páginas). O projeto de exemplos `DDM-HIBRIDO-2026.2` mostra os mesmos conceitos aplicados a pequenos programas. A tabela usa a numeração das páginas do PDF e relaciona os temas à implementação do TCC.

| Páginas do e-book | Conceito aproveitado | Aplicação no Códice |
| --- | --- | --- |
| 1–40 | Evolução do desenvolvimento móvel, restrições de hardware e ciclo da aplicação | O Diário permanece utilizável offline. Ao deixar a tela de leitura, o app para a voz e a escuta do movimento. O histórico de J2ME fornece o contexto para essas decisões. |
| 41–66 | Desenvolvimento híbrido, ambiente, organização por funcionalidade | A entrada Flutter é compartilhada por Android e web. `lib/app` monta rotas e dependências, `core` concentra os elementos comuns e `funcionalidades` reúne cada parte do domínio. A decisão segue o exemplo `lib/exemplo_arquitetura` do ZIP. |
| 67–117 | Dart, tipos, orientação a objetos, contratos e composição | `Memoria` representa um registro com identidade estável. O contrato `RepositorioMemorias` define as operações que o estado pode chamar. A implementação recebe uma fábrica de banco para permitir testes em arquivo temporário. |
| 118–164 | Widgets, composição e ciclo de vida | O editor administra seus próprios campos. A lista cuida de apresentação e busca. O repositório cuida de SQL. Controladores, timers e assinaturas são liberados no ciclo de vida da tela. |
| 165–207 | Layout adaptável, tema e consistência visual | `Moldura` adapta a navegação a telas grandes. Tema, cores e tipografia ficam em `core/temas`. O arquivo de memórias limita a largura de leitura, usa rolagem e acomoda etiquetas em várias linhas. |
| 208–254 | Eventos, foco, validação, feedback e gestos | O editor oferece confirmação, validação e retorno após falhas. A busca aguarda uma pausa curta na digitação. Revisitar uma lembrança oferece botão, áudio e, em Android compatível, gesto opcional. |
| 255–282 | Navegação, rotas, argumentos e pilhas | Cada aba conserva sua pilha. As rotas do Diário abrem o arquivo e a leitura. As de Encontros abrem a presença local, o detalhe do NAVI e a edição de apelido. |
| 283–316 | Estado local e global | Rascunho, foco e campo de busca vivem na tela. Provider e `ChangeNotifier` mantêm o estado compartilhado entre Diário, Home e conversa. Os exemplos com BLoC e MobX serviram de comparação para manter uma única estratégia global. |
| 317–350 | HTTP, JSON, Futures, serviços e separação MVC/Repository | A interface delega as chamadas a clientes de conta, NAVICity e Ollama. O exemplo `6) exemplos_comunicacao/3) MVC e Repository` orienta o limite entre estado e acesso aos dados. |
| 351–373 | Persistência de segredos e criptografia | Token, identidade de assinatura e credencial da Iris passam pelo cofre. O acesso à conta usa JWT. A cidade verifica assinaturas Ed25519. O compilador escolhe o suporte de plataforma para o cofre web. |
| 374–401 | Persistência relacional e operações assíncronas | SQLite v3 conserva os IDs e migra cada registro em transação. A busca roda no aplicativo após a abertura do conteúdo. |
| 402–410 | Sensores, streams e comunicação com a plataforma | O acelerômetro permite sortear uma memória por movimento. A busca BLE anuncia um código temporário. As permissões são solicitadas ao iniciar o recurso e a busca termina ao sair ou atingir o tempo limite. |

O ZIP também reúne exemplos de notificação local/remota, multimídia e Bluetooth com um módulo HC-06. Para o produto, a notificação local virou o lembrete de escrita, o áudio virou leitura de memórias e a comunicação entre dois celulares usa BLE. As notificações remotas via Firebase e o protocolo serial do HC-06 pertencem a outros cenários do curso. O Códice usa seus próprios serviços de contas e cidade.

## Guia da Iris e navegação

A [abertura](../aplicativo/lib/funcionalidades/conta/apresentacao/boas_vindas_tela.dart) oferece o treino antes do login. Pelo [menu](../aplicativo/lib/app/menu.dart), a mesma tela recebe também o número de aprendizados que faltam para a cidade e uma função para abrir o destino. A navegação verifica novamente o desbloqueio antes de mudar para Cidade ou Encontros.

```mermaid
flowchart TD
    A["Abertura"] --> G["Guia da Iris"]
    M["Menu do aplicativo"] --> G
    Q["12 missões e alternativas"] --> G
    G --> R{"Acertou?"}
    R -->|Ainda não| D["Dica e nova tentativa"]
    D --> G
    R -->|Sim| P["Marcar missão nas preferências"]
    P --> F["Avançar ou ver conquista"]
    P -->|Pelo menu| T{"Destino disponível?"}
    T -->|Sim| N["Abrir aba ou tela"]
    T -->|Falta idade| B["Mostrar aprendizados restantes"]
```

- [Missões](../aplicativo/lib/app/missoes_iris.dart) reúne enunciados, alternativas, dicas e destinos. O catálogo de atalhos vem de [Integrações](../aplicativo/lib/app/integracoes.dart).
- [Guia](../aplicativo/lib/app/guia_iris.dart) controla o mapa, as animações, as respostas e a retomada. Sem acesso às preferências, o treino segue na sessão atual. O simulador usa um contador temporário de 0 a 50.
- [Estado do Diário](../aplicativo/lib/funcionalidades/diario/estado/estado_codice.dart) calcula a idade real. Reiniciar o treino preserva as memórias. A administração da Iris na cidade usa uma credencial separada.

## Vida da NAVI

A [tela](../aplicativo/lib/funcionalidades/navi/apresentacao/vida_navi.dart) combina duas fontes independentes. As [regras de convivência](../aplicativo/lib/funcionalidades/navi/dominio/convivencia.dart) produzem dados derivados em memória, sem nova tabela ou chamada de rede.

| Origem | Cálculo e atualização | Limite |
| --- | --- | --- |
| EstadoCodice | A releitura do repositório invalida o vínculo. Textos pessoais normalizados alimentam dias, temas, mudanças simples de opinião e aniversários. | O cálculo da idade continua separado. As notas comuns ficam fora do vínculo. |
| CidadeNavi | A entrada de novos fatos ou a limpeza da sessão invalida o caderno. O número de sequência identifica uma página na simulação. | Eventos sem narrativa são ignorados. O relógio começa no dia 1 da cidade. |
| ConversaGemma | O contexto temático é reconstruído com as fontes aceitas naquele envio. A etapa orienta o estilo. A partir dos 14 anos, o episódio mais recente e o local preferido podem acompanhar o contexto da cidade. | O histórico do chat continua no pedido. Desmarcar uma fonte não desfaz envios anteriores. |

O [vocabulário](../aplicativo/lib/funcionalidades/navi/dominio/assuntos.dart) associa termos a nove temas. Na seleção, uma palavra coincidente vale dez pontos e cada tema comum vale um. Em empate, prevalece o registro mais recente. A lista mantém o limite de seis sugestões.

## Percurso de uma memória

| Etapa | O que verificar no código |
| --- | --- |
| Escrever | A tela calcula palavras, sugere etiquetas, pede confirmação e aguarda a gravação. [diario_tela.dart](../aplicativo/lib/funcionalidades/diario/apresentacao/diario_tela.dart) |
| Compartilhar estado | As operações seguem a ordem recebida. O estado relê a base após a confirmação e emite a atualização que recalcula a idade. [estado_codice.dart](../aplicativo/lib/funcionalidades/diario/estado/estado_codice.dart) |
| Persistir | O modelo converte texto, etiquetas e data. O repositório mapeia cada linha para um objeto. [memoria.dart](../aplicativo/lib/funcionalidades/diario/modelos/memoria.dart) · [memorias_sqlite.dart](../aplicativo/lib/funcionalidades/diario/dados/memorias_sqlite.dart) |
| Administrar | A lista abre o diálogo de edição, exige confirmação para exclusão e busca em texto e etiquetas. [memorias_tela.dart](../aplicativo/lib/funcionalidades/diario/apresentacao/memorias_tela.dart) |
| Relembrar | A tela de leitura usa a mesma coleção, a voz do dispositivo e o acelerômetro quando a pessoa ativa o gesto. [revisitar_memoria.dart](../aplicativo/lib/funcionalidades/diario/apresentacao/revisitar_memoria.dart) |

## Aprendizado e comunicação com o aparelho

- [Memoria](../aplicativo/lib/funcionalidades/diario/modelos/memoria.dart) usa a etiqueta `pessoal` para identificar ensinamentos. O cálculo de textos distintos não muda o esquema SQLite. Registros antigos sem a etiqueta permanecem consultáveis e podem ser reclassificados.
- [Seleção de contexto](../aplicativo/lib/funcionalidades/conversa/dados/aprendizado.dart) ordena por correspondência lexical e data. A tela permite revisar os candidatos antes de montar a instrução. A contagem de idade independe dessa seleção.
- [Ações da conversa](../aplicativo/lib/funcionalidades/conversa/apresentacao/acoes_conversa.dart) usa síntese de fala do dispositivo. O canal `codice/assistente` abre as interfaces nativas por intenções Android. O app recebe o texto do reconhecimento, sem gravar um arquivo de áudio próprio.
- [Mapa local](../aplicativo/lib/funcionalidades/navicity/apresentacao/mapa.dart) combina o canal de localização com as leituras de pressão, rotação e campo magnético. A confirmação social usa o serviço de encontros, sem envio das coordenadas.

### Do pedido ao Android

```mermaid
flowchart TD
    T["Texto ou transcrição revisada"] --> C{"Pedido reconhecido?"}
    C -->|Sim| P{"Atalho habilitado?"}
    P -->|Sim| V["Prévia com confirmação"]
    V -->|Confirmar| A["Canal Android"]
    V -->|Cancelar| R["Manter rascunho"]
    P -->|Não| R
    C -->|Não| L{"Consulta local?"}
    L -->|Sim| D["Diário ou último episódio"]
    L -->|Não| G["Fluxo de conversa com Ollama"]
```

A [central](../aplicativo/lib/funcionalidades/conversa/dados/central.dart) usa o relógio local e regras de idioma. A missão 7 reutiliza o interpretador e só exibe a prévia. A [confirmação](../aplicativo/lib/funcionalidades/conversa/apresentacao/central_tela.dart) verifica o atalho antes e depois do diálogo. A resposta do modelo não é interpretada como comando.

A [sessão de voz](../aplicativo/lib/funcionalidades/conversa/apresentacao/sessao_voz.dart) aguarda o término da síntese e verifica a rota ativa e o primeiro plano antes de escutar outra frase. O reconhecedor abre uma atividade Android. Ao retornar, o texto aguarda revisão. O resumo de sete dias reutiliza o vocabulário do vínculo e não cria registros persistentes.

## Conta, bloqueio e continuidade

A tela [Privacidade e conta](../aplicativo/lib/funcionalidades/conta/apresentacao/privacidade.dart) reúne o bloqueio Android, os atalhos e a cópia manual. O [bloqueio](../aplicativo/lib/app/bloqueio.dart) usa o canal nativo `codice/protecao`. A ativação, desativação e abertura protegida pedem autenticação do dispositivo.

O [pacote](../aplicativo/lib/funcionalidades/conta/dados/copia.dart) preserva datas em UTC e reconstrói o horário local. [Continuidade](../aplicativo/lib/funcionalidades/conta/dados/continuidade.dart) coordena conta, apelidos, identidade da cidade e importação transacional do Diário vazio. A criptografia protege a cópia remota. O SQLite usado para consultas locais continua sem criptografia própria.

A lista de atalhos é uma preferência da instalação. A tela de permissões do sistema é a autoridade para conceder ou revogar acessos Android.

## Dados e compatibilidade

| Origem anterior | Comportamento na primeira abertura |
| --- | --- |
| Bancos v1 e v2 | Preserva IDs e datas, cifra os registros e esvazia as colunas auxiliares antigas. O cofre guarda uma chave por espaço de Diário. |
| Lista JSON `codice.memorias` | Importa os registros em transação. Compara data, texto e etiquetas com os registros existentes e preserva a quantidade de repetições legítimas. A tabela `migracoes` evita a reimportação. |
| Perfil e sessão em Android | O identificador de instalação do produto continua `br.edu.ifrn.codice`. A atualização precisa usar a mesma assinatura Android da instalação anterior. |
| Aplicativo web | O SQLite roda em um worker e usa IndexedDB. Mudar protocolo, domínio, porta ou perfil do navegador muda a origem dos dados. |
| Preferências de aparência e conversa | Lê o arquivo móvel legado `ajustes.json` quando necessário e passa a gravar em preferências disponíveis nas duas plataformas. |

O [repositório](../aplicativo/lib/funcionalidades/diario/dados/memorias_sqlite.dart) separa visitante e contas por origem da API e usuário. A [proteção](../aplicativo/lib/funcionalidades/diario/dados/protecao_diario.dart) usa AES-GCM de 256 bits e autentica o contexto do Diário. Um verificador impede abrir o arquivo com uma chave diferente. O app recusa a abertura se a chave estiver ausente. A busca decifra os registros e filtra em memória, com custo proporcional ao volume do Diário.

A lista antiga em preferências é removida após a transação de importação. Cópias anteriores do arquivo, exportações e metadados do SQLite exigem proteção própria. A chave local é independente da chave pessoal usada na transferência entre aparelhos.

## Verificação

Consulte os [resultados da estabilização](ESTABILIZACAO.md) para a rodada mais recente.

Na consolidação, o analisador do Flutter 3.50.2 terminou sem apontamentos. Passaram 40 testes Flutter com o servidor Go ativo e 12 testes Node das duas versões da API de contas. A suíte do Go também passou. No Chromium, a equipe consegue reproduzir o fluxo de criar uma memória, fechar a página, voltar à mesma origem, buscar o registro, editar e excluir. A compilação web de distribuição inclui o worker e o SQLite WASM. O empacotamento do visualizador 3D também reproduziu o arquivo JavaScript distribuído com o app.

Dentro de `projeto/aplicativo`, `flutter test` executa a suíte sem exigir credenciais reais. O teste de migração cria um arquivo SQLite v1 temporário, simula um JSON inválido, repete a importação após a correção, busca, altera e reabre o banco. [Teste de migração e reabertura](../aplicativo/test/memorias_sqlite_test.dart)

Para executar os testes Flutter que conversam com a cidade, inicie o servidor em um primeiro PowerShell na pasta `projeto/servicos/navicity`. Use uma credencial criada apenas para a instância de teste.

```powershell
$env:NAVICITY_ENDERECO = "127.0.0.1:8099"
$env:NAVICITY_ADMIN_TOKEN = "credencial-local-de-teste"
$env:NAVICITY_DADOS = Join-Path $env:TEMP "codice-navicity-teste"
go run ./cmd/navicity-server
```

No segundo PowerShell, em `projeto/aplicativo`, execute a suíte com os mesmos dados.

```powershell
$env:NAVICITY_TESTE_URL = "http://127.0.0.1:8099"
$env:NAVICITY_ADMIN_TOKEN = "credencial-local-de-teste"
flutter test
```

Os testes de SQLite usam a biblioteca nativa do SQLite no computador. No Linux com Debian/Ubuntu, ela é disponibilizada pelo pacote `libsqlite3-dev`. As capturas de demonstração usam um servidor simulado. Para reproduzi-las, em `projeto/aplicativo`, defina `$env:CAPTURAS = "1"` e execute `flutter test --update-goldens test/capturas/capturas_test.dart`.

### Compilação Android

O APK de depuração foi gerado no Flutter 3.50.2 com JDK 21 e teve sua assinatura verificada com `apksigner`. O pacote é `br.edu.ifrn.codice` e a entrada é `MainActivity`. O projeto usa a plataforma Android 36. No ambiente de verificação também estavam instalados a plataforma 35 para o plugin JNI, o NDK 28.2.13676358 e o CMake 3.22.1. No Windows, esses componentes ficam em **Android Studio → SDK Manager**. Se o Flutter solicitar a aceitação das licenças, execute `flutter doctor --android-licenses`.

No perfil de depuração, o plugin de leitura em voz alta `flutter_tts` ainda gera um aviso sobre a futura migração do plugin Kotlin. A verificação do APK abrangeu o empacotamento e a assinatura. Os passos de demonstração em aparelho abaixo cobrem o comportamento do Bluetooth, da voz, do movimento e das notificações físicas.

### Recursos da versão web

O repositório inclui `web/sqlite3.wasm` e `web/sqflite_sw.js`. O worker foi compilado do pacote `sqflite_common_ffi_web` 1.0.1, e o binário WASM corresponde ao `sqlite3` 2.9.4 fixado no projeto. Em uma atualização desses pacotes, execute o preparo indicativo abaixo na pasta do aplicativo e repita o teste de fechar e reabrir a página na mesma origem.

```powershell
dart run sqflite_common_ffi_web:setup --force --sqlite3-wasm-url=https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.4/sqlite3.wasm
```

### Demonstração em aparelho

Com duas memórias confirmadas, abra **Revisitar memórias**, ative **Agitar para sortear** e confira que também é possível trocar de memória pelo botão. Teste a leitura com uma voz em português instalada. Para BLE, use dois Androids que suportem anúncio e varredura. Até a API 30, o manifesto pede acesso à localização para a varredura. Ative o Bluetooth, abra a busca nos dois e compare os códigos. Para o lembrete, autorize a notificação, escolha um horário próximo e confira a entrega pelo sistema e a desativação nas configurações.

## Origem da consolidação

As branches abaixo foram reunidas e depois removidas. Os commits continuam no histórico da `main`.

| Branch | Ponto integrado | Contribuição |
| --- | --- | --- |
| `main` | `6b7908b` | Fundação do app, identidade visual inicial e navegação. |
| `Atividades` | `9a422ce` | Evolução didática, esquema SQLite anterior e acervo de entregas e relatórios. |
| `dev` | `67b68b2` | Modularização, conversa com Gemma, personalização e visualização 3D. |
| `remake-visual` | `6edcd54` | Interface, componentes, artes e temas. |
| `servidor-navicity` | `4f0250b` | Serviço de cidade, integração com o app e suporte web. |

O primeiro commit de consolidação liga os históricos de `main`, `Atividades` e `servidor-navicity`. Os commits de `dev` e `remake-visual` já pertenciam à ancestralidade da cidade. Os commits seguintes tratam uma responsabilidade por vez.
