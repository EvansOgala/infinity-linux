#!/usr/bin/env bash
set -euo pipefail

# --- SilentSDDM Git Setup ---
THEME_DIR="/usr/share/sddm/themes/silent"
rm -rf "$THEME_DIR"
git clone --depth 1 https://github.com/uiriansan/SilentSDDM.git "$THEME_DIR"
rm -rf "$THEME_DIR/.git"
cp -r "$THEME_DIR/fonts/"* /usr/share/fonts/
chmod -R 755 "$THEME_DIR"

# Configure SDDM drop-in with required QML2_IMPORT_PATH & virtual keyboard
mkdir -p /etc/sddm.conf.d
cat <<EOF > /etc/sddm.conf.d/theme.conf
[General]
InputMethod=qtvirtualkeyboard
GreeterEnvironment=QML2_IMPORT_PATH=/usr/share/sddm/themes/silent/components/,QT_IM_MODULE=qtvirtualkeyboard

[Theme]
Current=silent
EOF

# Chaotic-AUR Setup
pacman-key --init
pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
pacman-key --lsign-key 3056513887B78AEB
pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
cat >> /etc/pacman.conf <<EOF
[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist
EOF
pacman -Syu --noconfirm

# User skeleton & services
cp -rT /etc/skel /home/live
chown -R 1010:1010 /home/live
systemctl disable plasmalogin 2>/dev/null || true
systemctl enable bluetooth
systemctl enable sddm

# Flatpak Fixes
flatpak remote-delete --force flathub 2>/dev/null || true
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
curl -fsSL https://dl.flathub.org/repo/flathub.gpg -o /tmp/flathub.gpg
flatpak remote-modify --gpg-import=/tmp/flathub.gpg flathub
rm -f /tmp/flathub.gpg

flatpak install -y flathub org.gtk.Gtk3theme.adw-gtk3 org.gtk.Gtk3theme.adw-gtk3-dark
plymouth-set-default-theme -R infinity-bgrt
dconf update

# --- SilentSDDM Aesthetic Customization ---
USER_CONF="/usr/share/sddm/themes/silent/theme.conf"

cat <<EOF > "$USER_CONF"
[General]
# Color Scheme (options: catppuccin, nord, everforest, gruvbox, default, etc.)
color_scheme="catppuccin"

# Layout Style (options: Left, Center, Right)
layout_style="Center"

# Background type (options: color, image, animated)
background_type="image"

# Path to the default background image inside the ISO filesystem
background_path="/usr/share/backgrounds/default.jpg"

# Custom greeting text
greeting_text="Welcome to Infinity Linux!"
EOF
