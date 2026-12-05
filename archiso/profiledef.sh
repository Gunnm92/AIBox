#!/usr/bin/env bash
# shellcheck disable=SC2034
# Profil aibox : système live CachyOS chargé entièrement en RAM.

iso_name="aibox"
iso_label="AIBOX_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="aibox"
iso_application="aibox"
# Version donnée par build.sh (AAAA.MM.JJ.HHMM-<commit>, unique à chaque build) ;
# à défaut, la date seule.
iso_version="${AIBOX_VERSION:-$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)}"
install_dir="aibox"
bootmodes=('uefi.grub')
pacman_conf="pacman.conf"

# EROFS lz4hc : l'image est bloquée en RAM (copytoram), la compression réduit
# cette part ; la décompression lz4 est négligeable.
airootfs_image_type="erofs"
airootfs_image_tool_options=('-zlz4hc,12' '-Eztailpacking')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '-19')

# copytoram (y : image copiée en RAM, clé retirable ; n : dépannage) est donné
# par chaque entrée du menu (grub/grub.cfg), pas ici.
# cow_spacesize=1G : plafond des écritures dans le système.
kernel_params_x86_64="cow_spacesize=1G ttm.pages_limit=28835840 ttm.page_pool_size=4194304"

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-wheel"]="0:0:440"
  ["/usr/local/bin/steamos-session-select"]="0:0:755"
  ["/usr/local/bin/aibox"]="0:0:755"
  ["/usr/lib/ds5dongle/ds5dongle-loopback-stop"]="0:0:755"
  ["/usr/local/sbin/aibox-setup-disk"]="0:0:755"
  ["/usr/local/lib/aibox/"]="0:0:755"
  # NetworkManager refuse un script dispatcher qui n'est pas exécutable par root.
  ["/etc/NetworkManager/dispatcher.d/50-aibox-wifi-secours"]="0:0:755"
  # Venv de Selkies (build.sh) : mkarchiso ne garde pas les droits des fichiers
  # copiés, ses scripts seraient en 644 (build d'essai du 27/11/2026).
  ["/opt/selkies/bin/"]="0:0:755"
  # Moonshine (archive moonshine-ds, build.sh) : même raison.
  ["/usr/bin/moonshine"]="0:0:755"
  ["/usr/bin/moonshine-gamescope"]="0:0:755"
  ["/etc/aibox/web.htpasswd"]="1000:1000:600"
  ["/etc/aibox/web-tls.key"]="1000:1000:600"
  ["/etc/aibox/nas.cred"]="0:0:600"
)
