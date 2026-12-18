# Projeto Códice

[Galeria](#por-dentro-do-códice) · [Instalação](#como-experimentar-no-windows) · [Sensores](#mapa-e-sensores-no-android) · [Arquitetura](#arquitetura-e-integrações) · [Serviços](#como-ligar-os-serviços-no-powershell) · [Testes](#testes-e-manutenção)

O **Códice** é um diário pessoal acompanhado por uma criatura digital, a **NAVI**. Você registra uma lembrança, confirma o que deseja guardar e vê esse conhecimento aparecer no crescimento da personagem e nas conversas. Na **NAVICity**, a mesma personagem participa de uma cidade simulada com lugares, encontros e afinidades.

Esta é a **`main_atualizada`**, a base de desenvolvimento do TCC. Ela reúne o histórico de `main`, `Atividades`, `dev`, `remake-visual` e `servidor-navicity`. O app que a equipe desenvolve fica em [projeto/aplicativo](../projeto/aplicativo).

| A NAVI e seu crescimento | Escrevendo no Diário | A cidade |
| :---: | :---: | :---: |
| ![Tela inicial com a NAVI e o painel de crescimento](../projeto/documentacao/imagens/navi.webp) | ![Diário em funcionamento, com a NAVI reagindo ao texto escrito](../projeto/documentacao/imagens/diario.webp) | ![Lugares da NAVICity exibidos no app](../projeto/documentacao/imagens/cidade.webp) |

## Por dentro do Códice

| Primeiro acesso | Menu da NAVI |
| :---: | :---: |
| <img src="../projeto/documentacao/imagens/boas-vindas.webp" width="270" alt="Iris apresenta o Códice e oferece criação ou acesso"> | <img src="../projeto/documentacao/imagens/10_menu.webp" width="270" alt="Menu com perfil, importação, Iris e configurações"> |
| Crie sua NAVI ou abra um Códice existente. | Personalize a personagem, importe um modelo ou ajuste os serviços. |

As cinco capturas mostram uma versão anterior do app. Os nomes e acontecimentos da cidade são demonstrativos. Os novos controles de GPS e confirmação presencial ainda não aparecem nelas.

### As expressões da NAVI

A mesma personagem reage à leitura e à conversa. Estas são as seis artes vetoriais do [aplicativo](../projeto/aplicativo/assets/arte).

| Esperando | Lendo | Pensando |
| :---: | :---: | :---: |
| ![NAVI esperando](../projeto/aplicativo/assets/arte/navi_esperando.svg) | ![NAVI lendo](../projeto/aplicativo/assets/arte/navi_lendo.svg) | ![NAVI pensando](../projeto/aplicativo/assets/arte/navi_pensando.svg) |
| **Curiosa** | **Feliz** | **Confusa** |
| ![NAVI curiosa](../projeto/aplicativo/assets/arte/navi_curiosa.svg) | ![NAVI feliz](../projeto/aplicativo/assets/arte/navi_feliz.svg) | ![NAVI confusa](../projeto/aplicativo/assets/arte/navi_confusa.svg) |

Em **Menu → Personalidade**, o nome, o elemento e os traços influenciam a forma de conversar. O perfil também participa da simulação da cidade. Para experimentar a versão tridimensional, use **Importar NAVI** com um modelo VRM e animações FBX compatíveis. A arte vetorial permite começar sem importar arquivos. Consulte o [guia do visualizador](../projeto/aplicativo/README.md) e as [instruções dos recursos locais](../projeto/aplicativo/assets/navi_local/LEIA-ME.md).

### O que muda dos 8 aos 18 anos

| Memórias distintas | Idade da NAVI | Experiência |
| ---: | --- | --- |
| 0 a 29 | 8 a 13 anos | A criança conhece a pessoa pelo Diário. As abas Cidade e Encontros mostram quantas memórias faltam. |
| 30 a 49 | 14 a 17 anos | A cidade abre. A NAVI encontra outras personagens e a pessoa pode acompanhar relatos, dar apelidos e explorar o mapa no Android. |
| 50 ou mais | 18 anos | A Home indica a conclusão da primeira etapa. O diário continua recebendo memórias e a idade para de aumentar. |

A idade acompanha a quantidade atual de textos distintos. Editar uma lembrança pode alterar a contagem se criar ou remover uma repetição. Excluir pode reduzir a idade e fechar novamente as abas. O Diário preserva textos repetidos. Para a idade, textos iguais após normalizar maiúsculas, espaços e pontuação contam uma vez. A conclusão indica o marco de crescimento da personagem.

### Uma tarde na biblioteca

1. Escreva “Marquei uma reunião na biblioteca para sexta-feira” no Diário. Revise as sugestões e mantenha a etiqueta **compromisso**.
2. Confirme a lembrança. A Home atualiza o progresso e a busca do Diário passa a encontrar “biblioteca”.
3. Abra **Conversa** e digite `/agenda`. A consulta mostra os cinco registros mais recentes com a etiqueta. A data exibida é a da escrita. O app ainda não interpreta “sexta-feira” como data de calendário.
4. Experimente `/lembrar biblioteca` para pesquisar por texto ou etiqueta. Use `/ajuda` para consultar os comandos. Os resultados aparecem em uma janela local e ficam fora do histórico do chat.
5. Para uma resposta livre, pergunte “O que eu combinei na biblioteca?”. Nesse modo o app envia ao Ollama configurado o histórico, o perfil, o contexto da cidade e os textos das memórias, inclusive os que não correspondem à pergunta. Configure um destino de confiança antes de usar dados pessoais.

O **Lembrete do Diário** programa um aviso diário de escrita no Android. Os compromissos pesquisados por `/agenda` não geram alarmes individuais.

### Como a cidade continua funcionando

Enquanto o processo Go está ativo, a simulação avança mesmo com o aplicativo fechado. As NAVIs podem sair de uma área, chegar a outra, iniciar ou recusar uma conversa. O servidor considera a personalidade de cada uma. Duas NAVIs podem sair do mesmo encontro com impressões diferentes.

Ao retornar, o app consulta os fatos da sua personagem. Um marcador chamado `cursor` indica de onde continuar a leitura. A Home resume a novidade e o detalhe do encontro reúne o histórico. O apelido escolhido fica no aparelho. Reiniciar o servidor reinicia a simulação em memória.

```mermaid
sequenceDiagram
    participant A as Aplicativo
    participant C as NAVICity
    participant S as Simulação
    A->>C: Registrar personagem ou consultar situação
    C-->>A: Área atual e lugares disponíveis
    loop Enquanto o servidor estiver ativo
        C->>S: Avançar relógio
        S-->>C: Deslocamentos e encontros
    end
    A->>C: Consultar fatos desde o último marcador
    C-->>A: Relatos da NAVI e novo marcador
```

**Iris** aparece como guia e como personagem administradora da cidade. O acesso à configuração da GM depende de credencial administrativa. O uso comum do Diário dispensa essa credencial.

### Encontro entre dois celulares

Use dois Androids com Bluetooth LE, duas NAVIs de pelo menos 14 anos e a mesma instância do servidor. Ambos os aparelhos precisam conseguir procurar e anunciar ao mesmo tempo.

1. Nos dois aparelhos, abra **Encontros → NAVIs por perto** e inicie a busca. Cada busca dura até um minuto e gera outro código.
2. Confira se o código exibido por um aparelho aparece no outro. Toque no NAVI encontrado para ouvir os cliques em Navidês e ler a interpretação. O som depende dos efeitos do sistema.
3. Para registrar o encontro, cada pessoa toca em **Confirmar** na linha do outro código. O app ordena os códigos, calcula um resumo SHA-256 e assina a solicitação com a chave da NAVI. O servidor exige duas personagens diferentes e lados complementares em até 60 segundos.
4. Volte para **Encontros** e atualize após a próxima batida da simulação. Na primeira vez, a afinidade deriva dos perfis. Em reencontros confirmados, cada lado ganha até dois pontos, respeitando o teto de 100. Aguarde mais de dois minutos antes de confirmar um novo par.

A saudação usa o mesmo par de códigos nos dois aparelhos. Ela é uma interpretação local de um sinal curto. A confirmação depende da rede e não comprova distância física. A lista de encontros apresenta impressões em linguagem natural.

### Mapa e sensores no Android

Abra **Cidade → Mapa de descobertas**. Ao visitar um lugar real, toque em **Marcar** junto ao lugar virtual correspondente. Por exemplo, associe a biblioteca do campus à Biblioteca Velha. Em outra visita, toque em **Explorar agora**. O app compara a posição com as marcações e revela as que estiverem a até 100 metros. Uma nova consulta no mesmo local também pode revelar o ponto.

| Recurso | Uso | Limites |
| --- | --- | --- |
| GPS | Marcar e consultar lugares | Pede localização precisa por ação. Espera até 30 segundos por uma leitura de até 10 segundos de idade e precisão declarada de até 40 m. |
| Acelerômetro | Agitar para sortear outra lembrança | Ativação opcional em Revisitar memórias. Há um botão para o mesmo sorteio. |
| Barômetro | Pressão do ambiente em hPa | Requer barômetro físico. |
| Giroscópio | Velocidade de giro no eixo Z em rad/s | Mede rotação. |
| Magnetômetro | Campo magnético no eixo X em µT | A leitura de um eixo não indica o norte. |
| Bluetooth LE | Anunciar e localizar códigos temporários | Requer permissões de dispositivos próximos ou localização nas versões antigas do Android. |

O painel **Sensores ao vivo** usa leituras temporárias. Ele desliga ao pausar o app ou fechar o mapa. As marcações GPS permanecem no cofre da instalação, compartilhadas pelos perfis locais. A lixeira remove a marcação e sua descoberta. O servidor não recebe as coordenadas. O mapa atual é uma lista de destinos com distâncias aproximadas. A associação com lugares reais é manual.

## Como experimentar no Windows

Instale o Flutter e o Android Studio com o Android SDK. A compilação foi verificada com Flutter 3.50.2, Dart 3.14.2 e JDK 21. O guia técnico lista os componentes usados no Android. Inicie um emulador pelo **Device Manager** ou conecte um Android com depuração USB. No PowerShell, execute o bloco a partir da pasta em que deseja baixar o projeto.

```powershell
git clone --branch main_atualizada https://github.com/RamonCout0/Projeto-Codice.git
Set-Location Projeto-Codice/projeto/aplicativo
flutter doctor
flutter pub get
flutter devices
flutter run
```

Quem já clonou o repositório pode executar `git fetch origin` e `git switch main_atualizada` antes de entrar em `projeto/aplicativo`. No Android Studio, abra essa pasta, que contém o `pubspec.yaml`. Para usar o navegador no PC, execute `flutter run -d chrome --web-port 8090`. Mantenha a mesma porta para reabrir o mesmo diário web.

Na tela de abertura, toque em **já tenho um códice** e depois em **entrar sem conta**. O Diário funciona localmente. Conta, conversa com IA e simulação da cidade têm serviços próprios, descritos abaixo.

## O que já funciona

| Recurso | Como a pessoa usa | Onde funciona |
| --- | --- | --- |
| Diário e memórias | Escreve pelo menos cinco palavras, ajusta as etiquetas e confirma. Pelo contador de memórias, busca por texto ou etiqueta, edita ou exclui um registro. | Android e web, com SQLite local |
| Crescimento | A NAVI começa aos oito anos e cresce a cada cinco memórias distintas confirmadas, até os dezoito. A Home acompanha as alterações do Diário. | Android e web |
| Revisitar memórias | No arquivo de memórias, abre o ícone do livro para ouvir o texto ou sortear outra lembrança. No Android pode ativar o gesto de agitar. | Leitura conforme as vozes disponíveis no dispositivo. Gesto com acelerômetro |
| Lembrete de escrita | Em **Configurações → Lembrete do Diário**, escolhe um horário, altera ou desativa o aviso. O Android pode ajustar o instante de entrega para economizar bateria. | Android, com permissão para notificações |
| Perfil e aparência | Escolhe o nome, o elemento e os traços da NAVI. Pode usar tema claro, noturno ou o tema do aparelho. | Android e web |
| Conversa | A NAVI conversa em português com personalidade, memórias e contexto da cidade. A resposta aparece à medida que o modelo a produz. | Requer Ollama com Gemma no computador ou servidor configurado |
| NAVI em 3D | Importa um modelo VRM e animações compatíveis. O pacote do projeto também inclui a arte vetorial da personagem. | Android e web, conforme o formato e os recursos do aparelho |
| NAVICity e Iris | Explora lugares, lê acontecimentos e consulta encontros, afinidade e apelidos. A configuração da Iris, GM da cidade, exige credencial administrativa. | Requer o servidor Go |
| Encontro presencial | Em **Encontros → NAVIs por perto**, dois participantes iniciam a busca e comparam os códigos que aparecem. Os códigos mudam a cada busca. | Dois Androids compatíveis com busca e anúncio Bluetooth LE |
| Conta e sessão | Cadastro, login e perfil utilizam a API de contas. O app pode restaurar a sessão de quem escolheu mantê-la. | Requer a API Node. Na web, a persistência de segredos requer contexto seguro |

## Onde fica cada parte

| Pasta | Responsabilidade |
| --- | --- |
| [Aplicativo Flutter](../projeto/aplicativo) | Código, testes, assets e projetos de plataforma Android e web. |
| [Inicialização e navegação](../projeto/aplicativo/lib/app) | Montagem do app, provedores, rotas e navegação independente por aba. |
| [Código compartilhado](../projeto/aplicativo/lib/core) | Tema, componentes usados em várias telas e armazenamento de credenciais. |
| [Funcionalidades](../projeto/aplicativo/lib/funcionalidades) | Início, Diário, conversa, NAVI, cidade, encontros, conta e configurações. Cada pasta reúne o código daquele recurso. |
| [Serviço de contas](../projeto/servicos/contas) | API Node de cadastro, login, sessão e perfil. |
| [Servidor da NAVICity](../projeto/servicos/navicity) | Simulação em Go, API da cidade, administração da Iris e servidor do app web. |
| [Ferramentas](../projeto/ferramentas) | Geração da arte vetorial e código JavaScript do visualizador 3D. |
| [Documentação do projeto](../projeto/documentacao) | Decisões, rastreabilidade do e-book, histórico técnico e imagens do app. |
| [Arquivo acadêmico](../projeto/atividades) | Exercícios executáveis e relatórios organizados por tema, em um projeto Flutter próprio. |

## Como ler o código

Para acompanhar uma funcionalidade inteira, siga uma memória desde o toque na tela até sua recuperação.

1. **A tela** recolhe o texto e confirma com a pessoa. [Tela do Diário](../projeto/aplicativo/lib/funcionalidades/diario/apresentacao/diario_tela.dart)
2. **O estado** coordena as operações assíncronas e avisa as telas que usam o Diário via Provider. [Estado do Códice](../projeto/aplicativo/lib/funcionalidades/diario/estado/estado_codice.dart)
3. **O modelo** representa a lembrança e converte seus campos para a tabela. [Modelo Memoria](../projeto/aplicativo/lib/funcionalidades/diario/modelos/memoria.dart)
4. **O repositório** abre o banco, migra os dados antigos e executa as consultas. A tela de busca usa o mesmo repositório que alimenta a Home e a conversa. [Implementação SQLite](../projeto/aplicativo/lib/funcionalidades/diario/dados/memorias_sqlite.dart)

A equipe adotou a organização por funcionalidade e a divisão entre apresentação, estado, modelo e acesso a dados tratadas no material do professor Gracon Lima. O guia relaciona os assuntos das 410 páginas com exemplos do ZIP e decisões do Códice. [Material da disciplina aplicado ao TCC](../projeto/documentacao/arquitetura-e-referencias.md)

## Arquitetura e integrações

```mermaid
flowchart TD
    UI["Telas Flutter"] --> P["Estado com Provider"]
    P --> D["Repositório do Diário"]
    D --> DB["SQLite local"]
    P --> A["Contas em Node.js"]
    P --> C["NAVICity em Go"]
    P --> O["Ollama e Gemma"]
    UI --> H["Sensores e canais Android"]
    H --> K["Cofre local das marcações"]
```

| Componente | Contrato principal | Quando é necessário |
| --- | --- | --- |
| [Contas](../projeto/servicos/contas/servidor.mjs) | `POST /auth/registro`, `POST /auth/login`, `GET /perfil` e `PUT /perfil` | Cadastro, autenticação JWT e perfil da conta. A API deriva o hash da senha com scrypt e sal aleatório. |
| [Cliente da cidade](../projeto/aplicativo/lib/funcionalidades/navicity/dados/api_navicity.dart) | `POST /navis`, `GET /cidade`, `GET /fatos?desde=N` | Identidade da NAVI e histórico com assinatura Ed25519. O servidor verifica o horário da requisição. |
| [API de encontros](../projeto/servicos/navicity/internal/api/api.go) | `POST /encontros/{par}/{lado}` | Duas confirmações assinadas vinculam a interação presencial à simulação. |
| [Administração](../projeto/servicos/navicity/README.md) | `GET /saude` e `GET/PUT /gm/iris` | Saúde pública do serviço. A configuração da Iris exige um token separado. |
| [Conversa](../projeto/aplicativo/lib/funcionalidades/conversa/dados/conversa_gemma.dart) | Modelo configurado no Ollama | Respostas livres em português, exibidas gradualmente. |
| [Assistente local](../projeto/aplicativo/lib/funcionalidades/conversa/dados/assistente_local.dart) | Pesquisa sobre memórias já carregadas | Consultas sem rede. Funciona também ao entrar sem conta. |

### Se algo não funcionar

| Sintoma | Primeira verificação |
| --- | --- |
| Flutter não encontra `lib/main.dart` | Confirme que o terminal está em `projeto/aplicativo` e que a pasta contém `pubspec.yaml`. |
| Cidade pede mais memórias | Confira o contador do Diário. A abertura ocorre com 30 textos distintos guardados. |
| Cidade indisponível | Teste `http://127.0.0.1:8080/saude` no computador, confira o relógio do celular e refaça o encaminhamento USB. |
| Conta funciona e conversa falha | Confira o endereço do Ollama e execute `ollama list` no computador. Verifique se o modelo selecionado existe. |
| GPS não localiza | Autorize localização precisa e tente ao ar livre. A lista de lugares depende de uma cidade conectada. |
| Sensor permanece sem leitura | Confira se há suporte físico. Emuladores podem oferecer somente parte dos sensores. |
| Aparelhos se encontram mas o relato não chega | Confira a versão do servidor, o intervalo entre confirmações e se ambos tocaram no código correto. Atualize a lista. |

## Como ligar os serviços no PowerShell

Execute cada bloco em um terminal próprio, começando na raiz do repositório. Esta configuração de desenvolvimento usa a porta **8081 para contas**, **8080 para a cidade** e **11434 para o Ollama**. Use Node.js para a API de contas e Go 1.27.4 para a NAVICity.

**Terminal 1 · Contas**

```powershell
$env:PORT = "8081"
node projeto/servicos/contas/servidor.mjs
```

**Terminal 2 · Cidade**

```powershell
Set-Location projeto/servicos/navicity
$env:NAVICITY_ENDERECO = "127.0.0.1:8080"
go run ./cmd/navicity-server
```

**Terminal 3 · Aplicativo Android**

```powershell
adb reverse tcp:8081 tcp:8081
adb reverse tcp:8080 tcp:8080
adb reverse tcp:11434 tcp:11434
Set-Location projeto/aplicativo
flutter run --dart-define=CODICE_API_URL=http://localhost:8081 --dart-define=NAVICITY_URL=http://localhost:8080 --dart-define=OLLAMA_URL=http://localhost:11434
```

O comando `adb` faz parte do Android SDK Platform Tools. Para a conversa, inicie o Ollama no PC e baixe o modelo com `ollama pull gemma3:1b`. Para servir o Flutter web e repassar a conversa pela mesma origem, use o procedimento do servidor web. [Guia da NAVICity e da versão web](../projeto/servicos/navicity/README.md)

## Dados e limites

- O arquivo **codice_memorias.db** usa o esquema v2. A tabela **memorias** guarda identificador, texto, etiquetas, data de criação e texto normalizado para busca. A tabela **migracoes** registra a importação do formato antigo. No Android o banco usa o SQLite da plataforma. Na web usa SQLite WebAssembly, com persistência em IndexedDB por origem.
- O diário pertence à instalação ou ao perfil do navegador. Quem utiliza a conversa permite que o app envie os textos do Diário e o contexto da conversa ao endereço do Ollama configurado. A NAVICity recebe os dados usados na simulação e na identificação da personagem.
- O banco do Diário usa SQLite convencional. As credenciais têm um mecanismo próprio. No Android o app usa armazenamento seguro da plataforma. Na web, em contexto seguro, ele migra as antigas entradas locais para o cofre. Uma página HTTP comum mantém os novos segredos durante a sessão da aba.
- O servidor da cidade mantém a simulação em memória. Ao reiniciar o serviço, a simulação recomeça. As memórias do Diário continuam no cliente.
- Modelos VRM e animações de terceiros são importados pela equipe conforme suas licenças. [Orientações sobre os modelos](../projeto/aplicativo/assets/navi_local/LEIA-ME.md)

## Roteiro de demonstração

1. Entre sem conta, abra **Diário** e escreva “Hoje visitei a biblioteca do campus”. Confirme e abra o contador de memórias.
2. Procure por “biblioteca”, edite a lembrança e acrescente a etiqueta “campus”. Busque pela nova etiqueta.
3. Feche o app por completo e abra novamente no mesmo dispositivo. Confira o texto editado e a contagem na Home.
4. Abra o ícone de livro para ouvir o registro. Com duas memórias, experimente o sorteio. Num Android com sensor, ative o gesto de agitar.
5. Com 30 memórias distintas e os serviços ligados, mostre uma conversa e um acontecimento da cidade. Para demonstrar presença física, abra a busca nos dois Androids por até um minuto.

## Testes e manutenção

```powershell
Set-Location projeto/aplicativo
flutter analyze
flutter test
flutter build apk --debug
flutter build web --release --no-web-resources-cdn
```

A suíte cobre a lógica de progressão, a migração de um banco real v1, a reabertura do SQLite, o CRUD, a busca, a navegação e clientes HTTP. A documentação técnica explica como executar os testes que dependem de uma NAVICity ativa e como regenerar os recursos da versão web. [Arquitetura e verificação](../projeto/documentacao/arquitetura-e-referencias.md)

A partir da raiz, execute `node --test projeto/servicos/contas/servidor.test.mjs` para a API de contas. Dentro de `projeto/servicos/navicity`, execute `go test ./...` para os testes do servidor. A licença do projeto está em [projeto/LICENSE](../projeto/LICENSE).

**Equipe** · Ramon Couto Santo e Aaron Guerra Goldberg · Desenvolvimento para Dispositivos Móveis, IFRN Campus Natal-Central.
