#!/usr/bin/env bash
# Exécuté dans le chroot à la fin du build (mkarchiso), après l'installation des paquets.
set -euo pipefail

# Agent PolicyKit retiré : son entrée d'autostart du paquet est supprimée.
# Il exige une session logind, absente du bureau d'administration (voir docs/problemes-connus.md).
# Ne pas la mettre dans airootfs : pacman refuse un fichier déjà présent à l'installation.
rm -f /etc/xdg/autostart/polkit-kde-authentication-agent-1.desktop
