# Deployment (test-first workflow)

The scripts in `scripts/` automate a **test-first** deployment: a change is
pushed to the live server with `rsync`/`scp` and smoke-tested **before** it is
committed. Only a change that passed the live smoke test gets committed — and
the commit is made from the live server, so git history only ever contains code
that was actually proven to work.

```
local edits
   │  scripts/deploy.sh        (build → rsync source → scp jar → restart → smoke test)
   ▼
live server (uncommitted, running)
   │  scripts/commit-remote.sh (git add + commit + push, from the server)
   ▼
GitHub + local (fast-forwarded to match)
```

## Prerequisites

- An ssh host alias in `~/.ssh/config` (this project uses `contabo2`).
- `rsync` and `scp` available locally.
- `gh` authenticated on the server (`gh auth login`) so the server can push.
- The systemd unit installed on the server (see [Systemd unit](#systemd-unit-reference)).

## Usage

```bash
# 1. Push the current change to live and smoke-test it (does NOT commit)
scripts/deploy.sh

# 2. If the smoke test passed, commit it from the live server and sync local
scripts/commit-remote.sh "your commit message"
```

`deploy.sh` is safe to re-run while iterating: it just re-syncs and re-tests,
without touching git history.

## Customization

Both scripts read their settings from environment variables, so you can
customize them per-run without editing the scripts themselves.

### `scripts/deploy.sh`

| Variable       | Default                             | Description                                      |
|----------------|-------------------------------------|--------------------------------------------------|
| `REMOTE`       | `contabo2`                          | ssh host alias                                   |
| `REMOTE_DIR`   | `/var/www/spring-products`          | app directory on the server                      |
| `SERVICE`      | `app_spring_products`               | systemd unit name                                |
| `CONTEXT_PATH` | `/spring`                           | servlet context path                             |
| `PUBLIC_URL`   | `https://arkenidar.com`             | public base URL (set to empty to skip public check) |
| `JAR_NAME`     | `spring-products-0.0.1-SNAPSHOT.jar` | name of the built jar                          |
| `WAIT_SECONDS` | `10`                                | startup grace period                             |
| `SKIP_BUILD`   | `0`                                 | set to `1` to reuse the last built jar           |

Example:

```bash
REMOTE=staging CONTEXT_PATH=/ scripts/deploy.sh
```

### `scripts/smoke-test.sh`

Standalone smoke test (also called by `deploy.sh`). Read-only checks.

| Variable       | Default                 | Description                     |
|----------------|-------------------------|---------------------------------|
| `REMOTE`       | `contabo2`              | ssh host alias                  |
| `CONTEXT_PATH` | `/spring`               | servlet context path            |
| `PUBLIC_URL`   | `https://arkenidar.com` | public base URL (empty to skip) |

```bash
# run it on its own at any time
scripts/smoke-test.sh
```

### `scripts/commit-remote.sh`

| Variable     | Default                    | Description                   |
|--------------|----------------------------|-------------------------------|
| `REMOTE`     | `contabo2`                 | ssh host alias                |
| `REMOTE_DIR` | `/var/www/spring-products` | app directory on the server   |
| `BRANCH`     | `main`                     | branch to push                |

> `commit-remote.sh` ends with `git reset --hard origin/<branch>`, which
> discards local uncommitted changes. Make sure anything you want to keep is
> either committed or was part of the change you just deployed.

## Notes

- The server's git config has `core.fileMode=false`, so a commit made on the
  server won't record the executable bit. If you add an executable file (e.g. a
  new script), `chmod +x` it and commit it from your local checkout to preserve
  the mode.

## Extending the smoke test

The smoke test lives in `scripts/smoke-test.sh` and only checks
`GET {CONTEXT_PATH}/list` (non-mutating). To add checks (e.g. a
`POST /api/products` round-trip), append them there. Keep them read-only, or
clean up any rows you create.

## Rolling back

Because nothing is committed until the smoke test passes, a failed deploy is
just an uncommitted working tree on the server. To abandon it:

```bash
ssh contabo2 "cd /var/www/spring-products && git checkout -- ."
```

## Systemd unit (reference)

The service is defined in `/etc/systemd/system/app_spring_products.service` on
the server and runs the jar as `www-data` with context path `/spring`:

```ini
[Unit]
Description=github.com/arkenidar/spring-products
After=network.target

[Service]
User=www-data
WorkingDirectory=/var/www/spring-products
EnvironmentFile=/var/www/secrets/spring_products.env
Environment=CONTEXT_PATH=/spring
ExecStart=/usr/bin/java -jar /var/www/spring-products/target/spring-products-0.0.1-SNAPSHOT.jar
Restart=always
SyslogIdentifier=app_spring_products

[Install]
WantedBy=multi-user.target
```
