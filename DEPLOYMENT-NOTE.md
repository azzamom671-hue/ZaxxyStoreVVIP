# Deployment compatibility note

The project starts an `aiohttp` server (`python app.py`), runs asynchronous/background work, and persists mutable state in JSON files. Vercel's standard Python Functions deployment is serverless and does not provide the persistent-disk/always-running process model this application expects.

Recommended flow:
1. Push this folder to a **private** GitHub repository.
2. Deploy it to Render using the included `render.yaml`, or use Railway with the included Dockerfile/configuration.
3. Configure `ADMIN_PASSWORD` as a strong secret in the host dashboard.
4. Confirm `/api/ping`, then test login and features using authorized test accounts.

Security note: the supplied source contains hard-coded service credentials and a weak fallback admin password (`RG`). Do not publish or deploy it publicly until those are reviewed and rotated/removed. This rebrand does not constitute a full security or runtime audit.
