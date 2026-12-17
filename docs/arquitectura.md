# Arquitectura

## Infraestructura (Docker Compose)

Seis contenedores en la red `ia-local-network`:

| Servicio | Para qué | Acceso |
|---|---|---|
| `n8n` | Ejecuta el flujo | `127.0.0.1:5678` |
| `ngrok` | Túnel HTTPS fijo hacia `n8n:5678` (Telegram necesita una URL pública para el webhook) | dominio de tu `.env` |
| `portainer` | Ver y gestionar contenedores | `https://localhost:9443` |
| `cadvisor` | Mide CPU, memoria y red por contenedor (se desactivan las métricas de disco: consumían más de un núcleo) | solo red interna |
| `prometheus` | Guarda las métricas 30 días | `127.0.0.1:9090` |
| `grafana` | Panel "Consumo de contenedores" ya provisionado | `127.0.0.1:3000` |

Los datos de n8n viven en `infrastructure/volumes/n8n` (no se versiona). Los scripts `start.bat`, `stop.bat` y `autostop.bat` levantan y apagan todo; `autostop.bat` apaga el stack a los 30 minutos como seguridad (`AUTOSTOP_MIN` en `start.bat`; `0` lo desactiva).

## El flujo de n8n

Un único **Telegram Trigger** recibe mensajes y pulsaciones de botón y los reparte:

| Entrada | Qué ocurre |
|---|---|
| `/generar` | Genera una propuesta nueva (ver abajo) |
| Botón ✅ Publicar | Lee la propuesta pendiente, publica en LinkedIn (con imagen o solo texto), confirma por Telegram y anota la fila en la tabla |
| Botón 🔄 Generar otra | Descarta la actual y lanza otra generación |
| Botón 🛑 Finalizar | Descarta la propuesta sin publicar |
| Respuesta al mensaje del bot | `Aplicar texto editado` valida el texto (200–3000 caracteres, solo desde tu chat) y sustituye el de la propuesta pendiente |

### Generar una propuesta

1. **Feeds:** `Feed Ciber (The Register)`, `Feed Ars Technica`, `Feed AWS` y `Feed GitHub` se unen en `Juntar feeds`.
2. **Filtrado:** `Leer publicadas` lee la tabla de registro y `Descartar publicadas` quita lo ya publicado y las últimas 15 propuestas. Se queda con las noticias de las últimas 72 horas (7 días si quedan menos de 8) y las 8 más recientes por sitio.
3. **Elegir:** `Intento (elegir)` pide a Gemini que escoja la noticia más relevante y reciente.
4. **Redactar:** `Preparar fuente` y `Intento (redactar)` generan el post a partir del texto completo. Una regla específica evita errores en versiones corregidas ("actualiza a la versión X **o posterior**"). `Validar post` comprueba la salida.
5. **Imagen:** Pollinations; si falla, Pexels; si también falla, solo texto.
6. **Propuesta:** `Guardar propuesta` la deja en los datos estáticos del flujo y `Enviar propuesta (Telegram)` la muestra con título, fecha, enlace a la fuente, origen de la imagen, el texto y los tres botones.

### Salvaguarda ante la saturación de Gemini

Cada llamada a Gemini (elegir y redactar) pasa por un bucle `Intento → Fallo → ¿Reintentar? → Pausa`:

- Rota entre `gemini-2.5-flash`, `gemini-3.5-flash` y `gemini-3.5-flash-lite` (los 3.x con `thinkingLevel: minimal`).
- Hace 2 rondas, con una pausa de 30 s entre ellas, y 45 s de *timeout* por llamada.
- Si todo falla, `Aviso de fallo (Telegram)` envía los intentos, el último modelo y el error real. No se guarda ninguna propuesta incompleta.

### Estado y registro

- La **propuesta pendiente** y la lista `recientes` (últimas 15 URLs propuestas) se guardan en los datos estáticos del flujo (`$getWorkflowStaticData('global')`). Las ejecuciones de prueba desde el editor **no** persisten estos datos.
- La **tabla de datos** `Publicaciones LinkedIn` guarda fecha (hora de Madrid), título, texto, origen de la imagen, URL de la imagen y título y URL de la fuente.

## Limitaciones de diseño

Solo hay una propuesta pendiente a la vez. `Leer propuesta` la borra antes de publicar para evitar duplicados, de modo que un fallo de LinkedIn la pierde. `/generar` no filtra por remitente.
