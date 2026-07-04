# prometheus

Esta stack sobe Prometheus para coletar métricas dos serviços na rede `docker-services`.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `PROMETHEUS_LOG_LEVEL`: nível de log; padrão `info`.
- `WORKDIR_MINDEPTH`: profundidade usada em limpezas do volume.

## Arquivos de configuração

- `config/prometheus.yml`: configuração principal.
- `config/scrape_configs/*.yml`: alvos de coleta por serviço.

Configuração global:

- `scrape_interval: 1s`
- `evaluation_interval: 1s`
- `--web.enable-lifecycle` habilita reload via API.

Alvos atuais:

- `cloudflared:20241`
- `grafana:3000`
- `loki:3100`
- `prometheus:9090`
- `promtail:19080`
- `pushgateway:9091`

Para adicionar um alvo, crie um novo arquivo `*.yml` em `config/scrape_configs/`.

## Como subir

```shell
make -C prometheus start
```

## Acesso

- UI: <http://localhost:9090>
- Health check: <http://localhost:9090/-/healthy>
- Pela rota sugerida do túnel: `https://prometheus.YOUR_DOMAIN`

## Dados persistentes

`${WORKDIR}` é montado em `/prometheus` e guarda a base TSDB.

## Pushgateway

O Prometheus coleta o Pushgateway em `pushgateway:9091`.

Exemplo de envio:

```sh
cat <<'EOF' | curl --data-binary @- http://localhost:9091/metrics/job/batch_cleanup
# TYPE backup_duration_seconds gauge
backup_duration_seconds 3.42
EOF
```

## Operação

Ver logs:

```shell
make -C prometheus logs
```

Recarregar configuração sem reiniciar, quando o contêiner estiver de pé:

```shell
curl -X POST http://localhost:9090/-/reload
```

## Referências

<https://prometheus.io/docs/prometheus/latest/getting_started/>
<https://prometheus.io/docs/prometheus/latest/configuration/configuration/>
