# Infraestrutura

Este repositório organiza serviços Docker em diretórios independentes. Cada diretório com `docker-compose.yml` representa uma stack própria e usa o `Makefile` compartilhado da raiz por meio de um link simbólico.

## Fluxo padrão

Crie a rede compartilhada uma vez, caso ainda não exista:

```shell
docker network create \
  --driver bridge \
  --attachable \
  --subnet 172.30.0.0/24 \
  --gateway 172.30.0.1 \
  docker-services
```

Se a rede já existir com outra faixa, pare os serviços, remova a rede antiga e recrie com o comando acima:

```shell
docker network inspect docker-services
docker network rm docker-services
```

Para subir um serviço:

```shell
make -C nome-do-servico start
```

Para ver logs:

```shell
make -C nome-do-servico logs
```

Para recriar um serviço executando scripts auxiliares `pre.sh` e `post.sh`, quando existirem:

```shell
make -C nome-do-servico deploy
```

O `Makefile` cria `.env` a partir de `.env.sample` quando o arquivo ainda não existe. Revise esse `.env` antes de subir serviços que exigem senhas, domínios, credenciais ou nomes de instância.

## Variáveis globais

O arquivo `.env` da raiz é carregado junto com o `.env` de cada serviço.

Variáveis globais principais:

- `DOCKER_VOLUMES_ROOT_PATH`: raiz dos dados persistentes, por exemplo `/docker-volumes`.
- `TZ`: timezone padrão, por exemplo `America/Sao_Paulo`.
- `WORKDIR_MINDEPTH` e `WORKDIR_MAXDEPTH`: profundidade usada pelos comandos de limpeza.

Cada serviço recebe `WORKDIR=${DOCKER_VOLUMES_ROOT_PATH}/${CONTAINER_NAME}`. Em geral, dados persistentes ficam nesse caminho.

## Cloudflare Tunnel

O acesso remoto recomendado é via Cloudflare Tunnel com Zero Trust. Consulte:

- [`cloudflared/README.md`](cloudflared/README.md)

## Acessando portas remotas via túnel SSH

Quando não houver VPN e você precisar acessar uma porta da VM remotamente, use um túnel SSH.

Exemplo:

```sh
ssh -D 5432 -N my_user@localhost -p 22 -v
```

Ou, se o servidor estiver acessível por um host específico e uma porta SSH não padrão:

```sh
ssh -D 5432 -N my_user@your-server-host -p YOUR_SSH_PORT -v
```

- `5432` é a porta local que será roteada para a porta remota, por exemplo Postgres.
- `my_user@your-server-host` é o usuário remoto e o hostname ou IP do servidor.
- `YOUR_SSH_PORT` é a porta SSH no servidor, como `22` ou uma porta ofuscada.

## Google Cloud

### Instalação do Ops Agent

Referência:

<https://docs.cloud.google.com/logging/docs/agent/ops-agent/installation?hl=en>

```shell
curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
sudo bash add-google-cloud-ops-agent-repo.sh --also-install
```
