# AIDIS local lab

This exercise runs the public website with a separate PostgreSQL 18 database. The database
has no published port. Staff login and external email are disabled. Use fictional data.
The original development database in `docker-compose.yml` stays separate.

## Run on Windows

Use PowerShell, Node 24 and Docker Desktop with Linux containers and Compose v2.
From the repository root, run these commands once per fresh lab database. Keep this shell
open so the randomly generated values stay available.

```powershell
$env:LAB_PASSWORD = node -p "require('node:crypto').randomBytes(24).toString('hex')"
$env:LAB_SESSION_SECRET = node -p "require('node:crypto').randomBytes(32).toString('hex')"
docker compose -p aidis-lab -f compose.lab.yml up -d --build
docker compose -p aidis-lab -f compose.lab.yml ps -a
```

The first build needs internet access for dependencies and fonts. The migration job
should exit with code 0 and the web service should become healthy. Open
[the homepage](http://localhost:3000) and [database health](http://localhost:3000/api/health).
If port 3000 is busy, stop the other local server before starting the lab.

## Demonstrate recovery

```powershell
docker compose -p aidis-lab -f compose.lab.yml stop db
curl.exe -i http://localhost:3000/api/health
curl.exe -I http://localhost:3000/
docker compose -p aidis-lab -f compose.lab.yml start db
docker compose -p aidis-lab -f compose.lab.yml logs --tail 30 web
```

During the outage expect a 503 from health and 200 from the homepage. Once PostgreSQL
accepts connections, refresh health to see 200 again. This checks dependency recovery.
A hosting platform error page can have a different cause.

Use `docker compose -p aidis-lab -f compose.lab.yml stop` and `start` to pause and resume
in the same shell. For a complete reset, the following command **deletes the lab database**.
Use it only after saving anything you want to keep, before generating a new password.

```powershell
docker compose -p aidis-lab -f compose.lab.yml down -v
```

## Local architecture

```mermaid
flowchart TD
  Browser[Local browser] --> Web[Next.js standalone server]
  Web --> DB[(PostgreSQL 18)]
  Migration[One-time migration] --> DB
  Migration -->|Successful exit| Web
```

## Automated checks

```mermaid
flowchart TD
  Source[Git checkout] --> CI[GitHub Actions]
  Source --> Jenkins[Jenkins lab agent]
  CI --> Checks[Lint, types, unit tests, integration tests and browser tests]
  CI --> Smoke[Disposable Compose project]
  Jenkins --> Validate[Lint, types, unit tests and build]
  Validate --> Smoke
  Smoke --> Health[Check database health and public pages]
  Health --> Cleanup[Remove test containers and volume]
```

Use a trusted Linux Jenkins agent labeled `aidis-lab` with Node 24, npm, Git supporting
the repository object format, Docker Compose v2, OpenSSL and curl. The job expects
Pipeline from SCM. Never run unreviewed code on a privileged Docker agent.
Run `sh scripts/check-lab.sh` for the same local smoke test. Keep port 3100 free.
The script generates new disposable credentials and removes only its own lab project.

These checks end locally. Registry publishing, hosted releases, release rollback and
live monitoring are separate coursework milestones. Record actual runs before claiming them.
