# SapphireOS

Here's the instructions for setting up SapphireOS (the way I do).

## Installing SapphireOS itself

Install Fedora Silverblue, then follow the instructions for [installing SapphireOS](https://github.com/opossalite/sapphireos).

Stay on GNOME for now until otherwise stated.

## Initial boot

Log into Firefox at this time for easier browsing.

Switch to zsh:

```
chsh -s $(which zsh)
```

Change hostname (customize this):

```
sudo hostnamectl set-hostname CyberDimension03e
```

Generate SSH keys (do one key with _psilocybin suffix and another with _mescaline suffix):

```
ssh-keygen
```

## Set up distroboxes

### OpenSUSE box

This box will handle stable packages that don't need to be bleeding edge.

Create a new OpenSUSE distrobox:

```
distrobox create --image registry.opensuse.org/opensuse/tumbleweed:latest --name emerald
```

Then install these packages:

```
sudo zypper in cmatrix cowsay duf fzf git htop mpv neovim no-more-secrets nodejs npm ouch python3 stow trash-cli zoxide
```

Then export them:

```
distrobox-export --app "mpv"
distrobox-export -b $(which cmatrix)
distrobox-export -b $(which cowsay)
distrobox-export -b $(which duf)
distrobox-export -b $(which fzf)
distrobox-export -b $(which htop)
distrobox-export -b $(which mpv)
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

### Arch box

This box will handle bleeding edge packages, and packages unavailable in OpenSUSE.

Create a new Arch distrobox:

```
distrobox create --image docker.io/library/archlinux:latest --name diamond
```

Then install these pacman packages:

```
sudo pacman -S --needed bat fastfetch git neovim python base-devel rustup yazi
rustup default stable
```

Then install paru:

```
cd ~
mkdir gits
cd gits
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

And then install these AUR packages:

```
paru -S <none right now>
```

Then export:

```
distrobox-export -b $(which bat)
distrobox-export -b $(which cargo)
distrobox-export -b $(which rustup)
distrobox-export -b $(which yazi)
distrobox-export -b $(which ya)
```

## Set up configs

Clone this repo to `Projects/`:

```
git clone git@github.com:opossalite/linuxfiles.git
```

Then stow with the script provided:

```
./stow.sh
```

Then install the zsh plugins with the script provided:

```
./zsh-plugin-install.sh
```

## Switch to Umbriel

At this time, you can now log out and switch over to Umbriel

## Logging in

Log into tailscale:

```
tailscale login
```

Then log into nextcloud.

## Fix Flatpak issues

### Symlink access

Flatpaks have issues accessing symlinks, so the end location needs to be added.

For terminal only, do this (ADJUST to your repository location AND to your user's name):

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

## Post setup

Now let's just make the desktop a little more usable.

### Switch icon theme

Use this command:

```
gsettings set org.gnome.desktop.interface icon-theme 'Gruvbox-Plus-Dark'
```

### Install Umbriel link opening

Use the script:

```
./install-umbriel-open-url.sh
```
























## Optional: Fix greeter scaling

Edit `/var/lib/noctalia-greeter/greeter.toml` with sudo privileges and add:

```
[output]
scale = 1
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
- lolcat
- pipes.sh

Needed flatpaks:

- org.kde.kid3

