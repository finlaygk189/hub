# hub

The start page for my self-hosted apps on my Oracle Cloud server, reached over Tailscale.

| App | What it is | Repo |
|---|---|---|
| Sekai | Manga and novel reader (my modded OmniReader) | [finlaygk189/Sekai](https://github.com/finlaygk189/Sekai) |
| Yotei | Week planner: uni timetable, Tesco shifts, gym and plans | [finlaygk189/Yotei](https://github.com/finlaygk189/Yotei) |

## Running it

`index.html` is a single static page. Edit the `APPS` list at the bottom with each app's Tailscale address and port, then serve the folder, e.g.:

```bash
python3 -m http.server 8080
```

Each tile shows a green dot when that app responds.
