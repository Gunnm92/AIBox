#!/usr/bin/env bash
# Exécuté dans le chroot à la fin du build (mkarchiso), après l'installation des paquets.
set -euo pipefail

# Agent PolicyKit retiré : son entrée d'autostart du paquet est supprimée.
# Il exige une session logind, absente du bureau d'administration (voir docs/problemes-connus.md).
# Ne pas la mettre dans airootfs : pacman refuse un fichier déjà présent à l'installation.
rm -f /etc/xdg/autostart/polkit-kde-authentication-agent-1.desktop

# Mission Center : débit réseau par processus (nethogs lancé en utilisateur),
# capacités que pose son script « valeurs supplémentaires » (pkexec, perdu au
# redémarrage sinon). La fenêtre de ce script est coupée par
# 90-aibox-missioncenter.gschema.override, compilé ici.
setcap cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep /usr/bin/nethogs
getcap /usr/bin/nethogs | grep -q cap_net_admin
glib-compile-schemas /usr/share/glib-2.0/schemas/
