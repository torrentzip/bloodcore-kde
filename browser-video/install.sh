#!/usr/bin/env bash
# Optional: lets the music widget show the video playing in Brave, Chrome or Chromium. Run as your normal user, then load the extension by hand (see README).
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd); d=$HOME/.local/share/noir-pip
python3 -c 'import dbus' 2>/dev/null || { echo "python-dbus is needed (Arch: sudo pacman -S python-dbus)"; exit 1; }
mkdir -p "$d"; cp -r "$here/host.py" "$here/extension" "$d/"; chmod +x "$d/host.py"
# the browser identifies the extension by its public key
id=$(python3 - "$d/extension/manifest.json" <<'P'
import base64,hashlib,json,sys
h=hashlib.sha256(base64.b64decode(json.load(open(sys.argv[1]))['key'])).hexdigest()[:32]
print(''.join(chr(97+int(c,16)) for c in h))
P
)
n=0
for b in BraveSoftware/Brave-Browser google-chrome chromium; do
    [[ -d $HOME/.config/$b ]] || continue
    mkdir -p "$HOME/.config/$b/NativeMessagingHosts"; n=$((n+1))
    printf '{"name":"org.mactheme.noir_pip","description":"Video position for the Noir music widget","path":"%s","type":"stdio","allowed_origins":["chrome-extension://%s/"]}\n' "$d/host.py" "$id" > "$HOME/.config/$b/NativeMessagingHosts/org.mactheme.noir_pip.json"
done
((n)) || { echo "No Brave, Chrome or Chromium settings folder found."; exit 1; }
echo "Now open your browser's extensions page, turn on Developer mode, choose Load unpacked and pick: $d/extension"
