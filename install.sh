#!/usr/bin/env bash
# Bloodcore installer. Run as your normal user inside a KDE Plasma session. Everything goes into your home folder; no sudo.
#   ./install.sh                 install (asks first)
#   ./install.sh --check         only check this computer
# Options: --yes  --no-layout (keep your panels and widgets)  --name "you"  --tagline "a software engineer"
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ $EUID -ne 0 ]] || { echo "Run this as your normal user, not root."; exit 1; }
yes=0 check=0 layout=1 name=${USER:-you} tagline="a dark desktop"
while (($#)); do case $1 in
    --yes) yes=1;; --check) check=1;; --no-layout) layout=0;;
    --name) name=${2:?--name needs a value}; shift;; --tagline) tagline=${2:?--tagline needs a value}; shift;;
    -h|--help) sed -n '2,5s/^# \{0,1\}//p' "$0"; exit 0;;
    *) echo "Unknown option: $1"; exit 2;; esac; shift; done
# BLOODCORE_LIVE=0 only writes files (used for testing in an empty home folder)
live=${BLOODCORE_LIVE:-1}
data=$HOME/.local/share; conf=$HOME/.config; plasmoids=$data/plasma/plasmoids
state=$data/bloodcore; cache=${XDG_CACHE_HOME:-$HOME/.cache}/bloodcore

