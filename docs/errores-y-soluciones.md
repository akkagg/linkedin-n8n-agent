# Errores y soluciones

Problemas reales que aparecieron durante el desarrollo.

## 1. Gemini devuelve 503 "high demand"
- **Síntoma:** aviso de saturación; el flujo antiguo reintentaba 5 veces el mismo modelo.
- **Solución:** rotación de modelos con dos rondas, pausa de 30 s, *timeout* de 45 s y aviso final con el error real.

## 2. LinkedIn: "OAuth access token expired and no refresh token is available"
- **Síntoma:** el botón Publicar falla y la propuesta se pierde, porque se borra antes de publicar.
- **Solución:** reconectar la credencial de LinkedIn en n8n (Credentials → LinkedIn → Reconnect) y generar otra propuesta.
- **Pendiente:** restaurar la propuesta si LinkedIn falla y avisar por Telegram.

## 3. Fechas del registro en hora de Nueva York
- **Causa:** `$now` usa la zona del servidor.
- **Solución:** `$now.setZone('Europe/Madrid')`.

## 4. El texto editado no llega
- **Causa:** la edición solo se acepta **respondiendo** al mensaje del bot; un mensaje suelto se ignora a propósito.
- **Solución:** usar "Responder" sobre el mensaje de la propuesta.

## 5. Posts con datos mal copiados de la fuente
- **Ejemplos:** "posterior a la versión X" cuando la fuente decía "X o posterior"; "en pocas horas" cuando decía 36 horas.
- **Solución:** regla añadida al prompt para versiones corregidas, y revisar siempre la fuente antes de publicar.

## 6. Fuentes con poco texto
- Un feed RSS que solo trae resúmenes de menos de 500 caracteres no sirve para redactar a partir del texto completo (se descartó BleepingComputer). Se comprobó cada feed antes de incluirlo.

## 7. Mover el proyecto a otro equipo
- **Portainer** pide crear un administrador: es normal, el volumen es nuevo.
- **n8n** muestra "Last session crashed" si la base de datos se copió con n8n encendido. Para copiar con seguridad, apaga el stack antes (`stop.bat`).
- La `N8N_ENCRYPTION_KEY` debe coincidir con la original o las credenciales no se descifran.
- Si n8n "rechaza la conexión" desde el equipo anfitrión de una máquina virtual, comprueba la red de la VM (modo puente), el puerto publicado y la memoria disponible (con los seis contenedores conviene tener al menos 2 GB libres).
