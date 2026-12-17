# Docker Automation Infrastructure

[🇪🇸 Español](README.md) · 🇬🇧 English

An **n8n** agent that proposes LinkedIn posts about technology from real news, shows them to you on **Telegram** and **only publishes after you approve**. Everything runs in Docker with an ngrok tunnel and monitoring (Prometheus, Grafana, cAdvisor).

🔧 **[Full setup guide](docs/guia-de-instalacion.md)** (Spanish: how to get every API key and credential, step by step) · 📖 **[User manual](docs/manual-de-uso.md)** (Spanish) · [Architecture](docs/arquitectura.md) · [Troubleshooting](docs/errores-y-soluciones.md)

## What it does

1. Send `/generar` to the Telegram bot.
2. The workflow reads 4 RSS feeds (The Register Security, Ars Technica, AWS, GitHub Blog), drops already-published items and asks **Gemini** to pick a recent story.
3. Gemini writes the post from the full article text; an image comes from **Pollinations** (or **Pexels** as a fallback).
4. You get the proposal on Telegram with the source link and three buttons: **Publish · Generate another · Finish**.
5. You can **edit the text** by replying to the bot's message with your version.
6. On publish it posts to LinkedIn and logs the story in an n8n data table to avoid repeats.

If Gemini is overloaded (503), the workflow **rotates models** (2.5-flash → 3.5-flash → 3.5-flash-lite), retries after a pause and, if everything fails, alerts you on Telegram with the real error.

## Layout

| Path | Content |
|---|---|
| `infrastructure/` | `docker-compose.yml` (n8n + ngrok always; monitoring and Portainer as optional profiles), `.env.example`, `.bat` and `.sh` scripts, monitoring config |
| `workflows/agente-linkedin.json` | The n8n workflow, ready to import (placeholders instead of personal data) |
| `docs/` | Setup guide (APIs and credentials), user manual, architecture and troubleshooting (Spanish) |

## Quick start (in this order)

Getting the keys is covered step by step, with official links, in the [setup guide](docs/guia-de-instalacion.md) (Spanish). Services needed: ngrok (authtoken + free static domain), a Telegram bot from BotFather plus your chat ID, a Google Gemini API key (AI Studio), a LinkedIn developer app (products *Share on LinkedIn* and *Sign In with LinkedIn using OpenID Connect*; Client ID/Secret; redirect URL from n8n), and optionally Pollinations (images) and Pexels (fallback photos; new key issuance was paused when last checked).

Telegram and LinkedIn need n8n to be reachable through your ngrok address, so start the stack before creating credentials.

1. Copy `infrastructure/.env.example` to `infrastructure/.env` and fill it in (`openssl rand -hex 24` for the n8n encryption key).
2. From `infrastructure/`: `start.bat` (Windows) or `./start.sh` (Linux/macOS), then `check.bat` / `./check.sh`. Set `COMPOSE_PROFILES=monitoring` and/or `admin` in `.env` to add Grafana/Prometheus or Portainer.
3. Open n8n at `http://localhost:5678` and create the owner account.
4. Create the credentials: Telegram, Google Gemini (PaLM), LinkedIn OAuth2 (use the redirect URL n8n shows, on your ngrok domain) and, optionally, Header Auth for Pollinations.
5. Create a data table `Publicaciones LinkedIn` with text columns: `fecha`, `titulo`, `texto`, `fuente_imagen`, `image_url`, `source_title`, `source_url`.
6. In `workflows/agente-linkedin.json`, replace `TELEGRAM_CHAT_ID`, `LINKEDIN_PERSON_ID` and `PEXELS_API_KEY`, then import it, attach your credentials, point the two table nodes to your table and publish it.
7. Pick your topic: in the `Preparar candidatas` code node set `PERFIL` to a template (`devops-cloud`, `ciberseguridad`, `inteligencia-artificial`, `curiosidades-informatica`, `desarrollo-open-source`, `redes-sysadmin` or `personalizado`) and swap the RSS feed URLs to match. See `docs/plantillas-de-perfil.md` (Spanish).
8. Send `/generar` to your bot.

## License

[MIT](LICENSE)

## Security notes

Never commit `.env`, `volumes/` or `backups/`. If you move n8n's data to another machine, keep the same `N8N_ENCRYPTION_KEY` or the stored credentials become unreadable. n8n is bound to `127.0.0.1`; external access goes through the ngrok tunnel only.

## Known limitations

One pending proposal at a time; a failed LinkedIn publish loses the proposal; `/generar` does not check the sender; Pollinations may render garbled text on screens; free Gemini has rate limits.
