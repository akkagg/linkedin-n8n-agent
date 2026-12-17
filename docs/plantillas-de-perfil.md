# Plantillas de perfil: elige de qué quieres publicar

El agente viene con **plantillas de perfil** listas para usar. Cada una define el rol desde el que se escribe, los temas, qué noticias priorizar, qué evitar, el tono y la estructura del cierre del post. Cambiar de tema es cambiar **una palabra**.

## Cómo elegir una plantilla (1 minuto)

1. En n8n, abre el flujo y haz doble clic en el nodo de código **`Preparar candidatas`**.
2. Arriba del todo verás esta línea:
   ```js
   const PERFIL = 'devops-cloud';
   ```
3. Cambia el texto entre comillas por el nombre de una plantilla de la tabla de abajo. Por ejemplo `'ciberseguridad'`.
4. Guarda el flujo y envía `/generar` a tu bot.

Si escribes un nombre que no existe, se usa `devops-cloud` por defecto.

## Plantillas incluidas

| Valor de `PERFIL` | Para quién | Prioriza | Tono | Cierre del post |
|---|---|---|---|---|
| `devops-cloud` | Cloud, DevOps, automatización | Cambios de servicios cloud, herramientas, incidentes | Profesional y directo | ✅ Cómo aplicarlo |
| `ciberseguridad` | Divulgación de seguridad | Vulnerabilidades explotadas, brechas, campañas, parches | Serio, sin alarmismo | ✅ Cómo protegerte |
| `inteligencia-artificial` | IA y herramientas | Lanzamientos con utilidad real, casos de uso | Curioso y crítico | ✅ Cómo sacarle partido |
| `curiosidades-informatica` | Divulgación amena | Datos curiosos, historia, cómo funcionan las cosas | Ameno y divulgativo | 💡 Por qué importa |
| `desarrollo-open-source` | Programación y código abierto | Versiones, herramientas, seguridad de paquetes | Práctico y técnico | ✅ Cómo probarlo |
| `redes-sysadmin` | Administración de sistemas y redes | Parches, fallos, buenas prácticas | Profesional y claro | ✅ Cómo aplicarlo en tu entorno |
| `personalizado` | Tú | Lo que tú definas | El que elijas | El que elijas |

## Las noticias salen de los feeds: cámbialos también

La plantilla decide **qué noticia se elige entre las candidatas** y **cómo se escribe**, pero las candidatas vienen de los cuatro nodos de feeds RSS del flujo (por defecto: The Register Security, Ars Technica, AWS y GitHub Blog). Si cambias de tema, cambia también las URLs de esos nodos por medios de ese tema. Si no, el agente solo podrá elegir entre lo que esos feeds publiquen.

Sugerencias de feeds por tema. **No las he verificado una a una**: comprueba cada URL en el navegador antes de usarla.

| Tema | Feeds a probar |
|---|---|
| Ciberseguridad | `https://krebsonsecurity.com/feed/` · `https://feeds.feedburner.com/TheHackersNews` · `https://www.theregister.com/security/headlines.atom` |
| Cloud y DevOps | `https://aws.amazon.com/blogs/aws/feed/` · `https://www.docker.com/blog/feed/` · `https://kubernetes.io/feed.xml` · `https://thenewstack.io/blog/feed/` |
| Inteligencia artificial | `https://huggingface.co/blog/feed.xml` · `https://www.theverge.com/rss/ai-artificial-intelligence/index.xml` |
| Curiosidades e historia | `https://hackaday.com/blog/feed/` · `https://feeds.arstechnica.com/arstechnica/index` |
| Desarrollo y open source | `https://github.blog/feed/` · `https://thenewstack.io/blog/feed/` |
| General en español | `https://www.xataka.com/feedburner.xml` |

**Requisito de un buen feed:** debe traer el **texto completo** de cada noticia, no solo un resumen. El flujo descarta las entradas con menos de 500 caracteres porque, sin texto suficiente, la IA tendría que inventar. Un feed que solo da resúmenes no sirve (por ejemplo, BleepingComputer se descartó por esto).

Para cambiar un feed: abre el nodo RSS, sustituye la URL, y si cambias el nombre del nodo no pasa nada, porque no se usa en el código.

## Crear tu propia plantilla

1. Pon `const PERFIL = 'personalizado';`.
2. Edita el bloque `'personalizado'` más abajo en el mismo nodo, campo a campo:

