# Projeto Códice

> Um diário pessoal onde uma criatura digital aprende com a convivência.

O Projeto Códice é um aplicativo móvel de diário pessoal e assistência. O
usuário cria um NAVI, uma criatura digital que começa criança e aprende com o
que é compartilhado ao longo do tempo.

## O NAVI

O NAVI nasce aos **8 anos** e é analfabeto: ele não sabe nada além do que o
usuário ensina. O diário é a principal forma de entrada. Nele, o usuário pode
registrar acontecimentos, compromissos e informações para que o NAVI possa
lembrar e ajudar no dia a dia.

O NAVI também percebe outros NAVIs próximos por Bluetooth. Quando dois aparelhos
se encontram, os NAVIs conversam, criam afinidade e podem contar ao usuário o
que acharam do encontro. A interação acontece entre os NAVIs, sem revelar a
identidade real dos usuários.

## NAVICity

A NAVICity é o mundo onde os NAVIs vivem e continuam suas próprias rotinas.
Mesmo quando o usuário não está usando o aplicativo, o seu NAVI pode passear,
encontrar outros NAVIs e participar de acontecimentos dentro da cidade.

O usuário não controla tudo o que acontece na NAVICity. Ao retornar ao
aplicativo, ele recebe um relato do que o seu NAVI fez, incluindo encontros,
amizades e situações inesperadas. Assim, a cidade parece continuar existindo
mesmo quando não está sendo observada.

Os lugares da NAVICity possuem nomes e características próprias. Alguns são
revelados conforme o usuário passa fisicamente por locais correspondentes no
mundo real. Assim, o mapa é descoberto aos poucos.

## Navidês

Navidês é a linguagem usada pelos NAVIs quando conversam entre si. Ela não é
formada por palavras, mas por bipes, ritmos, pausas e diferentes entonações.
Cada NAVI se expressa de uma maneira própria, de acordo com sua personalidade
e com a relação que possui com os outros.

O usuário não precisa entender a conversa em Navidês. Depois do encontro, o
NAVI pode voltar a falar em português e contar o que achou da situação. Dessa
forma, a linguagem mantém os NAVIs independentes sem deixar a interação confusa
para quem está usando o aplicativo.

## Progressão

A idade representa o conhecimento adquirido pela convivência:

| Fase | Idade | O que está disponível |
| --- | ---: | --- |
| Criança | 8 anos | Diário, conversa, memória e assistência pessoal |
| Adolescente | 14 anos | NAVICity, mapa, conversa entre NAVIs e apelidos |
| Adulto | 18 anos | Conclusão da primeira etapa e autonomia total |

O NAVI cresce por convivência e conhecimento compartilhado, não por compras ou
repetição. A primeira etapa se encerra aos 18 anos.

## Escopo da primeira etapa

O projeto atual acompanha o NAVI desde o nascimento até a fase adulta, com
diário, memória, assistência pessoal, encontros por Bluetooth, afinidade e
NAVICity.

> A primeira etapa se encerra aos 18 anos.

## Projeto acadêmico

Desenvolvido para a disciplina de Desenvolvimento para Dispositivos Móveis por
**Ramon Couto Santo** e **Aaron Guerra Goldberg**.

**Referências:** Pokémon GO, Mega Man NT Warrior, POU e Waze.

Link do Figma:https://www.figma.com/design/Do7j79OBvSKrucbwdNoc1S/C%C3%B3dice?node-id=0-1&t=tFKnwnIfS7nye4Rc-1

## Comunicação segura

A atividade integra login JWT e consulta protegida à versão principal com Provider (`AtvNavegacao_provider.dart`). A entrada pelo Códice abre a autenticação e, depois da consulta, dá acesso às telas de diário, cidade e encontros.

- [Atividade de comunicação segura](COMUNICACAO_SEGURA.md)
- [Relatório da atividade](Relatorio_Comunicacao_Segura.pdf)
- [Dependências do Flutter](../pubspec.yaml)

## Persistência local

O Diário salva as memórias da Frost em SQLite. A tela de memórias permite
inserir, listar, editar, excluir e buscar no texto dos registros.

- [Relatório e roteiro da atividade](PERSISTENCIA.md)
- [Demonstração independente](../lib/persistencia/AtvPersistencia.dart)
