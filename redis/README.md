# redis

Esta stack sobe Redis Alpine com configuração local.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `REDIS_LOG_LEVEL`: nível de log; padrão `notice`.
- `WORKDIR_MINDEPTH`: profundidade usada em limpezas do volume.

## Arquivos de configuração

- `config/redis.conf`: configuração usada por `redis-server`.

Configuração atual:

```conf
appendonly yes
maxmemory-policy allkeys-lru
```

Isso habilita AOF e define política LRU para remoção de chaves quando houver limite de memória.

## Como subir

```shell
make -C redis start
```

## Acesso

- Host: `localhost`
- Porta: `6379`
- Dentro da rede Docker: `redis:6379`

## Dados persistentes

`${WORKDIR}` é montado em `/data`.

## Ajuste obrigatório no host

O overcommit de memória precisa estar habilitado. Sem ele, salvamento em segundo plano ou replicação podem falhar.

Adicione ao `/etc/sysctl.conf`:

```conf
vm.overcommit_memory = 1
```

Ou aplique imediatamente:

```shell
sudo sysctl vm.overcommit_memory=1
```

Referência do problema:

<https://github.com/jemalloc/jemalloc/issues/1328>

## Operação

Ver logs:

```shell
make -C redis logs
```
