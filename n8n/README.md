# n8n

Esta stack sobe o n8n com um processo web e um worker.

## Serviços

- `n8n`: interface web e execução principal.
- `n8n-worker`: worker iniciado com `command: worker`.

Ambos compartilham a mesma configuração por meio do bloco `x-shared` do Compose.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `DB_TYPE=postgres`: usa PostgreSQL.
- `DB_POSTGRESDB_HOST`: host do banco; padrão sugerido `postgres17`.
- `DB_POSTGRESDB_DATABASE`: banco; padrão sugerido `n8n`.
- `DB_POSTGRESDB_SCHEMA`: schema; padrão sugerido `public`.
- `DB_POSTGRESDB_USER`: usuário do banco.
- `DB_POSTGRESDB_PASSWORD`: senha do banco.
- `N8N_DEFAULT_LOCALE`: localidade; padrão `pt-BR`.
- `N8N_LOG_LEVEL`: nível de log; padrão `info`.
- `N8N_ENCRYPTION_KEY`: chave de criptografia. Defina antes de uso real e nunca troque sem planejar migração.
- `WEBHOOK_URL` e `N8N_EDITOR_BASE_URL`: URLs públicas recomendadas quando exposto por túnel ou proxy.

## Como subir

```shell
make -C n8n start
```

## Acesso

- UI principal: <http://localhost:5678>
- Portas adicionais publicadas: `5679` e `5680`.
- Pela rota sugerida do túnel: `https://n8n.YOUR_DOMAIN`

## Dados persistentes

O compose atual não monta o diretório de dados do n8n. O estado principal deve ficar no PostgreSQL configurado no `.env`.

Se você usar credenciais ou arquivos locais do n8n fora do banco, adicione um volume persistente antes de produção.

## Particularidades

- O worker depende do serviço `n8n`.
- Para execução em fila, configure também Redis e variáveis `EXECUTIONS_MODE`, `QUEUE_BULL_REDIS_HOST` e relacionadas.
- Se usar HTTPS externo pelo Cloudflare Tunnel, revise `N8N_SECURE_COOKIE`, `WEBHOOK_URL` e `N8N_HOST`.

## Operação

Ver logs:

```shell
make -C n8n logs
```

Recriar:

```shell
make -C n8n restart
```
