---
title: Security and CVE remediation — ChangeDetection.io for TOS
---

# Security and CVE remediation (`0.71.1-2`)

The container image is unchanged from `0.71.1-1` (upstream 0.71.1, same OCI index
digest); this iteration only fixes packaging, metadata and documentation.

This page records the T1 (high/critical CVE) work for the TOS package. It is
written so a reviewer can reproduce every number.

## 1. Upstream version check (do this first)

The upstream project ships often. On **2026-12-02** the release list was:

| Tag | Published | Image? |
|---|---|---|
| **0.71.1** | **2026-11-30** | yes, Docker Hub, multi-arch |
| 0.70.4 | 2026-11-19 | yes |
| 0.70.3 | 2026-11-09 | yes |
| 0.70.2 (old package) | 2026-11-05 | yes |

The previous package used the mutable tag `0.70.2`. This package uses the newest
release and pins the **OCI index digest**:

```
dgtlmoon/changedetection.io:0.71.1@sha256:abac7e59b7dd891e25b4f9aba264335fc382c4bfd0fea57c33b0aca336784351
  linux/amd64  sha256:cfd943bbd0f0557e4e244b7aa5e9e788d9bc63262ab04e8b577281edfaf5481a
  linux/arm64  sha256:7350f7a1a3ad17b82fb41fbb502204a401ac49c6114bc0cfa2d215829c94eed2
```

Two independent Docker Hub mirrors (`docker.1ms.run`, `docker.1panel.live`)
returned the same index digest, and the pulled image's `RepoDigests` contains the
canonical `dgtlmoon/changedetection.io@sha256:abac7e59…4351`.

## 2. What the scanner sees

The review report is a Trivy-style scan of the **image**, so both OS packages and
language packages matter. The scan below was run against the delivered digest,
not against another tag.

### 2.1 Debian 12 packages (OSV `Debian:12`)

```
docker run --rm --entrypoint sh <image> -c "dpkg-query -W -f='\${Package} \${Version}\n'"
-> 157 packages -> https://api.osv.dev/v1/querybatch
```

| Image | Vulnerable package versions | High/critical |
|---|---|---|
| 0.70.2 (old) | libxml2 `2.9.14+dfsg-1.3~deb12u6`, openssl/libssl3 `3.0.22-1~deb12u2`, util-linux `2.38.1-5+deb12u3`, gzip `1.12-1`, libtasn1-6 `4.19.0-2+deb12u1`, libgcrypt20 `1.10.1-3+deb12u1` | **17** |
| **0.71.1 (new)** | **exactly the same Debian package versions** | **17** |

The 0.71.1 image was rebuilt on 2026-11-30 but still carries Debian bookworm
`deb12u6`; Debian has not published a fixed `libxml2`/`openssl`/`util-linux`
package for these 2026 CVEs yet. **The upgrade does not reduce the OSV count.**
The app-level changes in 0.71.1 are still picked up (SSRF/security fixes and the
current Flask/Werkzeug/lxml stack).

Full high/critical list (CVSS v3 base score):

| CVE | Score | Package | Reachable from the app? |
|---|---|---|---|
| CVE-2026-6653 | 9.8 | libxml2 2.9.14 | **No** — lxml uses its own static libxml2 2.14.6 (see §3) |
| CVE-2026-74860 | 8.5 | libxml2 | No (same reason) |
| CVE-2026-86144 / 86142 / 86140 / 86138 / 11979 / 86143 | 7.8 / 7.3 | libxml2 | No (same reason) |
| CVE-2026-53615 / 78410 / 53613 | 8.0 / 7.8 / 7.0 | util-linux | No — the app never runs `mount`, `login`, `su`, `runuser`, `script` or `wall` |
| CVE-2026-107493 | 7.7 | openssl | No — `AV:L`, needs local access |
| CVE-2026-84786 / 107496 | 7.5 | openssl | **Partly** — network DoS from a malicious watched site; availability only |
| CVE-2026-41992 | 7.5 | gzip binary | No — Python's `gzip`/`zlib` module does not execute `/usr/bin/gzip` |
| CVE-2025-13151 | 7.5 | libtasn1-6 / GnuTLS | No — Python's `ssl` uses OpenSSL, not GnuTLS |
| CVE-2018-6829 | 7.5 | libgcrypt20 | No — no GnuPG use |

