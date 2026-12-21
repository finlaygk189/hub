# hub

The start page for my self-hosted apps on my Oracle Cloud server, reached over Tailscale only. Each tile shows whether that app is online.

| App | What it is | Repo |
|---|---|---|
| Sekai | Manga and novel reader (my modded OmniReader) | [finlaygk189/Sekai](https://github.com/finlaygk189/Sekai) |
| Yotei | Week planner: uni timetable, Tesco shifts, gym and plans | [finlaygk189/Yotei](https://github.com/finlaygk189/Yotei) (private) |

## Setting it up on the server

```bash
git clone https://github.com/finlaygk189/hub.git
cd hub
bash deploy/setup.sh
```

It asks which port Sekai uses, writes `apps.json`, and starts the hub as a service. `apps.json` holds the real addresses, so it stays on the server and out of this public repo. `apps.example.json` shows the format.

## Adding an app

```bash
nano ~/hub/apps.json
```

Add an entry with `name`, `description`, `url`, `icon` (one character) and `color`, then refresh the page. No restart needed.

## Updating

```bash
cd ~/hub && git pull
```

## Live tiles and server health

If you're logged into Yotei in the same browser, the Yotei tile shows what's next and a **Server** card appears: disk, memory, services, last backup and last update, plus an **Update everything** button (it runs Yotei's update, which updates Yotei, Kintore, Tabi, the hub and Sekai). Anyone else opening the hub sees just the tiles.

## HTTPS

`deploy/setup.sh` also serves the hub over HTTPS on port 10000 through Tailscale (`https://<machine>.<tailnet>.ts.net:10000`), if HTTPS certificates are on in the Tailscale admin console. On the HTTPS hub, links go to each app's HTTPS address (`https_url` in apps.json; Yotei's 8443 is worked out automatically).

## Shared look (suite/)

`suite/suite.js` and `suite/suite.css` are the master copies of the kit Yotei, Kintore and Tabi share (each has a copy in its `frontend/`, and Sekai in `app/dist/`):

- **Theme:** one Auto / Light / Dark choice for every app on a device, kept in a `suite_theme` cookie (cookies ignore the port, so every app on the server name reads it). The hub has the switch at the bottom.
- **Apps menu:** the grid button at the top right of each app.
- **Settings:** grouped rows that open their own page, ending with the same App group (Appearance, Update) and Log out.
- **One sign-in (`suite/suite_sso.py`):** when you log in to Yotei, Kintore or Tabi with your password, a signed `suite_sso` cookie signs you in to the others and the hub too. Mates' logins don't get it. The key lives in `~/.config/suite/sso.key` on the server; Yotei › Settings › Signing in › Sign out everywhere throws it away. Each app's `backend/` has a copy.

Change the master copy, then copy it into each app so they stay the same.
