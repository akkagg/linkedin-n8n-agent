# Infraestructura de automatización con Docker

🇪🇸 Español · [🇬🇧 English](README.en.md)

Un agente de **n8n** que propone posts de LinkedIn sobre tecnología a partir de noticias reales, te los enseña por **Telegram** y **solo publica si tú lo apruebas**. Todo corre en Docker, con un túnel ngrok y monitorización (Prometheus, Grafana y cAdvisor).

🔧 **[Guía de instalación completa](docs/guia-de-instalacion.md)**: cómo conseguir cada clave y credencial, paso a paso. · 🎯 **[Plantillas de perfil](docs/plantillas-de-perfil.md)**: elige el tema de tus posts. · 📖 **[Manual de uso](docs/manual-de-uso.md)**: cómo se maneja día a día, qué hacer ante cada aviso y cómo mantenerlo. · 🧩 [Arquitectura](docs/arquitectura.md) · 🛠️ [Errores y soluciones](docs/errores-y-soluciones.md)

## Qué hace

1. Mandas `/generar` al bot de Telegram.
2. El flujo lee hasta 8 feeds RSS (según el tema que elijas: Cloudflare, Kubernetes, Krebs, The Hacker News, Genbeta y otros), descarta lo ya publicado y le pide a **Gemini** que elija una noticia reciente.
3. Gemini redacta el post a partir del texto completo de la noticia, y una imagen de **Pollinations** (o **Pexels** si falla) completa la propuesta.
4. Te llega a Telegram con el enlace a la fuente y tres botones: **✅ Publicar · 🔄 Generar otra · 🛑 Finalizar**.
5. Puedes **corregir el texto** respondiendo al mensaje del bot con tu versión.
6. Al publicar, se sube a LinkedIn y se anota en una tabla de n8n para no repetir noticias.

Si Gemini está saturado (error 503), el flujo **rota de modelo** (2.5-flash → 3.5-flash → 3.5-flash-lite), reintenta tras una pausa y, si todo falla, avisa por Telegram con el error real.

```mermaid
flowchart LR
  T[Telegram /generar] --> F[8 feeds RSS]
  F --> D[Descartar publicadas]
  D --> G1[Gemini: elegir noticia]
  G1 --> G2[Gemini: redactar post]
  G2 --> I[Imagen: Pollinations / Pexels]
  I --> P[Propuesta en Telegram]
  P -->|Publicar| L[LinkedIn]
  P -->|Responder con texto editado| P
  P -->|Generar otra| F
  L --> R[(Tabla de registro)]
```

## Estructura

| Ruta | Contenido |
|---|---|
| `infrastructure/` | `docker-compose.yml` (n8n y ngrok siempre; monitorización y Portainer como perfiles opcionales), `.env.example`, scripts `.bat` y `.sh` y configuración de monitorización |
| `workflows/agente-linkedin.json` | El flujo de n8n, listo para importar (con marcadores en lugar de datos personales) |
| `docs/` | Guía de instalación (APIs y credenciales), plantillas de perfil, manual de uso, arquitectura y errores y soluciones (incluye red, puertos y firewall) |

## Requisitos

- **Docker Desktop** (los scripts `.bat` son para Windows; el `docker-compose.yml` vale en cualquier sistema).
- **ngrok**: cuenta gratuita con un dominio estático (el túnel que usa Telegram para avisar a n8n).
- **Telegram**: un bot creado con BotFather y tu *chat ID*.
- **Gemini**: una clave de la API (Google AI Studio).
- **LinkedIn**: una app en LinkedIn Developers con el producto *Share on LinkedIn* para la credencial OAuth2 de n8n.
- *Opcional:* claves de **Pollinations** y **Pexels** para las imágenes. Si ambas fallan o no están, la propuesta sale solo con texto.

## Puesta en marcha (en este orden)

El orden importa: Telegram y LinkedIn necesitan que n8n ya sea accesible por la dirección pública de ngrok.

> 🔑 **¿Aún no tienes las claves?** La [guía de instalación](docs/guia-de-instalacion.md) explica cómo obtener cada una (ngrok, bot de Telegram y chat ID, Gemini, app de LinkedIn, Pollinations y Pexels) con enlaces oficiales. Hazla primero y vuelve aquí; cada paso de abajo indica el apartado correspondiente.

