# rabbitmq

Esta stack sobe RabbitMQ com interface de gerenciamento, métricas Prometheus e plugins adicionais.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `RABBITMQ_DEFAULT_USER`: usuário inicial.
- `RABBITMQ_DEFAULT_PASS`: senha inicial.
- `RABBITMQ_ADMIN_PASSWORD`: senha administrativa usada por fluxos auxiliares.

Evite manter `guest` em ambientes acessíveis pela rede.

## Arquivos de configuração

- `config/enabled_plugins`: habilita `rabbitmq_management`, `rabbitmq_management_agent`, `rabbitmq_prometheus`, `rabbitmq_top` e `rabbitmq_message_deduplication`.
- `config/rabbitmq.conf`: ajusta coleta de estatísticas para `1000 ms`, nível de log e permissões temporárias para funcionalidades depreciadas.
- `config/TLS-STRATEGY.md`: estratégia documentada para migração gradual para TLS e mTLS.

## Como subir

```shell
make -C rabbitmq start
```

## Acesso

- AMQP: `localhost:5672`
- UI de gerenciamento: <http://localhost:15672>
- Métricas Prometheus: <http://localhost:15692/metrics>
- Pela rota sugerida do túnel: `https://rabbitmq.YOUR_DOMAIN`

## Dados persistentes

- `${WORKDIR}/var_lib` -> `/var/lib/rabbitmq`
- `${WORKDIR}/plugins` -> `/extra-plugins`

Plugins extras podem ser colocados em `${WORKDIR}/plugins` e serão adicionados ao diretório de plugins do RabbitMQ.

## Monitoramento

O plugin `rabbitmq_prometheus` expõe métricas na porta `15692`. O Grafana já possui datasource e dashboards relacionados ao RabbitMQ.

## TLS

O TLS ainda não está ativo no Compose principal. Para planejar a migração, siga [`config/TLS-STRATEGY.md`](config/TLS-STRATEGY.md).

## Operação

Ver logs:

```shell
make -C rabbitmq logs
```

Recriar:

```shell
make -C rabbitmq restart
```

## Referência

<https://www.rabbitmq.com/configure.html>
