#!/bin/bash

base="$HOME/backups"

registrar() {
    echo "$(date '+%F %T')" "$carpeta" "$1" >> "$base/backup.log"
}

if [ $# -ne 1 ]; then
    echo "Uso: $0 carpeta_REMOTA"
    echo "Ejemplo: $0 /home/soporte/datos"
    exit 1
fi

carpeta="$1"

mkdir -p "$base"

if ! ssh -o BatchMode=yes -o ConnectTimeout=5 servidor true; then
    echo "Error: no se puede conectar al servidor sin contraseña."
    registrar "ERROR: conexion SSH"
    exit 1
fi

nombre=$(basename -- "$carpeta")
fecha=$(date +%F_%H-%M)
destino="$base/${nombre}_${fecha}"

if [ -e "$destino" ]; then
    echo "Error: el destino ya existe: $destino"
    echo "Espera al siguiente minuto para crear otra copia."
    registrar "ERROR: destino existente"
    exit 1
fi

if scp -r "servidor:$carpeta" "$destino"; then
    echo "Copia completada: $destino"
    registrar "OK"
else
    echo "Error durante la copia."
    registrar "ERROR: copia SCP"
    exit 1
fi