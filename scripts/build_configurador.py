#!/usr/bin/env python3
"""Genera configurador/index.html incrustando workflows/agente-linkedin.json en la plantilla.

Uso (desde la raíz del repositorio):  python scripts/build_configurador.py
Ejecútalo cada vez que cambie el workflow, para que el configurador no se desfase.
"""
import json
from pathlib import Path

raiz = Path(__file__).resolve().parent.parent
plantilla = (raiz / "configurador" / "configurador.template.html").read_text(encoding="utf-8")
workflow = json.loads((raiz / "workflows" / "agente-linkedin.json").read_text(encoding="utf-8"))
# JSON compacto; se escapa "</" para que no cierre la etiqueta <script> del HTML
incrustado = json.dumps(workflow, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
marca = "/*__WORKFLOW__*/"
if marca not in plantilla:
    raise SystemExit("La plantilla no contiene el marcador " + marca)
salida = raiz / "configurador" / "index.html"
salida.write_text(plantilla.replace(marca, incrustado), encoding="utf-8")
print("Generado", salida.relative_to(raiz), f"({salida.stat().st_size // 1024} KB)")
