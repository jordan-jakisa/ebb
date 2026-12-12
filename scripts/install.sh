#!/bin/zsh
# Installs Ebb.app and wires Claude Code's documented status line to feed it.
set -euo pipefail
cd "${0:A:h}/.."
./scripts/bundle.sh
support="$HOME/Library/Application Support/TicUsage"
mkdir -p "$support"
cp scripts/statusline.sh "$support/statusline.sh"
python3 -I - <<'PY'
import json, os, shutil
p = os.path.expanduser("~/.claude/settings.json")
d = json.load(open(p))
cmd = '"$HOME/Library/Application Support/TicUsage/statusline.sh"'
current = d.get("statusLine", {}).get("command", "")
if current == cmd:
    print("statusLine already set")
elif current:
    print("another statusLine is set; left unchanged")
else:
    shutil.copy(p, p + ".bak-ticusage")
    d["statusLine"] = {"type": "command", "command": cmd}
    json.dump(d, open(p, "w"), indent=2)
    print("statusLine added")
PY
pkill -x TicUsage 2>/dev/null || true; pkill -x Ebb 2>/dev/null || true
rm -rf /Applications/TicUsage.app /Applications/Ebb.app
cp -R build/Ebb.app /Applications/Ebb.app
open /Applications/Ebb.app
