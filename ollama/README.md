# ollama

Esta stack sobe o Ollama, servidor de inferência local com API compatível com o padrão OpenAI. Modelo recomendado para hardware com 4 núcleos e sem GPU: Microsoft Phi-4 Mini (`phi4-mini`).

## Como configurar

Crie ou revise o `.env`:

```shell
cp .env.sample .env
```

Variáveis principais:

- `OLLAMA_CONTEXT_LENGTH`: janela de contexto; padrão `8192`. Menor = mais rápido.
- `OLLAMA_KEEP_ALIVE`: tempo que o modelo fica carregado em memória; `-1` = sempre, sem recarregar.
- `OLLAMA_MAX_LOADED_MODELS`: quantos modelos carregados em RAM; padrão `1`.
- `OLLAMA_NUM_PARALLEL`: requisições paralelas por modelo; padrão `1` (4 núcleos não sustentam mais).
- `OLLAMA_NUM_THREAD`: threads de inferência; padrão `4` (todos os núcleos do i5-7500).

## Como subir

```shell
make -C ollama start
```

## Baixar o modelo

Recomendado para este hardware (`phi4-mini`, ~3 GB):

```shell
docker exec ollama ollama pull phi4-mini
```

Alternativas por velocidade:

- Mais rápido ainda: `qwen2.5:3b` (~2 GB), porém qualidade de raciocínio e português inferiores.
- Mais qualidade, mais lento: `phi4` (~9 GB), ~6-10 tok/s em CPU.

## Acesso

- API nativa Ollama: `http://localhost:11434`
- API compatível com OpenAI: `http://localhost:11434/v1`
  - `GET /v1/models`
  - `POST /v1/chat/completions`
- Dentro da rede Docker: `ollama:11434`

Exemplo com `curl`:

```shell
curl http://localhost:11434/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"phi4-mini","messages":[{"role":"user","content":"Olá"}],"stream":false}'
```

## Dados persistentes

O volume `ollama_data` é montado em `/root/.ollama` e guarda os modelos baixados.

## GPU

Sem configuração extra, a inferência roda em CPU. Para usar GPU NVIDIA, instale o `nvidia-container-toolkit` no host e adicione ao serviço:

```yaml
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```

## Operação

Ver logs:

```shell
make -C ollama logs
```

Recriar:

```shell
make -C ollama restart
```