# SapphireOS

Create a new OpenSUSE distrobox, and run this:

```
sudo zypper in bat cmatrix cowsay duf git htop neovim no-more-secrets nodejs npm ouch python3 stow trash-cli yazi zoxide
```

Then:

```
distrobox-export -b $(which bat)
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
distrobox-export -b $(which yazi)
distrobox-export -b $(which zoxide)
```

Create a new Arch distrobox, and run this:

```
sudo pacman -S --needed fastfetch neovim python base-devel rustup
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

Then get the AUR packages:

```
paru -S luciole-git
```

Then:

```
distrobox-export --app luciole
distrobox-export -b $(which cargo)
distrobox-export -b $(which rustup)
```

## To-Do

Needed packages:
- lolcat
- pipes.sh
- satty
- consider gcc and g++ on arch or exporting from it if already installed

Needed flatpaks:
- File usage analyzer

