# Guía de instalación completa

Esta guía lleva de cero a un agente funcionando, **en el orden en que hay que hacerlo**. Cada servicio externo tiene su apartado con enlaces oficiales y los pasos para conseguir su clave o credencial.

> Las pantallas de LinkedIn, ngrok, Google y Pollinations cambian con el tiempo. Si algún nombre de botón no coincide, usa los enlaces oficiales de cada apartado: son la referencia.

## Índice

0. [Visión general y orden](#0-visión-general-y-orden)
1. [Preparar el equipo](#1-preparar-el-equipo)
2. [ngrok: el túnel y el dominio](#2-ngrok-el-túnel-y-el-dominio)
3. [Telegram: bot, token y chat ID](#3-telegram-bot-token-y-chat-id)
4. [Gemini: clave de API](#4-gemini-clave-de-api)
5. [LinkedIn: app de desarrollador](#5-linkedin-app-de-desarrollador)
6. [Pollinations: imágenes (opcional)](#6-pollinations-imágenes-opcional)
7. [Pexels: imagen de reserva (opcional)](#7-pexels-imagen-de-reserva-opcional)
8. [El archivo `.env`](#8-el-archivo-env)
9. [Arrancar y comprobar el stack](#9-arrancar-y-comprobar-el-stack)
10. [Configurar n8n](#10-configurar-n8n)
11. [Preparar, importar y personalizar el flujo](#11-preparar-importar-y-personalizar-el-flujo)
12. [Publicar el flujo y primera prueba](#12-publicar-el-flujo-y-primera-prueba)
13. [Problemas frecuentes en la instalación](#13-problemas-frecuentes-en-la-instalación)
14. [Seguridad y rotación de claves](#14-seguridad-y-rotación-de-claves)
15. [Enlaces de referencia](#15-enlaces-de-referencia)

---

## 0. Visión general y orden

| # | Servicio | Para qué lo usa el agente | ¿Obligatorio? | Qué obtienes |
|---|---|---|---|---|
| 2 | **ngrok** | Dirección pública HTTPS para que Telegram y LinkedIn lleguen a tu n8n local | Sí | Authtoken y dominio |
| 3 | **Telegram** (BotFather) | Interfaz: recibe `/generar`, muestra la propuesta y los botones | Sí | Token del bot y tu chat ID |
| 4 | **Google Gemini** | Elige la noticia y redacta el post | Sí | Clave de API |
| 5 | **LinkedIn Developers** | Publica el post en tu perfil | Sí | Client ID, Client Secret |
| 6 | **Pollinations** | Genera la imagen del post | No | Clave de API |
| 7 | **Pexels** | Foto de reserva si Pollinations falla | No | Clave de API (ver aviso) |

**Por qué este orden:** el dominio de ngrok (paso 2) va dentro de varias configuraciones posteriores (el `.env`, el bot de Telegram y la *redirect URL* de LinkedIn). Por eso se consigue primero. Y el `.env` (paso 8) se rellena cuando ya tienes todos los datos.

> **Cuenta de empresa u organización.** Algunos servicios no entregan la clave con una cuenta personal sencilla: pueden pedir crear una **cuenta de empresa/organización**, una página asociada, un proyecto o verificar la identidad antes de dar acceso a la API. En la instalación original fue necesario crear una cuenta de empresa para poder obtener una de las claves. Si al seguir un paso te pide algo así, es normal: créala (casi siempre es gratuita y basta con datos básicos, aunque sea un proyecto personal) y continúa. Los requisitos cambian con el tiempo, así que ante cualquier diferencia manda la documentación oficial del servicio.

**Costes:** n8n, Docker, ngrok (plan gratuito) y la creación de la app de LinkedIn no tienen coste. Gemini, Pollinations y Pexels tienen niveles gratuitos con límites que cambian con el tiempo: consulta cada web antes de depender de ellos.

**Apunta mientras avanzas** (en un gestor de contraseñas, no en un archivo dentro del repositorio):

```
Dominio ngrok:          ______________.ngrok-free.dev
Authtoken ngrok:        ______________
Token del bot:          ______________
Chat ID de Telegram:    ______________
Clave de Gemini:        ______________
LinkedIn Client ID:     ______________
LinkedIn Client Secret: ______________
Clave de Pollinations:  ______________ (opcional)
Clave de Pexels:        ______________ (opcional)
Clave de cifrado n8n:   ______________ (la generas en el paso 8)
```

## 1. Preparar el equipo

1. Instala **Docker Desktop**: <https://docs.docker.com/desktop/>. En Windows usa el backend WSL 2 si te lo propone. Comprueba que funciona abriendo una terminal y ejecutando `docker --version` y `docker compose version`.
2. Descarga el proyecto: `git clone https://github.com/akkagg/linkedin-n8n-agent` (o descarga el ZIP desde GitHub y descomprímelo).
3. Recursos recomendados: unos **2 GB de RAM libres** como mínimo para los seis contenedores. Si el equipo va justo, puedes arrancar solo lo imprescindible con `docker compose up -d n8n ngrok`.
4. Para generar la clave de cifrado de n8n necesitarás `openssl` (viene con Git para Windows) o cualquier generador de 48 caracteres hexadecimales aleatorios.

## 2. ngrok: el túnel y el dominio

Telegram solo envía mensajes a una dirección **HTTPS pública**, y tu n8n está en tu equipo. ngrok crea ese túnel. El plan gratuito incluye **un dominio estático** (`algo.ngrok-free.dev`) que no cambia al reiniciar, que es justo lo que necesitamos.

1. Crea la cuenta en <https://dashboard.ngrok.com/signup> e inicia sesión.
2. **Authtoken:** cópialo desde <https://dashboard.ngrok.com/get-started/your-authtoken>. Es un secreto.
3. **Dominio:** ngrok asigna automáticamente un *dev domain* a cada cuenta. Lo ves en <https://dashboard.ngrok.com/domains> (en el panel: *Domains*). Acaba en `ngrok-free.dev` o `ngrok-free.app` y no se puede renombrar.
4. Anota los dos datos. En el `.env` serán:
   - `NGROK_AUTHTOKEN=` el authtoken.
   - `N8N_HOST=` el dominio **sin** `https://`.
   - `WEBHOOK_URL=` el dominio **con** `https://`.

Notas:
- El plan gratuito permite una sola sesión de agente a la vez: no ejecutes `ngrok http` a mano mientras el contenedor esté en marcha.
- Al abrir la dirección en el navegador, ngrok puede mostrar una pantalla de aviso del plan gratuito; pulsa el botón para continuar. No afecta a Telegram.

Documentación: <https://ngrok.com/docs/gateway/domains> · <https://ngrok.com/docs/getting-started/>

## 3. Telegram: bot, token y chat ID

### 3.1 Crear el bot y obtener el token

1. En Telegram, abre una conversación con **BotFather**: <https://telegram.me/BotFather>.
2. Envía `/newbot`.
3. Dale un **nombre** (el que se verá en los contactos, se puede cambiar).
4. Dale un **username**: de 5 a 32 caracteres, solo letras latinas, números y guiones bajos, y **debe terminar en `bot`**. No se puede cambiar después.
5. BotFather te devuelve el **token** (algo como `123456789:AAH...`). Es un secreto: quien lo tenga controla tu bot.

### 3.2 Obtener tu chat ID

El flujo solo atiende a **un** chat: el tuyo. Necesitas su identificador numérico.

1. Abre tu bot en Telegram (BotFather te da el enlace `t.me/<username>`) y pulsa *Iniciar* o envíale cualquier mensaje.
2. En el navegador, abre (sustituyendo `<TOKEN>` por tu token):
   `https://api.telegram.org/bot<TOKEN>/getUpdates`
3. En la respuesta busca `"chat":{"id":123456789,...}`. Ese número es tu **chat ID**.

Importante: este método solo funciona **antes** de publicar el flujo en n8n. Cuando n8n registra su webhook, `getUpdates` deja de funcionar (Telegram lo documenta así). Si ya publicaste el flujo, desactívalo un momento, o usa el nodo *Telegram Trigger* en modo de prueba y lee el `chat.id` del mensaje.

No pegues el token en sitios públicos ni en capturas.

Documentación: <https://core.telegram.org/bots/api> · <https://docs.n8n.io/integrations/builtin/credentials/telegram/>

## 4. Gemini: clave de API

1. Abre **Google AI Studio**: <https://aistudio.google.com/apikey> con tu cuenta de Google.
2. Pulsa **Create API Key**.
3. Elige **Create API key in new project** (o un proyecto de Google Cloud existente).
4. Copia la clave. Es un secreto.

Notas:
- Las claves de Gemini están asociadas a un proyecto de Google Cloud. Google está pasando de las claves "estándar" a las "de autorización", y las claves nuevas creadas en AI Studio ya son de este segundo tipo. Detalles en <https://ai.google.dev/gemini-api/docs/api-key>.
- El flujo usa tres modelos en rotación: `gemini-2.5-flash`, `gemini-3.5-flash` y `gemini-3.5-flash-lite`. Si Google retira o renombra alguno, edita la línea `const MODELS = [...]` en los nodos de código **`Intento (elegir)`** e **`Intento (redactar)`**.
- El nivel gratuito tiene límites por minuto y por día. Si se agotan, el flujo reintenta con otro modelo y, si todo falla, te avisa por Telegram.

Documentación: <https://ai.google.dev/gemini-api/docs/api-key> · <https://docs.n8n.io/integrations/builtin/credentials/googleai/>

## 5. LinkedIn: app de desarrollador

Es el paso más largo. n8n publica en tu perfil a través de una **app de LinkedIn Developers** que tú creas.

### 5.1 Requisitos

LinkedIn es el servicio que más exige: la app de desarrollador **debe estar asociada a una Página de empresa**, por lo que necesitarás crearla aunque sea un proyecto personal.

- Una cuenta de LinkedIn.
- Una **Página de empresa (Company Page)** de LinkedIn para asociar a la app. Si no tienes ninguna, el propio formulario de creación de la app te deja crear una (puede ser una página sencilla).

### 5.2 Crear la app

1. Abre <https://www.linkedin.com/developers/apps/new>.
2. **App name:** por ejemplo `n8n integration`.
3. **LinkedIn Page:** elige tu página de empresa, o **Create a new LinkedIn Page**.
4. Sube un **App logo**.
5. Marca la casilla de **Legal agreement**.
6. Pulsa **Create app**.
7. Si LinkedIn te pide **verificar** la app, sigue el aviso: normalmente genera un enlace que debe aprobar un administrador de la página.

### 5.3 Añadir los productos

En la pestaña **Products** solicita estos dos productos:

- **Share on LinkedIn**: da el permiso de publicar (`w_member_social`).
- **Sign In with LinkedIn using OpenID Connect**: da los permisos de identidad (`openid`, `profile`, `email`).

(El producto *Advertising API* solo hace falta si publicas como organización, y no es el caso de este proyecto.)

### 5.4 Obtener Client ID y Client Secret

1. Abre la pestaña **Auth** de la app.
2. Copia el **Client ID**.
3. Copia el **Primary Client Secret** (icono *Copy*). Es un secreto.
4. **No cierres esta pestaña todavía:** en el paso 10 volverás a ella para añadir la *redirect URL*.

### 5.5 La redirect URL (se completa en el paso 10)

Cuando crees la credencial en n8n, n8n te mostrará una **OAuth Redirect URL**. Con `WEBHOOK_URL` configurado, empezará por tu dominio de ngrok y acabará en `/rest/oauth2-credential/callback`. Hay que pegarla en LinkedIn:

- Pestaña **Auth** → **OAuth 2.0 settings** → **Authorized redirect URLs for your app** → *Add redirect URL*.

### 5.6 Qué tipo de credencial usa el flujo

n8n ofrece dos credenciales de LinkedIn: **Community Management OAuth2** (la que n8n recomienda para apps nuevas) y **LinkedIn OAuth2 API** (la más antigua). El flujo de este repositorio está construido con **LinkedIn OAuth2 API**. En ella aparecen dos opciones que debes fijar:

| Opción | Valor recomendado | Por qué |
|---|---|---|
| **Organization Support** | Desactivado | Publicamos como persona. Activarlo exige pasar la revisión *Community Management App Review* de LinkedIn |
| **Legacy** | Desactivado | Activado, usa los permisos antiguos `r_liteprofile` y `r_emailaddress` en lugar de `profile` y `email`, que las apps nuevas ya no admiten |

Si prefieres la credencial **Community Management OAuth2**, créala y selecciónala en los dos nodos de LinkedIn del flujo (`Publicar en LinkedIn` y `Publicar LinkedIn (texto)`). Los dos pasos de arriba (productos, Client ID y Secret) son los mismos.

### 5.7 Tu Person ID

El nodo de LinkedIn publica "como persona" y necesita tu identificador de miembro en el campo **Person Name or ID**. n8n no documenta cómo obtenerlo. Una vez conectada la credencial (paso 10), abre el nodo `Publicar en LinkedIn`: ese campo suele ofrecerte tu perfil en un desplegable; elígelo. Si no aparece, puedes escribir el identificador a mano: es el campo `sub` que devuelve el endpoint `userinfo` de LinkedIn (<https://api.linkedin.com/v2/userinfo>, con tu token de acceso).

Hazlo en **los dos** nodos de LinkedIn.

### 5.8 Caducidad del token

El acceso OAuth de LinkedIn **caduca periódicamente** y esta credencial no se renueva sola. Cuando ocurra, la publicación fallará con "OAuth access token expired and no refresh token is available". Solución: n8n → **Credentials** → tu credencial de LinkedIn → **Reconnect**. La propuesta pendiente se pierde; genera otra con `/generar`.

Documentación: <https://docs.n8n.io/integrations/builtin/credentials/linkedin/> · <https://learn.microsoft.com/en-us/linkedin/consumer/integrations/self-serve/sign-in-with-linkedin-v2> · <https://learn.microsoft.com/en-us/linkedin/shared/authentication/getting-access>

## 6. Pollinations: imágenes (opcional)

1. Regístrate y crea una clave en <https://enter.pollinations.ai>.
2. Hay claves **secretas** (`sk_...`, para servidor, sin límite de peticiones) y **publicables** (`pk_...`, para el navegador, con límite). Para n8n usa una **secreta**.
3. La autenticación es una cabecera HTTP: `Authorization: Bearer TU_CLAVE`.
4. Las imágenes consumen créditos de Pollinations ("pollen"). Revisa tu saldo en su panel o con el endpoint `https://gen.pollinations.ai/account/balance` (con tu clave en la cabecera).

Si no quieres usar Pollinations, no crees su credencial: el nodo fallará sin detener el flujo y se pasará a Pexels o a solo texto.

Documentación: <https://gen.pollinations.ai/api/docs>

## 7. Pexels: imagen de reserva (opcional)

Pexels aporta una foto de archivo cuando Pollinations no genera nada.

1. La web de claves es <https://www.pexels.com/api/> y la documentación, <https://www.pexels.com/api/documentation/>.
2. **Aviso:** en la última comprobación de esta guía, Pexels mostraba que **la emisión de claves nuevas estaba pausada**. Si no puedes conseguir una, simplemente no la uses: el flujo seguirá funcionando y, si Pollinations falla, la propuesta saldrá solo con texto.
3. La clave se envía en la cabecera `Authorization` (sin `Bearer`). En este flujo va **escrita en el nodo `Buscar foto (Pexels)`** (marcador `PEXELS_API_KEY`), no en una credencial.
4. Si usas fotos de Pexels, la licencia de Pexels pide dar crédito a la fuente cuando sea posible.

## 8. El archivo `.env`

Copia `infrastructure/.env.example` como `infrastructure/.env` y rellénalo. **Este archivo nunca se sube a git** (el `.gitignore` ya lo excluye).

| Variable | Qué poner | Obligatoria |
|---|---|---|
| `TZ` | Zona horaria, por ejemplo `Europe/Madrid` | Sí |
| `N8N_ENCRYPTION_KEY` | Clave aleatoria con la que n8n cifra las credenciales. Genérala con `openssl rand -hex 24` y **guárdala**: sin ella no se pueden recuperar las credenciales si mueves o restauras los datos | Sí |
| `N8N_DATA_PATH` | Carpeta de datos de n8n. Deja el valor por defecto (`./volumes/n8n`) | Sí |
| `N8N_PROTOCOL` | `https` | Sí |
| `N8N_HOST` | Tu dominio de ngrok **sin** `https://` | Sí |
| `WEBHOOK_URL` | Tu dominio de ngrok **con** `https://` | Sí |
| `NGROK_AUTHTOKEN` | El authtoken del paso 2 | Sí |
| `GRAFANA_ADMIN_PASSWORD` | Contraseña del usuario `admin` de Grafana | Sí |
| `N8N_BASIC_AUTH_*` | Heredadas de versiones antiguas de n8n; las versiones recientes protegen el acceso con la cuenta de propietario. Se pasan al contenedor por compatibilidad | No |
| `N8N_PORT`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_ALLOWED_CHAT_ID` | Solo como anotación: **no las lee el `docker-compose.yml`**. El token del bot y el chat ID se configuran en n8n (pasos 10 y 11) | No |

## 9. Arrancar y comprobar el stack

1. Abre **Docker Desktop** y espera a que indique que está en marcha.
2. Desde `infrastructure/`: ejecuta `start.bat` (Windows) o `docker compose up -d` (cualquier sistema; en ese caso crea antes el volumen de Portainer con `docker volume create portainer_data`).
3. Ejecuta `check.bat`. Debes ver Docker en marcha, **6 contenedores** en `running` y respuestas HTTP 200 de n8n, Prometheus y Grafana (Portainer puede dar 200 o 307).
4. Si algo falla, mira los logs: `docker compose logs n8n` o `docker compose logs ngrok`. Los errores de ngrok más comunes son un authtoken mal copiado o un dominio que no es el de tu cuenta.

## 10. Configurar n8n

### 10.1 Crear la cuenta de propietario

Abre n8n en `http://localhost:5678`. En el primer acceso te pide crear la **cuenta de propietario** (correo y contraseña). Es local a tu instancia.

### 10.2 Crear las credenciales

Menú **Credentials** → **Create credential** (o **Create** → *Credential*):

| Credencial (tipo en n8n) | Campos |
|---|---|
| **Telegram API** | *Access Token*: el token del bot (paso 3) |
| **Google Gemini(PaLM) API** | *Host*: déjalo en `https://generativelanguage.googleapis.com` (no se admite otro). *API Key*: tu clave de Gemini (paso 4) |
| **LinkedIn OAuth2 API** | *Client ID* y *Client Secret* del paso 5. *Organization Support* y *Legacy*: desactivados. Copia la **OAuth Redirect URL** que muestra el formulario y añádela en LinkedIn (apartado 5.5). Después pulsa **Connect** e inicia sesión en LinkedIn |
| **Header Auth** (opcional, Pollinations) | *Name*: `Authorization`. *Value*: `Bearer TU_CLAVE` (la clave secreta del paso 6). Ponle de nombre `Pollinations API` para reconocerla |

Guarda cada credencial y comprueba que n8n muestra la prueba de conexión correcta cuando la ofrece.

### 10.3 Crear la tabla de datos

La tabla evita repetir noticias ya publicadas.

1. En tu proyecto de n8n abre la pestaña **Data tables**.
2. Pulsa el botón desplegable de arriba a la derecha → **Create Data table**.
3. Nombre: `Publicaciones LinkedIn`. Elige **From scratch**.
4. Añade estas **siete columnas de tipo texto**, con estos nombres exactos:

| Columna | Qué guarda |
|---|---|
| `fecha` | Fecha y hora de la publicación (hora de Madrid) |
| `titulo` | Primera línea del post |
| `texto` | El post completo |
| `fuente_imagen` | De dónde salió la imagen (Pollinations, Pexels o ninguna) |
| `image_url` | URL de la imagen |
| `source_title` | Título de la noticia original |
| `source_url` | Enlace a la noticia original |

Documentación: <https://docs.n8n.io/data/data-tables/> (el almacenamiento total de las tablas tiene un límite por defecto, más que suficiente para este uso).

## 11. Preparar, importar y personalizar el flujo

### 11.1 Sustituir los marcadores

Abre `workflows/agente-linkedin.json` en un editor de texto y usa **Buscar y reemplazar** (en todo el archivo):

| Marcador | Se sustituye por | Apariciones |
|---|---|---|
| `TELEGRAM_CHAT_ID` | Tu chat ID (paso 3.2), sin comillas ni espacios | 10 |
| `LINKEDIN_PERSON_ID` | Tu Person ID (apartado 5.7). Si prefieres seleccionarlo desde el desplegable del nodo, puedes dejarlo y cambiarlo después | 2 |
| `PEXELS_API_KEY` | Tu clave de Pexels. Si no tienes, déjalo como está | 1 |

Guarda el archivo. **No subas esta versión personalizada a ningún repositorio.**

### 11.2 Importar

1. En n8n: **Workflows** → menú de la esquina → **Import from file** → elige el JSON.
2. Se abrirá el flujo con 50 nodos, **inactivo**.

### 11.3 Asignar credenciales y tablas

Recorre los nodos y revisa los que n8n marque con un aviso:

| Nodos | Qué asignar |
|---|---|
| Todos los de Telegram (11) | Credencial **Telegram API** |
| `Elegir noticia (Gemini)` y `Redactar post (Gemini)` | Credencial **Google Gemini(PaLM) API** |
| `Publicar en LinkedIn` y `Publicar LinkedIn (texto)` | Credencial **LinkedIn OAuth2 API**, y **Person Name or ID** (apartado 5.7) |
| `Generar imagen (Pollinations)` | Credencial **Header Auth** de Pollinations (o déjalo sin credencial si no la usas) |
| `Leer publicadas` y `Registrar publicación` | La tabla **Publicaciones LinkedIn** (selecciónala de nuevo: el identificador de tu tabla es distinto del original) |

Un truco: abrir un nodo de Telegram, elegir la credencial y guardar; n8n suele ofrecer aplicarla al resto.

### 11.4 Personalizar el agente a tu perfil (importante)

El flujo viene con un perfil **genérico** (profesional de TI, Cloud y DevOps). Para que los posts suenen a ti, edita el bloque `CONFIG` que está **al principio del nodo de código `Preparar candidatas`**. Es el único sitio: el nodo `Preparar fuente` lee los valores de ahí.

| Campo | Qué es | Ejemplo |
|---|---|---|
| `rol` | Quién eres, tal y como se lo describes a la IA | `una persona profesional de TI especializada en ciberseguridad` |
| `idioma` | Idioma de los posts | `español` |
| `temas` | Temas que te interesan (orientan qué noticia se elige) | `cloud, redes, ciberseguridad, IA` |
| `prioridad` | Qué priorizar al elegir noticia | `vulnerabilidades, incidentes, herramientas` |
| `evitar` | Qué descartar | `política, ofertas, famosos, contenido patrocinado` |
| `tono` | Cómo suena el texto | `profesional, cercano y directo` |
| `palabrasMin` / `palabrasMax` | Longitud del post | `120` / `280` |
| `hashtags` | Cuántos hashtags al final | `4-6` |
| `diasMax` | Antigüedad máxima de las noticias | `7` |
| `pilares` | Temas de reserva si no hay noticia válida | lista de frases |

**Cómo hacerlo rápido:** abre el nodo, cambia solo esos valores y guarda. No hace falta tocar nada más.

**Con ayuda de una IA:** pega en cualquier asistente tu apartado «Acerca de» de LinkedIn y pídele: *«Rellena estos campos para mi perfil: rol, temas, prioridad, evitar, tono y 4 pilares de reserva»*, y copia el resultado dentro de `CONFIG`. Revísalo antes de usarlo.

**Otros ajustes que quizá quieras cambiar:**
- **Fuentes de noticias:** los cuatro nodos de feeds RSS (The Register Security, Ars Technica, AWS, GitHub Blog). Cambia la URL por la de los medios que sigues.
- **Estructura del post** (gancho, contexto, claves, consejos, pregunta, hashtags) y **reglas de veracidad:** están en el nodo `Preparar fuente`. Conviene mantener las reglas de veracidad: evitan que la IA invente datos.
- **Modelos de Gemini:** línea `const MODELS` de los nodos `Intento (elegir)` e `Intento (redactar)`.

Nunca escribas en el `CONFIG` datos que no quieras que acaben en un post (teléfono, correo, empleador...), ni subas tu flujo personalizado a un repositorio público sin revisarlo.

## 12. Publicar el flujo y primera prueba

1. Con el stack en marcha (ngrok incluido), activa el flujo con el interruptor **Publish/Active** (arriba a la derecha). Al hacerlo, n8n registra el webhook de Telegram con tu dominio de ngrok.
2. En Telegram, abre tu bot y envía `/generar`. En unos segundos debe llegar la propuesta con imagen, el enlace a la fuente y tres botones.
3. Prueba, por este orden: **Generar otra**, responder al mensaje con un texto editado (200–3000 caracteres) y **Finalizar**.
4. Publica una vez de verdad con **✅ Publicar** y comprueba que aparece en tu LinkedIn y que se añadió una fila en la tabla.

**Si el bot no responde**, comprueba qué dirección tiene registrada Telegram abriendo `https://api.telegram.org/bot<TOKEN>/getWebhookInfo`: el campo `url` debe ser tu dominio de ngrok (`.../webhook/...`) y no debe haber un `last_error_message`. Con `check.bat` verifica también que el túnel esté activo.

## 13. Problemas frecuentes en la instalación

| Síntoma | Causa probable | Solución |
|---|---|---|
| El bot no responde a `/generar` | Flujo sin publicar, ngrok caído o webhook mal registrado | Paso 12: revisa `getWebhookInfo` y `check.bat`. Desactiva y vuelve a activar el flujo |
| `getUpdates` devuelve un error de conflicto | Ya hay un webhook registrado (flujo publicado) | Desactiva el flujo temporalmente o lee el chat ID desde el *Telegram Trigger* en modo de prueba |
| ngrok: `ERR_NGROK_...` en los logs | Authtoken incorrecto, dominio de otra cuenta o sesión duplicada | Revisa `NGROK_AUTHTOKEN` y `WEBHOOK_URL`; no uses `ngrok http` a mano a la vez |
| Un servicio no me da la clave con mi cuenta personal | Pide cuenta de empresa/organización, proyecto o verificación | Crea la cuenta de empresa o la página que pida (ver el aviso del apartado 0) y repite el paso |
| LinkedIn: error de scope (`unauthorized_scope_error`) | Faltan productos en la app, o *Legacy* activado | Añade los dos productos del apartado 5.3 y desactiva *Legacy* |
| LinkedIn: redirección no válida | La redirect URL no coincide exactamente | Copia la URL tal cual la muestra n8n y añádela en la pestaña *Auth* |
| Gemini devuelve 429 o 503 | Cuota agotada o servicio saturado | Es normal de vez en cuando: el flujo rota de modelo y avisa por Telegram si no lo consigue |
| n8n arranca pero las credenciales fallan tras mover datos | `N8N_ENCRYPTION_KEY` distinta de la original | Usa la misma clave. Si no la tienes, recrea las credenciales |
| n8n se reinicia en bucle y los logs solo dicen "Last session crashed" | Poca memoria disponible o base de datos copiada con n8n encendido | Comprueba `docker inspect` (reinicios y `OOMKilled`) y la RAM; copia siempre con el stack apagado |
| Portainer pide registrarse | Primer arranque con volumen nuevo | Normal: crea el usuario administrador (en los primeros minutos o `docker restart` del contenedor) |

## 14. Seguridad y rotación de claves

- **Nunca subas** `.env`, `volumes/`, `backups/` ni el JSON ya personalizado con tu chat ID y tu Person ID.
- Si alguna clave se filtra, **revócala y crea otra**:
  - *Bot de Telegram:* en BotFather, `/revoke` y elige el bot.
  - *ngrok:* regenera el authtoken en el panel.
  - *Gemini:* elimina la clave en AI Studio y crea otra.
  - *LinkedIn:* regenera el *Client Secret* en la pestaña *Auth*.
  - *Pollinations / Pexels:* revócala en su panel.
- Mantén la **aprobación manual**: el flujo no debe publicar nada sin que pulses el botón.
- Copia de seguridad: ver el [manual de uso](manual-de-uso.md#7-mantenimiento).

## 15. Enlaces de referencia

| Tema | Enlace |
|---|---|
| Docker Desktop | <https://docs.docker.com/desktop/> |
| ngrok (alta, authtoken, dominios) | <https://dashboard.ngrok.com/signup> · <https://dashboard.ngrok.com/get-started/your-authtoken> · <https://dashboard.ngrok.com/domains> · <https://ngrok.com/docs/gateway/domains> |
| Telegram | <https://telegram.me/BotFather> · <https://core.telegram.org/bots/api> |
| Credencial de Telegram en n8n | <https://docs.n8n.io/integrations/builtin/credentials/telegram/> |
| Gemini | <https://aistudio.google.com/apikey> · <https://ai.google.dev/gemini-api/docs/api-key> |
| Credencial de Gemini en n8n | <https://docs.n8n.io/integrations/builtin/credentials/googleai/> |
| LinkedIn Developers | <https://www.linkedin.com/developers/apps/new> |
| Credencial de LinkedIn en n8n | <https://docs.n8n.io/integrations/builtin/credentials/linkedin/> |
| LinkedIn: OpenID Connect y permisos | <https://learn.microsoft.com/en-us/linkedin/consumer/integrations/self-serve/sign-in-with-linkedin-v2> · <https://learn.microsoft.com/en-us/linkedin/shared/authentication/getting-access> |
| Pollinations | <https://enter.pollinations.ai> · <https://gen.pollinations.ai/api/docs> |
| Pexels | <https://www.pexels.com/api/> · <https://www.pexels.com/api/documentation/> |
| Tablas de datos de n8n | <https://docs.n8n.io/data/data-tables/> |
