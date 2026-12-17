#!/usr/bin/env bash
# Arranca el agente en Linux o macOS. Uso: ./start.sh
set -e
cd "$(dirname "$0")"
if [ ! -f .env ]; then
  echo "Falta el archivo .env en esta carpeta."
  echo "Genera uno con el configurador (configurador/index.html) o copia .env.example como .env y rellenalo."
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "Docker no esta en marcha. Inicialo (por ejemplo: sudo systemctl start docker) y vuelve a probar."
  exit 1
fi
mkdir -p volumes/n8n
# n8n corre como el usuario "node" (uid 1000) dentro del contenedor
if [ "$(id -u)" = "0" ] || [ "$(stat -c %u volumes/n8n 2>/dev/null || echo 1000)" != "1000" ]; then
  chown -R 1000:1000 volumes/n8n 2>/dev/null || echo "Aviso: si n8n no arranca por permisos, ejecuta: sudo chown -R 1000:1000 volumes/n8n"
fi
docker compose up -d
echo
echo "Servicios iniciados. n8n: http://localhost:5678"
echo "Comprobar que todo responde: ./check.sh    Apagar: ./stop.sh"
