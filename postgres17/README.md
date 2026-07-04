# postgres 17

Esta stack sobe PostgreSQL 17 Alpine com locale `pt_BR.UTF-8` e extensões contrib.

## Particularidades

- A imagem é construída localmente pelo `Dockerfile`.
- O `Dockerfile` instala `musl-locales`, `tzdata` e `postgresql-contrib`.
- `POSTGRES_INITDB_ARGS` usa ICU com locale `pt-BR`.
- `PGDATA` aponta para `/var/lib/postgresql/data/pgdata`.
- O PostgreSQL escuta em `0.0.0.0`, conforme `config/postgresql.conf`.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `POSTGRES_PASSWORD`: senha do superusuário padrão.
- `POSTGRES_LOG_LEVEL`: nível de log passado via `log_min_messages`; padrão `info`.

## Arquivos de configuração

- `config/postgresql.conf`: configuração montada como leitura em `/etc/postgresql/postgresql.conf` e `/etc/postgresql17/postgresql.conf`.
- `config/postgresql.conf.sample`: referência local.

Configuração atual:

```conf
listen_addresses = '0.0.0.0'
log_destination = 'stdout'
```

## Como subir

```shell
make -C postgres17 start
```

## Acesso

- Host: `localhost`
- Porta: `5432`
- Dentro da rede Docker: `postgres17:5432`

## Dados persistentes

`${WORKDIR}` é montado em `/var/lib/postgresql`.

## Criando banco e extensões

```sql
CREATE DATABASE "my_database";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; -- habilita uuid_generate_v4()
```

## Criando superusuário de aplicação

Armazene a senha em `.env` local ou exporte no shell:

```sh
export POSTGRES_APP_PASSWORD='replace_with_a_strong_password'
psql -v app_password="$POSTGRES_APP_PASSWORD" <<'SQL'
CREATE ROLE "my.username" WITH LOGIN SUPERUSER PASSWORD :'app_password';
GRANT ALL PRIVILEGES ON DATABASE postgres TO "my.username";
SQL
```

Para tornar um usuário existente superusuário:

```sql
ALTER USER "my.username" WITH SUPERUSER;
```

## Backup

```shell
PGPASSWORD="$POSTGRES_PASSWORD" pg_dump --file=/tmp/postgres_backup_file.sql --verbose --data-only --large-objects --encoding=utf-8 --quote-all-identifiers --dbname=my_database --host=localhost --username=my.username --no-password
```

## Restauração

```shell
PGPASSWORD="$POSTGRES_PASSWORD" psql --dbname=my_database --host=localhost --username=my.username --no-password < /tmp/postgres_backup_file.sql
```

## Backup e restauração direta

```shell
PGPASSWORD="$POSTGRES_PASSWORD" pg_dump --verbose --data-only --large-objects --encoding=utf-8 --quote-all-identifiers --dbname=my_database --host=localhost --username=my.username --no-password | PGPASSWORD="$POSTGRES_PASSWORD" psql --dbname=my_database --host=localhost --username=my.username --no-password
```

## Solução de problemas

Se aparecer:

```bash
postgres  | mkdir: can't create directory '/var/lib/postgresql/data/pgdata': Permission denied
```

Ajuste permissões no volume do host:

```bash
sudo chmod -R ugo-rwX,u+rwX,g+rwX,o+rwX .../docker-volumes/postgres17
```
