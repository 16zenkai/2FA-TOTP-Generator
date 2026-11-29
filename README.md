# TOTP

A single-page two-factor code generator. Paste a base32 secret or a full `otpauth://totp/...` URI, get a live code, copy it.

No build step, no dependencies, no network requests. One HTML file, two self-hosted fonts, and a tiny optional Node server for LAN use.

```
index.html                  the entire app (HTML + CSS + JS)
fonts/inter.woff2           UI typeface (variable, self-hosted)
fonts/jetbrains-mono.woff2  code typeface (variable, self-hosted)
og.png                      1200x630 social preview image
apple-touch-icon.png        180x180 home screen icon
favicon.svg                 vector SVG favicon
robots.txt                  crawler rules
sitemap.xml                 single URL sitemap
scripts/server.js           optional static server for local / LAN hosting
scripts/start-hidden.vbs    launches that server with no console window
scripts/serve.cmd           start the scheduled task and open the page
scripts/stop.cmd            stop the local server
```

## Use it

Open the page and paste either:

- a **base32 secret**: `JBSWY3DPEHPK3PXP`
- an **`otpauth://` URI**: `otpauth://totp/GitHub:you?secret=...&digits=6&period=30&algorithm=SHA1`

The code refreshes automatically. The key is stored only in this browser's `localStorage`. It is never sent anywhere.

Supported parameters from `otpauth` URIs: `secret`, `digits` (4-10), `period` (10-120s), `algorithm` (`SHA1` / `SHA256` / `SHA512`), and the label/issuer shown as the title.

## Host it

### Vercel (public, HTTPS)

1. Push this repo to GitHub.
2. On [vercel.com/new](https://vercel.com/new), import the repo.
3. Framework preset **Other**, no build command, no output directory.
4. Deploy.

`.vercelignore` keeps `scripts/`, `README.md`, `LICENSE` and `package.json` out of the deployment, so only `index.html` + `fonts/` are published.

Any static host works the same way (Netlify, Cloudflare Pages, GitHub Pages), the site is just `index.html` next to `fonts/`.

### Local / LAN (Windows)

```
npm start              # serves on http://127.0.0.1  (port 80 needs admin)
PORT=8080 npm start    # any other port  (PowerShell: $env:PORT="8080"; npm start)
```

The included scheduled task setup:

1. Register a task that runs `wscript.exe "<repo>\scripts\start-hidden.vbs"` at logon, run level *Limited*.
2. Allow inbound TCP 80 for the Private/Domain profiles.
3. `scripts\serve.cmd` starts the task and opens the page; `scripts\stop.cmd` stops it.

Devices on the same network reach it at `http://<this-pc-lan-ip>/`.

> **HTTPS or localhost is required.** The code is generated with `crypto.subtle`, which browsers only expose in a secure context. A public plain-HTTP URL will show "Needs localhost or https". `http://127.0.0.1` and `http://localhost` count as secure. `http://192.168.x.x` does not work in Chrome for WebCrypto, so use a host with TLS for phones.

## How it works

- Base32 is decoded by hand (no library), padding and separators tolerated.
- HOTP is computed with WebCrypto: HMAC over the 8-byte big-endian time counter, dynamic truncation, modulo `10^digits`.
- The countdown ring is one SVG circle whose `stroke-dashoffset` tracks the seconds left in the period; it turns amber at ~33% and coral at ~15%.
- Keys live in `localStorage` only. Nothing is transmitted, no analytics, no cookies, no external assets (fonts are local files).

## Notes

- Verified against the RFC 6238 test vectors and cross-checked against Node's `crypto` HMAC.
- Works offline once loaded.
- `index.html` is the whole application; there is nothing to compile.
- The canonical link, `og:url`, `og:image`, `twitter:image`, `robots.txt` and `sitemap.xml` all use `https://2fa-zenkai.vercel.app/`. If the site moves to another domain, change those five absolute URLs in `<head>` plus those two files.

## License

MIT, see [LICENSE](LICENSE).
