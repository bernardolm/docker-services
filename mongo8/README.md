# mongo 8

Esta stack sobe MongoDB 8 e Mongo Express para administração via navegador.

## Serviços

- `mongo8`: banco MongoDB, porta `27017`.
- `mongo-express`: interface web, porta `8081`.

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Atualmente o compose não define usuário e senha para o MongoDB. Use esta stack apenas em ambiente restrito ou adicione autenticação antes de expor qualquer porta.

## Como subir

```shell
make -C mongo8 start
```

## Acesso

- MongoDB: `mongodb://localhost:27017`
- Mongo Express: <http://localhost:8081>

Dentro da rede Docker, outros serviços acessam o banco por:

```text
mongodb://mongo8:27017
```

## Dados persistentes

O compose atual não monta `/data/db`. Isso significa que os dados do MongoDB ficam no filesystem interno do contêiner e podem ser perdidos quando o contêiner for removido.

Antes de usar em produção, adicione um volume persistente para `/data/db`.

## Operação

Ver logs:

```shell
make -C mongo8 logs
```
