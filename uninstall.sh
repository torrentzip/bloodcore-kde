#!/usr/bin/env bash
# Puts back the settings saved by install.sh and removes what it added. Run as your normal user.
set -euo pipefail
live=${BLOODCORE_LIVE:-1}; state=$HOME/.local/share/bloodcore
[[ -e $state/installed ]] || { echo "Bloodcore is not installed (no saved settings in $state)."; exit 1; }
if [[ ${1:-} != --yes ]]; then
    echo "This restores your settings from before the install ($(cat "$state/installed"))."
    echo "Changes you made to panels, widgets or theme settings since then are replaced; a copy is kept in $state-replaced."
    read -rp "Uninstall? [y/N] " a; [[ $a == [yY]* ]] || { echo "Cancelled."; exit 1; }
fi
if ((live)); then systemctl --user stop plasma-plasmashell.service 2>/dev/null || kquitapp6 plasmashell || true; fi
keep=$state-replaced/$(date +%Y%m%d-%H%M%S)
aside() { [[ ! -e $HOME/$1 && ! -L $HOME/$1 ]] || { mkdir -p "$keep/$(dirname "$1")"; mv "$HOME/$1" "$keep/$1"; }; }
while read -r p; do aside "$p"; mkdir -p "$(dirname "$HOME/$p")"; cp -a "$state/before/$p" "$HOME/$p"; done < "$state/saved"
while read -r p; do [[ -z $p ]] || aside "$p"; done < "$state/absent"
while read -r p; do case $p in ''|/*|*..*) ;; .cache/punchi-dock-remastered|.local/share/*|.icons/*|.themes/*|.config/*) rm -rf "${HOME:?}/$p";; esac; done < "$state/added"
rm -rf "$state" "${XDG_CACHE_HOME:-$HOME/.cache}/bloodcore"
if ((live)); then
    s=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme); [[ -z $s ]] || plasma-apply-colorscheme "$s" >/dev/null 2>&1 || true
    c=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme); [[ -z $c ]] || plasma-apply-cursortheme "$c" >/dev/null 2>&1 || true
    i=$(kreadconfig6 --file kdeglobals --group Icons --key Theme); [[ -z $i ]] || /usr/lib/plasma-changeicons "$i" 2>/dev/null || true
    qdbus6 org.kde.KWin /KWin reconfigure || true
    systemctl --user start plasma-plasmashell.service 2>/dev/null || (kstart plasmashell >/dev/null 2>&1 &)
fi
echo "Done. Log out and back in to finish. Your replaced settings are in $keep"
