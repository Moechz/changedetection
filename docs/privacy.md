---
title: Privacy policy — ChangeDetection.io Monitor
---

# Privacy Policy — ChangeDetection.io Monitor for TerraMaster TOS (`changedetectiondocker`)

**Package version:** 0.71.1-2 (upstream ChangeDetection.io 0.71.1)
**Last updated:** 14 December 2026
**Data controller / contact:** Moechz — moechz@163.com
**Public rendered copy:** <https://moechz.github.io/changedetection/privacy.html>

This policy covers the TOS application `changedetectiondocker` (the “app”) and the
packaging around it. It is part of the App Center submission. The App Center
**Help** button opens the rendered help site
<https://moechz.github.io/changedetection/>, which links to this policy. The app is
self-hosted: it runs on **your** NAS and the developer neither receives nor has
access to your watches, page snapshots, notification secrets or logs.

**Required disclosures at a glance:** retention period (§5), user rights (§6),
security measures (§7), third-party sharing (§4) and the deletion channel (§6).

## 1. Summary

- The app is self-hosted. The developer does not operate a server for this package,
  receives no telemetry from it, and holds no copy of your data.
- The app's core function is to **actively fetch web pages that you configure**.
  Each check is an HTTP request from your NAS to the website you chose, so that
  website sees your NAS's public IP address, the request headers the app sends
  (including a User-Agent), and any custom headers, cookies, HTTP authentication or
  POST body you configured for that watch. This is described in detail in §3.
- Notifications are optional and are sent only to the destinations you enter.
- The package sets `DISABLE_VERSION_CHECK=true`, so the upstream daily
  version/statistics call to `changedetection.io/check-ver.php` does **not** run.
- There is no analytics SDK, no advertising, no account and no developer-operated
  collection endpoint.

## 2. What data is collected and where it is stored

The app collects only what is needed to watch the pages you add. Everything is
stored under the application data folder on your NAS:

| Path | Content | Notes |
|---|---|---|
| `/Volume1/DockerAppData/changedetectiondocker/datastore/changedetection.json` | Application settings, the API access token, notification URLs (which may contain SMTP passwords, webhook tokens or ntfy topics), tags, the installation's random `app_guid` | Plain JSON, readable by uid 1000 and by anyone who can read the folder. Protect the folder. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/watch.json` | The URL, title, check interval, filters, browser steps, request method/body, headers (which may include cookies or an `Authorization` header), tags and per-watch notification settings | One folder per watch. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/last-fetched.*` | The last downloaded page (HTML, JSON, PDF or screenshot) | This is a copy of content from the monitored site. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/history.txt`, snapshots, screenshots, `*.pdf` | The change history and every stored version | Grows with the number of changes you keep. |
| Docker logs (`docker logs changedetectiondocker`) | Startup messages, check results, errors, URLs of checked pages | Kept by the Docker logging driver on the NAS. The package sets `LOGGER_LEVEL=WARNING` to reduce URL logging. |
| `/tmp` inside the container | Temporary downloads, runtime files, the application's `HOME` | Not persistent; discarded when the container is recreated. `HOME` is pointed at `/tmp` so the read-only application code is not modified. |

The app does not write outside `/datastore` and the container's `/tmp`.

**What the developer does not collect:** no account data, no e-mail address, no
telemetry, no crash reports, no usage statistics, no watch URLs and no page
content are sent to the developer. There is no developer-operated database that
could be breached.

## 3. Active fetching — what the monitored website sees

This is the behaviour the App Center reviewer asked to see declared explicitly.
When you add a URL and let the app check it, the app sends a request **from your
NAS** to that URL. The target website, its CDN, WAF, reverse proxy and any
third-party analytics or advertising code embedded in the page can see:

| Data | When | Why |
|---|---|---|
| Your NAS's public IP address (and, for IPv6, the NAS's public IPv6 prefix) | Every check and every recheck | It is the source address of an ordinary HTTP request. The developer cannot hide or proxy it. |
| The requested URL path and query string | Every check | The app must request the page you configured. |
| A `User-Agent` and standard `Accept` / `Accept-Language` / `Accept-Encoding` headers | Every check | Sent by the HTTP client. You can override the User-Agent per watch. |
| Custom headers, cookies, HTTP Basic/Digest credentials, proxies and a POST body | Only if you configure them for that watch | They are stored in `watch.json` and sent with each request. |
| The page's subresources (scripts, images, fonts, frames) | Only if you connect an external browser/Playwright service and use a browser-rendered watch | The browser requests those resources from their own origins, which see the same NAS address. **This package does not bundle a browser**; browser rendering is off unless you point `PLAYWRIGHT_DRIVER_URL` at your own browser service. |
| The `app_guid`, version and watch count | Never in this package | The upstream version/statistics call is disabled with `DISABLE_VERSION_CHECK=true`. |

Because the app fetches pages you choose, you are responsible for only watching
pages you are allowed to access and for complying with the target site's terms of
service and applicable law. The package does not bypass authentication, paywalls
or access controls, and it does not include illegal, violent, pornographic or
gambling content.

## 4. Outbound requests and third-party sharing

The developer does **not** sell, rent, trade or share your data with third
parties. The only recipients of data are the destinations **you** configure or
trigger, listed here in full. “You” means the NAS administrator.

