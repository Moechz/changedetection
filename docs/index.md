---
title: ChangeDetection.io for TerraMaster TOS
---

# ChangeDetection.io for TerraMaster TOS 7

ChangeDetection.io watches web pages for you. Point it at a product page, a price,
a release note or a public announcement, and it notifies you when the content
changes. This package installs it as a Docker application in the TerraMaster App
Center, using the unmodified upstream image from Docker Hub.

This page is the end-user help document for the package. It is also the target of
the `help` link in the application metadata, so it opens without signing in.

**Important:** the application fetches the pages **you** choose from your NAS.
Those websites therefore see the NAS's public IP address and the request headers
the application sends. Read the [privacy policy](https://github.com/Moechz/changedetection/blob/main/PRIVACY.md) before watching
pages that are not yours.

## Requirements

- TOS 7 with DockerEngine (the App Center installs it automatically if missing).
- About 2 GB of disk for the image, plus the space used by the page snapshots you
  keep.
- 1 GB of RAM for normal HTML watching; more when you use the bundled browser to
  render JavaScript pages.

## Install and first start

1. App Center → search **ChangeDetection.io** → **Install**.
2. Open `http://<NAS-IP>:8037/` (or press **Open** in the App Center).
3. The first start creates the data folder and two upstream example watches
   (`news.ycombinator.com` and `changedetection.io/CHANGELOG.txt`). They are there
   to show how the list looks; delete them in the web UI if you do not want them.
4. The package pins the container image by digest, so an App Center update always
   installs exactly the reviewed image.

No account is created. The web interface is **not password protected by default**
because it is meant for a trusted LAN. Before exposing it to other networks, set a
password in *Settings → Password* and put it behind a TLS reverse proxy.

## Add a watch

1. Paste the page address into **URL** and press **Watch**. The first check runs
   immediately.
2. Open the watch's **Edit** page to change:
   - **Check interval** (the default is every 3 hours);
   - **CSS/XPath filters** (`include_filters`) to watch only part of a page;
   - **Ignore text** / **ignore whitespace** to suppress noise;
   - **Fetch method**: the default plain HTTP client is fastest. Choose the
     bundled **Playwright/Chromium** backend for pages that need JavaScript.
3. The watch list shows the last check, the last change and a diff. **Recheck**
   queues an immediate check; **Pause** stops it without deleting its history.

Browser-rendered watches start a headless Chromium inside the container. They are
noticeably slower and use more memory than plain HTTP watches; keep an eye on the
NAS when watching many of them.

## Notifications

Notifications are configured **per watch** (and optionally globally in
*Settings → Notifications*). The application uses
[Apprise](https://github.com/caronc/apprise), so it supports e-mail (SMTP),
webhooks, ntfy, Gotify, Discord, Slack, Telegram and many other services.

- Enter the destination in the watch's **Notification URL** field, for example
  `mailto://user:password@smtp.example.com` or `ntfy://ntfy.sh/my-topic`.
- Press **Send test notification** to verify it.
- Notification URLs often contain passwords or tokens. They are stored in
  `changedetection.json` inside the application data folder; protect that folder
  and do not post its contents in bug reports.

## API

The HTTP API is the upstream API v1. The key is shown in
*Settings → API Access* (the `x-api-key` value). It is enabled by default.

```bash
KEY=<key from Settings → API Access>
BASE=http://<NAS-IP>:8037

# create a watch
curl -X POST "$BASE/api/v1/watch" \
  -H "x-api-key: $KEY" -H "Content-Type: application/json" \
  -d '{"url":"https://example.com/"}'

# list watches
curl -H "x-api-key: $KEY" "$BASE/api/v1/watch"
```

The API can create, change, pause, recheck and delete watches. Deleting a watch
also deletes its stored snapshots and history.

## Data, backup and restore

Everything the application writes is under:

```
/Volume1/DockerAppData/changedetectiondocker/datastore/
├── changedetection.json          settings, notification URLs, API key
└── <watch-uuid>/                 one folder per watch
    ├── watch.json                watch configuration
    ├── last-fetched.*            the last downloaded page
    ├── history.txt               change history
    └── ...                       snapshots, screenshots, PDFs
```

- **Backup:** stop the container, then archive the whole `datastore` folder with
  `tar czf changedetection-backup.tgz -C /Volume1/DockerAppData/changedetectiondocker datastore`.
  Start it again afterwards. Copying the folder while the container runs can
  capture a half-written JSON file.
- **Restore:** stop the container, replace `datastore` with the archived copy,
  start the container. The data folder must stay owned by uid 1000.
- **Reset:** stop the container and delete `datastore`; the next start creates a
  fresh install with the two example watches.

The container's `/tmp` (including the browser cache) is discarded when the
container is recreated; it is not part of the backup.

## Update

Use the App Center update. The package image is pinned by digest and the data
folder is preserved. The application itself does **not** contact
`changedetection.io` for version checks in this package: the upstream daily
version/statistics call is disabled with `DISABLE_VERSION_CHECK=true`.

## Uninstall and delete

- **Uninstall** in the App Center removes the container. The data folder is kept,
  so a later reinstall finds the watches again.
- **Delete the data:** after uninstalling, remove the folder:

  ```bash
  sudo rm -rf /Volume1/DockerAppData/changedetectiondocker
  ```

  This is the only copy of the watches, snapshots and settings. There is no cloud
  copy and the developer cannot recover it.

## Troubleshooting

| Symptom | Check |
|---|---|
| The page does not open | `docker logs changedetectiondocker`; the first start can take ~30 s. Confirm port 8037 is not used by another application. |
| `Permission denied` for `/datastore` | The folder must be writable by uid 1000. Reinstall through the App Center, or `sudo chown -R 1000:1000 /Volume1/DockerAppData/changedetectiondocker`. |
| A watch always fails | Open the watch; the error is shown in the list. Pages behind a login need cookies/headers in the watch settings. |
| Browser rendering fails | The bundled Chromium needs more memory; try the plain HTTP fetch method, or reduce the number of visual watches. |
| Forgot the web password | Stop the container, edit `changedetection.json` and set `"password": false`, then start it again. |

## Privacy and licences

- [Privacy policy](https://github.com/Moechz/changedetection/blob/main/PRIVACY.md) — what is stored, every outbound request, retention
  and deletion.
- [Third-party notices](https://github.com/Moechz/changedetection/blob/main/NOTICE.md) — upstream licence, image source and
  trademarks.
- The upstream project is
  [dgtlmoon/changedetection.io](https://github.com/dgtlmoon/changedetection.io),
  licensed Apache-2.0.
