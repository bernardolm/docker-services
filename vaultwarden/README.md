# vaultwarden

Esta stack sobe Vaultwarden, implementação leve e compatível com Bitwarden.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `DOMAIN`: URL pública do Vaultwarden; padrão de exemplo `https://my-vw.site.com`.
- `SIGNUPS_ALLOWED`: controla cadastro público; padrão `false`.
- `ADMIN_TOKEN`: token do painel administrativo.
- `LOG_LEVEL` e `RUST_LOG`: níveis de log.

## Token administrativo

O `.env.sample` define:

```env
ADMIN_TOKEN=this_will_be_generated_in_post_script
```

Quando esse valor ainda está presente, o `post.sh` executa:

```shell
docker exec -it vaultwarden /vaultwarden hash --preset owasp
```

Use o hash gerado como `ADMIN_TOKEN` no `.env`.

## Como subir

Para primeira configuração, use `deploy` para executar o `post.sh`:

```shell
make -C vaultwarden deploy
```

Depois, para iniciar normalmente:

```shell
make -C vaultwarden start
```

## Acesso

- HTTP: <http://localhost:19380>
- HTTPS do contêiner: <https://localhost:19443>
- Pela rota sugerida do túnel: `https://vw.YOUR_DOMAIN`

## Dados persistentes

`${WORKDIR}` é montado em `/data` e guarda banco, anexos, chaves e configurações do Vaultwarden.

## Particularidades

- `WEBSOCKET_ENABLED=true` está habilitado.
- Cadastros públicos ficam desabilitados por padrão.
- Ajuste `DOMAIN` para a URL externa real; isso é importante para links, WebSocket e e-mails.

## Operação

Ver logs:

```shell
make -C vaultwarden logs
```

## Referência

<https://github.com/dani-garcia/vaultwarden>