| Destination | When | Data sent | Why | How to stop it |
|---|---|---|---|---|
| **The websites you add as watches** (any host, including third-party CDNs used by those pages) | On every check (default every 3 hours) and when you press Recheck | The request data in §3: NAS IP address, User-Agent, `Accept` headers, HTTP method, URL path/query, and any custom headers/cookies/body you configured | This is the app's core function: downloading the page to compare it. | Delete or pause the watch. |
| **Upstream example watches** — `https://news.ycombinator.com/` and `https://changedetection.io/CHANGELOG.txt` | Only on a fresh install, until you delete them | The same request data as any watch | Upstream ships two example watches so the list is not empty. | Delete both example watches in the web UI. |
| **Your notification destination** (SMTP server, webhook, ntfy, Gotify, Discord, Slack, Telegram, or any other Apprise URL) | When a watch changes, or when you press “Send test notification” | Watch title, URL, the changed text/diff, tags, a screenshot or PDF when the notification format includes one, and the notification metadata. The destination sees your NAS's IP address. | Delivering the alert you configured. | Remove the notification URL from the watch/settings. |
| **Your LLM provider** (OpenAI, OpenRouter, Anthropic, a local Ollama, …) | Only if you configure an LLM key/model and use the AI features | The page text and the prompt needed for the requested summary/classification; possibly a screenshot when the feature asks for one | Optional AI-assisted summaries and filters. Off unless you configure it. | Remove the LLM configuration and do not enable it for sensitive pages. |
| **`changedetection.io` share service** — `https://changedetection.io/share/share` | Only if you enable *Settings → Share watch* (off by default) and click **Share** on a watch | The watch configuration JSON (URL, title, filters, browser steps, request method/body, custom headers — which may include cookies — and tags; notification settings and history are removed) plus the installation's random `app_guid`. The service returns a public share key. | Creating a share link you explicitly requested. | Leave *Share watch* disabled; do not share sensitive watches. Importing a `https://changedetection.io/share/...` link downloads that JSON from the same service. |
| **Docker Hub / your registry mirror** | Install and App Center update only | Anonymous image pull: image name/tag or digest, Docker client headers, your NAS's IP address | Downloading the container image. | Use a local registry mirror or pre-pull the image. |
| **GitHub** | Only when you click the help/privacy/source links in this package | A normal web request from your browser, not from the app | Reading documentation. | Do not click the links. |

There is **no** connection to `changedetection.io/check-ver.php` in this package,
and no other telemetry, crash reporting, advertising or analytics endpoint.
The share feature above is the only optional upload to a changedetection.io
service, it is off by default, and it is controlled by you.

## 5. Retention period

- **Watches, snapshots and history:** kept until you delete the watch or the data
  folder. There is no automatic expiry and no upload.
- **Logs:** kept by the Docker logging driver according to its configuration on
  your NAS. The app does not rotate files outside `/datastore`.
- **Container `/tmp`:** discarded when the container is recreated.
- **Notification queue:** entries are kept until they are sent or you clear them.
  A failed notification may retain its payload in the app's queue.
- **Share links:** if you explicitly share a watch, the copy on the
  `changedetection.io` share service is outside this package and outside the
  developer's control. Do not share watches containing secrets.

## 6. Your rights (user rights) and the deletion channel

You can exercise every data right locally, without asking the developer, because
the complete dataset is on your NAS.

| Right | How |
|---|---|
| Access / export | Copy `/Volume1/DockerAppData/changedetectiondocker/datastore/`; it is the complete state. Individual watches can also be exported from the web UI. |
| Correct | Change the URL, filters, intervals, headers, cookies and notification settings in the web UI, or edit `changedetection.json` while the container is stopped. |
| Delete one watch | Delete the watch in the web UI; its folder and history are removed. |
| Delete everything (the deletion channel) | Uninstall the app, then `sudo rm -rf /Volume1/DockerAppData/changedetectiondocker`. This is irreversible and is the only copy. |
| Restrict outbound traffic | Delete/pause watches, remove notification URLs, do not configure an LLM, do not enable watch sharing, and do not connect a browser service. |
| Ask a question / request assistance | E-mail **moechz@163.com** with the subject “ChangeDetection.io data request”. The developer holds no copy of your data, so access/correction/deletion are completed by the local steps above; the e-mail channel is for questions about the package, this policy and its documentation. Requests are answered within 30 days. |

## 7. Security measures

- The container runs as **uid 1000**, never root. The compose file drops all Linux
  capabilities (`cap_drop: [ALL]`), sets `no-new-privileges`, publishes only port
  8037, uses no `privileged` mode, no host network and no Docker socket.
- The image is **pinned by digest**
  (`dgtlmoon/changedetection.io:0.71.1@sha256:abac7e59…4351`), so the reviewed
  image is the installed image. The package is rebuilt when upstream ships
  security fixes.
- The application data folder is owned by uid 1000 and contains secrets
  (notification URLs, API token, watch headers/cookies); treat it like a password
  store and restrict who can read it.
- Logging is reduced to `WARNING` so page URLs and tokens are not written to the
  Docker log during normal operation. Errors and warnings can still contain a URL.
- The web UI is **plain HTTP and has no login until you set a password** in
  *Settings → Password*. Do that before exposing the UI to other machines and
  terminate TLS in a reverse proxy.
- The health check only requests the local start page; it does not send data
  outside the container.
- No data is sent to the developer, so there is no developer-side store to breach.

## 8. Children

The app is a self-hosted utility for NAS administrators and is not directed at
children.

## 9. Changes

Material changes are published in this file, reflected in the “Last updated” date
and, when relevant, in the app's changelog and release notes. The rendered copy at
<https://moechz.github.io/changedetection/privacy.html> is generated from this
file, so every package version has the policy that applied to it.

## 10. Contact

Moechz — **moechz@163.com**

Public policy URL:
<https://moechz.github.io/changedetection/privacy.html>
