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
# Converte para minúsculas, remove acentos e caracteres especiais, substitui espaços por hífen
CLIENT_SLUG=$(echo "$CLIENT_NAME" | sed 's/[^a-zA-Z0-9 -]//g' | tr ' ' '-' | tr '[:upper:]' '[:lower:]')

# Exibe o nome do cliente capturado e normalizado
echo "Criando novo cliente: $CLIENT_NAME"
echo "Nome normalizado (slug): $CLIENT_SLUG"

# Define o caminho da pasta do cliente
CLIENT_PATH="./clients/$CLIENT_SLUG"

# Verifica se a pasta do cliente já existe
if [ -d "$CLIENT_PATH" ]; then
    echo ""
    echo "⚠️  A pasta do cliente '$CLIENT_SLUG' já existe!"
    echo ""
    
    # Gera uma opção de nome alternativo
    COUNTER=2
    ALTERNATIVE_SLUG="$CLIENT_SLUG-$COUNTER"
    while [ -d "./clients/$ALTERNATIVE_SLUG" ]; do
        COUNTER=$((COUNTER + 1))
        ALTERNATIVE_SLUG="$CLIENT_SLUG-$COUNTER"
    done
    
    if [ "$AUTO_YES" = true ]; then
        # Em modo automático, usa o nome alternativo sugerido
        CLIENT_SLUG="$ALTERNATIVE_SLUG"
        CLIENT_PATH="./clients/$CLIENT_SLUG"
        echo "Nome aceito (modo automático): $CLIENT_SLUG"
    else
        echo "Escolha uma opção:"
        echo "1) Usar o nome alternativo sugerido: $ALTERNATIVE_SLUG"
        echo "2) Informar um novo nome customizado"
        echo "3) Cancelar a operação"
        echo ""
        read -p "Opção (1/2/3): " OPTION
        
        if [[ "$OPTION" == "1" ]]; then
            CLIENT_SLUG="$ALTERNATIVE_SLUG"
            CLIENT_PATH="./clients/$CLIENT_SLUG"
            echo "Nome aceito: $CLIENT_SLUG"
        elif [[ "$OPTION" == "2" ]]; then
            echo "Digite um novo nome para a pasta do cliente:"
            read -p "Novo nome: " NEW_CLIENT_NAME
            
            if [ -z "$NEW_CLIENT_NAME" ]; then
                echo "Erro: Nome não pode estar vazio"
                exit 1
            fi
            
            # Normaliza o novo nome
            CLIENT_SLUG=$(echo "$NEW_CLIENT_NAME" | sed 's/[^a-zA-Z0-9 -]//g' | tr ' ' '-' | tr '[:upper:]' '[:lower:]')
            CLIENT_PATH="./clients/$CLIENT_SLUG"
            
            # Verifica novamente se a nova pasta já existe
            if [ -d "$CLIENT_PATH" ]; then
                echo "Erro: A pasta '$CLIENT_SLUG' também já existe"
                exit 1
            fi
            
            echo "Novo nome normalizado: $CLIENT_SLUG"
        elif [[ "$OPTION" == "3" ]]; then
            echo "Operação cancelada pelo usuário"
            exit 0
        else
            echo "Opção inválida"
            exit 1
        fi
    fi
else
    echo "Pasta do cliente não existe. Será criada em: $CLIENT_PATH"
fi

# Cria a pasta do cliente
mkdir -p "$CLIENT_PATH"
echo "✓ Pasta criada com sucesso: $CLIENT_PATH"

# Copia o conteúdo da pasta base para a pasta do novo cliente
echo ""
echo "Copiando conteúdo da pasta base..."

if [ -d "./base" ]; then
    cp -r ./base/* "$CLIENT_PATH/"
    echo "✓ Conteúdo da pasta base copiado com sucesso!"
else
    echo "⚠️  Pasta './base' não encontrada"
    exit 1
fi

echo ""
echo "✓ Novo cliente criado com sucesso: $CLIENT_SLUG"
