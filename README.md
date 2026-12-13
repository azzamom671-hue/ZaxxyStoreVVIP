# Ashok Guild Bot

Support / contact: **@ogios1** (https://t.me/ogios1)

Login: owner account `OGBHAGWAN` or `ashok` — same account, same password.

Rebranded from the supplied project. In-game guest account names now use the `ASHOK` prefix (e.g. `ASHOK1234567⁰`) instead of the old vendor prefix; password generation and protocol code are unchanged.

Note: guest names created before this build keep their old prefix — the new prefix applies to newly generated accounts. Existing accounts in `data/` are not renamed.

## Hosting

This is an `aiohttp` Python web server with background tasks and local JSON/file storage. GitHub can store and deploy the source, but Vercel is not a suitable drop-in host for this complete application. Use a persistent Python service such as Render (with a persistent disk) or Railway. The included `render.yaml` is configured for Render.

## Before public deployment

- Keep the GitHub repository private.
- Set a strong, unique `ADMIN_PASSWORD` in the hosting provider's environment settings.
- Review and rotate any credentials/secrets embedded in `app.py` before exposing the service.
- The application stores mutable data locally; use persistent storage and backups.
- Deployment success does not guarantee that external game services or protocol integrations still work.

## Run locally

```bash
pip install -r requirements.txt
python app.py
```

The server reads `PORT` from the environment (default `8080`).
