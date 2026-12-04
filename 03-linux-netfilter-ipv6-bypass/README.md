# 03 · Linux Netfilter IPv6 firewall atlatma (CVE-2026-139281)

**▶ [Hareketli infografik](infografik.html)** (GitHub kodu gösterir; repoyu indirip tarayıcıda açın)

![03 infografik önizlemesi](../docs/media/03.png)

> **Kısa cevap:** Linux çekirdeğinin bağlantı takibindeki (conntrack) IPv6 parça birleştirme kodunda 21 yıllık bir hata. Uzaktaki bir saldırgan, özel hazırlanmış IPv6 parçalarıyla **durum tabanlı (stateful) IPv6 firewall kurallarını atlatabiliyor**. CVSS 3.1: **9.1 (Kritik)**. **pfSense etkilenmez**, çünkü Linux değil FreeBSD üzerinde çalışır ve Netfilter değil **pf** kullanır. Çözüm: çekirdeği güncelle ve yeniden başlat.

---

## Seviye 1 · Ne oldu?

| | |
|:--|:--|
| **CVE** | CVE-2026-139281 |
| **Bileşen** | Netfilter → `nf_conntrack` → IPv6 parça birleştirme (`net/ipv6/netfilter/nf_conntrack_reasm.c`) |
| **Etki** | IPv6 firewall kurallarını atlatma. Kimlik bilgisi ve kullanıcı etkileşimi gerekmez. |
| **Yaş** | Linux 2.6.15'ten (Ocak 2006) beri |
| **Bulan** | Jérémy Jean, ANSSI (Fransa siber güvenlik ajansı) |
| **Takvim** | Yama listeye 22 Ağustos'ta gönderildi → 1 Kasım 7.4-rc1'e girdi → CVE 30 Kasım 2026'da yayımlandı → Red Hat RHSA-2026:107608 (3 Aralık) |

**Benzetme:** Kapıdaki güvenlik görevlisi (conntrack) zarfın üstünde "Muhasebe" yazdığını görüyor ve içeri alıyor. Ama zarf içeride açılınca "Sunucu Odası"na gidiyor. Görevli ile postacı aynı zarfı farklı okuyor.

### Sunucu ele geçiriliyor mu?

**Hayır.** Bu açık yalnızca **firewall kuralını atlatır**: kod çalıştırma, root olma ya da konteynerden kaçış yok. "Linux sunucuları etkilenebilir" denmesinin sebebi, sunucunun kendi firewall'unun (`ufw`, `firewalld`, `nftables`) da Netfilter kullanmasıdır.

| Durum | Sonuç |
|:--|:--|
| Servis **parolasız** ve yalnızca firewall ile korunuyor | Saldırgan ulaşabilirse veriyi okuyabilir veya değiştirebilir. Asıl tehlike bu. |
| Serviste **kimlik doğrulama** var | Porta ulaşsa da parolayı bilmesi gerekir. |
| Servis yalnızca `127.0.0.1` / `::1` dinliyor | Dışarıdan bu yolla ulaşılması beklenmez. |

**Saldırının işlemesi için birlikte gerekenler:** yamasız çekirdek, **global IPv6 adresi** ve dışarıdan ulaşabilen IPv6 parçaları, bağlantı takibi kullanan kurallar (`ct state` / `conntrack`), IPv6'da dinleyen ve yalnızca firewall'a güvenen bir servis.

Okunan kaynaklarda yalnızca **UDP** örneği gösteriliyor; çalışan bir TCP örneği doğrulanmadı. 4 Aralık 2026 itibarıyla bilinen bir gerçek saldırı veya herkese açık exploit bildirilmemişti.

```bash
ip -6 addr show scope global     # global IPv6 var mı?
sudo ss -6 -tulpn                # IPv6'da hangi servisler dinliyor?
sudo nft list ruleset | grep -E "ct state|conntrack"
uname -r                         # çekirdek sürümü
```

## Seviye 2 · Arka plan: Netfilter, conntrack, IPv6 parçaları

