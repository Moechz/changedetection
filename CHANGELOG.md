# Changelog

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
