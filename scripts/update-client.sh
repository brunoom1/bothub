#!/bin/bash

# Captura o nome do cliente como parâmetro
CLIENT_NAME=$1
AUTO_YES=false

# Verifica se o parâmetro -y foi informado
if [[ "$2" == "-y" ]] || [[ "$1" == "-y" ]]; then
    AUTO_YES=true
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

# Verifica se a pasta base existe
if [ ! -d "./base" ]; then
    echo "Erro: Pasta './base' não encontrada. Não é possível atualizar sem a pasta base."
    exit 1
fi

echo ""
echo "⚠️  AVISO: Esta operação irá sobrescrever arquivos na pasta do cliente '$CLIENT_SLUG' com o conteúdo da pasta base."
echo "Pasta do cliente: $CLIENT_PATH"
echo "Pasta base: ./base"
echo ""

if [ "$AUTO_YES" = true ]; then
    echo "Atualizando cliente em modo automático..."
    cp -r ./base/* "$CLIENT_PATH/" --exclude .env
    echo "✓ Cliente '$CLIENT_SLUG' atualizado com sucesso com o conteúdo da pasta base!"
else
    read -p "Tem certeza que deseja atualizar o cliente '$CLIENT_SLUG'? (s/n) " CONFIRM

    if [[ "$CONFIRM" =~ ^[Ss]$ ]]; then
        echo "Copiando conteúdo da pasta base para '$CLIENT_PATH'..."
        cp -r ./base/* "$CLIENT_PATH/" --exclude .env
        echo "✓ Cliente '$CLIENT_SLUG' atualizado com sucesso com o conteúdo da pasta base!"
    elif [[ "$CONFIRM" =~ ^[Nn]$ ]]; then
        echo "Operação de atualização cancelada"
        exit 0
    else
        echo "Opção inválida"
        exit 1
    fi
fi