- **Netfilter:** Linux çekirdeğindeki paket filtreleme altyapısı. `iptables`, `ip6tables`, `nftables`, `firewalld`, `ufw` hepsi bunun üstünde çalışan arayüzlerdir.
- **conntrack (bağlantı takibi):** "Bu paket kurulmuş bir bağlantıya mı ait?" bilgisini tutar. `ct state established,related accept` gibi kurallar buna dayanır. Bağlantıyı bir **5'li (tuple)** ile tanır: kaynak IP, hedef IP, protokol, kaynak port, hedef port.
- **IPv6 uzantı başlıkları (extension headers):** IPv6 başlığı ile TCP/UDP arasında zincir hâlinde dizilen ek başlıklar (Hop-by-Hop, Routing, Destination Options, **Fragment**...). Her biri "sonraki başlık" (Next Header) alanıyla bir sonrakini gösterir.
- **Parçalama (fragmentation):** Büyük bir paket parçalara bölünür. Firewall portlara bakabilmek için önce parçaları **birleştirir** (`nf_defrag_ipv6`), sonra karar verir.

## Seviye 3 · Hata nasıl çalışıyor?

1. Birleştirme sırasında `find_prev_fhdr()` yardımcı fonksiyonu, Fragment başlığından hemen önceki başlığın "Next Header" alanının pakette **kaçıncı baytta** olduğunu hesaplar.
2. Bu bayt konumu, **`int` yerine `u8`** (0-255 arası tutabilen 8 bitlik tür) bir değişkende tutuluyordu.
3. Saldırgan, uzantı başlıklarını uzatarak bu konumu **255'in ötesine** iter → **tamsayı taşması**: değer başa sarar (ör. 260 → 4).
4. Çekirdek birleştirme sırasında **yanlış baytı** değiştirir. Sonuç: conntrack paketi bir hedefe ait sanırken ağ yığını onu başka yere teslim eder.
5. CVE kaydındaki örnek: iki parçalı bir paket conntrack'te **UDP 53 (DNS)** olarak görünüyor, ama yük aslında **UDP 9999**'a ulaşıyor. "Yalnızca 53'e izin ver" kuralı, kapalı olması gereken 9999'u açmış oluyor.

```
Saldırgan ──IPv6 parçaları (uzun uzantı başlığı zinciri)──▶ Linux firewall
                                                     conntrack: "UDP/53, izin" ✅
                                                     ağ yığını:  "UDP/9999'a teslim" 💥
```

Neden 21 yıl fark edilmedi? Normal trafikte uzantı başlıkları birkaç düzine bayttır. 255 baytı aşan bir zincir neredeyse yalnızca kasıtlı olarak üretilir.

## Seviye 4 · Kim etkileniyor? pfSense?

### Etkilenebilir (Linux + IPv6 + conntrack)

| Sistem | Neden |
|:--|:--|
| Linux sunucu ve masaüstleri (Ubuntu, Debian, RHEL, Fedora, **Kali**...) | `ip6tables` / `nftables` / `firewalld` / `ufw` ile durum tabanlı IPv6 kuralları |
| Linux tabanlı router/firewall dağıtımları: **OpenWrt**, IPFire, VyOS ve benzerleri | Firewall'ın kendisi Netfilter |
| **Docker**, **Kubernetes** (kube-proxy iptables/nftables modu), LXC | Ağ izolasyonu Netfilter ve conntrack'e dayanır |
| Linux tabanlı ev modemleri, NAS'lar, IoT cihazlar | Çoğu eski çekirdekte, güncellemesi üreticiye bağlı |
| Bulut VM'leri | Yalnızca VM içindeki Linux firewall'a güveniliyorsa. Bulut sağlayıcının güvenlik grupları ayrı katmandır. |

Etki **yalnızca IPv6** içindir. IPv4 trafiği ve IPv6'sı kapalı sistemler bu açıktan etkilenmez.

### Etkilenmez

| Sistem | Neden |
|:--|:--|
| **pfSense** (CE ve Plus) | **FreeBSD** çekirdeği + **pf** firewall. Hatalı kod (`nf_conntrack_reasm.c`) pfSense'te hiç yok. |
| **OPNsense** | Aynı şekilde FreeBSD + pf |
| OpenBSD, macOS (pf), Windows Defender Firewall | Netfilter kullanmazlar |

