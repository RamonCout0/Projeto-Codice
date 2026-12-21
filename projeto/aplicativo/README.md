# Aplicativo Flutter do Códice

O guia de entrada, o mapa das funcionalidades e os comandos de integração estão no [README principal](../../.github/README.md). Abra esta pasta no Android Studio.

Na abertura, **Conhecer o Códice com Iris** inicia 12 missões. Depois de entrar, **Menu → Guia da Iris** permite retomar o treino e abrir as telas relacionadas. [Ver a tela de boas-vindas](../documentacao/imagens/boas-vindas.webp)

## Atualizar uma instalação

Leia o [marco de estabilização](../documentacao/ESTABILIZACAO.md) antes de migrar. O SQLite v3 depende do cofre seguro. Use uma cópia protegida e guarde a chave separadamente. Uma exportação JSON não substitui a cópia. A missão 8 diferencia as opções de privacidade.

Execute `flutter test test/memorias_sqlite_test.dart test/central_test.dart test/guia_iris_test.dart` para verificar migração, isolamento, horários e acessibilidade do guia. A versão web exige HTTPS ou localhost para persistir as chaves.

## Rodando no celular

Precisa do Flutter 3.47+ e do Dart 3.13+ (ambiente validado anteriormente com JDK 21). Ative a depuração USB no Android,
conecte o cabo e, na pasta do projeto:

```sh
flutter pub get
flutter devices   # o celular tem que aparecer aqui
flutter run       # instala e abre no aparelho
```

Para gerar um APK e mandar para o celular: `flutter build apk --debug`
(o arquivo sai em `build/app/outputs/flutter-apk/`). No PC, o app aparece
dentro de uma moldura de celular; no aparelho ele ocupa a tela toda.

## Conversa com o Gemma (Ollama no PC)

