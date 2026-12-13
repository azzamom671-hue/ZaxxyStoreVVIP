# Render deployment guide and audit notes

## Deploy on Render
1. Push the `ashok-guild-bot` folder to a private GitHub repository (it contains account and service configuration data; do not publish it publicly).
2. In Render, choose **New + → Blueprint** and select the repository.
3. Render reads `render.yaml`, installs `requirements.txt`, and starts `python app.py`.
4. The Blueprint uses a **Starter** web service and a 1 GB persistent disk mounted at `/var/data`. This is required because the application stores users, account metadata, team files, notices, coupons, and history as local JSON files. Render's free web service does not provide a persistent disk.
5. After deployment, open `/api/ping` on the Render URL. A healthy response includes `pong: true`.
6. Render generates `ADMIN_PASSWORD`. Copy it from the service's Environment page and keep it private. The old hard-coded fallback is still present for local development; the Render Blueprint overrides it with a generated secret.

## Changes in this build
- Added the missing `POST /api/team/action` endpoint for the dashboard's pause, resume, toggle-pause, and restart squad actions.
- Added the missing `POST /api/clan/reset_baseline` endpoint.
- Added session and team-owner checks to squad actions and squad deletion.
- Added a configurable persistent data directory (`DATA_DIR`) and one-time migration of existing JSON/team files into that directory.
- Added a `COOKIE_SECURE` setting; Render sets secure session cookies for HTTPS.
- Kept templates and static assets in the application directory while storing mutable state on the persistent disk.

## Verification limits
- Python syntax compilation passes for all checked-in `.py` files.
- Full runtime/import and live game-service tests could not be completed in the offline build environment because the pinned third-party dependencies could not be installed here; Render performs dependency installation during deployment.
- The two previously missing dashboard API routes are now registered.
- A successful deployment does not guarantee the external Free Fire/Garena endpoints, login protocol, game version, or third-party services remain compatible. Those services are controlled externally and must be tested with accounts you are authorized to use.
- The app's core game automation is not certified by this build. Do not assume a green web health check means the external game workflows succeeded.

## Cost and data safety
The persistent disk requires a paid Render service plan. Review Render's current pricing before deploying. Do not commit live account passwords, tokens, or generated admin credentials to GitHub. Use a private repository and rotate any credentials that have already been exposed.
