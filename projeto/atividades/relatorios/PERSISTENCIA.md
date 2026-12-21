# Implementação de Persistência

Projeto Códice · Desenvolvimento para Dispositivos Móveis

Aaron Guerra Goldberg e Ramon Couto Santo

## Funcionalidade e justificativa

No Códice, o Diário é onde o usuário conta à Frost o que aconteceu no dia. Antes, as memórias novas ficavam em uma lista em RAM e desapareciam ao encerrar o app. Escolhemos persistir essas memórias porque elas registram o que a Frost aprendeu com o usuário e precisam continuar disponíveis nas próximas sessões.

Na aba **Diário**, o botão **Guardar** mantém a confirmação existente e passa a salvar no SQLite. O atalho de **memórias**, no topo do Diário, abre a lista para inserir, buscar, editar e excluir registros. A Frost continua reconhecendo etiquetas ao digitar pelo Diário. Na tela de gerenciamento, as etiquetas podem ser informadas manualmente. O rascunho ainda não confirmado e as reações momentâneas da Frost ficam em memória.

## Banco e código

O pacote `sqflite` abre o arquivo no diretório de bancos do aplicativo. No primeiro uso, `onCreate` cria a tabela `memorias` automaticamente, na versão 1 do esquema.

| Coluna | Tipo | Uso |
| --- | --- | --- |
| `id` | INTEGER | Chave primária gerada pelo SQLite. Identifica o registro na edição e na exclusão. |
| `texto` | TEXT | O relato que o usuário quer guardar. |
| `etiquetas` | TEXT | As etiquetas serializadas em uma lista JSON. |
| `criada_em` | INTEGER | Data e hora da criação em milissegundos desde a época Unix. |

- [Memoria.dart](../lib/persistencia/Memoria.dart) representa o registro. `toMap()` prepara os dados para salvar e `fromMap()` reconstrói o objeto a partir da linha do banco.
- [BancoMemorias.dart](../lib/persistencia/BancoMemorias.dart) abre o SQLite e executa o CRUD com `Future`, `async` e `await`. A lista vem das memórias mais recentes para as mais antigas. A edição preserva o ID e a data de criação, e a exclusão pede confirmação na tela.
- [AtvPersistencia.dart](../lib/persistencia/AtvPersistencia.dart) é a tela de gerenciamento e também pode rodar sozinha. A busca usa a expressão SQL `instr(lower(texto), lower(?)) > 0`. O termo entra como parâmetro e o SQLite devolve apenas as linhas que contêm o trecho digitado. A conversão de maiúsculas e minúsculas do SQLite padrão cobre ASCII. Para letras acentuadas, digite com a mesma capitalização do registro.
- [AtvNavegacao_provider.dart](../lib/integracao/AtvNavegacao_provider.dart) integra a persistência ao Diário do app principal, iniciado por [main.dart](../lib/main.dart).

O app principal usa `codice_memorias.db` e insere o exemplo da livraria somente na criação do banco. A demonstração usa `codice_memorias_demo.db` e começa vazia na primeira execução. Os bancos são independentes.

## Como rodar no Android

Na raiz do repositório, com o emulador ligado:

```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554 -t lib/persistencia/AtvPersistencia.dart
```

Troque `emulator-5554` pelo ID listado no seu PC. A demo roda localmente, sem API e sem login. Para ver a integração, inicie `main.dart` com a URL HTTPS da API e siga o [roteiro de comunicação segura](COMUNICACAO_SEGURA.md) até abrir o Diário.

## Roteiro para apresentar em 5 a 8 minutos

1. **Contexto (1 min).** Explique por que perder a lista do Diário afetava as memórias da Frost.
2. **Inserção e leitura (1 a 2 min).** Na demo, toque em **Nova memória**. Use “Hoje estudei SQLite com a Frost” e as etiquetas “estudo, SQLite”. Salve e mostre o registro na lista. Crie uma segunda memória para a busca ficar visível.
3. **Busca e edição (1 min).** Busque por “SQLite” e mostre que sobra a memória relacionada. Edite o texto para “Hoje revisei SQLite com a Frost” e salve.
4. **Reinício e exclusão (1 a 2 min).** Encerre o app com `q` no terminal do Flutter. Rode o mesmo comando de novo, sem desinstalar o app nem limpar seus dados. Mostre que o texto editado continua na lista. Exclua a segunda memória, confirme e mostre que ela sumiu.
5. **Código (1 a 2 min).** Mostre `toMap()` e `fromMap()`, a criação da tabela no `onCreate`, o `whereArgs` da busca e os métodos assíncronos.

## Entrega

Envie o [link da pasta das atividades](https://github.com/RamonCout0/Projeto-Codice/tree/main/projeto/atividades) no Moodle. A atividade aceita o link do repositório como formato de entrega.
