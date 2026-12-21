# Projeto Códice

[Estabilização da versão atual](../projeto/documentacao/ESTABILIZACAO.md) · [Testes pendentes](../projeto/documentacao/ROTEIRO.md#validação-antes-de-publicar)

**NAVI • Nuvem Assistencial de Virtualização Interativa**

A NAVI sabe explicar as regras do basquete. Para saber que **você** joga aos sábados, precisa que você conte. Essa diferença guia o Códice, um diário pessoal em Flutter com uma companheira digital que cresce dos 8 aos 18 anos e participa de uma cidade simulada.

**Você decide o que ensinar.** Uma nota pode ficar no Diário sem influenciar a personagem. Quando marca uma lembrança como pessoal, ela passa a contar para o crescimento e pode ser sugerida em conversas.

[Trocar de celular](#levar-sua-navi-para-outro-aparelho) · [Pedidos](#pedidos-em-português) · [Atalhos](#atalhos-do-android) · [Ver as telas](#por-dentro-do-códice) · [Experimentar no Windows](#como-experimentar-no-windows) · [Serviços](#como-ligar-os-serviços-no-powershell) · [Responsabilidades](#responsabilidades) · [Testes](#testes-e-manutenção)

> **[Roteiro do Códice • escopos 1 e 2](../projeto/documentacao/ROTEIRO.md)** reúne a visão original, as entregas em aberto, as decisões de produto e as sugestões da equipe. Esta página descreve a versão atual da branch `main_atualizada`, em desenvolvimento para Android e web.

## Primeiros cinco minutos

1. **Conheça a Iris.** Na abertura, toque em **Conhecer o Códice com Iris**. São 12 missões interativas, com desafios e dicas para tentar de novo. Reabra em **Menu → Guia da Iris**.
2. **Entre sem conta.** Escolha **já tenho um códice → entrar sem conta**. Em **Personalidade**, escolha como chamar sua NAVI e configure elemento e traços.
3. **Experimente os dois tipos de registro.** Salve “Preciso comprar uma bola de basquete” como nota. Depois escreva “Eu jogo basquete aos sábados com amigos” e marque **Ensinar à NAVI**. O Diário contém dois textos e o crescimento registra um aprendizado.
4. **Confira a diferença.** Na Conversa, use `/lembrar basquete` para consultar os dois registros. Depois, `/aprendi` lista até cinco memórias pessoais e o total de aprendizados distintos. Os comandos locais funcionam sem o Ollama.
5. **Puxe assunto.** Toque na pergunta do dia na Home para abrir o Diário ou digite `/pergunta` na Conversa. O tema varia com o dia, as etiquetas pessoais e os registros ensinados.

### 🎮 Treine com a Iris

Você pode começar antes de fazer login. Toque numa resposta e leia a dica da Iris. Acertou? Avance para a próxima missão pendente ou use o **mapa** no alto da tela para ir direto ao assunto que interessa. Quando abrir o guia pelo menu do app, você também pode ir da missão concluída à tela correspondente, respeitando os bloqueios por idade.

| Missões | O que você experimenta |
| --- | --- |
| 01 a 03 • Primeiro contato | Explore como visitante, conheça a personalidade e aprenda a guardar um hobby como memória. |
| 04 a 06 • Conversa | Encontre uma nota, escolha o que enviar à IA e revise um ditado antes de falar com a NAVI. |
| 07 e 08 • Celular | Teste frases no Laboratório da Iris e expanda o catálogo dos 14 atalhos Android. Descubra como proteger o acesso e o que guardar antes de trocar de aparelho. |
| 09 a 12 • Crescimento | Arraste o simulador até 30 aprendizados para ver a cidade abrir e até 50 para chegar aos 18 anos. Aprenda a conferir um encontro e a mudar a escala do avatar. |

O treino usa situações fictícias. Acertar uma missão não grava ensinamentos, abre permissões ou desbloqueia a cidade real. A etapa atual e as conquistas ficam no aparelho, compartilhadas entre os usuários desse dispositivo, fora da cópia do Diário. Depois das 12 missões, escolha **Ver conquista**. Você pode rever etapas pelo mapa ou selecionar **Jogar de novo** para zerar apenas o treino.

| O primeiro desafio | Mapa de missões | Simulador aos 15 anos |
| :---: | :---: | :---: |
| ![Iris explica o treino e oferece duas escolhas](../projeto/documentacao/imagens/iris_inicio.webp) | ![Mapa com progresso e temas das missões](../projeto/documentacao/imagens/iris_mapa.webp) | ![Simulação de 35 aprendizados com acesso à cidade](../projeto/documentacao/imagens/iris_simulador.webp) |

### Já usava outra versão?

Os textos antigos permanecem no Diário sem conta. Para levá-los à sua conta, siga as instruções de troca de celular abaixo. A idade agora considera somente registros com a etiqueta **pessoal**. Se nenhum estiver marcado, a NAVI volta aos 8 anos. Uma etiqueta antiga com esse nome também conta. Para revisar, abra o contador de memórias e escolha **Opções da memória → Editar → Ensinar à NAVI**. Desmarcar, editar ou excluir pode reduzir a idade e fechar as abas sociais. O recálculo preserva o conteúdo dos outros registros.

## Proteção e troca de celular

Abra **Menu → Privacidade e conta**. O login identifica sua conta no servidor. O bloqueio protege a abertura no Android. A cópia protegida leva as memórias de um aparelho para outro.

### Bloqueio no Android

No Android 11 ou superior, ative **Bloquear ao sair do app** e confirme no sistema. Há também um botão para bloquear imediatamente. O Android oferece digital ou rosto quando classificados como biometria forte e cadastrados no dispositivo. Também aceita o PIN, padrão ou senha de desbloqueio. A disponibilidade depende do aparelho.

- O Códice recebe o resultado da autenticação. O aplicativo não cria um cadastro próprio de digitais ou rostos.
- A proteção vale para o aplicativo neste aparelho. Outras pessoas com credenciais de desbloqueio cadastradas também podem abri-lo. A preferência não é transferida ao trocar de celular.
- A tela é ocultada ao passar para segundo plano. O Android recebe a opção de proteção contra captura enquanto o bloqueio está habilitado. O conteúdo dos registros também é cifrado no SQLite.

### Exportar e apagar registros

Em **Menu → Privacidade e conta → Seus registros**, escolha a operação pelo destino dos dados. A missão 8 do guia explica cada opção sem tocar no seu Diário.

| Controle | Consequência |
| --- | --- |
| Exportar Diário em JSON | Gera um arquivo legível com textos, datas e etiquetas, inclusive notas privadas. Proteja o destino. Para trocar de aparelho use a cópia protegida. |
| Apagar Diário local | Após confirmação, remove os registros do espaço atual. A NAVI volta aos 8 anos. O perfil, a conversa, outros Diários e a cópia no servidor permanecem. |
| Excluir cópia do servidor | Exige sessão e confirmação da versão atual. Remove o pacote da conta e preserva o Diário do aparelho. Se outra pessoa ou aparelho atualizar a cópia durante a confirmação, o servidor recusa a exclusão. |

### Levar sua NAVI para outro aparelho

**Antes de trocar**, mantenha o celular antigo disponível. Ambos precisam apontar para o mesmo serviço de contas atualizado. O servidor precisa conservar a pasta de dados entre execuções.

1. No celular antigo, entre com usuário e senha. Se usava uma versão anterior ou o modo sem conta, abra **Privacidade e conta → Importar Diário sem conta** antes de escrever no diário da conta. Confira a quantidade e importe apenas se os registros forem seus. Os originais continuam acessíveis no espaço sem conta.
2. Escolha **Salvar cópia protegida**. Na primeira vez, guarde a chave de 43 caracteres em um gerenciador de senhas e confirme a chave. Revise os dados e conclua. Faça uma nova cópia depois de alterações importantes.
3. No celular novo, entre na mesma conta e abra **Privacidade e conta → Restaurar cópia** antes de escrever. Informe a chave, confira a data e a quantidade e confirme. O app exige um Diário vazio para evitar sobrescrita.
4. Confira nome, perfil, registros, idade e vínculos disponíveis. Ative novamente o bloqueio. Preserve o aparelho antigo até terminar a conferência.

**Guarde a chave separadamente.** A senha de login não recupera uma chave perdida. O envio é manual. A versão mais recente substitui a anterior, e a API rejeita uma atualização se outra cópia tiver sido gravada enquanto você confirmava.

| Informação | Como é recuperada |
| --- | --- |
| Nome, elemento, traços e gostos da NAVI | O login consulta o perfil gravado na conta. |
| Diário, notas locais, etiquetas e datas | A cópia inclui os registros, inclusive os que não foram ensinados à IA. A idade é recalculada. |
| Apelidos e identidade de assinatura da cidade | Incluídos quando disponíveis. Para retomar o mesmo personagem social, use o mesmo servidor da NAVICity. O servidor precisa conservar os dados da cidade. |
| Conversas temporárias, configurações do aparelho, GPS, login, dados biométricos e modelos 3D | Ficam fora da cópia. O histórico da sociedade também não é arquivado nesse pacote. |

### Atalhos do Android

Em **Privacidade e conta → Atalhos do celular**, escolha quais ações aparecem em **Conversa → Mais opções**. Os ajustes são locais ao aparelho. O botão de permissões abre os controles do Android. Ocultar um atalho não revoga permissões já concedidas.

| Objetivo | Como experimentar |
| --- | --- |
| Organizar o dia | Use o rascunho como título de calendário ou rótulo de alarme. Para o temporizador, digite de 1 a 1440 minutos. O atalho de foco abre uma sessão de 25 minutos no relógio. |
| Entrar em contato | Com o rascunho vazio, escolha um telefone no seletor do sistema. Confira o número e abra o discador. Para SMS ou e-mail, escreva o texto e escolha o destinatário no aplicativo externo. |
| Encontrar um local | Digite um endereço e abra a pesquisa no aplicativo de mapas. |
| Guardar ou consultar algo | Compartilhe a nota pelo seletor de aplicativos ou abra um link completo iniciado por `https://`. |
| Usar o aparelho | Abra a câmera, consulte o percentual de bateria ou abra os ajustes de som. As fotos da câmera permanecem fora do Códice. |

Cada ação exige um toque. Um aplicativo externo pode ignorar campos preenchidos ou estar ausente. Confira a conclusão nele. O contato escolhido vira texto editável, que pode ser apagado antes de usar. Enviar esse rascunho à IA compartilha o conteúdo com o servidor configurado.

### Pedidos em português

Na aba **Conversa**, escreva ou dite uma frase. Para praticar primeiro, abra **Guia da Iris → Mapa de missões → Missão de foco**. No laboratório, escolha um exemplo ou escreva seu próprio pedido e toque em **Simular pedido**. O treino mostra o resultado sem acionar aplicativos.

| Laboratório da Iris • missão 7 | Voz em turnos • Android |
| :---: | :---: |
| <img src="../projeto/documentacao/imagens/iris_comandos.webp" width="275" alt="Prévia de um treino agendado para amanhã no simulador"> | <img src="../projeto/documentacao/imagens/voz_turnos.webp" width="275" alt="Explicação sobre o microfone e botão para iniciar a conversa"> |

| Experimente dizer ou escrever | O que acontece |
| --- | --- |
| “NAVI, amanhã tenho prova de matemática às 14:30” | Mostra título e data local. Ao confirmar, abre o calendário com duração inicial de uma hora. Revise e salve no calendário. |
| “Me acorde às sete e meia” | Propõe a próxima ocorrência no relógio. Se o dia solicitado não coincidir, sugere usar o calendário. |
| “Timer de 10 minutos” ou “modo foco” | Prepara 10 ou 25 minutos. “Estou muito cansado hoje” oferece uma pausa de cinco minutos. |
| “Como chegar em Natal?” ou “abrir https://example.org” | Oferece abrir o mapa ou um endereço HTTPS. |
| “Escolher contato” ou “ligar para (84) 99999-9999” | Abre o seletor de telefone ou o discador. Confira o número antes de ligar. |
| “Preparar SMS Cheguei!”, “preparar e-mail Reunião” ou “compartilhar nota Lista de livros” | Preenche o texto. Escolha o destinatário e conclua no outro aplicativo. |
| “Abra a câmera”, “ajustar som” ou “ver bateria” | Abre a câmera, os ajustes ou consulta a carga. |
| “Como foi minha semana?” ou `/rotina` | Mostra temas de registros pessoais escritos em pelo menos dois dias diferentes entre hoje e os seis dias anteriores. As datas indicam quando você escreveu, sem comprovar que praticou um hábito. |
| “O que você fez enquanto eu estava fora?” | Lê o último relato disponível da NAVICity. A NAVI não mede sua ausência. |
| “Minha agenda” ou “o que você aprendeu?” | Consulta os registros do Diário no próprio aparelho. O calendário do Android não é lido. |

**O que sai do aparelho?** Pedidos reconhecidos usam regras locais e seguem as preferências dos atalhos. Para abrir outra aplicação, confirme a prévia. Cancelar preserva o rascunho. O Códice não verifica se o evento foi salvo ou se o alarme foi criado. Frases fora dos formatos reconhecidos podem seguir para a conversa livre no Ollama. Evite digitar informações confidenciais para testar um comando. O ditado e a síntese podem usar serviços de rede do aparelho.

## Inteligência, memória e voz

| Recurso | O que acontece | O que você controla |
| --- | --- | --- |
| Conhecimento geral | O Gemma roda no computador ou servidor com Ollama. Pode usar o que aprendeu no treinamento. | Configure o destino. Um servidor local pode operar sem internet após a instalação, mas o celular precisa alcançá-lo. |
| Conhecimento pessoal | O app sugere até seis registros pessoais, priorizando palavras em comum, data e temas como hobbies, valores e orientações. | Revise a seleção antes do envio. É possível desmarcar tudo ou cancelar. |
| Crescimento | Cinco textos pessoais distintos equivalem a um ano. Respostas do modelo, tempo online, passos e eventos da cidade não somam idade. | Só a confirmação de um registro pessoal ou sua edição muda essa contagem. |
| Comportamento | As instruções pedem curiosidade na infância, opiniões próprias na adolescência e iniciativa na fase adulta. | O perfil é configurável. A resposta pode variar porque depende do modelo. A IA não é retreinada com o Diário. |
| Aparência | A escala da NAVI aumenta na Home. Aos 18, o controle no canto do palco permite escolher a escala infantil, adolescente ou adulta. | A preferência visual fica salva no aparelho e não altera a idade. |

### Conversar por voz e usar os aplicativos do Android

Na aba **Conversa**, os controles ficam acima do campo de texto. O rascunho pode seguir caminhos independentes.

| Controle | Como usar |
| --- | --- |
| Voz em turnos | Com o rascunho vazio, toque nas ondas sonoras e em **Iniciar conversa**. Revise cada frase e toque em **Enviar e ouvir**. Para uma ação, **Revisar pedido** encerra a sessão e devolve o comando à Conversa. |
| Microfone | Aceite abrir o reconhecimento de fala em português brasileiro. A transcrição é anexada ao rascunho para revisão. O Android pode usar a rede mesmo com a preferência por reconhecimento local. |
| Marcador | Guarde um rascunho de pelo menos cinco palavras no Diário. A caixa **Ensinar à NAVI** define se ele conta para o crescimento. Não é preciso enviar ao chat. |
| Enviar | Envie texto ao modelo ou execute um comando local. Enviar uma mensagem não cria uma memória automaticamente. |
| Alto-falante | Ouça ou interrompa a última resposta. A síntese do aparelho usa português brasileiro e ajusta altura e velocidade pela idade. Timbre e qualidade dependem das vozes instaladas. O avatar acompanha o período da fala. |
| Mais opções | Escolha um dos [14 atalhos do Android](#atalhos-do-android) habilitados. Confira os dados antes de concluir a ação no aplicativo de destino. |
| Limpar conversa | Com o teclado recolhido, use o ícone no palco depois de uma conversa. A ação limpa o histórico da tela e preserva o Diário. Não remove dados que já chegaram ao servidor. |

O ditado e os atalhos de aplicativos são exclusivos do Android. A leitura em voz alta depende do suporte do dispositivo. Em **Voz em turnos**, a leitura termina antes de o microfone reabrir. Cancele o ditado ou pare a leitura para pausar. Feche a tela para sair. Consultas ao Diário podem ler dados pessoais em voz alta.

## Por dentro do Códice

| A NAVI e seu crescimento | Escrevendo no Diário | A cidade |
| :---: | :---: | :---: |
| ![Tela inicial com a NAVI e o painel de crescimento](../projeto/documentacao/imagens/navi.webp) | ![Diário em funcionamento, com a NAVI reagindo ao texto escrito](../projeto/documentacao/imagens/diario.webp) | ![Lugares da NAVICity exibidos no app](../projeto/documentacao/imagens/cidade.webp) |

| Primeiro acesso | Menu da NAVI |
| :---: | :---: |
| <img src="../projeto/documentacao/imagens/boas-vindas.webp" width="270" alt="Iris apresenta o Códice e oferece criação ou acesso"> | <img src="../projeto/documentacao/imagens/10_menu.webp" width="270" alt="Menu com perfil, importação, Iris e configurações"> |
| Crie sua NAVI ou abra um Códice existente. | Personalize a personagem, importe um modelo ou ajuste os serviços. |

| Conversa | Encontros | Privacidade e conta |
| :---: | :---: | :---: |
| ![Conversa com o campo de rascunho e controles de voz](../projeto/documentacao/imagens/conversa.webp) | ![Lista de NAVIs conhecidas e busca por proximidade](../projeto/documentacao/imagens/encontros.webp) | ![Resumo do Diário e orientação de acesso para visitantes](../projeto/documentacao/imagens/privacidade.webp) |

As 15 imagens foram geradas pelo [teste de capturas](../projeto/aplicativo/test/capturas/capturas_test.dart) no tema noturno. A cidade e o Diário usam dados fictícios. Na Home, os 30 aprendizados da Frost equivalem a 14 anos. Os 35 do simulador pertencem apenas ao exercício. A tela de privacidade mostra o modo visitante fora do Android. Os controles nativos dependem do aparelho.

### Vida da NAVI

Na **Home**, role até **Vida da NAVI**. A primeira aba explica como as histórias que você ensinou se relacionam. A segunda conta o que a personagem viveu na NAVICity.

| Nosso vínculo | Meu diário |
| :---: | :---: |
| <img src="../projeto/documentacao/imagens/vinculo.webp" width="285" alt="Frost aos 14 anos com a expressão de alegria e uma pergunta sobre música"> | <img src="../projeto/documentacao/imagens/caderno.webp" width="285" alt="Caderno de Frost com dois episódios da Biblioteca Velha e seus números de origem"> |

**Experimente com música.** Guarde “Eu toco violão com meu avô” e “Aprendi uma canção nova no piano” como ensinamentos. Em **Nosso vínculo**, expanda **música** para rever os dois textos e as datas. O tema aparece como recorrente. Em Conversa, pergunte sobre música e confira quais lembranças foram sugeridas antes de enviar. O sistema usa um vocabulário local de nove temas. Palavras com mais de um significado podem sugerir relações incorretas.

- **Dias compartilhados.** O painel conta os dias de registros pessoais distintos. Dois textos no mesmo dia podem gerar dois aprendizados e um dia de convivência. Não existe penalidade por ausência. No aniversário de um registro de outro ano, abra **Neste dia, em outro ano** para rever a lembrança mais recente da data.
- **Mudança de opinião.** “Eu gosto de tocar violão” e “Eu não gosto mais de tocar violão” geram um convite à revisão. O reconhecimento cobre frases simples com o mesmo complemento. Em **Revisar memórias**, você decide se mantém, altera ou exclui o registro. As duas versões continuam contando enquanto forem ensinamentos distintos.
- **Expressão.** O último episódio narrado pode indicar curiosidade, alegria, surpresa, carinho ou reflexão. Antes dos episódios, o painel usa os dias compartilhados. A expressão é simulada e alguns estados usam a mesma arte.
- **Caderno da personagem.** A partir dos 14 anos, o aplicativo transforma acontecimentos disponíveis na cidade em páginas com horário da simulação, reflexão e número do evento. Duas ou mais conversas com aumento de afinidade no mesmo local podem gerar uma preferência. O local com mais conversas positivas ganha destaque. Isso orienta a conversa e não controla a movimentação no servidor.

O caderno é reconstruído com os eventos disponíveis. Perder a pasta da cidade ou ultrapassar a retenção pode remover histórias. A cópia protegida do Diário pessoal não guarda páginas da cidade. Ler um relato ou ganhar afinidade não aumenta a idade.

### As expressões da NAVI

A mesma personagem reage à leitura e à conversa. Estas são as seis artes vetoriais do [aplicativo](../projeto/aplicativo/assets/arte).

| Esperando | Lendo | Pensando |
| :---: | :---: | :---: |
| ![NAVI esperando](../projeto/aplicativo/assets/arte/navi_esperando.svg) | ![NAVI lendo](../projeto/aplicativo/assets/arte/navi_lendo.svg) | ![NAVI pensando](../projeto/aplicativo/assets/arte/navi_pensando.svg) |
| **Curiosa** | **Feliz** | **Confusa** |
| ![NAVI curiosa](../projeto/aplicativo/assets/arte/navi_curiosa.svg) | ![NAVI feliz](../projeto/aplicativo/assets/arte/navi_feliz.svg) | ![NAVI confusa](../projeto/aplicativo/assets/arte/navi_confusa.svg) |

Em **Menu → Personalidade**, o nome, o elemento e os traços influenciam a forma de conversar. O perfil também participa da simulação da cidade. Para experimentar a versão tridimensional, use **Importar NAVI** com um modelo VRM e animações FBX compatíveis. A arte vetorial permite começar sem importar arquivos. Consulte o [guia do visualizador](../projeto/aplicativo/README.md) e as [instruções dos recursos locais](../projeto/aplicativo/assets/navi_local/LEIA-ME.md).

### O que muda dos 8 aos 18 anos

| Memórias pessoais distintas | Idade da NAVI | Experiência |
| ---: | --- | --- |
| 0 a 14 | 8 a 10 anos | **Descoberta** • Perguntas simples e exemplos concretos. |
| 15 a 29 | 11 a 13 anos | **Exploração** • Comparação de ideias e interesses. |
| 30 a 39 | 14 a 15 anos | **Amizades** • Cidade e Encontros são liberados. A NAVI pode comentar os episódios vividos. |
| 40 a 49 | 16 a 17 anos | **Escolhas** • Ela é incentivada a explicar preferências e discordar com respeito. |
| 50 ou mais | 18 anos | **Autonomia** • Ela pode sugerir alternativas e explicar opiniões. O Diário continua recebendo memórias. |

As cinco etapas orientam as respostas do modelo. O comportamento pode variar. As regras de desbloqueio e idade são calculadas pelo aplicativo.

A idade acompanha a quantidade atual de textos pessoais distintos. Editar uma lembrança pode alterar a contagem se criar ou remover uma repetição. Excluir pode reduzir a idade e fechar novamente as abas. O Diário preserva textos repetidos. Para a idade, textos iguais após normalizar maiúsculas, espaços e pontuação contam uma vez. A conclusão indica o marco de crescimento da personagem.

### Uma tarde na biblioteca

1. Escreva “Marquei uma reunião na biblioteca para sexta-feira” no Diário. Revise as sugestões e mantenha a etiqueta **compromisso**.
2. Marque **Ensinar à NAVI** e confirme a lembrança. A Home atualiza o progresso e a busca do Diário passa a encontrar “biblioteca”.
3. Abra **Conversa** e digite `/agenda`. A consulta mostra os cinco registros mais recentes com a etiqueta. A data exibida é a da escrita. O app ainda não interpreta “sexta-feira” como data de calendário.
4. Experimente `/lembrar biblioteca` para pesquisar por texto ou etiqueta. Use `/ajuda` para consultar os comandos. Os resultados aparecem em uma janela local e ficam fora do histórico do chat.
5. Para uma resposta livre, pergunte “O que eu combinei na biblioteca?”. Nesse modo o app envia ao Ollama configurado o histórico, o perfil, o contexto da cidade e as lembranças que você autorizou nessa mensagem. Configure um destino de confiança antes de usar dados pessoais.

O **Lembrete do Diário** programa um aviso diário de escrita no Android. Os compromissos pesquisados por `/agenda` não geram alarmes individuais.

### Como a cidade continua funcionando

Enquanto o processo Go está ativo, a simulação avança mesmo com o aplicativo fechado. As NAVIs podem sair de uma área, chegar a outra, iniciar ou recusar uma conversa. O servidor considera a personalidade de cada uma. Duas NAVIs podem sair do mesmo encontro com impressões diferentes.

Ao retornar, o app consulta os fatos da sua personagem. Um marcador chamado `cursor` indica de onde continuar a leitura. A Home resume a novidade e o detalhe do encontro reúne o histórico. O apelido escolhido fica no aparelho. O servidor grava a cidade a cada 30 segundos e ao encerrar normalmente. O relógio fica pausado enquanto o servidor está desligado.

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

### Histórias e amizades

Em **Cidade → Histórias**, consulte os acontecimentos mais recentes. Use **Elogiar** ou **Orientar** em um evento social. Escreva pelo menos cinco palavras. Ao revisar, você escolhe se quer registrar a resposta apenas no Diário ou também ensiná-la à NAVI. O relato automático fica fora da contagem.

No detalhe de **Encontros**, a barra representa a afinidade da sua NAVI. O rótulo considera também quantos contatos a cidade registrou. Um primeiro contato cria um conhecido. Para avançar, valem os dois requisitos da linha mais alta atingida.

| Vínculo | Afinidade mínima | Contatos mínimos |
| --- | ---: | ---: |
| Conhecidos | 0% | 1 |
| Próximos | 45% | 2 |
| Amigos | 65% | 4 |
| Melhores amigos | 85% | 8 |

Um contato é um evento de apresentação ou conversa. O vínculo pode mudar se a afinidade cair. A escala é uma regra de apresentação da versão atual.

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

O painel **Sensores ao vivo** usa leituras temporárias. Ele desliga ao pausar o app ou fechar o mapa. As marcações GPS permanecem no cofre da instalação, separadas por espaço de conta. Os pontos antigos permanecem no modo sem conta. A lixeira remove a marcação e sua descoberta. O servidor não recebe as coordenadas. O mapa atual é uma lista de destinos com distâncias aproximadas. A associação com lugares reais é manual.

## O que já funciona

| Recurso | Como a pessoa usa | Onde funciona |
| --- | --- | --- |
| Diário e memórias | Escreve pelo menos cinco palavras, ajusta as etiquetas e confirma. Pelo contador de memórias, busca por texto ou etiqueta, edita ou exclui um registro. | Android e web, com SQLite local |
| Crescimento | A NAVI começa aos oito anos e cresce a cada cinco memórias pessoais distintas confirmadas, até os dezoito. A Home acompanha as alterações do Diário. | Android e web |
| Revisitar memórias | No arquivo de memórias, abre o ícone do livro para ouvir o texto ou sortear outra lembrança. No Android pode ativar o gesto de agitar. | Leitura conforme as vozes disponíveis no dispositivo. Gesto com acelerômetro |
| Lembrete de escrita | Em **Configurações → Lembrete do Diário**, escolhe um horário, altera ou desativa o aviso. O Android pode ajustar o instante de entrega para economizar bateria. | Android, com permissão para notificações |
| Perfil e aparência | Escolhe o nome, o elemento e os traços da NAVI. Pode usar tema claro, noturno ou o tema do aparelho. | Android e web |
| Conversa | A NAVI conversa em português com personalidade, memórias e contexto da cidade. A resposta aparece à medida que o modelo a produz. | Requer Ollama com Gemma no computador ou servidor configurado |
| NAVI em 3D | Importa um modelo VRM e animações compatíveis. O pacote do projeto também inclui a arte vetorial da personagem. | Android e web, conforme o formato e os recursos do aparelho |
| NAVICity e Iris | Explora lugares, lê acontecimentos e consulta encontros, afinidade e apelidos. A configuração da Iris, GM da cidade, exige credencial administrativa. | Requer o servidor Go |
| Encontro presencial | Em **Encontros → NAVIs por perto**, dois participantes iniciam a busca e comparam os códigos que aparecem. Os códigos mudam a cada busca. | Dois Androids compatíveis com busca e anúncio Bluetooth LE |
| Conta e sessão | Cadastro, login e perfil utilizam a API de contas. O app pode restaurar a sessão de quem escolheu mantê-la. | Requer a API Node. Na web, a persistência de segredos requer contexto seguro |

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
$env:NAVICITY_DADOS = Join-Path $PWD "dados"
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

### Se algo não funcionar

| Sintoma | Primeira verificação |
| --- | --- |
| Flutter não encontra `lib/main.dart` | Confirme que o terminal está em `projeto/aplicativo` e que a pasta contém `pubspec.yaml`. |
| Cidade pede mais memórias | Confira o contador do Diário. A abertura ocorre com 30 textos pessoais distintos guardados. |
| Cidade indisponível | Teste `http://127.0.0.1:8080/saude` no computador, confira o relógio do celular e refaça o encaminhamento USB. |
| Conta funciona e conversa falha | Confira o endereço do Ollama e execute `ollama list` no computador. Verifique se o modelo selecionado existe. |
| GPS não localiza | Autorize localização precisa e tente ao ar livre. A lista de lugares depende de uma cidade conectada. |
| Sensor permanece sem leitura | Confira se há suporte físico. Emuladores podem oferecer somente parte dos sensores. |
| Aparelhos se encontram mas o relato não chega | Confira a versão do servidor, o intervalo entre confirmações e se ambos tocaram no código correto. Atualize a lista. |

## Roteiro de demonstração

1. Entre sem conta, abra **Diário** e escreva “Hoje visitei a biblioteca do campus”. Confirme e abra o contador de memórias.
2. Procure por “biblioteca”, edite a lembrança e acrescente a etiqueta “campus”. Busque pela nova etiqueta.
3. Feche o app por completo e abra novamente no mesmo dispositivo. Confira o texto editado e a contagem na Home.
4. Abra o ícone de livro para ouvir o registro. Com duas memórias, experimente o sorteio. Num Android com sensor, ative o gesto de agitar.
5. Com 30 memórias pessoais distintas e os serviços ligados, mostre uma conversa e um acontecimento da cidade. Para demonstrar presença física, abra a busca nos dois Androids por até um minuto.

## Dados e limites

- O Diário usa SQLite v3. Cada registro guarda conteúdo, etiquetas e datas cifrados com AES-GCM. A busca filtra os registros após a abertura no aplicativo. Os identificadores e a estrutura do banco continuam visíveis.
- Cada conta tem um Diário local por endereço de API e usuário. O modo sem conta conserva o Diário compartilhado de versões anteriores. Quem utiliza a conversa permite que o app envie as lembranças selecionadas e o contexto da conversa ao endereço do Ollama configurado. Mesmo ao desmarcar uma lembrança, uma resposta que já a mencionou pode continuar no histórico. Limpe a conversa antes de retomar um assunto privado. A NAVICity recebe os dados usados na simulação e na identificação da personagem.
- A chave local fica no cofre da plataforma. Na web, use HTTPS ou localhost. Sem cofre persistente, o Diário não abre. Antes de atualizar, siga as [orientações de migração](../projeto/documentacao/ESTABILIZACAO.md).
- A NAVICity usa a pasta de dados do servidor. Uma interrupção abrupta pode perder as alterações posteriores à última gravação bem-sucedida. A cidade mantém uma janela de eventos recentes.
- Modelos VRM e animações de terceiros são importados pela equipe conforme suas licenças. [Orientações sobre os modelos](../projeto/aplicativo/assets/navi_local/LEIA-ME.md)

## Responsabilidades

O código está organizado pelo que cada parte faz. Para corrigir uma tela, comece na funcionalidade. Para alterar uma regra compartilhada, procure o estado ou o domínio correspondente. A tabela indica responsabilidades técnicas, sem atribuir tarefas a integrantes da equipe.

| Se a mudança envolve… | Comece por… | Responsabilidade |
| --- | --- | --- |
| Abertura do app, abas e acesso por idade | [app](../projeto/aplicativo/lib/app) | Montar os provedores, conectar as telas e controlar a navegação. |
| Resumo da personagem e progresso | [inicio](../projeto/aplicativo/lib/funcionalidades/inicio) | Apresentar a idade, o crescimento e a novidade mais recente. |
| Aparência e personalidade | [navi](../projeto/aplicativo/lib/funcionalidades/navi) | Perfil, expressões vetoriais, avatar e importação 3D. |
| Escrita, busca, idade e leitura em voz alta | [diario](../projeto/aplicativo/lib/funcionalidades/diario) | Confirmar lembranças, persistir no SQLite, contar textos pessoais distintos e ler memórias. |
| Perguntas e respostas | [conversa](../projeto/aplicativo/lib/funcionalidades/conversa) | Interpretar pedidos, montar o resumo semanal, controlar voz e encaminhar a conversa livre ao modelo. |
| Lugares, GPS e relatos | [navicity no Flutter](../projeto/aplicativo/lib/funcionalidades/navicity) | Consultar o servidor, interpretar fatos e manter as marcações locais do mapa. |
| Proximidade e amizades | [encontros](../projeto/aplicativo/lib/funcionalidades/encontros) | Buscar NAVIs, tocar saudações, confirmar encontros e exibir apelidos. |
| Permissões e recursos do Android | [Código nativo](../projeto/aplicativo/android/app/src/main/kotlin/br/edu/ifrn/codice) | Integrar reconhecimento de voz, ações externas, GPS, Bluetooth e notificações ao Flutter. |
| Acesso e preferências | [conta](../projeto/aplicativo/lib/funcionalidades/conta) e [configuracoes](../projeto/aplicativo/lib/funcionalidades/configuracoes) | Gerenciar sessão, temas, lembrete de escrita e endereço do modelo. |
| Autenticação do usuário | [Servidor de contas](../projeto/servicos/contas) | Validar credenciais, emitir tokens e manter o perfil da conta. |
| Vida autônoma e relações | [Simulação](../projeto/servicos/navicity/internal/sim), [domínio](../projeto/servicos/navicity/internal/dominio) e [cidade](../projeto/servicos/navicity/internal/cidade) | Avançar o tempo, aplicar regras de afinidade e disponibilizar os fatos de cada personagem. |
| Contratos e administração | [API](../projeto/servicos/navicity/internal/api) e [GM](../projeto/servicos/navicity/internal/gm) | Conferir assinaturas, atender pedidos e administrar Iris. |

**Exemplo para quem vai contribuir.** Se a NAVI mostra a idade errada, confira a contagem no Diário antes de editar a Home. Se a idade está correta e uma NAVI adulta responde como criança, confira a instrução enviada ao modelo em [conversa_gemma.dart](../projeto/aplicativo/lib/funcionalidades/conversa/dados/conversa_gemma.dart). Se apenas a leitura de uma lembrança falha, investigue [revisitar_memoria.dart](../projeto/aplicativo/lib/funcionalidades/diario/apresentacao/revisitar_memoria.dart) e as vozes instaladas no aparelho.

### Onde fica cada parte

Esta é a **`main_atualizada`**, a base de desenvolvimento do TCC. Ela reúne o histórico de `main`, `Atividades`, `dev`, `remake-visual` e `servidor-navicity`. O app que a equipe desenvolve fica em [projeto/aplicativo](../projeto/aplicativo).

| Pasta | Responsabilidade |
| --- | --- |
| [Aplicativo Flutter](../projeto/aplicativo) | Código, testes, assets e projetos de plataforma Android e web. |
| [Inicialização e navegação](../projeto/aplicativo/lib/app) | Provedores, rotas, abas, guia da Iris, bloqueio e catálogo de atalhos. |
| [Código compartilhado](../projeto/aplicativo/lib/core) | Tema, componentes usados em várias telas e armazenamento de credenciais. |
| [Funcionalidades](../projeto/aplicativo/lib/funcionalidades) | Início, Diário, conversa, NAVI, cidade, encontros, conta e configurações. Cada pasta reúne o código daquele recurso. |
| [Serviço de contas](../projeto/servicos/contas) | API Node de cadastro, login, sessão, perfil e cópia protegida por conta. |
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
    UI --> I["Treino da Iris"]
    I --> L["Preferências da instalação"]
    P --> A["Contas em Node.js"]
    D -->|Cópia manual| B["Cifragem no aplicativo"]
    B -->|Pacote protegido| A
    P --> C["NAVICity em Go"]
    C -->|Eventos| J["Caderno da NAVI"]
    D -->|Ensinamentos| V["Temas e vínculo"]
    J --> HN["Vida da NAVI"]
    V --> HN
    P --> O["Ollama e Gemma"]
    UI --> H["Sensores e canais Android"]
    H --> K["Cofre local das marcações"]
```

| Componente | Contrato principal | Quando é necessário |
| --- | --- | --- |
| [Contas](../projeto/servicos/contas/servidor.mjs) | `POST /auth/registro`, `POST /auth/login`, `GET /perfil` e `PUT /perfil` | Cadastro, autenticação JWT e perfil da conta. A API deriva o hash da senha com scrypt e sal aleatório. |
| [Continuidade](../projeto/servicos/contas/README.md) | `GET`, `PUT` e `DELETE /continuidade` | Recuperar, atualizar ou excluir a cópia cifrada da conta. A chave é guardada pela pessoa. |
| [Cliente da cidade](../projeto/aplicativo/lib/funcionalidades/navicity/dados/api_navicity.dart) | `POST /navis`, `GET /cidade`, `GET /fatos?desde=N` | Identidade da NAVI e histórico com assinatura Ed25519. O servidor verifica o horário da requisição. |
| [API de encontros](../projeto/servicos/navicity/internal/api/api.go) | `POST /encontros/{par}/{lado}` | Duas confirmações assinadas vinculam a interação presencial à simulação. |
| [Administração](../projeto/servicos/navicity/README.md) | `GET /saude` e `GET/PUT /gm/iris` | Saúde pública do serviço. A configuração da Iris exige um token separado. |
| [Conversa](../projeto/aplicativo/lib/funcionalidades/conversa/dados/conversa_gemma.dart) | Modelo configurado no Ollama | Respostas livres em português, exibidas gradualmente. |
| [Assistente local](../projeto/aplicativo/lib/funcionalidades/conversa/dados/assistente_local.dart) | Pesquisa sobre memórias já carregadas | Consultas sem rede. Funciona também ao entrar sem conta. |

## Testes e manutenção

**Verificações registradas no projeto** • análise estática de `lib`, `test` e `tool`, 18 verificações Dart sem rede, testes de integridade da cópia, troca simulada com 50 registros e servidor local, testes dos serviços Go e Node e montagem do APK de depuração. A montagem não comprova o comportamento em aparelhos reais. Consulte a [matriz de validação](../projeto/documentacao/ROTEIRO.md#validação-antes-de-publicar).

Para repetir as verificações a partir da raiz, execute

```powershell
Set-Location projeto/aplicativo
flutter analyze
dart tool/verificar_aprendizado.dart
dart tool/verificar_copia.dart
dart tool/verificar_troca.dart
flutter test
flutter build apk --debug
flutter build web --release --no-web-resources-cdn
```

O [teste de convivência](../projeto/aplicativo/test/convivencia_test.dart) cobre as cinco fases, a seleção por temas, as lembranças de outros anos e a origem das páginas. O [teste do guia](../projeto/aplicativo/test/guia_iris_test.dart) percorre as 12 missões, testa retomada e reinício e abre o mapa com texto ampliado em tela pequena. As [instruções do app](../projeto/aplicativo/README.md#regenerar-as-prévias) permitem reproduzir as capturas.

A suíte cobre a lógica de progressão, a migração de um banco real v1, a reabertura do SQLite, o CRUD, a busca, a navegação e clientes HTTP. A documentação técnica explica como executar os testes que dependem de uma NAVICity ativa e como regenerar os recursos da versão web. [Arquitetura e verificação](../projeto/documentacao/arquitetura-e-referencias.md)

A partir da raiz, execute `node --test projeto/servicos/contas/servidor.test.mjs` para a API de contas. Dentro de `projeto/servicos/navicity`, execute `go test ./...` para os testes do servidor. A licença do projeto está em [projeto/LICENSE](../projeto/LICENSE).

**Equipe** · Ramon Couto Santo e Aaron Guerra Goldberg · Desenvolvimento para Dispositivos Móveis, IFRN Campus Natal-Central.
