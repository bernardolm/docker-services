# zabbix

Esta stack sobe Zabbix com PostgreSQL externo, interface web, SNMP traps e agent2 para monitorar o próprio host Docker.

## Serviços

- `zabbix-server`: servidor Zabbix com backend PostgreSQL.
- `zabbix-snmp`: receptor de SNMP traps.
- `zabbix-web`: interface web Nginx/PHP conectada ao servidor.
- `zabbix-agent2`: agente privilegiado para monitorar o host.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `DB_SERVER_HOST`: host PostgreSQL; padrão `postgres17`.
- `DB_SERVER_PORT`: porta PostgreSQL; padrão `5432`.
- `POSTGRES_DB`: banco; padrão `zabbix`.
- `POSTGRES_USER`: usuário; padrão `zabbix`.
- `POSTGRES_PASSWORD`: senha do banco.
- `POSTGRES_USE_IMPLICIT_SEARCH_PATH`: pode ser ajustado se usar schema diferente de `public`.
- `ZBX_DEBUGLEVEL`: nível de debug; padrão `3`.
- `HOSTNAME`: hostname usado pelo `zabbix-agent2`; padrão `docker-host`.

## Preparar o banco

Crie banco e usuário no PostgreSQL antes da primeira subida. Exemplo:

```sql
CREATE DATABASE zabbix;
CREATE USER zabbix WITH PASSWORD 'replace_with_a_strong_password';
GRANT ALL PRIVILEGES ON DATABASE zabbix TO zabbix;
```

Se usar schema específico, ajuste `POSTGRES_USE_IMPLICIT_SEARCH_PATH` e as permissões conforme a estratégia do seu banco.

## Como subir

```shell
make -C zabbix start
```

## Acesso

- Zabbix server/trapper: `localhost:10051`
- SNMP traps UDP: `localhost:162`
- Interface web HTTP: <http://localhost:9380>
- Interface web HTTPS: <https://localhost:9343>
- Pela rota sugerida do túnel: `https://zabbix.YOUR_DOMAIN`

## Dados persistentes

O servidor e o trapper usam subdiretórios de `${WORKDIR}`:

- `mibs`
- `snmptraps`
- `snmptrapd_config`

O banco principal fica no PostgreSQL configurado.

## Particularidades

- `zabbix-agent2` roda com `privileged: true`, `pid: host`, usuário `0:0` e monta `/`, `/proc`, `/sys` e o socket Docker em modo leitura. Isso é necessário para observar o host, mas aumenta o impacto de segurança do contêiner.
- SNMP traps estão habilitados com `ZBX_ENABLE_SNMP_TRAPS=true`.
- A interface usa idioma `pt_BR` e timezone herdado de `TZ`.
- `zabbix-server` depende de `zabbix-snmp`; `zabbix-web` e `zabbix-agent2` dependem do server.

## Operação

Ver logs:

```shell
make -C zabbix logs
```

Recriar:

```shell
make -C zabbix restart
```
