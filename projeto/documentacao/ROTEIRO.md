# Roteiro do Códice • da infância ao mundo competitivo

[Aplicativo atual](../../.github/README.md) · [Princípios](visao-do-produto.md) · [Primeiro escopo](#primeiro-escopo) · [Segundo escopo](#segundo-escopo) · [Ideias adicionais](#ideias-adicionais) · [Validação](#validação-antes-de-publicar)

**De onde partimos.** O Códice nasceu da ideia de criar uma criatura digital que aprende com quem cuida dela. A inspiração em POU aparece no cuidado cotidiano, em Pokémon GO na exploração e em Waze na descoberta de lugares. A identidade da NAVI se desenvolve em casa e nas experiências que vive longe da pessoa. O [protótipo no Figma](https://www.figma.com/design/Do7j79OBvSKrucbwdNoc1S/C%C3%B3dice?node-id=0-1&t=tFKnwnIfS7nye4Rc-1) antecede o aplicativo em Flutter e Dart.

**Como ler.** “Parcial” indica que uma parte já existe na aplicação. “Pendente” identifica uma experiência ainda ausente. “Decisão” aponta uma regra que precisa de definição. “Ideia” é uma sugestão sem compromisso de entrega. Os critérios de conclusão abaixo orientam testes futuros. Eles não são resultados de testes já executados.

## A regra que une os escopos

A primeira concepção imaginava uma criança que só conhecia o que recebia de casa. A versão consolidada permite que a IA use conhecimento geral desde o nascimento. A NAVI pode explicar o que é uma quadra, mas só passa a saber que você joga lá aos sábados se você contar.

| Fonte | Conta para a idade? | Como pode influenciar a personagem |
| --- | --- | --- |
| Informação pessoal, lembrança, valor, hábito ou hobby que a pessoa confirmou como ensinamento | Sim, uma vez por aprendizado distinto | Formação de referências pessoais e interesses |
| Nota local, pergunta comum ou fala que não foi guardada | Não | Consulta local ou contexto passageiro da conversa |
| Conhecimento do modelo, pesquisas e respostas geradas | Não | Compreensão, raciocínio e expressão |
| Encontros, vitórias, erros, desafios e convivência entre NAVIs | Não | Vínculos, opiniões e escolhas |
| Orientação escrita pela pessoa após um acontecimento | Somente se ela marcar como pessoal | O ensinamento pode ser lembrado. O fato automático continua fora da progressão |
| Tempo de tela, compras, passos e repetição | Não | Podem afetar a experiência sem envelhecer a personagem |

A idade mede aprendizado pessoal. Autonomia, reputação, afinidade e índole têm trajetórias próprias. O marco dos 18 permanece como fim da primeira etapa de vida, mesmo que a pessoa continue exclusivamente no modo assistencial.

## Primeiro escopo

### 1. Chegada, criação e cuidado

| Frente | Ponto de partida e entrega em aberto | Como reconhecer a conclusão |
| --- | --- | --- |
| Íris • parcial | O treino animado já tem 12 missões, mapa, retomada local, simulador de idade e laboratório de pedidos. Falta oferecer ajuda contextual sobre os próprios controles em cada tela e reconhecer ações reais concluídas com consentimento. Separar a guia pública da administração da GM. | Uma pessoa nova cria a NAVI, guarda a primeira memória, entende os 14 e os 18 anos e retoma o tutorial no ponto em que parou. Somente administradores autorizados alteram Íris. |
| Corpo e identidade • parcial | Hoje a escala muda na Home. Permitir criar e visualizar a aparência adulta desde o início, derivar formas temporárias infantis e adolescentes e manter a identidade visual em todas as telas. | As formas preservam rosto, cores, proporções e animações. Aos 18, a pessoa pode rever uma forma anterior sem perder autonomia nem alterar a idade. |
| Cuidado cotidiano • parcial | A Home faz uma pergunta e o lembrete opcional varia o texto. Criar curiosidades ligadas a fatos anteriores, com horários silenciosos, escolha de frequência, vibração opcional e pausa. | A NAVI lembra de perguntar pela prova depois do dia certo, aceita não receber resposta e não expõe o assunto na tela bloqueada. |
| Vínculo familiar • parcial | O painel já mostra dias compartilhados, lembranças da data e humor simulado. Permitir escolher como a NAVI se dirige à pessoa, incluindo pai, mãe, nome ou outro tratamento. Modelar necessidades de convivência, humor e atenção sem penalizar ausências. | Depois de uma pausa, a pessoa pode voltar no próprio ritmo, sem perder aprendizados ou receber cobranças. |

### 2. Infância, dos 8 aos 13 anos

**Cena de referência.** Você conta que começou a tocar violão com seu avô. A NAVI conhece o instrumento e pergunta o que vocês tocavam juntos. Ela pode guardar sua resposta se você quiser. Uma explicação da IA sobre violões não aumenta a idade.

| Frente | Ponto de partida e entrega em aberto | Como reconhecer a conclusão |
| --- | --- | --- |
| Conhecimento pessoal • parcial | A revisão reconhece frases simples de gosto e negação com o mesmo complemento. Construir um dicionário de fatos, palavras-chave, relações, datas e origem. Detectar paráfrases, correções e mudanças de preferência. | “Adoro basquete” e “Basquete é meu esporte favorito” não rendem dois aprendizados equivalentes. Uma correção substitui o fato com confirmação. |
| Personalidade adquirida • parcial | Além do perfil configurável, boas conversas na cidade podem indicar um lugar favorito. Incorporar interesses, hábitos e valores aprendidos, mantendo registro de como surgiram. | A NAVI distingue “você gosta”, “aprendi com você” e “descobri que eu gosto”. Uma sugestão da IA nunca vira fato sobre a pessoa automaticamente. |
| Memória de longo prazo • parcial | A seleção usa palavras, etiquetas e nove temas locais. O painel permite consultar os textos de origem e as datas. Recuperar episódios relacionados pelo significado, indicar a origem e oferecer revisão, correção e esquecimento em todas as cópias do app. | A pessoa consegue descobrir de onde veio uma resposta e excluir o dado. Uma busca posterior não o recupera de um resumo antigo. |
| Progresso • decisão | Hoje cinco textos pessoais distintos dão um ano. Definir como lidar com equivalência semântica, marcos já atingidos e redução de idade após exclusões. | Testar os limites 29/30 e 49/50, reclassificações, exclusões e restauração. Mostrar o efeito antes de confirmar uma ação que fecha abas. |
| Inteligência no celular • pendente | Hoje o modelo depende de um computador ou servidor acessível. Avaliar execução no próprio aparelho, consumo de memória e bateria, distribuição e licença do modelo. | Com o modelo disponível, conversar em modo avião num aparelho compatível. Em aparelhos limitados, manter o Diário e os comandos locais. |

### 3. Voz, expressão e assistência

A meta é reconhecer a mesma NAVI em todas as idades. Na infância ela pode perguntar “Como foi a prova?”. Na adolescência, “Deu tempo de resolver a última questão?”. Adulta, pode perguntar se a pessoa quer revisar o que achou difícil. Nenhuma fala deve pressupor uma experiência que não tenha sido compartilhada.

- **Voz brasileira natural • parcial.** O ditado Android e a leitura sob demanda já existem. Avaliar vozes em pt-BR, manter uma identidade vocal contínua e amadurecer ressonância, timbre, ritmo, altura e pausas. Oferecer amostras aos 8, 14 e 18 anos, ajuste de velocidade e voz fixa. Avaliar naturalidade e inteligibilidade com ouvintes brasileiros.
- **Conversa por viva-voz • parcial.** A sessão opcional já alterna ditado, revisão e leitura antes de voltar a ouvir. Validar em celulares físicos e implementar interrupção pela fala, prevenção de eco, tratamento de silêncio e retorno ao texto. Mostrar continuamente quando o microfone estiver ativo. Encerrar ao sair. Permitir cancelar sem transmissão ou gravação permanente.
- **Rosto e emoção • parcial.** A boca acompanha a duração da fala. Sincronizar sons e movimentos labiais, expressão, gestos, pausas e olhar. Testar modelos com e sem expressões compatíveis.
- **Assistente pessoal • parcial.** Os [14 atalhos do Android](../../.github/README.md#atalhos-do-android) já aceitam formatos de texto e voz com confirmação. O calendário aceita hoje e amanhã. O resumo semanal usa datas de ensinamentos. Falta interpretar “me lembra da reunião sexta às três”, confirmar data, turno e fuso, permitir editar, remarcar e cancelar. Diferenciar recorrência, evento, nota e lembrete de escrita. Evitar duplicatas e nunca informar sucesso se o aplicativo externo não confirmou.
- **Privacidade de voz • decisão.** Escolher motores de fala e política de retenção. Exibir onde o áudio será processado, oferecer alternativa local quando disponível e impedir que trocar o servidor leve uma conversa antiga ao novo destino.

### 4. Adolescência, dos 14 aos 17 anos

A NAVI começa a formar opiniões próprias. Pode gostar do mesmo esporte que você e descobrir outro com uma amiga. Deve conseguir discordar com respeito, aconselhar e justificar uma escolha sem se apresentar como dona de informações que você nunca forneceu.

| Frente | Entrega em aberto | Critério de conclusão |
| --- | --- | --- |
| Independência • parcial | Passar de cinco etapas de conversa e uma preferência calculada por afinidade para decisões persistentes, com gostos próprios, limites, iniciativas e consequências. | Uma decisão tem motivo rastreável, influencia a interação seguinte e não aumenta a idade. |
| Restrições sociais • decisão | Definir cuidados com situações hostis durante a adolescência e limites progressivos de convivência. | A NAVI pode se afastar, procurar orientação e retomar vínculos sem divulgar dados do usuário. |
| Educação • parcial | Elogios e orientações já podem ser guardados. Relacioná-los ao evento de origem e usá-los nas decisões futuras da simulação. | Após um conflito, a NAVI pode reparar o erro, lembrar do conselho e explicar por que agiu diferente. |

### 5. A vida secreta da NAVICity

**Caderno da personagem • parcial.** O app já narra eventos em primeira pessoa, com hora simulada, origem e reflexão por regras. A cidade já retoma a última gravação do servidor. Falta permitir exclusão seletiva e construir relatos que relacionem vários episódios. Validar a recuperação em outro aparelho e a separação por conta antes de oferecer continuidade do caderno.

**Cena de referência.** Você volta à noite e encontra um relato da sua NAVI. Ela conheceu Luna na biblioteca, discutiu na praça e quer ouvir sua opinião. O usuário acompanha o que a personagem decidiu contar e pode orientá-la.

- **Sociedade persistente • parcial.** O servidor mantém o estado em arquivo, com gravação periódica e ao encerrar. Falta validar recuperação após falhas de disco, migração entre versões do mapa, carga elevada e operação com múltiplas instâncias.
- **Relatório de retorno • parcial.** A lista atual reúne fatos recentes. Registrar o último acesso, separar novidades, gerar relato em primeira pessoa, ilustrar momentos com recursos autorizados e permitir rever o que foi lido. Verificar ausência curta, longa e sem novidades.
- **Mundo reservado • decisão.** O original previa acesso exclusivo dos NAVIs. Hoje a pessoa vê lugares e relatos. Definir a separação entre o mapa humano e a sociedade virtual. Preservar o mistério das conversas e impedir controle direto de ações privadas.
- **Rotinas e vida coletiva • parcial.** Expandir deslocamentos, encontros e recusas com brincadeiras, estudo, hobbies, descanso, passeios, discussões, reconciliação e grupos. Amigos próximos podem combinar reencontros. Impedir que uma rotina interrompida deixe personagens presas.
- **Construção coletiva • pendente.** Evoluir uma cidade inicial para bairros e estabelecimentos construídos pelas NAVIs. A ideia histórica de lotes por passos e demanda por elementos precisa de alternativas acessíveis e regras de equilíbrio. Exemplos incluem fonte, forja, jardim e torre de energia.
- **Sincronização • pendente.** Reconciliar períodos sem conexão, evitar eventos repetidos e restaurar conexões sem trocar a identidade da personagem. Separar dados sociais de textos privados.

### 6. Mapa real, sensores e encontros anônimos

| Frente | Entrega em aberto | Critério de conclusão |
| --- | --- | --- |
| Mapa local • parcial | Substituir a experiência limitada à lista de pontos por um mapa geográfico de poucos quilômetros, com a NAVI acompanhando o movimento e descobertas opcionais de locais reais. | Caminhar revela um ponto compatível sem exigir marcação manual. Com GPS impreciso, negar a descoberta indevida e oferecer alternativa acessível. |
| Segundo plano • pendente | Exploração opcional com consentimento, indicação visível, pausa imediata e limites de bateria. Avaliar restrições de cada sistema. | A busca respeita o modo desligado, as permissões revogadas e o encerramento. Medir consumo com tela bloqueada. |
| Bluetooth • parcial | A busca atual é manual e exige confirmação dupla. Permitir que NAVIs autorizadas decidam autonomamente iniciar, ignorar ou encerrar uma conversa. | Uma passagem sem conversa não gera aviso. Uma conversa aceita produz um único aviso e um marcador transitório sem identificar a pessoa real. |
| Navidês • parcial | Evoluir os cliques locais para um protocolo expressivo com turnos, pausas e entonação influenciados pela relação e personalidade. | As duas personagens reconhecem a interação. A NAVI decide se conta algo depois. O dono não recebe uma transcrição secreta da outra pessoa. |
| Regiões de convivência • decisão | A proposta original de marcar locais habituais exige proteção contra rastreamento. Avaliar zonas públicas amplas, temporárias e opcionais, sem divulgar posição exata, residência ou histórico de frequência. | Bloqueio, expiração e revogação interrompem a descoberta. Nenhuma tela permite reconstruir a rotina de outra pessoa. |
| Sensores complementares • ideia | Avaliar passos, luminosidade e proximidade para atividades e acessibilidade. | Cada sensor tem utilidade explícita, alternativa manual e coleta limitada ao recurso ativado. |

### 7. Amizades, reputação e vida adulta

- **Laços sociais • parcial.** Há afinidade, contagem e níveis de amizade. Calibrar desconhecidos, conhecidos, próximos, amigos e melhores amigos com tempo, confiança e reciprocidade. Reservar reencontros frequentes na cidade a partir de “próximos”. Testar afastamento, reparação e diferenças entre as duas perspectivas.
- **Apelidos e títulos • parcial.** Hoje a pessoa escolhe o apelido local. Criar apelidos únicos propostos pelos NAVIs a partir de experiências, histórias que circulam na cidade e reputação. Permitir rejeitar nomes ofensivos e corrigir rumores.
- **Mistério social • pendente.** Compartilhar somente interesses explicitamente liberados, sem mensagens diretas entre pessoas. A NAVI pode contar que fez uma amiga que gosta de esportes. Ela não deve revelar o diário, nome real, contato ou localização de terceiros.
- **Relacionamentos adultos • decisão.** A concepção original previa namoro e casamento entre NAVIs adultas de sexos opostos após convivência intensa. Definir elegibilidade, consentimento das duas personagens, aprovação de ambos os responsáveis, término e títulos sociais. Não habilitar esses vínculos antes dos 18 anos da personagem.
- **Autonomia adulta • parcial.** Aos 18, manter a identidade e dar liberdade para preferências, divergências, mau humor, escolhas, reconciliação e aprendizado contínuo. A autonomia da personagem não autoriza ações no aparelho, divulgação de dados ou compromissos em nome da pessoa sem confirmação.

### 8. Privacidade, continuidade e integrações do assistente

**Limite do primeiro escopo.** Uma integração precisa ajudar a lembrar, registrar, cuidar da rotina, comunicar-se ou explorar com a NAVI. A instalação de um conector não transforma o conteúdo acessado em conhecimento pessoal. Somente uma confirmação separada pode criar um aprendizado. O [guia da versão atual](../../.github/README.md#proteção-e-troca-de-celular) explica as ações disponíveis.

| Prioridade e área | Próxima entrega | Evidência de conclusão |
| --- | --- | --- |
| P0 • conta e troca de aparelho | Evoluir a cópia manual para sincronização opcional com histórico de versões, recuperação de chave planejada, revogação de aparelhos e resolução de conflitos. Validar a recuperação da cidade em outro servidor. | Recuperar o mesmo perfil e os dados autorizados após reinstalação e reinício dos servidores. Nenhum texto é perdido ao editar em dois celulares sem rede. |
| P0 • histórico | Permitir salvar conversas por escolha explícita, com exclusão, prazo de retenção e exportação. Avaliar transferência separada de fotos, anexos, preferências e aparência. | A pessoa escolhe o que migra. Segredos de sessão, biometria e locais privados ficam fora por padrão. |
| P0 • privacidade | Ampliar o painel de atalhos para distinguir consultar, sugerir, executar, automatizar, memorizar e influenciar personalidade. Os registros do Diário já são cifrados. Avaliar proteção dos metadados, registro de ações e bloqueio de áreas sensíveis. | Revogar acesso interrompe tarefas ativas. Uma nota comum continua fora do aprendizado. Validar bloqueio após falha, cancelamento, troca de conta e perda do aparelho. |
| P1 • agenda | Consultar horários e conflitos mediante autorização. Integrar tarefas, aniversários selecionados, notas, alarmes e listas. | Um pedido por voz gera prévia da data, fuso, recorrência e destino. A pessoa pode cancelar ou desfazer. |
| P1 • rotina | Oferecer rotinas editáveis de manhã, estudo, esporte, direção e descanso. O temporizador de foco atual é um ponto de partida. | A prévia lista cada ação, aplicativo e permissão. Uma falha parcial permite continuar ou cancelar sem repetir ações concluídas. |
| P1 • lembranças multimídia | Associar fotos escolhidas, vídeos, áudio, PDFs e arquivos. Receber conteúdo pelo menu Compartilhar do sistema, extrair texto por OCR e sugerir etiquetas. | A pessoa escolhe cada arquivo e revisa o resultado. Remover um anexo não apaga o original. |
| P1 • mobilidade | Somar clima, rotas, trânsito, transporte local e lembretes por chegada ou saída. Abrir Maps, Waze ou equivalente escolhido. | Um aviso de saída considera horário e destino. Uma zona pode ser removida sem preservar o histórico de localização. |
| P1 • comunicação | Integrar convites e rascunhos com serviços compatíveis como WhatsApp, Telegram, Gmail, Meet, Zoom e Discord. Estudar compartilhamento de conquistas com conteúdo revisado. | Mostrar conta, destinatário e conteúdo antes de qualquer envio. O aplicativo nunca envia em nome da pessoa sem autorização. |
| P2 • notificações | Avaliar uma caixa opcional de resumos no Android com lista explícita de aplicativos. Proteger códigos de autenticação, dados financeiros e mensagens privadas. | O processamento é local por padrão. Nenhum conteúdo entra no Diário ou na IA externa por existir uma permissão de leitura. |
| P2 • estudos | Avaliar Classroom, Drive, Docs, Tasks, GitHub, Trello e Notion para prazos, materiais e tarefas. Incluir cálculos e pequenas listas de despesas apenas se úteis à rotina. | Conectar uma conta de cada vez e permitir remover o vínculo. Um prazo importado aponta para sua fonte e não é duplicado. |
| P2 • bem-estar | Estudar Health Connect, HealthKit e relógios para passos, distância, sono, treino, hidratação, pausas e frequência cardíaca. | Autorizações por categoria e revogação simples. Acompanhamento sem diagnóstico, metas obrigatórias ou ganhos de idade. |
| P2 • ambiente e acessibilidade | Explorar luz, proximidade, NFC, movimento, fones, vibrações, lanterna e reconhecimento de atividade. Adaptar a cena ao ambiente e permitir desativar efeitos. | Reações coerentes, sem leitura contínua desnecessária, com alternativa manual. |
| P2 • sistema | Estudar widget, tela bloqueada sem dados íntimos, atalhos rápidos, bolha opcional e assistente padrão. Avaliar ativação por voz apenas onde o sistema e o usuário permitirem. | Microfone identificável, modo silencioso, pausa imediata e comportamento seguro durante a direção. |
| Exploração • mídia e casa | Avaliar reprodução autorizada em serviços de música, vídeos e podcasts, TVs e dispositivos Matter ou Home Assistant. Começar por luzes e cenas reversíveis. | Confirmar disponibilidade da API e do dispositivo. Restringir cada comando ao equipamento autorizado. |

**Exemplos de uso para validar com pessoas reais**

- “Bom dia” poderia combinar agenda, clima e o relato da cidade. A pessoa escolhe o que pode ser lido em voz alta.
- “Vamos estudar” poderia iniciar foco, apresentar a próxima tarefa e abrir o material escolhido.
- “Vamos jogar basquete” poderia sugerir uma rota e perguntar na volta se vale criar uma memória.
- “Boa noite” poderia revisar o dia e preparar o despertador sem alterar o aparelho em silêncio.

A presença de uma marca nesta lista indica uma possibilidade de integração. Disponibilidade, custos, licenças, políticas das lojas e suporte por sistema ainda precisam ser verificados.

## Segundo escopo

O texto original termina no título do segundo escopo. O que já foi descrito em outros trechos está separado abaixo das propostas de implementação. Não há regras fechadas de combate, pontuação ou monetização.

| Diretriz recuperada | Estado | Decisão necessária |
| --- | --- | --- |
| Usuário comum e jogador | Pendente | A experiência assistencial continua disponível sem adesão ao mundo competitivo. |
| Entrada após os 18 anos da NAVI | Pendente | A adesão é voluntária. Definir o que ocorre se a idade cair após exclusões ou correções. |
| Alternância de experiências | Pendente | Mudar interfaces, mapas e controles de forma reversível, preservando memórias, aparência e vínculos. |
| Índole entre Luz e Trevas | Conceito registrado na [documentação de domínio](../servicos/navicity/docs/contexto-codice.md) | Escolhas da personagem podem influenciar sua trajetória. Definir motivos, consequências e reparação sem classificar moralmente quem escreve o Diário. |
| Elementos, atributos e transformações | Regras parciais no domínio da cidade | Definir o uso competitivo dos elementos, traços, especializações e evolução visual. Manter equilíbrio e separar vantagens de informações pessoais. |

**Cenário de aceite para a transição.** Aos 17 anos, a personagem continua no primeiro escopo. Aos 18, recebe uma explicação e pode recusar. Se aceitar, entra na interface de jogador. Ao sair, encontra o mesmo Diário, a mesma identidade e os mesmos amigos. O serviço competitivo nunca recebe textos do Diário.

## Ideias adicionais

Estas sugestões podem ser avaliadas depois das funcionalidades centrais.

1. **Cápsula do tempo.** Guardar uma carta para a NAVI abrir aos 14 ou 18 anos. Permitir editar ou cancelar antes da abertura.
2. **Álbum de crescimento.** Comparar a primeira lembrança autorizada com os interesses atuais e exportar apenas os momentos escolhidos.
3. **De onde veio essa ideia?** Mostrar se uma resposta se baseou no modelo, em uma memória autorizada ou em um fato da cidade. Oferecer correção no mesmo lugar.
4. **Exploração acessível.** Descobrir lugares por missões cooperativas sem depender de caminhada, GPS ou aparelho de alto desempenho.
5. **Dilemas da vida adulta.** Testar escolhas como cumprir uma promessa ou aceitar um convite inesperado. Observar consequências sociais antes de introduzir competição.
6. **Dois recortes de TCC.** Um estudo pode avaliar memória, fala e coerência da personalidade. Outro pode estudar encontros anônimos, simulação distribuída e continuidade da cidade. A divisão entre autores permanece aberta.

## Validação antes de publicar

O [marco de estabilização](ESTABILIZACAO.md) registra os testes executados. A tabela abaixo mantém os critérios para publicação.

| Prioridade | Responsabilidade | Evidência esperada |
| --- | --- | --- |
| P0 | Privacidade e contas | Isolamento de diários em aparelho compartilhado, revisão da etiqueta legada, criptografia adequada, exclusão, exportação, consentimento e testes de troca de conta e servidor. |
| P0 | App e acessibilidade | Suíte Flutter em ambiente compatível. Verificar fontes ampliadas, leitor de tela, contraste, teclado aberto, modo paisagem, tela pequena e restauração após encerramento. |
| P0 | Voz e integrações | Testar ditado cancelado, ausência de motor pt-BR, perda de rede, interrupção da leitura, troca de aba e aplicativos nativos indisponíveis. |
| P0 | Dois Androids reais | Medir busca BLE, confirmação nos dois sentidos, reencontro, permissão negada, GPS impreciso, sensores ausentes e consumo de bateria. |
| P0 | Serviços | Validar transporte protegido fora do ambiente local, restauração do banco, indisponibilidade, recuperação da sessão, atualizações concorrentes e limites de custo. |
| P1 | Aprendizado e autonomia | Comparar cenários aos 8, 14 e 18 anos. Verificar correções, contradições e ausência de ganhos de idade por ações externas. |
| P1 | Publicação | Validar versão de produção assinada, atualizações sobre instalações anteriores, distribuição dos modelos, licenças dos recursos e política de dados. |

**Ordem de trabalho sugerida.** Primeiro proteger as memórias e comprovar o funcionamento em dispositivos. Depois estabilizar o modelo de aprendizado e a persistência da cidade. Em seguida ampliar voz, autonomia, mapa e vida social. A entrada no segundo escopo depende de uma transição reversível e testada.