**pfSense'in artısı:** pfSense varsayılan olarak **scrub** ile parçalanmış paketleri kendi içinde birleştirip sonra filtreler. Linux sunucuların önünde pfSense duruyorsa, dışarıdan gelen bu tür paketin gerçek portu (9999) pfSense'te görülür ve kural izin vermiyorsa düşürülür. Yani pfSense, arkasındaki yamasız Linux makineler için **ek bir savunma katmanı** olabilir. (Bu, pf'in genel davranışından çıkarılmış bir değerlendirmedir; bu CVE için resmî bir Netgate açıklaması görmedik. Yine de içerideki Linux makineleri yamalayın.)

### Çözüm

1. **Çekirdeği güncelle ve yeniden başlat** (asıl çözüm). Düzeltmeyi içeren sürümler:

   | Dal | Düzeltilmiş sürüm |
   |:--|:--|
   | 5.10 | 5.10.275+ |
   | 5.15 | 5.15.226+ |
   | 6.1 | 6.1.193+ |
   | 6.6 | 6.6.163+ |
   | 6.12 | 6.12.119+ |
   | 6.18 | 6.18.65+ |
   | 7.3 | 7.3.6+ |
   | ana dal | 7.4-rc1+ |

   Dağıtımlar yamayı kendi sürüm numaralarına geri taşır (backport). Örn. RHEL 8 için `RHSA-2026:107608`. Kendi dağıtımınızın güvenlik takipçisine bakın.

   ```bash
   # Debian / Ubuntu / Kali
   sudo apt update && sudo apt full-upgrade && sudo reboot
   # RHEL / Alma / Rocky
   sudo dnf update kernel && sudo reboot
   ```

2. **Yama hemen yapılamıyorsa:**
   - Kullanılmıyorsa ilgili arayüzde **IPv6'yı kapat** (Red Hat'in önerdiği geçici önlem):
     ```bash
     sudo sysctl -w net.ipv6.conf.all.disable_ipv6=1
     ```
   - Linux makinelerin önüne **pf tabanlı bir firewall (pfSense/OPNsense)** ya da yamalı bir sınır firewall'u koy.
   - *(Doğrulanmamış, test ederek kullanın)* Parça birleştirmeden **önce** çalışan bir nftables zinciriyle IPv6 parçalarını düşürmek. Meşru parçalı IPv6 trafiğini de (ör. büyük DNS cevapları) keser:
     ```bash
     sudo nft add table ip6 fragguard
     sudo nft add chain ip6 fragguard pre '{ type filter hook prerouting priority -450; }'
     sudo nft add rule ip6 fragguard pre exthdr frag exists drop
     ```

3. **Kontrol et:** [`kontrol.sh`](kontrol.sh) bu makinedeki durumu salt okunur şekilde gösterir.

> **Kali kullanıyorsanız:** Depodaki sürüm numarasını yukarıdaki listeyle karşılaştırın (`apt-cache policy linux-image-amd64`). Listede olmayan bir dal için yamanın geri taşındığını değişiklik notlarından doğrulamadan "güncel" saymayın.

## Yama geldi mi? (4 Aralık 2026)

| Nerede | Durum |
|:--|:--|
| kernel.org | ✅ Düzeltme yayımlandı (sürümler aşağıdaki tabloda) |
| Debian testing / unstable | ✅ `7.3.6-1` ve sonrası |
| Debian 12 / 13 (kararlı) | ❌ Takipçide açık görünüyor |
| RHEL 8 | ✅ `RHSA-2026:107608` |
| Ubuntu | ⏳ İkincil kaynaklara göre desteklenen çekirdeklerde henüz yayımlanmamış |
| Kali (rolling) | ❌ Düzeltmeli bir sürüm doğrulanamadı (görünen en yeni `7.2.15`) |

