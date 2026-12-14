#!/usr/bin/env bash
set -euo pipefail

# Keep sudo alive for the duration of bootstrap.
sudo -v
echo "$USER ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/dotfiles-bootstrap >/dev/null
sudo chmod 440 /etc/sudoers.d/dotfiles-bootstrap
trap 'sudo rm -f /etc/sudoers.d/dotfiles-bootstrap' EXIT

# Base tooling needed to clone dotfiles and build paru.
sudo pacman -Syu --needed --noconfirm git base-devel chezmoi

# Install paru (AUR helper) if missing.
if ! command -v paru >/dev/null 2>&1; then
  rm -rf /tmp/paru-bin
  git clone https://aur.archlinux.org/paru-bin.git /tmp/paru-bin
  (cd /tmp/paru-bin && makepkg -si --noconfirm)
  rm -rf /tmp/paru-bin
fi

# Clone and apply dotfiles.
if [[ -d ~/code/dotfiles/.git ]]; then
  chezmoi init --apply --source ~/code/dotfiles
else
  chezmoi init --apply --source ~/code/dotfiles jakobtfr/dotfiles
fi

# Install all official + AUR packages.
mapfile -t pkgs < <(grep -Ev '^\s*(#|$)' ~/code/dotfiles/packages-arch.txt)
paru -Syu --needed --removemake "${pkgs[@]}"

# Enable system services.
sudo systemctl enable \
  NetworkManager.service \
  bluetooth.service \
  tailscaled.service \
  ufw.service \
  docker.socket \
  paccache.timer \
  fstrim.timer

sudo usermod -aG docker "$USER"

if [[ "$SHELL" != "$(command -v zsh)" ]]; then
  sudo chsh -s "$(command -v zsh)" "$USER"
fi
