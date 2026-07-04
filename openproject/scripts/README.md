# Importador CSV do OpenProject

Este diretório contém um importador simples de work packages via API v3 do OpenProject.

## Arquivos

- `csv-importer.py`: lê `tasks.csv`, consulta os tipos disponíveis no projeto e cria work packages.
- `tasks.csv`: arquivo de entrada.
- `.env.sample`: modelo com URL base e chave de API.
- `requirements.txt`: dependências Python.

## Como configurar

Crie o `.env`:

```shell
cp .env.sample .env
```

Preencha:

```env
OPENPROJECT_BASE_URL=https://openproject.example.com
OPENPROJECT_API_KEY=your-api-key
```

## Formato do CSV

O arquivo `tasks.csv` deve ter exatamente estas colunas:

```csv
project,subject,description,type,parent
```

Campos:

- `project`: identificador do projeto no OpenProject.
- `subject`: título do work package.
- `description`: descrição opcional.
- `type`: tipo do work package, como `task`, `epic` ou outro tipo existente no projeto.
- `parent`: ID opcional do work package pai.

## Como executar

Instale dependências:

```shell
pip install -r requirements.txt
```

Em ambientes gerenciados pelo sistema, se necessário:

```shell
pip install python-dotenv --break-system-packages
```

Execute:

```shell
python3 csv-importer.py
```

## Particularidades

- A autenticação usa Basic Auth no formato `apikey:<OPENPROJECT_API_KEY>`.
- O script valida se o tipo informado existe no projeto antes de criar o item.
- Em erro HTTP, o script imprime método, URL, status e corpo da resposta para facilitar diagnóstico.
