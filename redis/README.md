# redis

Esta stack sobe Redis Alpine com configuração local.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `REDIS_LOG_LEVEL`: nível de log; padrão `notice`.

## Arquivos de configuração

- `config/redis.conf`: configuração usada por `redis-server`.

Configuração atual:

```conf
appendonly yes
appendfsync everysec
maxmemory 2gb
maxmemory-policy allkeys-lru
```

O serviço executa Redis 8.10 como instância standalone. AOF com sincronização a cada segundo e snapshots RDB mantêm os dados após reinicializações; isso não substitui backups fora da VM. O limite de dados é 2 GiB e o contêiner pode usar até 4 GiB para acomodar overhead e operações de persistência.

Sentinel não é usado: uma única VM é um único domínio de falha. Alta disponibilidade requer ao menos uma réplica e processos Sentinel em domínios de falha independentes.

## Como subir

```shell
make -C redis start
```

## Acesso

- Host: `localhost` (somente na própria VM)
- Porta: `6379`
- Dentro da rede Docker: `redis:6379`

## Dados persistentes

O volume nomeado `data` é montado em `/data`.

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
