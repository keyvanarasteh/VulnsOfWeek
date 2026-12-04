#!/usr/bin/env bash
# Ortak ağlarda (okul, kafe) laptop için geçici koruma. Wi-Fi/Ethernet bağlantısını KOPARMAZ.
#   sudo bash koruma.sh ac       → korumayı aç (yeniden başlatınca kalkar)
#   sudo bash koruma.sh durum    → kuralları ve engellenen paket sayısını göster
#   sudo bash koruma.sh kapat    → korumayı kaldır
#   sudo bash koruma.sh kalici   → kayıtlı Wi-Fi/Ethernet profillerinde IPv6'yı kapat (sonraki bağlanışta)
set -euo pipefail
T=gecici_koruma
[[ $EUID -eq 0 ]] || { echo "root gerekli: sudo bash $0 ${1:-ac}" >&2; exit 1; }

kurallar() {
  cat <<NFT
table inet $T
delete table inet $T
table inet $T {
  chain disaridan {
    meta nfproto ipv6 counter drop
    ct state established,related accept
    udp sport 67 udp dport 68 accept
    counter drop
  }
  chain input {
    type filter hook input priority -10; policy accept;
    iifname "wl*" jump disaridan
    iifname "en*" jump disaridan
    iifname "eth*" jump disaridan
    iifname "usb*" jump disaridan
  }
  chain forward {
    type filter hook forward priority -10; policy accept;
    iifname "wl*" jump disaridan
    iifname "en*" jump disaridan
    iifname "eth*" jump disaridan
    iifname "usb*" jump disaridan
  }
}
NFT
}

case "${1:-}" in
  ac)     kurallar | nft -f -; echo "Koruma AÇIK: Wi-Fi/Ethernet'ten yeni gelen bağlantılar ve gelen IPv6 engelleniyor." ;;
  kapat)  nft delete table inet $T 2>/dev/null && echo "Koruma kaldırıldı." || echo "Zaten kapalı." ;;
  durum)  nft list table inet $T 2>/dev/null || echo "Koruma kapalı." ;;
  kalici)
    nmcli -t -f UUID,TYPE connection show | while IFS=: read -r uuid type; do
      case "$type" in
        802-11-wireless|802-3-ethernet)
          nmcli connection modify "$uuid" ipv6.method disabled
          echo "IPv6 kapatıldı (sonraki bağlanışta): $(nmcli -g connection.id connection show "$uuid")" ;;
      esac
    done
    echo "Geri almak: nmcli connection modify PROFIL ipv6.method auto" ;;
  *) echo "Kullanım: sudo bash $0 {ac|durum|kapat|kalici}"; exit 1 ;;
esac
