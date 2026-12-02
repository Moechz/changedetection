# Privacy Policy — ChangeDetection.io for TerraMaster TOS (`changedetectiondocker`)

**Last updated:** 2 December 2026
**Data controller / contact:** Moechz — moechz@163.com

This policy covers the TOS application `changedetectiondocker` (the “app”) and its
packaging. It describes the data the app processes **on your NAS** and every
request the app can send **off your NAS**.

## 1. Summary

- The app is self-hosted. The developer does not operate a server for it, receives
  no telemetry from it, and has no access to your watches, pages or notifications.
- The app's core function is to **fetch web pages that you configure**. Those
  requests leave your NAS and go to the website you chose; that website sees your
  NAS's public IP address, the request headers the app sends (including a browser
  User-Agent) and any cookies or headers you configured for the watch.
- Notifications are optional and are sent only to the destinations you enter.
- This package disables the upstream daily version/statistics call
  (`DISABLE_VERSION_CHECK=true`), so the app does **not** contact
  `changedetection.io` for version checks.
- The developer never receives a copy of your data. There is no analytics SDK, no
  advertising and no account.

## 2. What data is stored and where

Everything is stored under the application data folder on your NAS:

| Path | Content | Notes |
|---|---|---|
| `/Volume1/DockerAppData/changedetectiondocker/datastore/changedetection.json` | Application settings, the API access token, notification URLs (which may contain SMTP passwords, webhook tokens or ntfy topics), tags | Plain JSON, readable by uid 1000 and by anyone who can read the folder. Protect the folder. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/watch.json` | The URL, check interval, filters, headers, cookies, notification settings and browser steps of one watch | One folder per watch. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/last-fetched.*` | The last downloaded page (HTML, JSON, PDF or screenshot) | This is a copy of content from the monitored site. |
| `/Volume1/DockerAppData/changedetectiondocker/datastore/<watch-uuid>/history.txt`, snapshots, screenshots, `*.pdf` | The change history and every stored version, including browser screenshots when visual comparison is enabled | Grows with the number of changes you keep. |
| Docker logs (`docker logs changedetectiondocker`) | Startup messages, check results, errors, URLs of checked pages | Kept by the Docker logging driver on the NAS. The package sets `LOGGER_LEVEL=WARNING` to reduce URL logging. |
| `/tmp` inside the container | Browser cache, temporary downloads, runtime files | Not persistent; discarded when the container is recreated. `HOME` is pointed at `/tmp` so the read-only application code is not modified. |

The app does not write outside `/datastore` and the container's `/tmp`.

## 3. Requests the app sends off the NAS

This is the complete disclosure of outbound traffic. “You” means the NAS
administrator who configures the app.

| Destination | When | Data sent | Why | How to stop it |
|---|---|---|---|---|
| **The websites you add as watches** (any host, including third-party CDNs used by those pages) | On every check (default every 3 hours) and when you press Recheck | HTTP/HTTPS request to the URL: your NAS's public IP address, a User-Agent, `Accept` headers, the HTTP method, any custom headers/cookies/body you configured, and the URL path/query. For browser-rendered watches, Chromium also requests the page's scripts, images, fonts and frames from their origins. | This is the app's core function: downloading the page to compare it. | Delete or pause the watch; use the plain HTTP fetcher if you do not want browser subresource requests. |
| **Upstream example watches** — `https://news.ycombinator.com/` and `https://changedetection.io/CHANGELOG.txt` | Only on a fresh install, until you delete them | The same request data as any watch | Upstream ships two example watches so the list is not empty. | Delete both example watches in the web UI. |
| **Your notification destination** (SMTP server, webhook, ntfy, Gotify, Discord, Slack, Telegram, or any other Apprise URL) | When a watch changes, or when you press “Send test notification” | Watch title, URL, the changed text/diff, tags, a screenshot or PDF when the notification format includes one, and the notification metadata. The destination sees your NAS's IP address. | Delivering the alert you configured. | Remove the notification URL from the watch/settings. |
| **Your LLM provider** (OpenAI, OpenRouter, Anthropic, a local Ollama, …) | Only if you configure an LLM key/model and use the AI features | The page text and the prompt needed for the requested summary/classification; possibly a screenshot when the feature asks for one | Optional AI-assisted summaries and filters. Off unless you configure it. | Remove the LLM configuration; do not enable it for sensitive pages. |
| **Docker Hub / your registry mirror** | Install and App Center update only | Anonymous image pull: image name/tag or digest, Docker client headers, your NAS's IP address | Downloading the container image. | Use a local registry mirror or pre-pull the image. |
| **GitHub** | Only when you click the help/privacy/source links in this package | Normal web request from your browser, not from the app | Reading documentation. | Do not click the links. |

There is **no** connection to `changedetection.io/check-ver.php` in this package:
the upstream daily version/statistics call is disabled. There is no other
telemetry, crash reporting, advertising or analytics endpoint.

## 4. Retention period

- **Watches, snapshots and history:** kept until you delete the watch or the data
  folder. There is no automatic expiry and no upload.
- **Logs:** kept by the Docker logging driver according to its configuration on
  your NAS; the app does not rotate files outside `/datastore`.
- **Container `/tmp` and browser cache:** discarded when the container is
  recreated.
- **Notification queue:** entries are kept until they are sent or you clear them;
  a failed notification may retain its payload in the app's queue.

## 5. Your rights and the deletion channel

| Right | How |
|---|---|
| Access / export | Copy `/Volume1/DockerAppData/changedetectiondocker/datastore/`; it is the complete state. Individual watches can also be exported from the web UI. |
| Correct | Change the URL, filters, intervals and notification settings in the web UI, or edit `changedetection.json` while the container is stopped. |
| Delete one watch | Delete the watch in the web UI; its folder and history are removed. |
| Delete everything | Uninstall the app, then `sudo rm -rf /Volume1/DockerAppData/changedetectiondocker`. This is irreversible and is the only copy. |
| Restrict outbound traffic | Delete/pause watches, remove notification URLs, do not configure an LLM, and use the plain HTTP fetcher. |
| Assistance | E-mail **moechz@163.com** with the subject “ChangeDetection.io data request”. The developer holds no copy of your data, so most requests are completed by the local deletion steps above; the e-mail channel is for questions about the package and its documentation. |

## 6. Security measures

- The container runs as **uid 1000**, never root. The compose file drops all Linux
  capabilities (`cap_drop: [ALL]`), sets `no-new-privileges`, publishes only port
  8037 and does not mount the Docker socket or use host networking.
- The image is **pinned by digest** (`dgtlmoon/changedetection.io:0.71.1@sha256:…`),
  so the reviewed image is the installed image. The package is rebuilt when
  upstream ships security fixes.
- The application data folder is owned by uid 1000. It contains secrets
  (notification URLs, API token); treat it like a password store.
- Logging is reduced to `WARNING` so page URLs and tokens are not written to the
  Docker log during normal operation. Errors and warnings can still contain a URL.
- The web UI has **no login by default**. Set a password in
  *Settings → Password* before exposing the UI to other machines, and terminate
  TLS in a reverse proxy. The app speaks plain HTTP.
- The health check only requests the local start page; it does not send data
  outside the container.

## 7. Children

The app is a self-hosted utility and is not directed at children.

## 8. Changes

Material changes are published in this file and reflected in the “Last updated”
date. The file is part of the public source repository, so every package version
has the policy that applied to it.

## 9. Contact

Moechz — **moechz@163.com** —
<https://github.com/Moechz/changedetection>
