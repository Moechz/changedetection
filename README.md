# changedetection-for-tos

> TerraMaster TOS 7 App Center — **Docker application** package for
> [ChangeDetection.io](https://github.com/dgtlmoon/changedetection.io), listed as
> **ChangeDetection.io Monitor** (app id `changedetectiondocker`).

Current package: **`0.71.1-2`** — upstream ChangeDetection.io **0.71.1**
(multi-arch image `linux/amd64` + `linux/arm64`, index digest pinned), works on
both `x86_64` and `aarch64` NAS models.

The `help` field points at the rendered help page
<https://moechz.github.io/changedetection/> (source: [`docs/index.md`](docs/index.md)).
The T1/CVE remediation evidence is in [`docs/security.md`](docs/security.md).

## What this is

A four-file TOS Docker application archive (`changedetectiondocker.tar.gz`) that
installs ChangeDetection.io Monitor on TOS 7 through the App Center:

- `config.ini` — TOS application metadata (`application_type: docker`, id `changedetectiondocker`)
- `changedetectiondocker.lang` — 23-language superset (TOS requires 14)
- `changedetectiondocker.svg` — application icon
- `docker-compose.yml` — one service, image `dgtlmoon/changedetection.io:0.71.1@sha256:…`

The repository also holds the build scripts, the review-standards self-check, the
on-device test script and the package documentation.

## How it works

| | |
|---|---|
| Container image | `dgtlmoon/changedetection.io:0.71.1` (Docker Hub, multi-arch index, digest pinned) |
| Open | `http://<NAS-IP>:8037/` (host port 8037 → container port 5000) |
| Runs as | non-root, `user: "1000:1000"`, `cap_drop: [ALL]`, `no-new-privileges` |
| Persistent data | `/datastore` → `/Volume1/DockerAppData/changedetectiondocker/datastore` |
| Logs | `docker logs changedetectiondocker` (level `WARNING`) |
| Health check | `GET /` on container port 5000 |
| Shutdown | `init: true` + a small entrypoint wrapper; `docker stop` completes in about 15 s |

### First start

1. Open `http://<NAS-IP>:8037/`. The first start takes about 30 seconds.
2. Upstream creates two example watches (`news.ycombinator.com` and
   `changedetection.io/CHANGELOG.txt`). They are safe to delete.
3. Add the URL you want to monitor. Everything is stored under
   `/Volume1/DockerAppData/changedetectiondocker/`.
4. The web UI has **no login by default** (it is a LAN tool). Set a password in
   *Settings → Password* and terminate TLS in a reverse proxy before exposing it.

### Design highlights

- **Non-root, least privilege.** uid 1000, no `privileged`, no `cap_add`, no host
  network, no Docker socket, all capabilities dropped, `no-new-privileges`.
- **Digest-pinned image.** The compose file pins the OCI index digest, so the
  reviewed image is exactly the installed image on both architectures.
- **Clean stop.** Upstream's SIGTERM handler persists state but the process can
  stay alive; the wrapper waits 15 s and then terminates it, so App Center stop
  and uninstall do not hang. `init: true` reaps the app's worker children.
- **No version-check telemetry.** `DISABLE_VERSION_CHECK=true` stops the upstream
  daily POST to `changedetection.io/check-ver.php`.
- **Quiet logs.** `LOGGER_LEVEL=WARNING` keeps page URLs and notification tokens
  out of the normal Docker log.
- **Outbound requests are documented.** The app fetches the pages you configure;
  [`PRIVACY.md`](PRIVACY.md) lists every endpoint and the data it receives.
- **Deterministic build.** GNU tar with uid/gid 0 and zeroed timestamps, gzip
  without a timestamp, plus the review-standards self-check.

## Repository layout

| Path | Purpose |
|---|---|
| `src/` | The four files copied into the archive, plus `entrypoint.sh` embedded into the compose file |
| `scripts/build.sh` | Build one architecture: stage, substitute, verify, tar + sha256 |
| `scripts/build-dual.sh` | Build `x86_64` and `aarch64` packages and run the official `-c` check on both |
| `tools/verify.py` | Review-standards self-check (layout, metadata, languages, icon, compose, digest, help URL) |
| `test/smoke.sh` | Functional probe: home page, API key, create/list/delete a watch |
| `test/install-and-verify.sh` | On-device end-to-end install/stop/uninstall check (needs root) |
| `docs/` | Rendered help page (`index.md`), the generated public privacy policy (`privacy.md`) and notices (`notices.md`), and CVE/remediation notes (`security.md`) |
| `CHANGELOG.md` | Package versions and the review codes each one addresses |
| `PRIVACY.md` / `NOTICE.md` / `LICENSE` | Privacy policy, third-party notices, MIT licence of the packaging |
| `scripts/sync-docs.py` | Regenerates `docs/privacy.md` and `docs/notices.md`; fails if the help page links a `blob/tree/raw` page |

## Privacy

The short version: the app runs on your NAS, the developer receives nothing, but
the app **fetches the pages you configure**, so those sites see your NAS IP
address and the headers/cookies you set. Notifications go only to the
destinations you enter. There is no analytics or account.

**Full policy:** [PRIVACY.md](PRIVACY.md) — rendered, anonymously reachable copy:
<https://moechz.github.io/changedetection/privacy.html> (source `docs/privacy.md`).

| Topic | Detail |
|---|---|
| Data processed | Watches, page snapshots, diff history, screenshots, settings, notification URLs, API token, logs |
| Where it is stored | `/Volume1/DockerAppData/changedetectiondocker/datastore/` on your NAS; container `/tmp` is ephemeral |
| Outbound requests | Your watched pages (the target sees the NAS IP, User-Agent and configured headers/cookies), your notification/LLM endpoints if configured, the optional changedetection.io share service, Docker Hub at install — see PRIVACY §3 and §4 |
| Retention | Until you delete a watch or the data folder; no automatic expiry |
| Your rights | Export by copying the folder; correct in the UI; delete a watch in the UI; delete everything with `rm -rf /Volume1/DockerAppData/changedetectiondocker` after uninstalling |
| Deletion / assistance | Local deletion is the real deletion; e-mail **moechz@163.com** for questions within 30 days |
| Security | uid 1000, all caps dropped, no-new-privileges, one port, no Docker socket, digest-pinned image, quiet logs |
| Children | Not directed at children |

## Notices and licences

| Component | Licence | Notes |
|---|---|---|
| ChangeDetection.io | **Apache-2.0** | upstream application, used unmodified inside the image |
| Container image `dgtlmoon/changedetection.io:0.71.1` | see the image metadata | pulled from Docker Hub, digest-pinned |
| This packaging (compose, metadata, translations, icon arrangement, scripts, docs) | **MIT** (see `LICENSE`) | independent community packaging |
| Icon mark | upstream project mark | used only to identify ChangeDetection.io |

“ChangeDetection.io”, “TerraMaster” and “TOS” are trademarks of their respective
owners. This package is not affiliated with, sponsored or endorsed by the
upstream project or TerraMaster. Full details: [NOTICE.md](NOTICE.md) (rendered: <https://moechz.github.io/changedetection/notices.html>).

## Build

```bash
bash scripts/build-dual.sh 0.71.1-2        # both architectures + official -c check
bash scripts/build.sh 0.71.1-2 x86_64       # one architecture
```

`build.sh` copies the four files, substitutes the version/platform placeholders,
syncs `help` from `tosapp.json` into `config.ini`, removes CRLF/BOM, then runs
`tools/verify.py`. It also regenerates the rendered privacy/notices pages with
`scripts/sync-docs.py`. The self-check fails the build on: wrong archive layout, a
missing/incorrect language, an icon outside the TOS spec, a non-Docker-Hub image,
an unpinned image (no `@sha256:`), a `help` URL that is not a public rendered
documentation page, ASCII `;` inside a `.lang` value, a port outside 8000–19999,
root/privileged settings, or a missing health check.

## Local verification

```bash
./TOSAppSelfTestingTool -c out/changedetectiondocker.tar.gz   # official spec check
python3 ../stage.py . --timeout 300                            # isolated runtime
python3 ../smoke.py . --timeout 300                            # functional smoke
```

`test/smoke.sh` is also run by `smoke.py`; it opens the home page, reads the API
key from the settings page, creates a watch through `/api/v1/watch`, lists it and
deletes it. A non-zero exit means the core flow is broken.

## Store submission checklist

1. Public GitHub repo (code + README + `docs/`).
2. Release tag `v0.71.1-2`, assets `changedetectiondocker_x86_64.tar.gz`,
   `changedetectiondocker_aarch64.tar.gz` and their `.sha256` files.
3. Developer platform: withdraw the on-hold `0.71.1-1` (x86_64 status 8, aarch64
   status 0), submit `0.71.1-2` for `x86_64` and `aarch64`, with the remark
   “Rectified per review comments”.
4. Verify the platform `hash` equals the local `sha256sum` for both packages.

## Limitations

- JavaScript/browser rendering is **not bundled** (the image has no Chromium);
  connect your own Playwright/browserless service if you need it. Plain HTTP
  watches are the supported default.
- The web UI is plain HTTP and has no login until you set a password in Settings;
  use a password and a TLS reverse proxy before exposing it.
- Notification channels (SMTP, webhook, ntfy, …) are configured per watch and are
  not pre-set by this package.
- The upstream image is Debian 12-based; base-image packages can carry CVEs that
  only the upstream maintainer can update. The package tracks the newest upstream
  release and documents the residual risk in `docs/security.md`.

---

Packaged for TOS 7 by Moechz. Upstream image used unmodified from Docker Hub.

## Support

- Help page: <https://moechz.github.io/changedetection/>
- Issues and questions: <https://github.com/Moechz/changedetection/issues>
- E-mail: moechz@163.com
- Privacy: <https://moechz.github.io/changedetection/privacy.html> · Notices: <https://moechz.github.io/changedetection/notices.html>
