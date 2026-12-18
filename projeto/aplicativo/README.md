# Aplicativo Flutter do Códice

O guia de entrada, o mapa das funcionalidades e os comandos de integração estão no [README principal](../../.github/README.md). Abra esta pasta no Android Studio.

Na abertura, Iris apresenta o aplicativo. [Ver a tela de boas-vindas](../documentacao/imagens/boas-vindas.webp)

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

No app de desktop do Windows o 3D não aparece. Sem modelo, a NAVI fica vazia
até você importar um `.vrm` (o app não traz imagem pronta).


## Desenvolvimento

O ponto de entrada é [lib/main.dart](lib/main.dart). As telas e seus dados estão em [lib/funcionalidades](lib/funcionalidades). O código dos serviços de conta e cidade fica em [../servicos](../servicos). A proposta de design e as referências originais estão em [Visão do produto](../documentacao/visao-do-produto.md).
