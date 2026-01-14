#!/bin/bash

# Captura o nome do cliente como parâmetro
CLIENT_NAME=$1

# Verifica se o parâmetro -y foi informado (compatível com o padrão, embora não afete este script)
if [[ "$2" == "-y" ]] || [[ "$1" == "-y" ]]; then
    if [[ "$1" == "-y" ]]; then
        echo "Erro: Nome do cliente não informado"
        echo "Uso: $0 <nome-do-cliente> [-y]"
        exit 1
    fi
fi

# Valida se o parâmetro foi informado
if [ -z "$CLIENT_NAME" ]; then
    echo "Erro: Nome do cliente não informado"
    echo "Uso: $0 <nome-do-cliente> [-y]"
    exit 1
fi

# Normaliza o nome do cliente para padrão slug
CLIENT_SLUG=$(echo "$CLIENT_NAME" | sed 's/[^a-zA-Z0-9 -]//g' | tr ' ' '-' | tr '[:upper:]' '[:lower:]')

# Define o caminho da pasta do cliente
CLIENT_PATH="./clients/$CLIENT_SLUG"

# Verifica se a pasta do cliente existe
if [ ! -d "$CLIENT_PATH" ]; then
    echo "Erro: Pasta do cliente '$CLIENT_SLUG' não encontrada em $CLIENT_PATH"
    echo "Por favor, crie o cliente primeiro usando './new-client.sh \"$CLIENT_NAME\"'"
    exit 1
fi

# Entra na pasta do cliente
echo "Entrando na pasta do cliente: $CLIENT_PATH"
cd "$CLIENT_PATH" || { echo "Erro: Não foi possível entrar na pasta $CLIENT_PATH"; exit 1; }

# Verifica se o arquivo docker-compose.yml existe
if [ ! -f "docker-compose.yml" ]; then
    echo "Erro: Arquivo 'docker-compose.yml' não encontrado em $CLIENT_PATH"
    echo "Certifique-se de que o cliente foi criado corretamente e o arquivo docker-compose.yml está presente."
    exit 1
fi

# Executa o docker-compose up
echo "Iniciando os containers Docker para o cliente '$CLIENT_SLUG'..."
docker compose up -d

echo "✓ Containers do cliente '$CLIENT_SLUG' iniciados com sucesso!"