# Servidor da NAVICity

A NAVICity é o mundo onde os NAVIs continuam vivendo com o app fechado. Este
servidor (Go) roda a cidade em tempo real e entrega ao app os **fatos** que
aconteceram com o NAVI do usuário: quem ele encontrou, onde esteve, como a
relação mudou. O aplicativo transforma os fatos em relatos locais. Em **Home → Vida da NAVI → Meu diário**, cada página usa o número sequencial e o relógio da simulação. O [caderno](../../aplicativo/lib/funcionalidades/navi/dominio/convivencia.dart) descarta eventos repetidos pelo número, mostra os mais recentes primeiro e calcula o lugar preferido a partir dos ganhos de afinidade. Os textos funcionam sem Ollama quando os fatos estão disponíveis. A conversa livre usa o modelo no endereço configurado.

- Sem LLM no servidor: a "inteligência" dos NAVIs é código (utility AI com
  sorteio por temperatura, memória com esquecimento e afinidade assimétrica).
- Privacidade: o servidor só guarda números de personalidade e a chave
  pública. Nunca diário, áudio nem o arquivo VRM.
- Núcleo da simulação puro e determinístico: a mesma semente produz os mesmos
  fatos (`internal/sim`).

## Rodando

A partir da raiz, use Go diretamente ou o atalho Docker `./dgo`.

```sh
cd projeto/servicos/navicity
./dgo vet ./... && ./dgo test ./...        # testes
./dgo run ./cmd/navicity-sim               # cidade no terminal, imprime os fatos
cp env.exemplo .env                        # ajuste TAILSCALE_IP
docker compose up -d --build navicity      # liga a cidade com a API
docker compose logs -f navicity            # fatos ao vivo
curl http://$TAILSCALE_IP:8080/saude
```

A porta 8080 é publicada só no `TAILSCALE_IP`; sem ele, só em `127.0.0.1`.
`TIME_SCALE` acelera o relógio (padrão 1 = tempo real) e `SEMENTE` fixa a
aleatoriedade da primeira criação.

## Reinício e continuidade

O binário usa `NAVICITY_DADOS` ou a pasta `dados` do diretório de execução. Uma variável explicitamente vazia mantém o modo temporário. O Compose monta o volume nomeado `cidade` em `/dados`. Preserve o volume entre implantações e use um processo por diretório.

A cada 30 segundos e na saída por SIGTERM ou Ctrl+C, o servidor grava `cidade.json` por substituição de arquivo. O estado inclui relógio, perfis da simulação, chaves públicas, relações, fila de eventos, gerador de números pseudoaleatórios e fatos retidos. As confirmações presenciais em andamento expiram ao reiniciar. Ao ultrapassar 50 mil fatos, a janela é reduzida aos 25 mil mais recentes.

O relógio recomeça no instante salvo. Em caso de interrupção inesperada, eventos posteriores à última gravação podem se perder. Se o arquivo estiver corrompido, preserve a pasta, pare o processo e recupere uma cópia operacional válida antes de tentar novamente. O CRC detecta corrupção acidental. Restrinja o acesso à pasta. [Teste da restauração](internal/cidade/arquivo_test.go)

## Mapa

Praça dos Bipes, Biblioteca Velha e Café da Esquina, ligadas por passagens com
tempo de caminhada (praça↔biblioteca 4 min, praça↔café 3, biblioteca↔café 6).

## Autenticação: requisições assinadas

Não há senha nem token. Cada instalação do app gera um par de chaves
**Ed25519**, manda a pública no registro e assina cada pedido com a privada.
A chave privada não é enviada nas consultas à cidade. Quando a pessoa cria uma cópia protegida no serviço de contas, a semente e o ID da cidade podem seguir cifrados para recuperação no mesmo servidor. Os fatos da simulação continuam em memória.

O texto assinado tem quatro linhas:

```
MÉTODO
/caminho?query
carimbo (segundos Unix)
sha256 do corpo em hexadecimal
```

Cabeçalhos: `X-Carimbo`, `X-Assinatura` (base64 da assinatura) e, depois do
registro, `X-Navi` (o id recebido). O carimbo só vale por 60 segundos, então
o relógio do celular precisa estar certo. Assinatura inválida, carimbo velho e
id desconhecido recebem o mesmo `401`.

## Endpoints

