# pushgateway

Esta stack sobe o Prometheus Pushgateway para receber métricas de jobs batch ou processos curtos.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `PUSHGATEWAY_LOG_LEVEL`: nível de log; padrão `info`.
- `WORKDIR_MINDEPTH`: profundidade usada em limpezas do volume.

## Como subir

```shell
make -C pushgateway start
```

## Acesso

- UI/métricas: <http://localhost:9091>
- Health check: <http://localhost:9091/-/healthy>
- Pela rota sugerida do túnel: `https://pushgateway.YOUR_DOMAIN`

## Dados persistentes

`${WORKDIR}` é montado em `/pushgateway`.

O compose usa:

```text
--persistence.file=/pushgateway/persistence.store
```

Isso preserva métricas entre reinícios do contêiner.

## Envio de métricas

Padrão do ponto de envio:

```text
http://localhost:9091/metrics/job/<job_name>
```

Exemplo:

```sh
cat <<'EOF' | curl --data-binary @- http://localhost:9091/metrics/job/batch_cleanup
# TYPE backup_duration_seconds gauge
backup_duration_seconds 3.42
EOF
```

## Particularidades

- `--web.external-url` está configurado como `https://pushgateway.my-domain.com`. Ajuste no Compose se o domínio público for outro.
- O Prometheus coleta este serviço em `pushgateway:9091` com `honor_labels: true`.

## Referências

<https://prometheus.io/docs/instrumenting/pushing/>
<https://github.com/prometheus/pushgateway>