Bu durum hızla değişir: [Debian takipçisi](https://security-tracker.debian.org/tracker/CVE-2026-139281) · [Ubuntu](https://ubuntu.com/security/CVE-2026-139281)

## IPv6 kapım var mı?

**1. İnternete açık IPv6 adresi ve çıkışı var mı?**
```bash
ip -6 addr show scope global        # boşsa global adres yok
ip -6 route show default            # boşsa IPv6 çıkışı yok
ping -6 -c1 2606:4700:4700::1111    # "Network is unreachable" → IPv6 interneti yok
```
Tarayıcıdan: [test-ipv6.com](https://test-ipv6.com). `fe80::` ile başlayan adres yalnızca yerel ağ içindir, ama aynı Wi-Fi'daki cihazlar size onunla ulaşabilir.

**2. IPv6'da hangi servisler dinliyor?**
```bash
sudo ss -6 -tulpn     # [::] veya * : tüm arayüzler · [::1] : yalnızca bu makine
```

**3. Firewall ne diyor?**
```bash
sudo nft list ruleset
sudo ip6tables -S
```
IPv6 için hiç engelleme kuralı yoksa dinleyen portlar zaten açıktır; atlatılacak bir kural da yoktur.

**4. Dışarıdan doğrula** (yalnızca kendi veya izinli olduğunuz cihazlarda):
```bash
nmap -6 -sT -p 22,80,445,5432 fe80::HEDEF_ADRES%eth0   # %eth0: taramayı yapanın arayüzü
```

## Yerel ağdan (LAN) risk

Global IPv6 adresi olmasa da `fe80::` (link-local) adresiyle **aynı ağ bölümündeki** cihazlar size ulaşabilir (ağ, cihazlar arası erişimi engellemiyorsa). "İnternetten yol yok" demek "risk yok" demek değildir. Aynı servisler çoğu zaman IPv4'te de açıktır.

## UFW kapalıysa bu açık beni etkiler mi?

Bu açık bir **kuralı atlatır**. Gelen trafiği engelleyen bir kural yoksa atlatılacak bir şey de yoktur: **portlar zaten doğrudan açıktır.** Bu daha güvenli değil, daha açık bir durumdur. (Docker gibi araçların kendi kuralları olabilir: `sudo nft list ruleset` ile bakın.)

## Yama yokken nasıl korunurum?

**1. Kullanmadığın servisi durdur** (kapalı porta hiçbir bypass ulaşamaz):
```bash
sudo ss -tulpn
sudo systemctl disable --now SERVIS_ADI
```

**2. Docker portlarını yalnızca bu makineye aç.** Docker'ın yayımladığı portlar UFW kurallarını atlar. `docker-compose.yml` içinde:
```yaml
ports:
  - "127.0.0.1:5432:5432"   # "5432:5432" tüm arayüzlere açar
```
```bash
docker compose up -d        # konteyneri yeni ayarla yeniden oluşturur
```

**3. Ağ arayüzünde IPv6'yı kapat** (bu CVE'nin yolunu o arayüzde kapatır):
```bash
nmcli connection show --active
nmcli connection modify "BAGLANTI_ADI" ipv6.method disabled
nmcli connection up "BAGLANTI_ADI"      # bağlantı kısa süre kopar
# geri almak: ipv6.method auto
```
Bu ayar bağlantı profiline özeldir: başka bir ağa bağlanınca o profil için de yapılmalıdır.

**4. UFW'yi aç** (IPv4 ve kalan arayüzler için):
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
# uzaktan SSH ile bağlıysan ÖNCE izin ver:  sudo ufw allow from GUVENILEN_IP to any port 22 proto tcp
sudo ufw enable
sudo ufw status verbose
```
UFW de bağlantı takibi kullanır; yamasız çekirdekte **IPv6 açık kalırsa** kuralları bu açıkla atlatılabilir. Bu yüzden 3. adımla birlikte uygulayın.

## Kaynaklar

- The Hacker News, [Critical 21-Year-Old Linux Kernel Flaw Lets Attackers Bypass Firewalls with Crafted IPv6 Packets](https://thehackernews.com/2026/12/critical-21-year-old-linux-kernel-flaw.html)
- BleepingComputer, [Critical 21-year-old Linux flaw lets hackers bypass IPv6 firewall rules](https://www.bleepingcomputer.com/news/security/critical-21-year-old-linux-flaw-lets-hackers-bypass-firewall-rules/)
- DEV Community, [A u8 Held the Offset (CVE-2026-139281)](https://dev.to/dohyeontech/a-u8-held-the-offset-how-an-ipv6-fragment-field-split-the-firewalls-tuple-from-the-kernels-12ne)
- Aviatrix, [CVE-2026-139281: 21-Year Linux Kernel Flaw Bypasses IPv6 Firewall Rules](https://aviatrix.ai/threat-research-center/linux-kernel-cve-2026-139281-ipv6-firewall-bypass-netfilter-conntrack/)
- GazeWire, [Patch Status by Distro](https://gazewire.com/technology-innovation/cybersecurity/twenty-year-linux-kernel-flaw-exposes-firewall-bypass-via-ipv6-fragments)
- CIRCL, [CVE-2026-139281 Vulnerability-Lookup](https://cve.circl.lu/vuln/CVE-2026-139281) · Red Hat, [CVE-2026-139281](https://access.redhat.com/security/cve/cve-2026-139281)
- Netgate, [pfSense: Firewall scrub ayarları](https://docs.netgate.com/pfsense/en/latest/config/advanced-firewall-nat.html)

> Not: Sürüm listesi ikincil kaynaklardan derlendi. Üretimde karar vermeden önce kernel.org stable commit'lerini ve dağıtımınızın CVE sayfasını kontrol edin.