0. **Atajo recomendado:** abre `configurador/index.html` en tu navegador (funciona sin internet, en local). Respondes unas preguntas, pegas tus claves y descargas un ZIP con el flujo ya configurado, un `.env` listo (con contraseñas y clave de cifrado aleatorias) y un instalador. Si lo usas, los pasos 1, 4 y 6 de abajo ya vienen hechos; sigue las instrucciones de su pantalla final.
1. **Prepara la configuración** (guía: [apartados 2 a 8](docs/guia-de-instalacion.md#2-ngrok-el-túnel-y-el-dominio)). Copia `infrastructure/.env.example` como `infrastructure/.env` y rellénalo: zona horaria, dominio y token de ngrok (`WEBHOOK_URL` y `N8N_HOST`), token del bot, tu chat ID, contraseña de Grafana, `COMPOSE_PROFILES` (vacío = solo n8n y ngrok; `monitoring` añade Grafana, Prometheus y cAdvisor; `admin` añade Portainer) y una `N8N_ENCRYPTION_KEY` (genérala con `openssl rand -hex 24` y guárdala: sin ella no podrás recuperar las credenciales).
2. **Arranca el stack.** Con Docker Desktop abierto, ejecuta `infrastructure/start.bat` en Windows o `./start.sh` en Linux y macOS (o `docker compose up -d` dentro de `infrastructure/`) y después `check.bat` / `./check.sh`: deben responder los servicios que hayas activado.
3. **Entra en n8n** en `http://localhost:5678` y crea la cuenta de propietario.
4. **Crea las credenciales** (guía: [apartado 10.2](docs/guia-de-instalacion.md#10-configurar-n8n); Credentials → Create):
   - *Telegram API*: el token del bot.
   - *Google Gemini (PaLM) API*: tu clave de Gemini.
   - *LinkedIn OAuth2 API*: en tu app de LinkedIn Developers añade como *redirect URL* la que te muestra n8n (empieza por tu dominio de ngrok), activa *Share on LinkedIn* y pulsa *Connect*.
   - *Header Auth* (opcional, para Pollinations): nombre `Authorization` y como valor la clave con el formato que indique la documentación de Pollinations (normalmente `Bearer <clave>`). Si no la usas, el nodo fallará sin detener el flujo y se pasará a Pexels.
5. **Crea la tabla de datos** (guía: [apartado 10.3](docs/guia-de-instalacion.md#10-configurar-n8n)) `Publicaciones LinkedIn` (Data tables) con estas columnas de tipo texto: `fecha`, `titulo`, `texto`, `fuente_imagen`, `image_url`, `source_title`, `source_url`.
6. **Prepara el flujo.** Antes de importar, abre `workflows/agente-linkedin.json` en un editor y **sustituye con buscar y reemplazar** estos marcadores:

   | Marcador | Qué poner |
   |---|---|
   | `TELEGRAM_CHAT_ID` | El chat ID con el que se usará el bot. Es la única conversación que podrá editar y pulsar botones |
   | `LINKEDIN_PERSON_ID` | El identificador de persona que pide el nodo de LinkedIn de n8n |
   | `PEXELS_API_KEY` | La clave de Pexels (si no la usas, déjalo: la imagen de reserva simplemente no se obtendrá) |

7. **Importa el flujo** (Workflows → Import from file). Revisa los nodos que marcan algo pendiente: asigna tus credenciales y apunta los dos nodos de tabla (`Leer publicadas` y `Registrar publicación`) a tu tabla.
8. **Elige tu tema** (guía: [apartado 11.4](docs/guia-de-instalacion.md#114-elegir-tema-y-personalizar-el-agente-importante) y [plantillas de perfil](docs/plantillas-de-perfil.md)): abre el nodo `Preparar candidatas` y cambia `PERFIL` por una plantilla (`ciberseguridad`, `inteligencia-artificial`, `curiosidades-informatica`, `desarrollo-open-source`, `redes-sysadmin`, `devops-cloud` o `personalizado`). Cambia también los feeds RSS si cambias de tema.
9. **Publica el flujo** (interruptor *Publish/Active*). Al hacerlo, n8n registra el webhook de Telegram.
10. **Pruébalo.** Manda `/generar` a tu bot.

Para apagar: `infrastructure/stop.bat` o `./stop.sh`. Hay un apagado automático de seguridad a los 30 minutos (`AUTOSTOP_MIN` en `start.bat`; `0` lo desactiva).

## Seguridad

- **Nunca subas** `.env`, `volumes/` ni `backups/`: contienen claves y las credenciales cifradas de n8n. El `.gitignore` ya los excluye.
- Si mueves `volumes/n8n` a otro equipo, la `N8N_ENCRYPTION_KEY` **tiene que ser la misma**, o n8n no podrá leer las credenciales.
- n8n, Portainer, Prometheus y Grafana se publican solo en `127.0.0.1`; desde fuera se llega únicamente por el túnel de ngrok (conexión saliente: no hay que abrir puertos ni desactivar el firewall). Detalle y diagnóstico de red en [Errores y soluciones](docs/errores-y-soluciones.md#a-red-puertos-y-firewall).
- La edición del texto y los botones solo responden al chat configurado. El comando `/generar` no filtra por remitente (ver limitaciones).

## Limitaciones conocidas

- Solo hay **una propuesta pendiente** a la vez: los botones de un mensaje antiguo publican la última.
- Si LinkedIn falla al publicar (por ejemplo, token OAuth caducado), **la propuesta se pierde** y hay que generar otra.
- `/generar` no comprueba quién lo envía.
- Las imágenes de Pollinations pueden salir con texto deformado cuando aparecen pantallas.
- Los modelos Gemini 3.5 de la rotación solo se probaron con fallos simulados; en uso real casi siempre respondió 2.5-flash.
- Gemini gratis tiene límites por minuto y por día.

## Licencia

[MIT](LICENSE)
