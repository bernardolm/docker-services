# docker-services

Receitas Docker Compose para os serviços que rodam no meu servidor caseiro: automação residencial, monitoramento, DNS, bancos de dados e aplicativos de uso pessoal.

Cada serviço fica num diretório próprio e independente, com o seu `compose.yaml`, um `.env.sample` com as variáveis que ele usa e, quando precisa, arquivos de configuração e scripts auxiliares.

## Serviços

| Diretório | Serviço |
|---|---|
| `atuin` | Servidor de sincronização do histórico do shell (Atuin) |
| `birdnet` | Identificação de aves pelo som de um microfone (BirdNET-Go) |
| `casaos` | Painel para gerenciar o servidor e os containers (CasaOS) |
| `emqx` | Broker MQTT (EMQX) |
| `grafana` | Dashboards e alertas (Grafana) |
| `homeassistant` | Automação residencial (Home Assistant) |
| `homebox` | Inventário de itens da casa (Homebox) |
| `linkwarden` | Gerenciador de links e favoritos (Linkwarden) |
| `loki` | Agregação de logs (Loki) |
| `node-red` | Automações em fluxos visuais (Node-RED) |
| `obsidian` | Obsidian acessível pelo navegador |
| `ollama` | Modelos de linguagem locais (Ollama) |
| `pihole` | DNS da rede local com bloqueio de anúncios (Pi-hole) |
| `postgres17` | Banco PostgreSQL 17 compartilhado |
| `prometheus` | Coleta de métricas (Prometheus) |
| `pushgateway` | Recebe métricas enviadas por jobs (Prometheus Pushgateway) |
| `redis` | Redis |
| `sencho` | Painel para gerenciar as stacks do Docker Compose (Sencho) |
| `siyuan` | Notas pessoais (SiYuan) |
| `vaultwarden` | Gerenciador de senhas compatível com Bitwarden (Vaultwarden) |
| `zigbee2mqtt` | Ponte entre dispositivos Zigbee e o MQTT (Zigbee2MQTT) |

Alguns diretórios têm um `README.md` com detalhes do próprio serviço.

## Como funciona

- **Base comum:** os serviços herdam de `_base/compose.yaml` (via `extends`) o fuso horário, a política de reinício, o `.env` do diretório e a rede compartilhada.
- **Rede compartilhada:** todos os containers usam a rede Docker externa `docker-services` (`172.42.0.0/24`), criada por `network.sh`. Assim um serviço acessa o outro pelo nome do container.
- **Makefile compartilhado:** o `Makefile` de cada diretório é um link simbólico para o `Makefile` da raiz. Ele só roda de dentro do diretório de um serviço.
- **Scripts opcionais:** se o diretório tiver `pre.sh`, ele roda antes de subir o serviço; se tiver `post.sh`, roda depois.

## Uso

1. Entre no diretório do serviço:

   ```sh
   cd grafana
   ```

2. Copie o `.env.sample` para `.env` e preencha os valores reais (senhas, tokens, IPs). O `.env` é ignorado pelo git e nunca deve ser commitado.

   ```sh
   cp .env.sample .env
   ```

3. Suba o serviço:

   ```sh
   make deploy
   ```

Principais alvos do `Makefile`:

| Alvo | O que faz |
|---|---|
| `make deploy` | Remove o container, roda `pre.sh`, sobe o serviço, roda `post.sh` e mostra os logs |
| `make restart` | Remove o container, sobe de novo e mostra os logs |
| `make start` | Cria a rede, se preciso, e sobe o serviço |
| `make stop` | Para o serviço |
| `make remove` | Para e remove o container |
| `make logs` | Acompanha os logs |
| `make info` | Mostra o serviço e os scripts que serão usados |

Para subir de uma vez todos os serviços que não estão na lista `ignore`, rode na raiz:

```sh
./restart-all.sh
```

## Outros arquivos da raiz

- `_etc_docker_daemon.json`: configuração do daemon do Docker no servidor (`/etc/docker/daemon.json`), com os dados em `/mnt/data` e métricas expostas para o Prometheus.
- `_etc_containerd_config.toml`: configuração do containerd no servidor (`/etc/containerd/config.toml`).

## Segurança

Nenhum segredo real fica no repositório. Os valores em `.env.sample`, `*.sample.yaml` e os padrões nos `compose.yaml` são apenas exemplos (`dummy-password`, `dummy-token`, `dummy-secret`, IPs genéricos). Os valores reais ficam nos arquivos `.env` e `secrets.yaml` de cada serviço, que o `.gitignore` exclui.