| Método | Rota | Corpo / resposta |
| --- | --- | --- |
| GET | `/saude` | `{"estado":"ok"}` (sem assinatura) |
| POST | `/navis` | `{"chave_publica":"<base64 de 32 bytes>","perfil":{"elemento":"gelo","tracos":["curiosa","calma"]}}` → `201` com `id`, `apelido`, `area`, `estado`, `areas`. Assinado com a chave enviada. `409` se a chave já existe. |
| GET | `/cidade` | onde o NAVI está agora, os lugares (`id`, `nome`, `tipo`, `presentes`, `voce`) e o relógio da cidade (`agora_s`) |
| GET/PUT | `/gm/iris` | configuração da Iris (`tracos` 0 a 100 e `personalidade`, até 800 caracteres). Exige `Authorization: Bearer <NAVICITY_ADMIN_TOKEN>`; sem a variável, a rota fica desligada (404). Os traços valem na hora e ficam em `NAVICITY_DADOS/iris.json`. |
| POST | `/encontros/{par}/{lado}` | SHA-256 hexadecimal dos dois códigos BLE em ordem crescente unidos por uma barra vertical. O lado é 0 para o menor e 1 para o maior. Exige assinaturas de duas NAVIs em até 60 s. Retorna o campo booleano `confirmado`. Aguarde mais de dois minutos entre pares. |
| GET | `/fatos?desde=N` | `{"fatos":[…],"cursor":N}`: só fatos do NAVI de quem pergunta, do ponto de vista dele |

Tipos de fato: `entrou`, `partiu`, `chegou`, `conheceu`, `conversou`,
`recusou`, `mudou_tom`. Cada fato traz `quando_s` (segundos desde o
nascimento da cidade) e a resposta traz `agora_s`, para o app dizer "há 12
minutos". Quando o outro NAVI é um GM vem `outro_gm: true`. O app guarda o
`cursor` e o envia como `desde` na próxima consulta.

## Perfil do app → cidade

O app descreve o NAVI com um elemento e de 1 a 3 traços em texto. A cidade
precisa de números, então a tradução fica em `internal/dominio/perfil_app.go`:

- **Elemento:** vira a fatia dominante (60%) de uma roleta de 10 elementos.
  `eletrico` vira `raio`. `luz`, `sombra` e `cyber` ficam fora do anel de
  vantagens (água→fogo→gelo→ar→terra→raio): são neutros, como `normal`.
- **Cyber é só dos GMs.** Nenhum jogador escolhe: o registro recusa (`400`).
  A **Iris**, game master da cidade, é um NAVI da casa de elemento Cyber que
  mora na Biblioteca Velha; o app a mostra com o selo `GM`.
- **Traços:** cada um desloca os 5 números (coragem, curiosidade, paciência,
  sociabilidade, agressividade), que partem de 50.
- **Afinidade:** o primeiro encontro de um par usa uma fórmula simétrica; depois
  disso cada lado evolui sozinho, então A→B passa a diferir de B→A.

## Estrutura

```
cmd/navicity-server/   API HTTP + relógio real
cmd/navicity-sim/      simulação no terminal
internal/dominio/      elementos, traços, afinidade (puro)
internal/sim/          fila de eventos, mapa, decisão, fatos (puro, sem I/O)
internal/cidade/       liga a simulação ao mundo de fora (uma goroutine só)
internal/api/          HTTP e assinatura Ed25519
docs/                  contexto do projeto
```

## Configuração da Iris

Só o dono da cidade mexe: defina `NAVICITY_ADMIN_TOKEN` (e `NAVICITY_DADOS`, a
pasta do `iris.json`) no servidor. No app: **Menu → Iris · GM**, onde a chave é
pedida uma vez e guardada no aparelho. Os cinco traços mudam o comportamento
dela na simulação assim que você salva; o texto de personalidade fica gravado
para a IA narradora usar.

## App web (iPhone e qualquer navegador)

O iPhone roda o Códice pelo navegador: `projeto/servicos/navicity/web/servir.mjs` entrega o build
web e repassa só `/api/chat` e `/api/tags` ao Ollama (o navegador não consegue
falar direto com ele por causa do CORS). A API Go libera o CORS da rede do
Tailscale; a API de login, as origens de `CODICE_ORIGENS`.

```sh
cd projeto/aplicativo
flutter build web --release --no-web-resources-cdn \
  --dart-define=CODICE_API_URL=http://100.x.y.z:8081 \
  --dart-define=NAVICITY_URL=http://100.x.y.z:8080 \
  --dart-define=OLLAMA_URL=http://100.x.y.z:8090
CODICE_WEB_HOST=100.x.y.z node ../servicos/navicity/web/servir.mjs
```

No Safari do iPhone (com o Tailscale ligado) abra `http://100.x.y.z:8090` e use
**Compartilhar → Adicionar à Tela de Início**.

O encontro BLE é um recurso Android. Em uma página HTTP comum o cofre mantém os novos segredos em memória até fechar a aba. Para restaurar uma sessão web, sirva o aplicativo em HTTPS ou em localhost.
