#!/usr/bin/env bash
# Comprueba que lo que has activado responde. Ejecutalo despues de ./start.sh
cd "$(dirname "$0")"
FALLOS=0
prof=$(grep -E '^COMPOSE_PROFILES=' .env 2>/dev/null | cut -d= -f2)
ok(){ echo "    $1"; }
echo "[1] Docker";            docker info >/dev/null 2>&1 && ok OK || { ok "FALLO: Docker no esta en marcha"; exit 1; }
echo "[2] Contenedores";      docker compose ps --format '    {{.Name}}  {{.State}}'
echo "[3] n8n";               curl -sf -o /dev/null -w '    HTTP %{http_code}\n' http://localhost:5678/healthz || FALLOS=1
echo "[4] Tunel ngrok";       docker compose logs ngrok --tail 20 2>/dev/null | grep -qi "started tunnel" && ok OK || { ok "Revisa: docker compose logs ngrok"; FALLOS=1; }
if [[ "$prof" == *monitoring* ]]; then
  echo "[5] Prometheus";      curl -sf -o /dev/null -w '    HTTP %{http_code}\n' http://localhost:9090/-/ready || FALLOS=1
  echo "[6] Grafana";         curl -sf -o /dev/null -w '    HTTP %{http_code}\n' http://localhost:3000/api/health || FALLOS=1
fi
if [[ "$prof" == *admin* ]]; then
  echo "[7] Portainer";       curl -sk -o /dev/null -w '    HTTP %{http_code}\n' https://localhost:9443 || FALLOS=1
fi
echo
[ "$FALLOS" = 1 ] && echo "HAY ALGO QUE REVISAR: mira las lineas marcadas." || echo "Todo responde."
echo "Prueba final: manda /generar a tu bot de Telegram."
