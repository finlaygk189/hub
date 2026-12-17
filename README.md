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