A conversa usa o **gemma3:1b** rodando no [Ollama](https://ollama.com), no
PC. O modelo (~800 MB) não vai para o GitHub: cada máquina instala o seu.

1. Instale o Ollama e baixe o modelo:
   ```sh
   ollama pull gemma3:1b
   ```
2. Deixe o Ollama aceitar conexões da rede (o celular fala com o PC pelo
   Wi-Fi). No Windows, crie a variável de ambiente `OLLAMA_HOST=0.0.0.0`,
   feche o Ollama pela bandeja e abra de novo. Se o Firewall perguntar,
   libere a rede privada (porta 11434).
3. Descubra o IP do PC (`ipconfig`, linha "Endereço IPv4") e, no app, abra
   **Menu → Configurações** e coloque `http://IP-DO-PC:11434`. Toque em
   "salvar e testar".

Celular e PC precisam estar na mesma rede Wi-Fi. No emulador Android o
endereço padrão `http://10.0.2.2:11434` já aponta para o PC. Também dá para
fixar o endereço na hora de rodar:
`flutter run --dart-define=OLLAMA_URL=http://192.168.0.10:11434`.

O aplicativo propõe até seis lembranças marcadas como pessoais. Revise o que será enviado ao Ollama. O histórico da conversa, o perfil e a cidade também entram no contexto. Comandos locais como `/aprendi`, `/pergunta`, `/agenda` e `/lembrar` dispensam o modelo.

No Android, use o microfone para ditar, o marcador para guardar um rascunho e o alto-falante para ouvir uma resposta. O reconhecimento e a voz dependem do aparelho. Veja o [roteiro de validação](../documentacao/ROTEIRO.md#validação-antes-de-publicar).

## NAVI em 3D (VRM)

O app mostra a NAVI em 3D a partir de um modelo **.vrm** (o formato do
VRoid). O modelo é importado no próprio celular: **Menu → Importar NAVI**
(ou "trocar NAVI" na Home). Copie o `.vrm` para o celular por cabo, Drive ou
e-mail e escolha o arquivo. Nenhum `.vrm` vai para o repositório, porque cada
modelo tem a sua licença (a Alice, por exemplo, não permite redistribuir).

Na mesma tela dá para importar **animações prontas**, em três momentos. Vale
`.vrma` (como as do VRoid Motion Pack) ou `.fbx` do **Mixamo**: o visualizador
converte o esqueleto do Mixamo para o do VRM sozinho (`../ferramentas/navi_3d/src/mixamo.js`).
No [mixamo.com](https://www.mixamo.com), baixe em **FBX Binary (.fbx)**, com
**Without Skin**. Os arquivos também ficam só no aparelho.

| Animação | Quando toca |
| --- | --- |
| Parada | o tempo todo, em repetição |
| Aceno | quando você toca na NAVI |
| Comemorar | quando ela fica feliz |

Sem animações importadas, a NAVI usa movimentos simples feitos pelo próprio app
(respirar, balançar e acenar). Por cima de qualquer animação, o app controla
o rosto: pisca, muda a expressão conforme o humor e mexe a boca enquanto o
Gemma responde. A foto pequena da NAVI (Diário, Conversa, menu) é tirada do
próprio modelo depois que ele carrega.

O 3D funciona no Android e na web (`flutter run -d edge`). Na web,
o que é importado pela tela vale só até fechar a aba, e o `flutter run -d edge`
abre um navegador limpo a cada execução. Para apresentar, coloque os arquivos em
[assets/navi_local/](assets/navi_local/LEIA-ME.md) (`modelo.vrm`,
`parada.fbx`, `aceno.fbx`, `comemorar.fbx`): o app carrega tudo sozinho, na web
e no celular, e a pasta fica fora do Git.

O 3D roda numa WebView com [three.js](https://threejs.org) e
[three-vrm](https://github.com/pixiv/three-vrm). O código fica em `../ferramentas/navi_3d/`
e é empacotado em `assets/navi_3d/navi.js`. Para alterar:

```sh
cd ../ferramentas/navi_3d
npm install
npm run build
```

O [avatar](lib/funcionalidades/navi/apresentacao/avatar_navi.dart) usa a arte vetorial quando não há modelo ou a plataforma não oferece suporte a 3D, inclusive no desktop Windows.


## Desenvolvimento

O ponto de entrada é [lib/main.dart](lib/main.dart). As telas e seus dados estão em [lib/funcionalidades](lib/funcionalidades). O código dos serviços de conta e cidade fica em [../servicos](../servicos). A proposta de design e as referências originais estão em [Visão do produto](../documentacao/visao-do-produto.md).

### Testar a central de pedidos

Use `flutter test test/central_test.dart test/guia_iris_test.dart`. Os testes simulam o reconhecimento de voz e a leitura. No aparelho, confira os exemplos do [guia de pedidos](../../.github/README.md#pedidos-em-português).

1. Abra a missão 7, escolha Agenda e simule uma frase. Nenhum aplicativo externo deve abrir.
2. Em Conversa, envie “modo foco” e cancele. Confira o rascunho. Oculte Foco nas preferências e repita a tentativa.
3. Limpe o rascunho e abra Voz em turnos. Dite “como foi minha semana?”, revise e ouça. Cancele o segundo ditado. Confira se a sessão pausou.
4. Teste a volta do reconhecedor com bloqueio ao sair ativo, voz indisponível, conexão interrompida e um aparelho sem aplicativo de calendário.

### Onde fazer cada alteração

| Tarefa | Comece por | Confira depois |
| --- | --- | --- |
| Incluir um formato de pedido | [Central](lib/funcionalidades/conversa/dados/central.dart) e [confirmação](lib/funcionalidades/conversa/apresentacao/central_tela.dart) | Verifique a missão 7, as preferências, a prévia e o cancelamento |
| Ajustar fases, expressões e páginas | [Convivência](lib/funcionalidades/navi/dominio/convivencia.dart) e [Vida da NAVI](lib/funcionalidades/navi/apresentacao/vida_navi.dart) | Execute `flutter test test/convivencia_test.dart test/telas_test.dart` |
| Relacionar um termo a um interesse | [Assuntos](lib/funcionalidades/navi/dominio/assuntos.dart) | Revise as sugestões e teste a exclusão de notas comuns |
| Mudar o texto ou as alternativas de uma missão | [Roteiro da Iris](lib/app/missoes_iris.dart) | [Teste do guia](test/guia_iris_test.dart) |
| Alterar animação, mapa ou simulador | [Interface do guia](lib/app/guia_iris.dart) | Texto grande, movimento reduzido e retomada |
| Abrir uma funcionalidade pelo guia | [Menu](lib/app/menu.dart) | Entrada como visitante e bloqueios da cidade |
| Adicionar um atalho do celular | [Integrações](lib/app/integracoes.dart) e [Android](android/app/src/main) | Catálogo da missão 7, preferências, cancelamento e ausência do app de destino |
| Rever a troca de aparelho | [Continuidade](lib/funcionalidades/conta/dados/continuidade.dart) e [API](../servicos/contas/README.md) | Execute `dart tool/verificar_troca.dart` com Node disponível |

O treino guarda o índice atual e as missões concluídas em `iris.missoes.v1`. Ao reordenar missões, planeje a migração dos índices ou uma nova versão da preferência. Confira também os conteúdos especiais das missões 7 e 9. O progresso pertence à instalação e fica fora da cópia da conta.

### Regenerar as prévias

No PowerShell, a partir de `projeto/aplicativo`, use o SDK Flutter com as fontes do Material e execute o teste de capturas. O cenário usa preferências temporárias, 30 memórias fictícias e uma cidade simulada.

```powershell
flutter test test/guia_iris_test.dart
$env:CAPTURAS = "1"
$env:CAPTURAS_TEMA = "noturno"
try {
  flutter test --update-goldens test/capturas/capturas_test.dart
} finally {
  Remove-Item Env:CAPTURAS, Env:CAPTURAS_TEMA
}
```

Os PNGs ficam em `test/capturas/saida/`. Para conferir o tema claro, troque `noturno` por `claro`. A galeria usa WebP com 540 pixels de largura. Confira o enquadramento antes de substituir os arquivos em [imagens](../documentacao/imagens). Os testes de interface não reproduzem diálogos nativos de biometria, microfone ou GPS.