### 2.2 Python packages (OSV `PyPI`)

```
docker run --rm --entrypoint sh <image> -c "python -m pip list --format=json"
-> 180 packages -> https://api.osv.dev/v1/querybatch
```

| Image | Findings | High/critical |
|---|---|---|
| 0.70.2 | 28 (filelock, pip, setuptools) | 0 |
| **0.71.1** | 15 (pip and build tooling) | 1 — `GHSA-wf93-45jw-7689` in **pip** |

`pip` is only invoked by the image entrypoint when `EXTRA_PACKAGES` is set. This
package does not set it, so pip is not on the runtime path. The application stack
itself (Flask 3.1.3, Werkzeug 3.1.9, lxml 6.1.3, requests 2.34.2, urllib3 2.8.0,
cryptography 50.0.2) has no high/critical advisory in this scan.

## 3. Reachability of the libxml2 findings (the important part)

`lxml` is the only XML/HTML parser the application uses. The manylinux wheel
**statically links its own libxml2**:

```
$ python -c "import lxml.etree as e; print(e.LIBXML_VERSION, e.LIBXML_COMPILED_VERSION)"
(2, 14, 6) (2, 14, 6)

$ ldd /usr/local/lxml/etree.cpython-311-x86_64-linux-gnu.so | grep -i xml
(no output — no dynamic libxml2 link)

$ command -v xmllint
(not installed)

$ for f in /usr/bin/* /usr/local/bin/*; do ldd "$f" 2>/dev/null | grep -q libxml2 && echo "$f"; done
(no output)
```

So the Debian `libxml2.so.2.9.14` package is present as a transitive apt
dependency, but **no process the application runs loads it**. The ten libxml2
CVEs therefore do not have a code path in this package. That is why they are not
counted as "fixed" (the package is still installed) but are not exploitable
through the app.

The remaining reachable high finding is the OpenSSL network DoS class in
`libssl3`: a watched site can make the TLS client work hard or fail. Impact is
limited to availability of that one fetch/worker; the container restarts cleanly.
There is no memory-corruption or privilege-escalation path demonstrated for those
CVEs in this configuration.

## 4. Compensating controls in this package

- **Non-root, least privilege.** uid 1000, `cap_drop: [ALL]`,
  `no-new-privileges:true`, no `privileged`, no `network_mode: host`, no
  `cap_add`, no Docker socket. A parser compromise does not become host root.
- **Single port, single volume.** Only 8037/5000 is published; the container can
  write only `/datastore` (and `/tmp`), both owned by uid 1000.
- **Digest pinning.** The reviewed image is the installed image; a moved tag
  cannot silently change the package.
- **SSRF guard.** Private/loopback/link-local/metadata addresses are refused by
  the upstream URL validator before a fetch, so the app cannot be pointed at the
  NAS's own services through a watch.
- **Quiet logs.** `LOGGER_LEVEL=WARNING`; notification tokens and page URLs are
  not written to the normal Docker log. The API key and notification URLs stay in
  `changedetection.json`, readable only by uid 1000 (and root).
- **No telemetry.** `DISABLE_VERSION_CHECK=true` removes the upstream daily
  version/statistics POST.

## 5. Follow-up plan

1. Re-check upstream tags and the image digest on **every** package build; 0.71.1
   is the current newest (2026-11-30).
2. Re-run the two OSV scans against the new digest. If Debian publishes
   `deb12u7`-style fixes, the next upstream rebuild will drop those rows.
3. Keep the digest pin and the least-privilege compose settings; do not add
   `cap_add` or host networking to work around a browser/launcher issue.
4. If a fixed upstream image is not available before the next review, attach this
   page as the remediation note rather than claiming the CVEs are fixed.

**Conclusion:** the package is on the newest upstream release and the delivered
image is digest-pinned. The 17 Debian high/critical rows remain in the base image
and cannot be removed without an upstream rebuild; the ten libxml2 rows are not
reachable because lxml uses its own libxml2 2.14.6, and the util-linux/gzip/
libgcrypt/libtasn1 rows are not on any code path. The reachable residual is a
network DoS in OpenSSL, bounded by the non-root, capability-free container. This
is a documented residual risk, **not** a claim that the CVEs are fixed.
