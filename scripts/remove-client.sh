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
    exit 1
fi

# Exibe informações sobre o cliente a ser removido
echo ""
echo "⚠️  AVISO: Esta operação irá remover permanentemente a pasta do cliente!"
echo "Pasta a ser removida: $CLIENT_PATH"
echo ""

if [ "$AUTO_YES" = true ]; then
    echo "Removendo cliente em modo automático..."
    rm -rf "$CLIENT_PATH"
    echo "✓ Pasta do cliente '$CLIENT_SLUG' removida com sucesso!"
else
    read -p "Tem certeza que deseja remover o cliente '$CLIENT_SLUG'? (s/n) " CONFIRM

    if [[ "$CONFIRM" =~ ^[Ss]$ ]]; then
        rm -rf "$CLIENT_PATH"
        echo "✓ Pasta do cliente '$CLIENT_SLUG' removida com sucesso!"
    elif [[ "$CONFIRM" =~ ^[Nn]$ ]]; then
        echo "Operação cancelada"
        exit 0
    else
        echo "Opção inválida"
        exit 1
    fi
fi