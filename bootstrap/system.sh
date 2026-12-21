#!/usr/bin/env bash
# One-time, root-level setup for this Debian 13 box: dev tools + minimal homelab.
# Read it before running. Every section is safe to re-run.
#
#   sudo ~/dotfiles/bootstrap/system.sh              # everything below except "headless"
#   sudo ~/dotfiles/bootstrap/system.sh samba ssh    # just these sections
#
# Sections: dev power updates storage samba jellyfin tailscale firewall ssh headless
set -euo pipefail

[ "$EUID" -eq 0 ] || { echo "Run me with sudo:  sudo $0 $*"; exit 1; }
U="${SUDO_USER:-}"; [ -n "$U" ] && [ "$U" != root ] || { echo "Run with sudo from your normal user, not as root."; exit 1; }
H="$(getent passwd "$U" | cut -d: -f6)"
SHARE=/srv/share
say() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
todo=()   # things only you can finish, printed at the end

# ---------------------------------------------------------------------------
s_dev() {
  say "Developer tools from Debian"
  apt-get update
  apt-get install -y \
    git gh git-lfs curl wget unzip build-essential pkg-config python3-venv \
    zsh zsh-autosuggestions zsh-syntax-highlighting tmux mosh stow \
    fzf ripgrep fd-find bat eza zoxide btop fastfetch tealdeer git-delta jq direnv \
    kitty wl-clipboard bubblewrap socat
  sudo -u "$U" git lfs install --skip-repo >/dev/null || true
  if [ "$(getent passwd "$U" | cut -d: -f7)" != /usr/bin/zsh ]; then
    chsh -s /usr/bin/zsh "$U"; echo "Login shell for $U is now zsh (takes effect next login)."
  fi
}

s_power() {
  say "Never sleep (a server must stay awake)"
  systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
  # Wi-Fi power saving adds lag and drops; turn it off (applies after reconnect/reboot)
  mkdir -p /etc/NetworkManager/conf.d
  printf '[connection]\nwifi.powersave = 2\n' > /etc/NetworkManager/conf.d/wifi-powersave-off.conf
}

s_updates() {
  say "Automatic security updates"
  apt-get install -y unattended-upgrades apt-listchanges
  echo 'unattended-upgrades unattended-upgrades/enable_auto_updates boolean true' | debconf-set-selections
  dpkg-reconfigure -f noninteractive unattended-upgrades
}

s_storage() {
  say "Shared folders in $SHARE"
  groupadd -f media
  usermod -aG media "$U"
  mkdir -p "$SHARE"/files "$SHARE"/media/{movies,shows,music}
  chown -R "$U":media "$SHARE"
  chmod -R u=rwX,g=rwX,o=rX "$SHARE"
  find "$SHARE" -type d -exec chmod g+s {} +   # new files inherit the media group
  todo+=("Log out and back in once so your user picks up the 'media' group.")
}

s_samba() {
  s_storage
  say "Samba (Windows/Mac/phone file sharing)"
  apt-get install -y samba
  local conf=/etc/samba/smb.conf
  [ -f "$conf.orig" ] || cp "$conf" "$conf.orig"
  if ! grep -q 'homelab-hardening' "$conf"; then
    sed -i '/^\[global\]/a \   # homelab-hardening\n   server min protocol = SMB2_10\n   server smb encrypt = desired\n   map to guest = never\n   load printers = no' "$conf"
  fi
  if ! grep -q '^\[share\]' "$conf"; then
    cat >> "$conf" <<EOF

[share]
   comment = Homelab files
   path = $SHARE
   valid users = @media
   read only = no
   browseable = yes
   force group = media
   create mask = 0664
   directory mask = 2775
EOF
  fi
  testparm -s "$conf" >/dev/null
  systemctl enable --now smbd
  systemctl restart smbd
  if ! pdbedit -L 2>/dev/null | grep -q "^$U:"; then
    echo "Set a Samba password for $U (this is what other devices will ask for):"
    smbpasswd -a "$U" || todo+=("Set your Samba password:  sudo smbpasswd -a $U")
  fi
}

s_jellyfin() {
  s_storage
  say "Jellyfin media server"
  apt-get install -y extrepo
  extrepo enable jellyfin
  apt-get update
  apt-get install -y jellyfin
  usermod -aG media,render jellyfin   # read your media, use the Intel GPU for transcoding
  systemctl restart jellyfin
  todo+=("Open http://$(hostname -I | awk '{print $1}'):8096 and run the Jellyfin setup wizard.")
}

s_tailscale() {
  say "Tailscale (private access from anywhere, no open ports)"
  if ! command -v tailscale >/dev/null; then
    curl -fsSL https://tailscale.com/install.sh | sh
  fi
  todo+=("Join your tailnet:  sudo tailscale up   (open the link it prints and sign in)")
  todo+=("In the Tailscale admin console, disable key expiry for this machine.")
}

s_firewall() {
  say "Firewall: allow only your home network and Tailscale"
  apt-get install -y ufw
  local ifc lan
  ifc="$(ip route show default | awk '{print $5; exit}')"
  lan="$(ip -4 route show dev "$ifc" scope link | awk '{print $1; exit}')"
  echo "Home network detected: $lan on $ifc"
  ufw default deny incoming
  ufw default allow outgoing
  ufw allow from "$lan" to any port 22 proto tcp comment 'SSH from LAN'
  ufw allow from "$lan" to any port 60000:61000 proto udp comment 'mosh from LAN'
  ufw allow from "$lan" to any port 445 proto tcp comment 'Samba from LAN'
  ufw allow from "$lan" to any port 8096 proto tcp comment 'Jellyfin from LAN'
  ufw allow from "$lan" to any port 7359 proto udp comment 'Jellyfin discovery'
  ufw allow in on tailscale0 comment 'everything over Tailscale'
  ufw --force enable
  ufw status verbose
}

s_ssh() {
  say "SSH: keys only, no root login"
  local keys="$H/.ssh/authorized_keys"
  if [ -s "$keys" ]; then
    cat > /etc/ssh/sshd_config.d/10-hardening.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
EOF
    sshd -t && systemctl reload ssh
    echo "Password login is off. Keep this session open and test a new SSH login first."
  else
    echo "No SSH key found in $keys, so password login stays ON (otherwise you'd be locked out)."
    todo+=("Add your laptop's SSH key (ssh-copy-id), then re-run:  sudo $0 ssh")
  fi
}

s_headless() {
  say "Boot to console; start the desktop with: sudo systemctl start sddm"
  systemctl set-default multi-user.target
}

# ---------------------------------------------------------------------------
all=(dev power updates storage samba jellyfin tailscale firewall ssh)
run=("$@"); [ ${#run[@]} -gt 0 ] || run=("${all[@]}")
for s in "${run[@]}"; do
  declare -F "s_$s" >/dev/null || { echo "Unknown section: $s"; exit 1; }
  "s_$s"
done

say "Done"
if [ ${#todo[@]} -gt 0 ]; then
  echo "Left for you:"; printf '  - %s\n' "${todo[@]}" | awk '!seen[$0]++'
fi
