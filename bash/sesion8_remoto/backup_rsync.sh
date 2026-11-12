#!/bin/bash

base="$HOME/backups"
destino="$base/espejo"

registrar() {
    echo "$(date '+%F %T')" "$carpeta" "$1" >> "$base/backup.log"
}

if [ "$#" -ne 1 ]; then
    echo "Uso: $0 CARPETA_REMOTA"
    echo "Ejemplo: $0 /home/soporte/datos"
    exit 1
fi

carpeta="$1"

mkdir -p "$destino"

if ! ssh -o BatchMode=yes -o ConnectTimeout=5 servidor true; then
    echo "Error: no se puede conectar al servidor sin contraseña."
    registrar "ERROR: conexion SSH"
    exit 1
fi

if rsync -av "servidor:${carpeta%/}/" "$destino/"; then
    echo "Sincronizacion completada: $destino"
    registrar "OK"
else
    echo "Error durante la sincronizacion."
    registrar "ERROR: copia rsync"
    exit 1
fi