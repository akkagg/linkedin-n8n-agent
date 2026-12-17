#!/usr/bin/env bash
# Apaga todos los servicios (tambien los de los perfiles monitoring y admin).
cd "$(dirname "$0")"
docker compose --profile "*" down
echo "Servicios detenidos."
