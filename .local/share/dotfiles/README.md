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

### 6. Install the SDDM login theme

`system/sddm/` holds the `tronlegacy-niri` theme and the `/etc/sddm.conf.d` file that selects it. It is a Qt 5 theme, so it needs the Qt 5 packages as well as SDDM:

```bash
cd ~/.local/share/dotfiles/system/sddm
sudo pacman -S --needed sddm qt5-declarative qt5-quickcontrols2
sudo cp -r themes/tronlegacy-niri /usr/share/sddm/themes/
sudo install -Dm644 -t /etc/sddm.conf.d sddm.conf.d/tronlegacy-sway.conf
sudo systemctl enable sddm.service
```

The background is `/home/tod/.cache/current_lock.png`, a symlink that is not in this repository. Change `wallpaper` in `Main.qml` if the username differs. The `sddm` user must be able to reach the image, which needs execute permission on the home and cache directories:

```bash
chmod o+x ~ ~/.cache
```

Preview the theme without logging out:

```bash
sddm-greeter --test-mode --theme /usr/share/sddm/themes/tronlegacy-niri
```

### 7. Install the Plymouth boot theme (optional)

`system/plymouth/tod-boot/` holds the `tod-boot` theme. Its `logo.png` is not in this repository, so add one first; the script scales it to 240x212.

```bash
cd ~/.local/share/dotfiles/system/plymouth
sudo pacman -S --needed plymouth
sudo cp -r tod-boot /usr/share/plymouth/themes/
sudo cp /path/to/logo.png /usr/share/plymouth/themes/tod-boot/logo.png
```

Add `plymouth` after `udev` in `HOOKS` in `/etc/mkinitcpio.conf`, and add `quiet splash` to the kernel command line in the bootloader config. Then select the theme and rebuild the initramfs:

```bash
sudo plymouth-set-default-theme -R tod-boot
```
