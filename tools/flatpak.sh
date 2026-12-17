#!/usr/bin/env bash
# Arma dist/sftp-commander-<versión>.flatpak (paquete único, trae GTK4 en el runtime de GNOME).
# Necesita flatpak y, del remoto flathub (en --user): org.flatpak.Builder, org.gnome.Sdk y org.gnome.Platform
# de la versión que diga el manifiesto.
set -euo pipefail
cd "$(dirname "$0")/.."
ID=io.github.reybendg.SftpCommander
VER=$(sed -n 's/^#define VERSION "\(.*\)"/\1/p' src/main.c)
RAMA=$(sed -n "s/^runtime-version: '\(.*\)'/\1/p" flatpak/$ID.yml)
# flatpak-builder del sistema si está; si no, el de Flathub
if command -v flatpak-builder >/dev/null; then FB=(flatpak-builder); else FB=(flatpak run --filesystem=host org.flatpak.Builder); fi
"${FB[@]}" --user --force-clean --install-deps-from=flathub --repo=flatpak/repo \
    --state-dir=flatpak/.flatpak-builder flatpak/build flatpak/$ID.yml
mkdir -p dist
# --runtime-repo: al instalar el paquete, flatpak baja solo el runtime de GNOME desde Flathub
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo \
    flatpak/repo "dist/sftp-commander-$VER.flatpak" $ID
ls -la "dist/sftp-commander-$VER.flatpak"
echo "Runtime: org.gnome.Platform//$RAMA"