echo "== Checking this computer"
v=$(QT_QPA_PLATFORM=offscreen plasmashell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' || true)
[[ -n $v ]] || { echo "KDE Plasma was not found."; exit 1; }
[[ $(printf '%s\n6.8\n' "$v" | sort -V | head -1) == 6.8 ]] || { echo "Plasma 6.8 or newer is needed (found $v)."; exit 1; }
echo "Plasma $v"
missing=(); for c in git curl python3 tar kpackagetool6 kwriteconfig6 qdbus6 kvantummanager cmake msgfmt pkg-config c++ strip unzip zip; do command -v $c >/dev/null || missing+=("$c"); done
if ((${#missing[@]})); then
    echo "Missing commands: ${missing[*]}"
    echo "On Arch or CachyOS: sudo pacman -S --needed git curl python kvantum cmake extra-cmake-modules base-devel gettext unzip zip"; exit 1
fi
for c in zsh fastfetch fzf konsole; do command -v $c >/dev/null || echo "Optional, not found: $c (terminal look)"; done
[[ -n $(fc-list 2>/dev/null | grep -i 'MesloLGS') ]] || echo "Optional, not found: MesloLGS Nerd Font (terminal and owl text; Arch: ttf-meslo-nerd)"
((check)) && exit 0
if ((!yes)); then
    echo; echo "This changes your Plasma theme, icons, terminal, splash and lock screen$( ((layout)) && echo ', and REPLACES your panels and desktop widgets')."
    echo "Your current settings are saved first; ./uninstall.sh puts them back."
    read -rp "Install? [y/N] " a; [[ $a == [yY]* ]] || { echo "Cancelled."; exit 1; }
fi

# ---- saving the current settings (only the first time, so running this again keeps the real original)
SETTINGS=(.config/kdeglobals .config/kwinrc .config/kwinrulesrc .config/plasmarc .config/plasmashellrc .config/plasma-org.kde.plasma.desktop-appletsrc
  .config/Kvantum .config/konsolerc .config/krunnerrc .config/ksplashrc .config/kscreenlockerrc .config/kcminputrc .config/kglobalshortcutsrc
  .config/plasma_calendar_holiday_regions .config/gtk-3.0 .config/gtk-4.0 .config/fastfetch .config/bloodcore .zshrc)
if [[ ! -e $state/installed ]]; then
    mkdir -p "$state/before"; : > "$state/absent"; : > "$state/added"; : > "$state/saved"
    for p in "${SETTINGS[@]}"; do
        if [[ -e $HOME/$p ]]; then mkdir -p "$state/before/$(dirname "$p")"; rm -rf "${state:?}/before/$p"; cp -a "$HOME/$p" "$state/before/$p"; echo "$p" >> "$state/saved"; else echo "$p" >> "$state/absent"; fi
    done
    date > "$state/installed"
fi
# what we add: uninstall.sh deletes only things that were not there before
added() { local p; for p in "$@"; do [[ -e $p || -L $p ]] || grep -qxF "${p#"$HOME"/}" "$state/added" || echo "${p#"$HOME"/}" >> "$state/added"; done; }
put() { added "$2"; rm -rf "${2:?}"; mkdir -p "$(dirname "$2")"; cp -rL "$1" "$2"; }
set_() { kwriteconfig6 --file "$conf/$1" "${@:2}"; }

# ---- other people's work, fetched from its own home at the versions this was made with
fetch() { # folder, repo, commit
    local d=$cache/$1
    if [[ $(git -C "$d" rev-parse HEAD 2>/dev/null) != "$3" ]]; then
        rm -rf "$d"; mkdir -p "$d"; git -C "$d" init -q; git -C "$d" fetch -q --depth 1 "https://github.com/$2" "$3"; git -C "$d" checkout -q FETCH_HEAD
    fi; }
file() { # name, address, sha256
    [[ -e $cache/$1 ]] && echo "$3  $cache/$1" | sha256sum --quiet -c 2>/dev/null && return
    curl -fsSL --retry 3 -o "$cache/$1" "$2"; echo "$3  $cache/$1" | sha256sum --quiet -c || { echo "Damaged or changed download: $1"; exit 1; }; }
echo "== Downloading themes and widgets"; mkdir -p "$cache"; pids=()
fetch kde vinceliuice/MacTahoe-kde cbf6a1f71b591d143184855d62f6272ce533e7c3 & pids+=($!)
fetch icons vinceliuice/MacTahoe-icon-theme 839848b9a8a38a92a6936e30c4abe35cc6f2546d & pids+=($!)
fetch glass jaxparrow07/liquidglass-kde-widgets 19d0f2208185cc446c7b60c92ee828568f005186 & pids+=($!)
fetch dock PunchiSoft/punchi-dock-remastered 4391db3a8c23178376bb1ef9a5c80264a0a1bc78 & pids+=($!)
file MacTahoe-Dark.tar.xz https://github.com/vinceliuice/MacTahoe-gtk-theme/raw/59fc8131e293bcf0c7a8eb55ba773cbcbcccb378/release/MacTahoe-Dark.tar.xz 08e816e5352247955d1cfa64b44af0aeee77cfbc52b52b4f4d4becf650cf5e15 & pids+=($!)
file titlebar.plasmoid https://github.com/antroids/application-title-bar/releases/download/v0.10.0/application-title-bar.plasmoid fb90a257ba9cce41deea27aef6f41a650a3a788af5542967d1d2c072c8ceac63 & pids+=($!)
file colorizer.plasmoid https://github.com/luisbocanegra/plasma-panel-colorizer/releases/download/v8.3.0/plasmoid-panel-colorizer-v8.3.0.plasmoid 52b2894b4828a6b3fdc24f41902af9f34abef4e7638b1f22809bf4fcd5949231 & pids+=($!)
for p in "${pids[@]}"; do wait "$p" || { echo "A download failed. Nothing on your desktop was changed yet; run this again."; exit 1; }; done

echo "== Themes, icons and cursor"
added "$data"/aurorae/themes/MacTahoe-{Dark,Noir}{,-1.25x,-1.5x} "$data"/color-schemes/{MacTahoeDark,MacTahoeNoir}.colors "$data"/plasma/desktoptheme/MacTahoe-{Dark,Noir} \
  "$data"/plasma/look-and-feel/com.github.vinceliuice.MacTahoe-Dark "$data"/plasma/layout-templates/org.github.desktop.MacOS{Dock,Panel} "$data"/wallpapers/MacTahoe{,-Dark} \
  "$data"/icons/MacTahoe{,-dark,-light,-noir,-cursors,-dark-cursors} "$HOME"/.icons/MacTahoe-cursors "$HOME"/.themes/MacTahoe-{Dark,Noir}
mkdir -p "$data"/{aurorae/themes,color-schemes,icons,wallpapers} "$data"/plasma/{desktoptheme,plasmoids,layout-templates,look-and-feel} "$conf/Kvantum" "$HOME"/.icons "$HOME"/.themes
bash "$cache/kde/install.sh" -c dark >/dev/null
bash "$cache/icons/install.sh" >/dev/null
(cd "$cache/icons/cursors" && bash install.sh >/dev/null)
# the cursor theme lacks some scalable pictures KWin needs; the icon theme has them
[[ ! -d $data/icons/MacTahoe/cursors_scalable ]] || cp -rn "$data/icons/MacTahoe/cursors_scalable/." "$data/icons/MacTahoe-cursors/cursors_scalable/"
rm -rf "$HOME/.icons/MacTahoe-cursors"; cp -a "$data/icons/MacTahoe-cursors" "$HOME/.icons/"
rm -rf "$HOME/.themes/MacTahoe-Dark"; tar -xJf "$cache/MacTahoe-Dark.tar.xz" -C "$HOME/.themes"
k=$conf/Kvantum/MacTahoe/MacTahoeDark.kvconfig
sed -i 's/^reduce_window_opacity=.*/reduce_window_opacity=14/;s/^reduce_menu_opacity=.*/reduce_menu_opacity=20/;s/^transparent_dolphin_view=.*/transparent_dolphin_view=true/;s/^blur_only_active_window=.*/blur_only_active_window=false/' "$k"
mkdir -p "$data/icons/hicolor/512x512/apps"; put "$here/icons/noir-apple-dock.png" "$data/icons/hicolor/512x512/apps/noir-apple-dock.png"
python3 "$here/icons/make-noir.py" >/dev/null

echo "== Widgets"
upstream() { # package id, target id: an original Liquid Glass widget, links resolved
    local m; m=$(grep -l "\"Id\": \"com.jaxparrow07.macoswidgets.$1\"" "$cache"/glass/packages/*/metadata.json); put "$(dirname "$m")" "$plasmoids/$2"; }
for w in clock-square weather calendar; do upstream $w com.jaxparrow07.macoswidgets.$w; done
upstream clock-square org.mactheme.owl-stats; upstream music org.mactheme.music-nolyrics
mkdir -p "$plasmoids/org.mactheme.owl-stats/contents/fonts"; cp "$cache"/glass/1-common/fonts/* "$plasmoids/org.mactheme.owl-stats/contents/fonts/"  # fetched from that project, not part of this repo
cp -r "$here/widgets/org.mactheme.owl-stats/." "$plasmoids/org.mactheme.owl-stats/"; cp -r "$here/widgets/org.mactheme.music-nolyrics/." "$plasmoids/org.mactheme.music-nolyrics/"
for w in "$here"/widgets/org.mactheme.*; do w=$(basename "$w"); case $w in *.owl-stats|*.music-nolyrics) ;; *) put "$here/widgets/$w" "$plasmoids/$w";; esac; done
put "$here/widgets/noir" "$data/plasma/noir"
added "$plasmoids/com.github.antroids.application-title-bar" "$plasmoids/luisbocanegra.panel.colorizer"
for p in titlebar:com.github.antroids.application-title-bar colorizer:luisbocanegra.panel.colorizer; do
    rm -rf "$plasmoids/${p#*:}"; mkdir -p "$plasmoids/${p#*:}"; unzip -qo "$cache/${p%%:*}.plasmoid" -d "$plasmoids/${p#*:}"
done
NAME=$name TAGLINE=$tagline python3 "$here/scripts/personalize.py" "$here"

echo "== Dock (compiled for this computer, takes a minute)"
added "${XDG_CACHE_HOME:-$HOME/.cache}/punchi-dock-remastered"; added "$plasmoids/org.kde.plasma.punchi-dock-remastered" "$plasmoids/org.mactheme.punchi-dock-slim" "$data/punchi-dock-remastered"
(cd "$cache/dock" && bash scripts-user/setup.sh --install --no-restart --lang en </dev/null > "$cache/dock.log" 2>&1) || { tail -15 "$cache/dock.log"; echo "The dock could not be built; full output: $cache/dock.log"; exit 1; }
mkdir -p "$data/punchi-dock-remastered/themes"; cp "$here/dock/6e6f6972676c6173.json" "$data/punchi-dock-remastered/themes/"
python3 "$here/dock/make-slim.py"

echo "== Colors and glass"
python3 "$here/scripts/apply-colors.py" >/dev/null; python3 "$here/scripts/apply-glass.py" >/dev/null; python3 "$here/scripts/apply-menu.py" >/dev/null

echo "== Wallpaper, splash and terminal"
for w in Noir-Flow Noir-Lock; do put "$here/wallpapers/$w" "$data/wallpapers/$w"; done
put "$here/splash/org.mactheme.splash-owl" "$data/plasma/look-and-feel/org.mactheme.splash-owl"
mkdir -p "$data/konsole"; for f in Noir.profile Noir.colorscheme; do put "$here/terminal/$f" "$data/konsole/$f"; done
[[ -e $data/kxmlgui5/konsole/sessionui.rc ]] || put "$here/terminal/sessionui.rc" "$data/kxmlgui5/konsole/sessionui.rc"
mkdir -p "$conf/bloodcore"; cp "$here"/terminal/noir.zsh{,-theme} "$conf/bloodcore/"
grep -qs 'bloodcore/noir.zsh' "$HOME/.zshrc" || printf '\n# Bloodcore terminal look\nsource ~/.config/bloodcore/noir.zsh\n' >> "$HOME/.zshrc"

echo "== Settings"
if ((live)); then systemctl --user stop plasma-plasmashell.service 2>/dev/null || kquitapp6 plasmashell || true; fi
export QT_QPA_PLATFORM=${QT_QPA_PLATFORM:-$( ((live)) && echo wayland || echo offscreen)}
plasma-apply-colorscheme MacTahoeNoir >/dev/null || echo "Pick the colors by hand: System Settings > Colors > MacTahoe Noir"
set_ kdeglobals --group KDE --key widgetStyle kvantum-dark
set_ kdeglobals --group Icons --key Theme MacTahoe-noir
set_ Kvantum/kvantum.kvconfig --group General --key theme MacTahoeNoir
set_ plasmarc --group Theme --key name MacTahoe-Noir
set_ kcminputrc --group Mouse --key cursorTheme MacTahoe-cursors
set_ kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2
set_ kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__MacTahoe-Noir
set_ kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
set_ kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""
set_ kwinrc --group Plugins --key blurEnabled true
set_ kwinrc --group Effect-blur --key BlurStrength 11
set_ kwinrc --group Effect-blur --key NoiseStrength 2
set_ krunnerrc --group General --key FreeFloating true
set_ ksplashrc --group KSplash --key Engine KSplashQML
set_ ksplashrc --group KSplash --key Theme org.mactheme.splash-owl
set_ kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
set_ kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$data/wallpapers/Noir-Lock/"
set_ konsolerc --group "Desktop Entry" --key DefaultProfile Noir.profile
set_ konsolerc --group UiSettings --key ColorScheme MacTahoeNoir
for g in 3 4; do mkdir -p "$conf/gtk-$g.0"
    set_ gtk-$g.0/settings.ini --group Settings --key gtk-theme-name MacTahoe-Noir
    set_ gtk-$g.0/settings.ini --group Settings --key gtk-icon-theme-name MacTahoe-noir
    set_ gtk-$g.0/settings.ini --group Settings --key gtk-cursor-theme-name MacTahoe-cursors
    set_ gtk-$g.0/settings.ini --group Settings --key gtk-application-prefer-dark-theme true
    set_ gtk-$g.0/settings.ini --group Settings --key gtk-decoration-layout close,minimize,maximize:
done
css="@import url(\"file://$HOME/.themes/MacTahoe-Noir/gtk-4.0/gtk-dark.css\");"
grep -qsF "$css" "$conf/gtk-4.0/gtk.css" || { { echo "$css"; cat "$conf/gtk-4.0/gtk.css" 2>/dev/null || true; } > "$conf/gtk-4.0/gtk.css.new"; mv "$conf/gtk-4.0/gtk.css.new" "$conf/gtk-4.0/gtk.css"; }

if ((layout)); then
    echo "== Top bar, dock and desktop widgets"
    python3 "$here/scripts/layout.py" "$here/layout/desktop.template"
    set_ plasmashellrc --group PlasmaViews --group "Panel 157" --key floating 0
    set_ plasmashellrc --group PlasmaViews --group "Panel 157" --group Defaults --key thickness 34
    [[ -e $conf/plasma_calendar_holiday_regions ]] || set_ plasma_calendar_holiday_regions --group General --key selectedRegions us_en-us
fi

if ((live)); then
    plasma-apply-cursortheme MacTahoe-cursors >/dev/null 2>&1 || true
    /usr/lib/plasma-changeicons MacTahoe-noir 2>/dev/null || true
    qdbus6 org.kde.KWin /KWin reconfigure || true
    systemctl --user start plasma-plasmashell.service 2>/dev/null || (kstart plasmashell >/dev/null 2>&1 &)
fi
echo; echo "Done. Log out and back in to see everything. To go back: ./uninstall.sh"
