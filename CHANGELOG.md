# Changelog

## 0.71.1-2 — 2026-12-14

Remediation for the on-hold review of `0.71.1-1` (x86_64, platform status 8).
Every row of the review table is answered below, including the blocking items
that were outside the `C01..C28` code list. The container image is unchanged
(upstream 0.71.1, same digest).

### Changed
- **P3 — duplicate display name.** The listing is now **ChangeDetection.io
  Monitor** instead of “ChangeDetection.io”. Three listings used the bare name
  (`changedetection-io`, `changedetection`, `changedetectiondocker`); the app id
  stays `changedetectiondocker`, and `config.ini.name`, `tosapp.json.title`, all
  23 language `name` fields and every document were updated.
- **C3 / C4 / C5 — privacy policy.** Added the complete policy sections that the
  review asks for: retention period, user rights, security measures, third-party
  sharing and the deletion channel. It is now published as an anonymously
  reachable rendered page, <https://moechz.github.io/changedetection/privacy.html>
  (source `docs/privacy.md`, generated from `PRIVACY.md` by
  `scripts/sync-docs.py`), and the help page links `privacy.html`. `config.ini.help`
  and `tosapp.json.help` remain identical (`verify.py` fails the build otherwise).
- **C6 — data collection is now declared exactly.** New §3 “Active fetching —
  what the monitored website sees” states that each check is an HTTP request from
  the NAS to the URL the user configured, so the target site (and its CDN/WAF)
  sees the NAS public IP, the URL, the User-Agent and Accept headers, and any
  custom headers, cookies, credentials or POST body configured on the watch. §4
  lists every outbound destination, including the **opt-in** `changedetection.io`
  share service (off by default, uploads the watch JSON + app_guid) and the
  optional LLM provider. The upstream version/statistics call is disabled with
  `DISABLE_VERSION_CHECK=true`.
- **C7 — user rights channel.** New §6 gives one row per right (access, correct,
  delete one watch, delete everything, restrict outbound traffic) with the exact
  local steps, the deletion command and the e-mail channel
  (**moechz@163.com**, 30-day response).
- **C2 — intellectual property.** Corrected `NOTICE.md`: upstream is Apache-2.0,
  the packaging is MIT, the image is named with its digest, the icon and
  trademarks are attributed, and the image ships the Playwright Python driver but
  **no Chromium binary**. Rendered copy: `docs/notices.md`.
- **C10 — repository and directory compliance.** The repository is public, the
  README has the required sections (layout, privacy, notices, build, data and
  uninstall), and `docs/` now contains the rendered help, privacy and notices
  pages plus the CVE notes.
- **C1 — content legality.** The description only claims what the package really
  delivers (plain HTTP fetching, diff history, notifications), and the help page
  states that only pages the user is allowed to access should be monitored.
- **Description accuracy.** “Bundled browser/Chromium” claims were removed; the
  package documents that JavaScript rendering needs an external browser service
  (`PLAYWRIGHT_DRIVER_URL`) and is not included.

### Verified — the finding does not reproduce in the submitted 0.71.1-1 package
- **C01 / C02:** `config.ini` exists and is valid JSON (official `-c` C01/C02 PASS).
- **C18:** exactly one category (`Utilities`), no duplicate.
- **C23:** `open_path` is `true`.
- **C25:** `relation` is `["docker", "DockerEngine"]` in `src/config.ini` and in
  the packaged `config.ini`; official `-c` C25 PASS. `depend` also lists
  `DockerEngine`.
- **C26:** `compose_project` is `changedetectiondocker` (valid compose name).
- **C28:** `system_id` is empty and `compose_project` contains only safe chars.
- **D10 / D11 / D12–D15:** the compose file is non-empty, ends with the top-level
  `x-app-meta` block, `web.port: 8037` (numeric) and `protocol: http`.
- **D16:** the only bind mount is the absolute
  `/Volume1/DockerAppData/changedetectiondocker/datastore`; there is no `./`.
- **D17:** the mapping is the two-part `"8037:5000"` that `config.ini.path`
  (`http://${ip}:8037`) and `x-app-meta.web.port` both name. The review quotes
  `127.0.0.1:19171:5000`, which does not exist anywhere in this package and looks
  like a rewritten mapping from another listing.
- **F1 / F2 / F3:** installation, start and clean stop are covered by
  `stage.py` + `smoke.py`; `docker stop` exits 0 after the SIGTERM wrapper.
- **S1 / S2 / S3:** uid 1000, no `privileged`, no host network, no Docker socket,
  `cap_drop: [ALL]`, `no-new-privileges`.
- **L01 / L03:** 23 language sections, non-empty `name`/`auth`/`descript`, LF
  line endings only.
