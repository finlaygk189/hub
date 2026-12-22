#!/usr/bin/env bash
# Writes whatsnew.json next to the hub page: the newest features across all the apps, taken from each
# app's change history on this server. Run by Yotei's update (nightly and "Update now"); safe to run by hand:
#   bash ~/hub/deploy/whatsnew.sh
set -uo pipefail
HUB="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$HUB/whatsnew.json" <<'PY'
import json, os, re, subprocess, sys, time
home = os.path.expanduser("~")
apps = [  # name, places it may live on this server
    ("Yotei", [f"{home}/Yotei", f"{home}/yotei"]),
    ("Kintore", [f"{home}/Kintore", f"{home}/kintore"]),
    ("Tabi", [f"{home}/Tabi", f"{home}/tabi"]),
    ("Kakeibo", [f"{home}/Kakeibo", f"{home}/kakeibo"]),
    ("Sekai", ["/opt/sekai", f"{home}/Sekai", f"{home}/sekai"]),
    ("Hub", [f"{home}/hub"]),
]
# Housekeeping, not features.
skip = re.compile(r"^(merge|revert|bump|wip|initial commit)\b|readme|typo|gitignore|cache version|formatting|tidy", re.I)
since = time.time() - 60 * 86400
items = []
for name, places in apps:
    repo = next((p for p in places if os.path.isdir(os.path.join(p, ".git"))), None)
    if not repo:
        continue
    try:
        out = subprocess.run(["git", "-c", "safe.directory=*", "-C", repo, "log", "--no-merges", "-n", "60",
                              f"--since=@{int(since)}", "--format=%ct%x1f%s"],
                             capture_output=True, text=True, timeout=20).stdout
    except Exception:
        continue
    for line in out.splitlines():
        when, _, text = line.partition("\x1f")
        text = text.strip()
        if not text or skip.search(text):
            continue
        if text.lower().startswith(name.lower() + ":"):  # "Kakeibo: budgets…" under Kakeibo reads as "Budgets…"
            text = text[len(name) + 1:].strip()
            text = text[:1].upper() + text[1:]
        items.append({"app": name, "text": text[:220], "at": int(when)})
items.sort(key=lambda i: -i["at"])
seen, unique = set(), []
for i in items:  # the same change pushed twice reads as one
    key = (i["app"], i["text"].lower())
    if key not in seen:
        seen.add(key)
        unique.append(i)
dest = sys.argv[1]
with open(dest + ".tmp", "w") as f:
    json.dump({"updated": int(time.time()), "items": unique[:60]}, f)
os.replace(dest + ".tmp", dest)
print(f"What's new on the hub: {len(unique[:60])} changes.")
PY
