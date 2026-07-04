# loki

Esta stack sobe o Grafana Loki para armazenamento e consulta de logs.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `LOKI_LOG_LEVEL`: nível de log; padrão `info`.
- `WORKDIR_MINDEPTH`: profundidade usada em limpezas do volume.

## Arquivos de configuração

- `config/config.yml`: configuração do Loki.

Pontos relevantes do arquivo:

- `auth_enabled: false`: sem autenticação interna.
- `schema: v13` com `store: tsdb`.
- `object_store: filesystem`: chunks e índice ficam no filesystem local.
- `path_prefix: /loki`: diretório base dentro do contêiner.
- Limites de ingestão aumentados para `32 MB`.
- Cache de query range habilitado com cache embutido de `100 MB`.

## Como subir

```shell
make -C loki start
```

## Acesso

- API HTTP: <http://localhost:3100>
- Ready check: <http://localhost:3100/ready>
- gRPC: `localhost:9095`
- Pela rota sugerida do túnel: `https://loki.YOUR_DOMAIN`

## Dados persistentes

`${WORKDIR}` é montado em `/loki` e guarda chunks, índice e dados TSDB.

## Integração

O Promtail envia logs para:

```text
http://loki:3100/loki/api/v1/push
```

O Prometheus coleta métricas de Loki em `loki:3100` quando `prometheus/config/scrape_configs/grafana_loki.yml` está ativo.

## Operação

Ver logs:

```shell
make -C loki logs
```

Instalar o driver Docker do Loki no host, se quiser enviar logs direto pelo Docker:

```sh
docker plugin install grafana/loki-docker-driver:3.3.2-amd64 --alias loki --grant-all-permissions
```

## Referências

<https://github.com/grafana/loki/blob/main/docs/sources/setup/install/docker.md>
<https://github.com/grafana/loki/blob/main/docs/templates/configuration.template>
<https://grafana.com/docs/loki/latest/configure/>
<https://grafana.com/docs/loki/latest/operations/storage/filesystem/>
