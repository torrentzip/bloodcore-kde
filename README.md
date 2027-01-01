# Bloodcore

A dark, glassy, Mac-inspired desktop for KDE Plasma 6: black lacquer, violet and crimson, a bitten apple and an owl.

> **Early version, tested only on CachyOS with Plasma 6.8.4. Back up first.**

![Desktop](docs/screenshots/desktop.jpg)

| Splash screen | Terminal |
|---|---|
| ![The owl biting the apple](docs/screenshots/splash.jpg) | ![Konsole with the owl and system info](docs/screenshots/terminal.jpg) |

![Lock screen](docs/screenshots/lock-screen.jpg)

*Lock screen. The login screen can use the same wallpaper (see Optional extras).*

## What you get

- **Top bar:** app name and menus on the left; updates, CPU and GPU rings, Discord, notifications, tray, overview, control center and a clock with a calendar on the right
- **Dock:** a slim glass version of Punchi Dock. Its PunchiMenu is the app launcher (Meta key, or the apple in the top left corner)
- **Desktop widgets:** clock, weather, calendar, music player and an owl that shows CPU, GPU and memory use
- **Windows:** dark translucent frames, red/yellow/green buttons on the left
- **Also:** dark app icons, splash screen, lock screen, Konsole colors and prompt, system info with the owl when Konsole opens
- Animations pause while a game is open or any app is fullscreen

## Requirements

- KDE Plasma **6.8 or newer** on Wayland. Made on CachyOS (Arch); other distributions are untested
- About 1 GB of free space while installing, and an internet connection

On Arch or CachyOS:

```sh
sudo pacman -S --needed git curl python kvantum cmake extra-cmake-modules base-devel gettext unzip zip kpipewire qt6-5compat python-dbus
# for the terminal look
sudo pacman -S --needed konsole zsh fastfetch fzf zsh-autosuggestions zsh-syntax-highlighting ttf-meslo-nerd noto-fonts
```

The prompt also uses [Oh My Zsh](https://ohmyz.sh) if it is installed. The Punchi Dock build may ask for more packages; `./install.sh` shows its message if so.

## Install

```sh
git clone https://github.com/torrentzip/bloodcore-kde.git
cd bloodcore-kde
./install.sh --check      # only checks your computer
./install.sh --name "your name" --tagline "what you do"
```

Then log out and back in.

- Run it as your normal user. It writes only to your home folder and never uses sudo.
- **It replaces your panels and desktop widgets.** Use `--no-layout` to keep yours and add the new widgets by hand.
- Your settings are saved to `~/.local/share/bloodcore` first.
- It downloads the themes and widgets listed under Credits at fixed versions and compiles the dock.
- Weather starts on New York: right-click the widget and configure it to set your city. It uses Fahrenheit and mph.
- If the Meta key still opens the old launcher, change it in System Settings > Keyboard > Shortcuts.

## Uninstall

```sh
./uninstall.sh
```

This puts back the settings saved at install time and removes what was added. Panel, widget and theme changes you made since then are replaced, but a copy is kept in `~/.local/share/bloodcore-replaced`. Log out and back in to finish.

## Optional extras

**Live browser video in the music widget** (Brave, Chrome, Chromium): run `browser-video/install.sh`, then load the extension it names. It can read the pages you visit to find the playing video, and sends its position only to the widget on your computer.

**Login screen wallpaper:** choose *Noir Lock* in System Settings > Login Screen.

**Owl boot screen** (Plymouth; changes system files, so read it first):

```sh
sudo cp -r splash/plymouth/noir-owl /usr/share/plymouth/themes/
sudo plymouth-set-default-theme noir-owl
# then rebuild your boot image, for example: sudo mkinitcpio -P
```

To undo it, set your old theme again, rebuild, and delete `/usr/share/plymouth/themes/noir-owl`.

## Privacy

The weather widget contacts open-meteo.com. The music widget loads cover art from the address the player gives. The notification list shows who and which app, never the message text.

## Credits and licenses

Thank you to everyone whose work this builds on. **Downloaded** means the installer gets it from the author; it is not in this repository.

| Part | Author and source | License | Here |
|---|---|---|---|
| MacTahoe Plasma, window and Kvantum theme | [vinceliuice/MacTahoe-kde](https://github.com/vinceliuice/MacTahoe-kde) | LGPL-3.0 | Downloaded, recolored on your computer |
| MacTahoe icons and cursors | [vinceliuice/MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme) | GPL-3.0 | Downloaded, darkened on your computer. `icons/messages.svg` is adapted from it |
| MacTahoe GTK theme | [vinceliuice/MacTahoe-gtk-theme](https://github.com/vinceliuice/MacTahoe-gtk-theme) | MIT | Downloaded, recolored on your computer |
| Liquid Glass clock, weather, calendar, music and glass effect | [jaxparrow07/liquidglass-kde-widgets](https://github.com/jaxparrow07/liquidglass-kde-widgets) | GPL-3.0 | Downloaded. Changed files for the music and owl widgets, and the glass effect in the control center, are included |
| Punchi Dock Remastered | [PunchiSoft/punchi-dock-remastered](https://github.com/PunchiSoft/punchi-dock-remastered) | GPL-3.0-or-later | Downloaded and compiled; `dock/make-slim.py` makes the slim copy |
| Application Title Bar | [antroids/application-title-bar](https://github.com/antroids/application-title-bar) | GPL-3.0 | Downloaded |
| Panel Colorizer | [luisbocanegra/plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer) | GPL-3.0 | Downloaded |
| Prompt | based on *robbyrussell* from [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) | [MIT](licenses/oh-my-zsh-MIT.txt) | Changed version included |
| KDE Plasma, KWin, Konsole | [KDE](https://kde.org) | GPL/LGPL | Not included |
| Top bar widgets, control center, owl, desktop menu, splash, boot screen, scripts | this repository | GPL-3.0 | Included |
| Wallpapers *Noir Flow* and *Noir Lock* | this repository, own 3D renders (`wallpapers/source`) | CC0-1.0 | Included |

**Fonts** (none are included)

| Font | Source | License |
|---|---|---|
| SF Pro and other Apple fonts used by the Liquid Glass widgets | Apple; they come with that project's download | Apple's own terms, **not** open source |
| MesloLGS Nerd Font | [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts) | Apache-2.0 (Meslo), MIT (Nerd Fonts) |
| Noto Sans | [notofonts](https://github.com/notofonts) | OFL-1.1 |

The code is under the [GPL-3.0](LICENSE). The Arch Linux and Discord logos are trademarks of their owners and only mark the matching buttons. This project isn't affiliated with Apple, Arch Linux, Discord or KDE.
