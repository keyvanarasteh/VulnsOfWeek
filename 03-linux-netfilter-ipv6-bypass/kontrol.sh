#!/usr/bin/env bash
# CVE-2026-139281 için salt okunur durum kontrolü. Hiçbir ayarı değiştirmez.
# Kullanım: bash kontrol.sh

set -u
k=$(uname -r)
echo "Çekirdek: $k"

# Sürüm karşılaştırması: kernel.org düzeltme listesine göre (dağıtım backport'larını göremez)
base=${k%%[-+]*}
IFS=. read -r maj min pat <<<"$base"; pat=${pat:-0}
declare -A fixed=([5.10]=275 [5.15]=226 [6.1]=193 [6.6]=163 [6.12]=119 [6.18]=65 [7.3]=6)
branch="$maj.$min"
if (( maj > 7 || (maj == 7 && min >= 4) )); then
  echo "  → 7.4 ve sonrası: düzeltme ana dalda."
elif [[ -n "${fixed[$branch]:-}" ]]; then
  if (( pat >= fixed[$branch] )); then
    echo "  → $branch dalı için düzeltilmiş sürüm (>= $branch.${fixed[$branch]})."
  else
    echo "  → $branch dalında düzeltme $branch.${fixed[$branch]} ile geldi: büyük olasılıkla AÇIK."
  fi
else
  echo "  → $branch dalı listede yok (desteği bitmiş olabilir): dağıtımın backport edip etmediğini kontrol edin."
fi

echo
if [[ "$(cat /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null)" == "1" ]]; then
  echo "IPv6: kapalı (all) → bu açık uzaktan kullanılamaz."
else
  echo "IPv6: açık. Global adresler:"
  ip -6 addr show scope global 2>/dev/null | awk '/inet6/{print "  " $2}' || true
fi

echo
if [[ -n "$(ip -6 route show default 2>/dev/null)" ]]; then
  echo "IPv6 varsayılan rota: var"
else
  echo "IPv6 varsayılan rota: yok (IPv6 ile internete çıkış yok)"
fi

echo
echo "Tüm arayüzlerde IPv6 dinleyen portlar (program adları için sudo ile çalıştırın):"
ss -6 -tulnH 2>/dev/null | awk '$5 ~ /^(\*|\[::\]):/{n=split($5,a,":"); print "  " $1 "/" a[n]}' | sort -u

echo
echo "Yüklü ilgili modüller:"
lsmod 2>/dev/null | awk '$1 ~ /^(nf_defrag_ipv6|nf_conntrack|nf_tables|ip6_tables)$/{print "  " $1}'
grep -qw nf_defrag_ipv6 /proc/modules 2>/dev/null \
  && echo "  → nf_defrag_ipv6 yüklü: IPv6 parça birleştirme etkin." \
  || echo "  → nf_defrag_ipv6 yüklü görünmüyor (çekirdeğe gömülü olabilir)."

echo
if command -v apt >/dev/null 2>&1; then
  echo "Bekleyen çekirdek güncellemeleri (apt önbelleğine göre):"
  apt list --upgradable 2>/dev/null | grep -E '^linux-image' | sed 's/^/  /' || echo "  yok"
fi
