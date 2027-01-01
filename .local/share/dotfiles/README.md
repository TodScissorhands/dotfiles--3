# Machine setup inventory

`packages/pacman-explicit.txt` is the explicit official-package list. Install it on a fresh Arch system with:

```bash
sudo pacman -S --needed - < packages/pacman-explicit.txt
```

`packages/aur-explicit.txt` lists explicit AUR packages; install them with `yay -S --needed - < packages/aur-explicit.txt` after installing `yay`.

This repository intentionally excludes credentials, browser/editor profiles, caches, package caches, game data, and application databases.

## Fresh machine setup

The repository is a bare Git repo at `~/.dotfiles` with `$HOME` as its work tree. Several configs hardcode `/home/tod`, so adjust those paths if the username differs.

### 1. Check out the dotfiles

```bash
git clone --bare https://github.com/TodScissorhands/dotfiles--3.git ~/.dotfiles
dot() { git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" "$@"; }
dot remote rename origin dotfiles3
dot config remote.dotfiles3.fetch '+refs/heads/*:refs/remotes/dotfiles3/*'
dot config status.showUntrackedFiles no
dot fetch dotfiles3
dot branch --set-upstream-to=dotfiles3/main main
dot checkout main
```

Checkout refuses to overwrite existing files; move any it lists out of the way and run it again. Then install the packages above from `~/.local/share/dotfiles`.

### 2. Install tools outside the package lists

`oniri` is in the official repositories, but `oniri.service` expects it in `~/.local/bin`:

```bash
sudo pacman -S --needed oniri
ln -s /usr/bin/oniri ~/.local/bin/oniri
```

`nirius` and `niriusd` go in `~/.cargo/bin`:

```bash
rustup default stable
cargo install --locked nirius
```

pywal16 provides `wal`; `wallpaper-prewarm.py` also uses its pipx environment directly:

```bash
pipx install pywal16
```

Install the Yazi plugins listed in `package.toml`:

```bash
ya pkg install
```

### 3. Recreate untracked symlinks

```bash
ln -s ~/.cache/wal/yazi-theme.toml ~/.config/yazi/theme.toml
for f in package.toml plugins theme.toml yazi.toml; do
    ln -s ~/.config/yazi/"$f" ~/.config/yazi-wallpaper/"$f"
done
```

### 4. Set up user services

SwayNC replaces Mako, so mask Mako to keep it from claiming notifications:

```bash
systemctl --user daemon-reload
systemctl --user mask mako.service
systemctl --user enable swaync.service xdg-desktop-portal-termfilechooser.service mpd.service mpd-mpris.service
```

Niri starts `oniri`, `nirius` and `niri-pip-follow` itself, so they do not need enabling.

### 5. Generate the colors

Log in to Niri and choose a wallpaper with `Mod+Alt+W`. This generates the theme files in `~/.cache/wal` that several configs include.

## Alienware 15 (DA15260)

The `alienware` branch targets this laptop. The package lists came from an AMD HP laptop, so skip its AMD and fingerprint packages:

- AMD: `amd-ucode`, `amdgpu_top`, `lib32-vulkan-radeon`, `vulkan-radeon`, `xf86-video-amdgpu`
- HP fingerprint reader: `fprintd` (official), `libfprint-tod` and `synaptics-00e7-fpdrv` (AUR)

```bash
cd ~/.local/share/dotfiles
grep -vxE 'amd-ucode|amdgpu_top|(lib32-)?vulkan-radeon|xf86-video-amdgpu|fprintd' packages/pacman-explicit.txt | sudo pacman -S --needed -
grep -vxE 'libfprint-tod|synaptics-00e7-fpdrv' packages/aur-explicit.txt | yay -S --needed -
```

Waybar uses GeistMono Nerd Font, which is not in the package lists:

```bash
sudo pacman -S --needed otf-geist-mono-nerd
```

Install the two system files. `alienware.conf` sets `alienware_wmi` options that force platform profile and fan/temperature sensor support. `90-platform-profile.rules` lets the `wheel` group change profiles without a password, which `Mod+F7`/`F8`/`F9` need.

```bash
sudo install -m644 ~/.local/share/dotfiles/system/alienware.conf /etc/modprobe.d/
sudo install -m644 ~/.local/share/dotfiles/system/90-platform-profile.rules /etc/udev/rules.d/
```

Reboot to apply both.
