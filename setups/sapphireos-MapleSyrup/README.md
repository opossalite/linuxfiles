# SapphireOS

## Fix greeter scaling

Edit `/var/lib/noctalia-greeter/greeter.toml` with sudo privileges and add:

```
[output]
scale = 1
```

## Set icon theme

Just run this, and there's a little script inside the theme too to change the folder colors.

```
gsettings set org.gnome.desktop.interface icon-theme 'Gruvbox-Plus-Dark'
```

## Fix Flatpak issues

### Symlink access

Flatpaks have issues accessing symlinks, so the location needs to be added.

For terminal only, do this (adjusting to your repository location):

```
flatpak override --user --filesystem=/var/home/pancake/Projects/linuxfiles com.github.wwmm.easyeffects
```

If you prefer Flatseal, go to <APP> >> Filesystem >> Other files, and add this for each app:

```
/var/home/pancake/Projects/linuxfiles
```

or your respective location for this git repository.
This'll give it access to the config files it needs.

### Drag n Drop

This is quite an insecure way of solving this, but I don't care.

Add drag n drop functionality to Discord and Firefox:

```
flatpak override --user --filesystem=home --filesystem=/run/media com.discordapp.Discord
flatpak override --user --filesystem=home --filesystem=/run/media org.mozilla.firefox
```

## Set up OpenSUSE box

This box will handle stable packages that don't need to be bleeding edge.

Create a new OpenSUSE distrobox, and install these:

```
sudo zypper in cmatrix cowsay duf git htop neovim no-more-secrets nodejs npm ouch python3 stow trash-cli zoxide
```

Then export them:

```
distrobox-export -b $(which cmatrix)
distrobox-export -b $(which cowsay)
distrobox-export -b $(which duf)
distrobox-export -b $(which fzf)
distrobox-export -b $(which htop)
distrobox-export -b $(which nms)
distrobox-export -b $(which node)
distrobox-export -b $(which npm)
distrobox-export -b $(which ouch)
distrobox-export -b $(which stow)
distrobox-export -b $(which trash)
distrobox-export -b $(which trash-empty)
distrobox-export -b $(which trash-list)
distrobox-export -b $(which trash-put)
distrobox-export -b $(which trash-restore)
distrobox-export -b $(which trash-rm)
distrobox-export -b $(which zoxide)
```

## Set up Arch box

This box will handle bleeding edge packages, and packages unavailable in OpenSUSE.

Create a new Arch distrobox, and install paru:

```
cd ~
mkdir gits
cd gits
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

Then install these pacman packages:

```
sudo pacman -S --needed bat fastfetch neovim python base-devel rustup yazi
rustup default stable
```

And then install AUR packages:

```
paru -S <none right now>
```

Then export:

```
distrobox-export -b $(which bat)
distrobox-export -b $(which cargo)
distrobox-export -b $(which lolcat)
distrobox-export -b $(which rustup)
distrobox-export -b $(which yazi)
distrobox-export -b $(which ya)
```

## Get FL Studio working

Based on: https://github.com/Torbuntu/fl-studio-linux-setup

In Bottles:
1. Preferences >> General >> Advanced, enable pre-release versions
2. Preferences >> Runners, install kron4ek-wine 11.21 or newer
3. Preferences >> DLL Components, install DXVK and VKD3D if not already
4. Create a bottle (top left button) with Kron4ek
5. Once created, open its Settings >> Options >> Dependencies, select `allfonts`
6. Settings >> Options >> Settings >> Compatibility, Windows Version 11
7. Place the msgothic.tcc (contained in the documents/ in this repo) at `C:/windows/Fonts`
8. Run the FL Studio executable, skipping the 64-bit FL and FL Cloud plugins
9. Restart Bottles and run again if it won't start after its installation process
10. After running FL, Settings >> MIDI Settings, disable all PipeWire entries labeled FAIL
11. Optional: Three dots next to FL64, Add Desktop Entry (name it FL Studio)
12. Sign in with credentials instead of web (there's a little tab switcher)
13. Optional: Use Flatseal to add xdg-music filesystem entry plus others to Bottles


## |OPTIONAL| Set Noctalia Greeter theme

If you want to sync your Noctalia Greeter theme, run this once (I don't):

```
sudo noctalia-greeter-apply-appearance --setup-system
```

## To-Do

Needed packages:
- consider removing yazi and ouch
- fix lolcat (doesn't work properly outside of box right now)
- pipes.sh
- satty??? maybe find an alternative

Needed flatpaks:
- file usage analyzer: org.gnome.baobab
- obs: com.obsproject.Studio
- iso flashing: io.gitlab.adhami3310.Impression
- wine or bottles: com.usebottles.bottles

