---
title: Third-party notices — ChangeDetection.io Monitor
---

# NOTICE — third-party components and attributions

This package (`changedetectiondocker`, TOS 7 Docker application) is an
independent packaging by Moechz of the upstream **ChangeDetection.io** project.
The App Center listing is named **ChangeDetection.io Monitor** so it can be told
apart from the other ChangeDetection.io listings; the app id stays
`changedetectiondocker`.

Rendered copy of this notice:
<https://moechz.github.io/changedetection/notices.html>

## 1. Upstream application — ChangeDetection.io

- Project: <https://github.com/dgtlmoon/changedetection.io>
- Copyright: the ChangeDetection.io authors and contributors
- Licence: **Apache-2.0** (`https://www.apache.org/licenses/LICENSE-2.0`)
- Relationship: the upstream application is used **unmodified**, inside the
  container image. No upstream source code is redistributed in this package.
  The upstream `LICENSE` and `NOTICE` files are part of the image.

## 2. Container image — `dgtlmoon/changedetection.io:0.71.1`

- Registry: Docker Hub, repository `dgtlmoon/changedetection.io`
- Tag: `0.71.1` (released 2026-11-30)
- Multi-arch OCI index digest:
  `sha256:abac7e59b7dd891e25b4f9aba264335fc382c4bfd0fea57c33b0aca336784351`
- Platform manifests in that index:
  - `linux/amd64` — `sha256:cfd943bbd0f0557e4e244b7aa5e9e788d9bc63262ab04e8b577281edfaf5481a`
  - `linux/arm64` — `sha256:7350f7a1a3ad17b82fb41fbb502204a401ac49c6114bc0cfa2d215829c94eed2`
  - `linux/arm/v7` — `sha256:1b63cd5916f4390661f82afdd504e70cac42f9787701a333e6462571388b2fb5`
  - `linux/arm/v8` — `sha256:2b43fff51b836bd5814a59483ab828094ea9e3fc71f3ca93264767960c97a847`
- Maintainer: dgtlmoon. The image is pulled from Docker Hub at install time and
  is not redistributed by this package.
- The compose file pins the **index digest**, so both `x86_64` and `aarch64`
  installations resolve to the same reviewed image.

## 3. Components inside the image

The image is built by its maintainer on top of Debian 12 (bookworm) with Python
3.11 and bundles the application's own dependencies (Flask, lxml, Apprise,
Playwright and others). The image does **not** include a Chromium/Chrome browser
binary, so this package only claims plain HTTP fetching; JavaScript rendering
needs an external browser service. Their licences are documented in the image's
package metadata and in the upstream repository; they are shipped inside the
image only and are not redistributed as separate files by this package.

## 4. This packaging

The files authored for this package — `docker-compose.yml`, `config.ini`,
`changedetectiondocker.lang`, `changedetectiondocker.svg` (icon), `entrypoint.sh`,
build scripts, `docs/` and the Markdown documentation — are released under the
**MIT licence** (see `LICENSE`), except where a file states otherwise.

The packaging is independent: it is not an upstream release and is not endorsed
by the ChangeDetection.io project.

## 5. Trademarks

“ChangeDetection.io”, “TerraMaster” and “TOS” are trademarks or registered
trademarks of their respective owners. Their use here is descriptive only. This
package is **not affiliated with, sponsored or endorsed by** the upstream project
or TerraMaster.

## 6. Icon

The application icon in `src/changedetectiondocker.svg` uses the ChangeDetection.io
mark and a blue tile so the application is recognisable in the App Center. The
mark remains the property of the upstream project and is used only to identify
that project; it is not presented as a trademark of this packaging.

## 7. Contact

Moechz — moechz@163.com — <https://github.com/Moechz/changedetection>