- **V6:** the archive contains exactly four text files; there is no bundled
  executable.
- **V7:** the platform `hash` equals the local `sha256sum` of the submitted asset.
- **V8:** every section has a non-empty `name` and `descript`.
- **S4 (residual):** the web UI has no login until the administrator sets the
  built-in password; the package and help page say so and require a TLS reverse
  proxy before exposure. There is no supported environment variable to force a
  first-run password.
- **V4 / V5 / V12:** no evidence of malicious code, a duplicate app id or illegal
  content; the app id is unique on the platform and the package has no executable.

### Gates (this build)
- `scripts/build-dual.sh 0.71.1-2`: both packages built, official `-c` **check
  passed** on `changedetectiondocker_x86_64.tar.gz` and
  `changedetectiondocker_aarch64.tar.gz`.
- `scripts/verify.py`: OK (4 files, 23 languages, host port 8037, 1 volume,
  wrapper mode); `scripts/sync-docs.py`: privacy/notices pages current, no
  `blob/tree/raw` links.
- `stage.py`: **passed 3, failed 0** (container running/healthy, HTTP 200,
  user=1000:1000).
- `smoke.py`: **OK** (home page 200, API key read, create/list/delete watch, no
  restarts, no fatal log lines).
- Clean stop: `docker stop` → container `exited` with **exit code 0** in 1.3 s.
- SHA-256: x86_64 `28e660c06bcb552ee8958b4eaca3c47c32419e0f90766f257aaf142324ac81be`,
  aarch64 `9fd992ee5d18878855781b567dd5c08e2048f21ae6cd7453069abb437bfc3f5c`.

## 0.71.1-1 — 2026-12-02

### Changed
- **T1 / CVE:** upgraded the container image to `dgtlmoon/changedetection.io:0.71.1`
  (released 2026-11-30) and pinned it to the OCI index digest
  `sha256:abac7e59…4351`. Rescan evidence and residual risk are in `docs/security.md`.
- **P2 / help:** `help` now points at the rendered help page
  <https://moechz.github.io/changedetection/> instead of a GitHub source/issues page.
  `build.sh` injects the URL from `tosapp.json` into `config.ini` and `verify.py`
  fails the build if the two disagree.
- **F3 / stop:** added `src/entrypoint.sh` and `init: true`. Upstream persists state
  on SIGTERM but its Python process can stay alive; the wrapper forwards SIGTERM,
  waits 15 s and terminates the child, so App Center stop/uninstall no longer hang.
- **F10 / logs:** `LOGGER_LEVEL=WARNING` keeps page URLs and notification tokens out
  of the normal Docker log.
- **F11 / F4 / uninstall:** README and the help page document the data folder and the
  exact deletion command; an App Center uninstall keeps the data by design.
- **F8 / F9:** data stays in the `/datastore` volume and `restart: unless-stopped`
  recovers the app after a NAS restart; both are documented.
- **C2:** corrected the notices — upstream is Apache-2.0, the packaging is MIT (not
  GPL-3.0), and the image is attributed with its digest. Split third-party notices
  out of `LICENSE`.
- **C3 / C4 / C5 / C6 / C7 / C8:** rewrote `PRIVACY.md` for a page-monitoring tool:
  the pages you watch see the NAS IP/User-Agent, browser rendering fetches their
  subresources, notification and optional LLM endpoints are listed, retention and
  deletion channels are explicit, and the upstream daily version/statistics call is
  disabled (`DISABLE_VERSION_CHECK=true`) and documented.
- **C10:** completed the README (repository layout, privacy, notices, build, data and
  uninstall), added `docs/index.md` and `docs/security.md`, and kept the repository
  public.
- **S1 / least privilege:** `cap_drop: [ALL]`, `no-new-privileges`, non-root uid 1000.
- **smoke:** added `test/smoke.sh` (home page, API key, create/list/delete a watch),
  run by `smoke.py`.

### Fixed
- **App Center online test: installation failed / cannot be opened / stop failed.**
  The old package left the image on a mutable tag and the container on the default
  10 s stop timeout; a `docker stop` of the 0.70.2 image exits 137 after the grace
  period. The new package pins the digest and stops cleanly in about 15 s.

All notable user-visible changes to the ChangeDetection.io TOS application package.

## 0.70.2-1 — 2026-11-09

### Added
- First release. ChangeDetection.io (`dgtlmoon/changedetection.io:0.70.2`, Docker Hub official image, unmodified)
  packaged as a TOS 7 Docker application, published on port 8037 and running
  as a non-root user (1000:1000).
- Persistent data is kept under `/Volume1/DockerAppData/changedetectiondocker/`.
