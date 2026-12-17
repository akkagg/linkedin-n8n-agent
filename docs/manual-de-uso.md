# Manual de uso

Cómo manejar el agente día a día. Para instalarlo desde cero, mira la [guía de instalación](guia-de-instalacion.md) y el [README](../README.md); para entender cómo funciona por dentro, la [arquitectura](arquitectura.md).

## 1. Rutina diaria

| Paso | Acción |
|---|---|
| 1 | Abre Docker Desktop y ejecuta `infrastructure/start.bat`. |
| 2 | (Opcional) Ejecuta `check.bat`: deben responder Docker, n8n y ngrok, y también Portainer, Prometheus y Grafana si los activaste en `COMPOSE_PROFILES`. |
| 3 | Manda `/generar` a tu bot de Telegram. |
| 4 | Revisa la propuesta y elige un botón (ver abajo). |
| 5 | Al terminar, `stop.bat`. Si lo olvidas, el apagado automático lo hace a los 30 minutos. |

> n8n debe estar encendido para que el bot responda: Telegram no puede entregar mensajes a un n8n apagado.

## 2. Leer una propuesta

El mensaje de Telegram trae, de arriba abajo: la fecha y hora de la propuesta, el título de la noticia con su sitio y fecha, el **enlace a la fuente**, de dónde viene la imagen y, bajo "TEXTO QUE SE PUBLICARÁ", el post completo.

**Antes de publicar, abre la fuente y compara.** El modelo puede cambiar un matiz al redactar (por ejemplo, convertir "36 horas" en "pocas horas", o "versión X o posterior" en "posterior a X"). Es lo primero que hay que revisar: cifras, versiones, nombres y plazos.

## 3. Los botones

| Botón | Qué hace |
|---|---|
| ✅ **Publicar** | Sube el post y la imagen a LinkedIn, te lo confirma por Telegram y anota la noticia en la tabla para no repetirla. |
| 🔄 **Generar otra** | Descarta la propuesta y busca otra noticia. |
| 🛑 **Finalizar** | Descarta la propuesta sin publicar nada. |

Hay **una sola propuesta pendiente**. Los botones de un mensaje antiguo actúan sobre la última que se generó, así que no pulses botones de propuestas viejas.

## 4. Corregir el texto antes de publicar

1. Copia el texto del post (sirve copiar el mensaje entero: el flujo extrae solo el post).
2. Edítalo.
3. Envíalo **respondiendo al mensaje del bot** (mantén pulsado el mensaje → *Responder*).
4. El bot confirma y vuelve a mostrar los tres botones con tu versión.

Reglas: el texto debe tener entre **200 y 3000 caracteres**, la propuesta pendiente tiene que existir y solo se acepta desde el chat configurado. Si lo mandas como mensaje suelto, **se ignora a propósito**.

## 5. Avisos y qué hacer

| Aviso o síntoma | Causa probable | Qué hacer |
|---|---|---|
| "No he podido generar el post tras N intentos con varios modelos de Gemini" (con el último modelo y error) | Gemini saturado (503) o límite de cuota | Espera unos minutos y repite `/generar`. El mensaje indica el modelo y el error real |
| "No hay ninguna propuesta pendiente: ya se publicó o caducó" | Se pulsó un botón sin propuesta (por ejemplo, tras publicar) | Manda `/generar` |
| La publicación falla y no llega el "✅ ¡Publicado en tu LinkedIn!" | Token OAuth de LinkedIn caducado | En n8n: Credentials → LinkedIn → *Reconnect*. La propuesta se pierde: genera otra |
| El texto editado no llega | Lo enviaste sin responder al mensaje, o fuera de 200–3000 caracteres | Reenvíalo respondiendo al mensaje del bot |
| La imagen sale con texto deformado | Pollinations con pantallas o carteles | Publica sin imagen o genera otra propuesta |
| El bot no responde | n8n apagado, flujo sin publicar o túnel caído | Ejecuta `check.bat`; comprueba que el flujo esté publicado y que el túnel de ngrok esté activo |

## 6. Monitorización

Solo desde el equipo donde corre Docker:

| Servicio | Dirección | Para qué |
|---|---|---|
| Grafana | http://localhost:3000 | Panel "Consumo de contenedores": CPU, memoria y red de cada contenedor, con 30 días de histórico. Usuario `admin`, contraseña la de `GRAFANA_ADMIN_PASSWORD` en tu `.env` |
| Prometheus | http://localhost:9090 | Consultas directas a las métricas |
| Portainer | https://localhost:9443 | Ver, reiniciar y leer los logs de los contenedores. En el primer acceso te pide crear un administrador |

Solo registra consumo; no envía alertas. El apagado automático también apaga la monitorización, y deja huecos en el histórico.

## 7. Mantenimiento

**Copia de seguridad.** Apaga el stack (`stop.bat`) y copia `infrastructure/volumes/n8n` junto con tu `.env` (o, al menos, tu `N8N_ENCRYPTION_KEY`). Copiar la base de datos con n8n encendido puede dejarla inconsistente ("Last session crashed" al volver a arrancar). Guarda además una exportación del flujo (menú del flujo → *Download*) antes de cambiarlo.

**Actualizar.** En `infrastructure/`: `docker compose pull` y `docker compose up -d`. La imagen de n8n usa la etiqueta `latest`, así que una actualización puede cambiar su comportamiento: haz antes la copia de seguridad.

**Cambiar los feeds.** Cada feed es un nodo *RSS Feed Read* conectado a `Juntar feeds`. Antes de añadir uno, comprueba que su RSS incluya el texto de la noticia y no solo un resumen corto: el flujo redacta a partir del texto completo.

**Cambiar el tono del post.** Las instrucciones para Gemini están en los nodos `Preparar candidatas` (cómo elegir) y `Preparar fuente` (cómo redactar).

## 8. Buenas prácticas

- Publica siempre desde una propuesta que hayas contrastado con su fuente.
- No compartas capturas ni exportaciones que incluyan tu `.env`, la carpeta `volumes/` o tus credenciales.
- Si cambias de equipo, lleva la misma `N8N_ENCRYPTION_KEY`.
- No pruebes el botón Publicar desde el modo de prueba del editor de n8n: ahí no se guardan los datos de la propuesta.
