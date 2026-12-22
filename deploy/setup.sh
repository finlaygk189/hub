#!/usr/bin/env bash
# Sets the hub up as a service on the server, reachable over Tailscale only.
# Run from inside the hub folder:  bash deploy/setup.sh
set -euo pipefail

HUB_DIR="$(cd "$(dirname "$0")/.." && pwd)"
RUN_USER="$(whoami)"
TS_IP="$(tailscale ip -4 | head -n1)"
TS_NAME="$(tailscale status --self --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["Self"]["DNSName"].rstrip("."))')"
HOST="${TS_NAME:-$TS_IP}"

# Port 80 means no ":port" in the address. Use 8000 if something already has 80,
# including Tailscale's own serve (which doesn't show up in `ss`).
if [ -z "${PORT:-}" ]; then
  if ss -ltnH | awk '{print $4}' | grep -Eq '[:.]80$' \
     || tailscale serve status 2>/dev/null | grep -Eq "^http://[^ ]*(:80)?( |/|$)"; then
    PORT=8000
  else
    PORT=80
  fi
fi

if [ ! -f "$HUB_DIR/apps.json" ]; then
  echo "Programs listening on this server:"
  ss -ltnpH 2>/dev/null | awk '{print "  port " $4}' | sed 's/.*[:.]\([0-9]*\)$/  port \1/' | sort -u
  echo
  read -rp "Which port is Sekai on? (or paste its full address): " SEKAI
  case "$SEKAI" in
    http*) SEKAI_URL="$SEKAI" ;;
    *) SEKAI_URL="http://$HOST:$SEKAI" ;;
  esac
  cat > "$HUB_DIR/apps.json" <<JSON
[
  { "name": "Sekai", "description": "Manga and novel reader", "url": "$SEKAI_URL", "icon": "世", "color": "#B4520A" },
  { "name": "Yotei", "description": "Uni, Tesco, gym and plans in one week", "url": "http://$HOST:5050", "https_url": "https://$HOST:8443", "kind": "yotei", "icon": "予", "color": "#3730A3" }
]
JSON
  echo "Saved apps.json. Edit it with: nano $HUB_DIR/apps.json"
fi

sudo tee /etc/systemd/system/hub.service >/dev/null <<UNIT
[Unit]
Description=Hub start page
After=network-online.target tailscaled.service
Wants=network-online.target

[Service]
User=$RUN_USER
WorkingDirectory=$HUB_DIR
ExecStart=/usr/bin/python3 -m http.server $PORT --bind $TS_IP --directory $HUB_DIR
AmbientCapabilities=CAP_NET_BIND_SERVICE
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

bash "$(dirname "$0")/whatsnew.sh" || true  # fill What's new straight away
sudo systemctl daemon-reload
sudo systemctl enable --now hub
sudo systemctl restart hub
sleep 1

# HTTPS through Tailscale on port 10000 (needs HTTPS Certificates on in the Tailscale admin console, under DNS).
HTTPS_URL=""
if sudo tailscale serve --bg --https=10000 "http://$TS_IP:$PORT" >/dev/null 2>&1; then HTTPS_URL="https://$HOST:10000"; fi

if systemctl is-active --quiet hub; then
  SUFFIX=""; [ "$PORT" != "80" ] && SUFFIX=":$PORT"
  echo
  echo "Hub is running. Open:  http://$HOST$SUFFIX"
  [ -n "$HTTPS_URL" ] && echo "                 or:  $HTTPS_URL   (secure)"
else
  echo "The hub didn't start. See why with: sudo journalctl -u hub -n 50" >&2
  exit 1
fi
