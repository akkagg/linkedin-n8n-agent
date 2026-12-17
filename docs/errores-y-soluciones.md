# Errores y soluciones

Problemas reales que aparecieron durante el desarrollo, más una sección de **red, puertos y firewall**. Si estás instalando por primera vez, empieza por el [índice](#índice).

## Índice

- [A. Red, puertos y firewall](#a-red-puertos-y-firewall)
- [B. Errores de conexión por servicio](#b-errores-de-conexión-por-servicio)
- [C. Errores del desarrollo](#c-errores-del-desarrollo)


---

## A. Red, puertos y firewall

### A.1 Cómo está expuesto el sistema (modelo de seguridad)

| Elemento | Puerto | Quién puede llegar |
|---|---|---|
| n8n | 5678 | Solo tu equipo (`127.0.0.1:5678`) y, a través del túnel, Telegram y LinkedIn |
| Portainer | 9443 | Solo tu equipo (`127.0.0.1:9443`) |
| Prometheus | 9090 | Solo tu equipo (`127.0.0.1:9090`) |
| Grafana | 3000 | Solo tu equipo (`127.0.0.1:3000`) |
| cAdvisor | no se publica | Solo la red interna de Docker |
| **ngrok** | ninguno entrante | Saca una conexión **saliente** (HTTPS, 443) hacia ngrok y publica ahí tu n8n |

Consecuencias:
- **No hay que abrir ningún puerto en el router ni en el firewall.** El túnel es una conexión saliente. Si alguien te dice que hay que abrir o redirigir puertos (port forwarding), no es necesario.
- Los paneles (Portainer, Grafana, Prometheus) **no son accesibles desde otros equipos de tu red**, solo desde el propio. No cambies `127.0.0.1:` por `0.0.0.0:` para "verlos desde el móvil": los dejarías abiertos a toda la red.
- Lo único accesible desde Internet es la dirección pública de ngrok, que apunta a n8n. Por eso la publicación pasa siempre por tu botón de aprobación y los botones y la edición solo responden al chat configurado. Ojo: el comando `/generar` no filtra por remitente (ver limitaciones del README), así que mantén en privado el nombre de usuario de tu bot.
- **No desactives el firewall de Windows como solución.** Si algo no conecta, el firewall casi nunca es la causa (no hay conexiones entrantes). Desactivarlo a ciegas solo añade riesgo y suele ocultar el problema real. Si quieres descartarlo, hazlo un minuto, comprueba y vuelve a activarlo.

### A.2 Qué debe poder salir a Internet

Si estás en una red corporativa, de universidad o con filtrado, estos destinos deben estar permitidos en **salida** por HTTPS (443):

| Destino | Para qué |
|---|---|
| `*.ngrok.com`, `*.ngrok-free.dev` / `*.ngrok-free.app` | El túnel |
| `api.telegram.org` | Bot de Telegram |
| `generativelanguage.googleapis.com` | Gemini |
| `api.linkedin.com`, `www.linkedin.com` | Publicar y autorizar |
| `gen.pollinations.ai` | Imágenes |
| `api.pexels.com`, `images.pexels.com` | Foto de reserva |
| Los dominios de los 4 feeds RSS | Noticias |
| `registry-1.docker.io` y similares | Descargar las imágenes de Docker la primera vez |

Un proxy que inspecciona HTTPS o un DNS filtrado puede romper el túnel o los webhooks sin dar un error claro. Si estás en una red así, prueba desde otra (por ejemplo, compartiendo datos del móvil).

### A.3 Diagnóstico por capas (de dentro hacia fuera)

Empieza siempre por la capa más cercana y avanza solo cuando la anterior está bien. `check.bat` automatiza las capas 1 a 3.

| Capa | Comprobación | Si falla |
|---|---|---|
| 1. Docker | `docker info` responde y Docker Desktop está abierto | Abre Docker Desktop y espera a que esté "running" |
| 2. Contenedores | `docker compose ps`: los seis en `running`, ninguno reiniciando | `docker compose logs <servicio>`; mira memoria (más abajo) |
| 3. n8n local | `http://localhost:5678/healthz` responde 200 | Ver A.4 |
| 4. Túnel | `docker compose logs ngrok` muestra el túnel iniciado | Ver A.5 |
| 5. Dominio público | Abrir `https://<tu-dominio>` en el navegador carga n8n (puede salir antes el aviso de ngrok) | Dominio mal escrito en `.env`, túnel caído o red que bloquea ngrok |
| 6. Webhook de Telegram | `https://api.telegram.org/bot<TOKEN>/getWebhookInfo`: `url` = tu dominio y sin `last_error_message` | Ver A.6 |
| 7. Flujo | Publicado (activo) y `/generar` responde | Ver el manual de uso |

### A.4 n8n "rechaza la conexión" en `localhost:5678`

Causas, por orden de frecuencia:
1. **n8n no está en marcha o se reinicia en bucle.** `docker compose ps` y `docker compose logs n8n`. Si solo ves "Last session crashed" repetido: memoria insuficiente o base de datos copiada con n8n encendido (ver el apartado 7 de abajo).
2. **El puerto no está publicado.** En una versión anterior del `docker-compose.yml` la línea `ports` estaba comentada, de modo que n8n solo era alcanzable por ngrok. Debe estar `127.0.0.1:5678:5678`.
3. **Otro programa usa el puerto 5678** (o 3000, 9090, 9443). En Windows: `netstat -ano | findstr :5678`. Cierra ese programa o cambia el puerto de la izquierda (`127.0.0.1:5679:5678`) y usa ese en el navegador.
4. **Accedes desde otro equipo** (por ejemplo, desde el anfitrión a n8n dentro de una máquina virtual). Está pensado así: solo escucha en `127.0.0.1`. Abre n8n **dentro** de la VM, o usa la dirección pública de ngrok.

### A.5 El túnel de ngrok no arranca o se cae

| Mensaje o síntoma en los logs | Causa | Solución |
|---|---|---|
| Authtoken inválido o ausente | `NGROK_AUTHTOKEN` mal copiado, con espacios o comillas | Cópialo de nuevo desde el panel de ngrok y reinicia: `docker compose up -d ngrok` |
| El dominio no pertenece a tu cuenta | `WEBHOOK_URL` de otra cuenta o con errores | Usa el dominio de **tu** panel (Domains), sin `/` final |
| "Only 1 simultaneous session" (límite de sesiones) | El plan gratuito permite una sesión: hay otro ngrok abierto (otro PC, otro contenedor, un `ngrok http` a mano) | Cierra la otra sesión; no uses la misma cuenta en dos equipos a la vez |
| Conecta y se cae cada poco | Red inestable, VPN o proxy corporativo | Prueba sin VPN o desde otra red |
| Abrir la URL desde el navegador muestra una pantalla de aviso | Pantalla de advertencia del plan gratuito | Es normal: pulsa para continuar. No afecta a Telegram |

El túnel solo existe mientras el equipo está encendido y Docker en marcha. Si el PC se suspende o se apaga, Telegram dejará de poder entregar mensajes.

### A.6 El bot de Telegram no responde

1. `getWebhookInfo` (ver A.3). Interpretación:
   - `url` vacío: el flujo no está publicado, o n8n no pudo registrar el webhook. Desactiva y vuelve a publicar el flujo con el túnel ya activo.
   - `url` con otro dominio: el flujo se publicó con una `WEBHOOK_URL` distinta. Corrige el `.env`, reinicia n8n y vuelve a publicar.
   - `last_error_message` presente: míralo. "Wrong response from the webhook" o 404/502 suelen indicar túnel caído o n8n parado; errores de certificado indican un proxy que intercepta HTTPS.
2. Si cambiaste de dominio o reiniciaste todo, **vuelve a publicar el flujo** para que se registre el webhook nuevo.
3. Si usas `getUpdates` para sacar el chat ID, no funciona con el webhook activo (ver la guía de instalación, apartado 3.2).
4. Telegram solo entrega a webhooks **HTTPS** con certificado válido; el de ngrok lo es. Con `http://` o IP directa no funcionará.

### A.7 Máquina virtual o segundo equipo

- Red de la VM en **modo puente** o NAT: para este proyecto basta cualquiera de los dos, porque todo funciona por el túnel de salida. El modo puente no es necesario y hace la VM visible en tu red local.
- Docker Desktop dentro de una VM necesita virtualización anidada o usar un Windows con WSL 2 / Hyper-V habilitado. Si Docker no arranca, es lo primero a revisar.
- Asigna a la VM **al menos 2 GB de RAM libres** para los seis contenedores (mejor 4 GB). Con poca memoria n8n se reinicia sin mostrar un error claro.
- Hora de la VM sincronizada: una hora muy desviada rompe el certificado TLS y la autorización OAuth de LinkedIn.

### A.8 Resumen rápido: qué NO hacer

- No abrir puertos en el router, ni exponer 3000, 9090 o 9443.
- No apagar el firewall "para ver si va".
- No ejecutar dos túneles con la misma cuenta gratuita.
- No pegar el token del bot ni la URL con el token en foros, capturas o issues públicos.
- No cambiar `127.0.0.1` por `0.0.0.0` en el `docker-compose.yml`.

---

## B. Errores de conexión por servicio

| Servicio | Síntoma | Causa habitual | Qué hacer |
|---|---|---|---|
| Gemini | HTTP 503 "high demand" / 429 | Saturación o cuota agotada del nivel gratuito | El flujo rota de modelo y reintenta; si agota, avisa por Telegram. Espera unos minutos o revisa la cuota en AI Studio |
| Gemini | 400/403 "API key not valid" | Clave mal copiada, revocada o con restricciones | Genera otra y actualiza la credencial en n8n |
| Gemini | 404 "model not found" | Modelo retirado o renombrado | Edita `MODELS` en `Intento (elegir)` e `Intento (redactar)` |
| Telegram | El flujo no recibe mensajes | Ver A.6 | `getWebhookInfo` |
| Telegram | El bot responde a cualquiera / a nadie | Chat ID mal puesto en los 10 nodos | Revisa el chat ID sustituido y que no tenga comillas |
| LinkedIn | "OAuth access token expired…" | Token caducado, sin refresco | Reconectar la credencial (ver el error 2 de abajo) |
| LinkedIn | Redirección no válida al conectar | La redirect URL no coincide con la de n8n | Copia la URL exacta de n8n y pégala en la pestaña *Auth* de la app |
| LinkedIn | `unauthorized_scope_error` | Faltan productos en la app o *Legacy* activado | Añade *Share on LinkedIn* y *Sign In with LinkedIn using OpenID Connect* y desactiva *Legacy* |
| Pollinations | Sin imagen / 401 / 402 | Clave ausente o mal formada (falta `Bearer `), o sin saldo | Revisa el valor `Bearer <clave>` de la credencial y tu saldo; si falla, el flujo pasa a Pexels o a texto solo |
| Pexels | 401/403 | Clave incorrecta (no lleva `Bearer`) o no disponible | La clave va tal cual en la cabecera; la emisión de claves nuevas estuvo pausada |
| Feeds RSS | Un medio devuelve 403 o vacío | El medio bloquea peticiones automáticas | Sustituye ese feed por otro; comprueba que trae texto completo (más de 500 caracteres) |
| Todos | Timeouts a todos los servicios a la vez | Sin Internet, DNS, VPN o proxy | Capa por capa, apartado A.3 |

---

## C. Errores del desarrollo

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

## 8. n8n 2.x ignora el usuario y contraseña básicos
- **Síntoma:** las variables `N8N_BASIC_AUTH_*` del `.env` no piden nada al abrir n8n.
- **Causa:** las versiones recientes de n8n protegen el acceso con la cuenta de propietario que se crea en el primer arranque.
- **Solución:** crear esa cuenta con una contraseña fuerte. Las variables se conservan solo por compatibilidad.

## 9. Una propuesta que no se publica porque falla la imagen
- **Causa:** si Pollinations falla (clave, saldo o caída), la propuesta se quedaba sin imagen.
- **Solución:** cadena de reserva Pollinations → Pexels → solo texto, de modo que siempre hay propuesta.

## 10. Credenciales que dejan de funcionar al restaurar datos
- **Causa:** la `N8N_ENCRYPTION_KEY` de la instalación nueva no es la de la original.
- **Solución:** usar la misma clave o volver a crear las credenciales. Guarda la clave junto a tus copias de seguridad, nunca dentro del repositorio.

## 11. El webhook queda apuntando a un dominio antiguo
- **Síntoma:** tras cambiar el dominio de ngrok o reconstruir los contenedores, el bot deja de responder.
- **Solución:** corregir `WEBHOOK_URL`/`N8N_HOST` en el `.env`, reiniciar y **volver a publicar el flujo** (ver A.6).
