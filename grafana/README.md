# grafana

Esta stack sobe o Grafana OSS com persistência local, provisionamento de datasources e dashboards.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_SCHEMA`, `DB_USER`, `DB_PASSWORD`: conexão PostgreSQL usada pelo Grafana.
- `GF_SERVER_DOMAIN`: domínio externo do Grafana.
- `GF_SERVER_ROOT_URL`: URL pública completa.
- `GF_AUTH_GOOGLE_ENABLED`: habilita login Google.
- `GF_AUTH_GOOGLE_CLIENT_ID` e `GF_AUTH_GOOGLE_CLIENT_SECRET`: credenciais OAuth.
- `GF_LOG_LEVEL`: nível de log.

## Arquivos de configuração

- `config/grafana.ini`: configuração principal do Grafana.
- `config/provisioning/datasources/datasources.yml`: provisiona Prometheus, PostgreSQL por variáveis, RabbitMQ, Pushgateway e Redis.
- `config/provisioning/dashboards/dashboards.yml`: carrega dashboards por arquivos.
- `config/provisioning/dashboards/from-own-grafana/*.json`: dashboards importados, incluindo RabbitMQ, PostgreSQL, Loki e métricas de processos.

## Como subir

```shell
make -C grafana start
```

## Acesso

- UI: <http://localhost:3000>
- Health check: <http://localhost:3000/api/health>
- Pela rota sugerida do túnel: `https://grafana.YOUR_DOMAIN`

Login padrão da imagem: `admin` / `admin`. Altere no primeiro acesso.

## Dados persistentes

O diretório `${WORKDIR}` é montado em `/var/lib/grafana` e armazena banco interno, plugins instalados e estado local.

## Particularidades

- O Grafana está em modo `production`.
- Login anônimo está desabilitado.
- A configuração já deixa Google OAuth preparado, mas desabilitado por padrão.
- O intervalo mínimo de atualização de dashboards é `1s`.
- Datasources provisionados esperam que serviços como `prometheus`, `rabbitmq`, `redis` e `pushgateway` estejam na rede `docker-services`.

## Operação

Ver logs:

```shell
make -C grafana logs
```

Reiniciar após alterar provisionamento:

```shell
make -C grafana restart
```

## Plugins removidos

### Por exigirem licença Enterprise

- grafana-cloudflare-datasource
- grafana-honeycomb-datasource
- grafana-jenkins-datasource
- grafana-logicmonitor-datasource
- grafana-looker-datasource
- grafana-mongodb-datasource
- grafana-zendesk-datasource

### Outros erros

- elasticsearch
- graph
- kensobi-spcboxplot-panel
- kensobi-spcbullet-panel
- loki
- tempo

## Referências

<https://grafana.com/docs/grafana/latest/administration/provisioning/>
<https://grafana.com/docs/grafana/latest/setup-grafana/configure-docker/#default-paths>