| Campo | Qué escribir | Ejemplo |
|---|---|---|
| `rol` | Quién eres, como si se lo contaras a un redactor. Va tras «el LinkedIn de…» | `una persona profesional de ciberseguridad que divulga para pymes` |
| `temas` | Lista de temas, separados por comas | `phishing, copias de seguridad, cumplimiento RGPD` |
| `prioridad` | Qué hace que una noticia gane | `brechas que afecten a pequeñas empresas y consejos de defensa` |
| `evitar` | Qué descartar siempre | `política, ofertas, rumores, contenido patrocinado` |
| `tono` | Cómo suena | `cercano, claro y sin tecnicismos` |
| `audiencia` | A quién le escribes | `profesionales de IT y estudiantes` |
| `encabezado` | Título de la parte final de acción | `✅ Qué puedes hacer hoy:` |
| `lineas` | Qué contienen las líneas bajo ese título | `pasos sencillos que cualquiera pueda seguir` |
| `hashtagsEjemplo` | Hashtags que quieres de referencia | `#Ciberseguridad #Pymes #RGPD` |
| `pilares` | Temas de reserva para cuando no haya noticia válida | tres o cuatro frases |

Los ajustes comunes (`AJUSTES`: idioma, longitud, nº de hashtags y antigüedad máxima de las noticias) están encima y valen para todas las plantillas.

### Ejemplo completo: una plantilla para pymes

```js
'personalizado': {
  rol: 'una persona asesora de ciberseguridad para pequeñas empresas',
  temas: 'phishing, ransomware, copias de seguridad, contraseñas, cumplimiento del RGPD',
  prioridad: 'incidentes y estafas que afecten a pequeñas empresas y medidas fáciles de aplicar',
  evitar: 'tecnicismos extremos, ofertas de productos, política, famosos y contenido patrocinado',
  tono: 'cercano, claro y sin tecnicismos',
  encabezado: '✅ Qué puedes hacer hoy:',
  lineas: 'pasos sencillos que cualquiera pueda seguir sin ser técnico',
  hashtagsEjemplo: '#Ciberseguridad #Pymes #RGPD #Phishing',
  pilares: ['cómo detectar un correo de phishing', 'por qué probar las copias de seguridad', 'un consejo para gestionar contraseñas en el equipo'],
},
```

## Cómo escribir buenos valores (consejos para los prompts)

- **`rol`: concreto.** «una persona profesional de TI» da posts genéricos; «una administradora de sistemas que trabaja con Windows Server» da posts con criterio.
- **`temas`: pocos y claros** (4 a 8). Una lista de 30 temas diluye la elección.
- **`prioridad`: describe el criterio, no el tema.** «Cambios con consecuencias prácticas» funciona mejor que repetir los temas.
- **`evitar`: sé explícito.** Lo que no excluyas, puede colarse (ofertas, contenido patrocinado, política).
- **`tono`: dos o tres adjetivos.** «Cercano, claro y sin tecnicismos» o «serio y sin alarmismo». Más palabras no mejoran el resultado.
- **No incluyas datos personales** en estos campos (nombre, empresa, teléfono, correo): el valor de `rol` se envía a Gemini en cada ejecución y puede acabar reflejado en el texto.
- **No toques las reglas de veracidad** del nodo `Preparar fuente`: son las que impiden que la IA invente cifras, versiones o consecuencias. Las plantillas cambian el estilo y el enfoque, nunca esas reglas.

## Cómo probar una plantilla

1. Cambia `PERFIL` y guarda.
2. Envía `/generar` tres o cuatro veces (usa **Generar otra**) y lee las propuestas.
3. Comprueba tres cosas: ¿las noticias encajan con el tema?, ¿el tono es el que querías?, ¿el cierre y los hashtags son coherentes?
4. Si algo no encaja, ajusta `prioridad`, `evitar` o `tono` (un cambio cada vez) y repite.
5. Antes de publicar de verdad, **comprueba siempre la noticia original**: la IA puede equivocarse, y el botón *Publicar* es tu aprobación final.

## Si quieres otra plantilla o más

Una plantilla es solo un bloque dentro de `PERFILES`. Para añadir una, copia cualquier bloque existente, cámbiale el nombre (la clave entre comillas), edita sus campos y úsala con `PERFIL`. Si crees que merece estar en el repositorio, puedes proponerla con un pull request.
