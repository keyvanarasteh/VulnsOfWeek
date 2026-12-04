# 05 · Ortak ağda laptop koruması (bağlantıyı koparmadan)

> **Kısa cevap:** Yama gelmemişken ve canlı bir görüşme sürerken Wi-Fi'ı kapatıp açmadan korunabilirsin: yalnızca **yeni gelen** bağlantıları engelleyen geçici bir `nftables` kuralı ekle. Senin başlattığın bağlantılar (web, görüşme) devam eder.

## Seviye 1 · Risk ne?

Okul, kafe, otel gibi ortak ağlarda aynı ağ bölümündeki cihazlar, bilgisayarında dinleyen servislere ulaşabilir. IPv4 ile de, `fe80::` IPv6 adresiyle de. Hem Wi-Fi hem Ethernet için geçerlidir.

## Seviye 2 · Hemen uygula

```bash
sudo bash koruma.sh ac       # aç
sudo bash koruma.sh durum    # kurallar ve engellenen paket sayacı
sudo bash koruma.sh kapat    # kaldır
```

- Arayüzü yeniden başlatmaz; Wi-Fi/Ethernet kopmaz.
- `wl*`, `en*`, `eth*`, `usb*` arayüzlerini kapsar, sonradan takılan kablo dahil.
- Yeniden başlatınca kalkar.
- Açıkken ağdan sana SSH, VNC, dosya paylaşımı ve ping **gelemez**; IPv6 gelen trafiği tamamen düşer (IPv6 kullanan bir ağda IPv6 erişimin de çalışmaz).
- VPN tünel arayüzlerini kapsamaz.

## Seviye 3 · Neden bu açığa karşı da işe yarar?

[CVE-2026-139281](../03-linux-netfilter-ipv6-bypass/), conntrack'in **port bilgisini** yanlış okumasına yol açar. "Şu porta izin ver" türü kurallar bu yüzden atlatılabilir. Buradaki IPv6 kuralı ise hiçbir porta izin vermez ve porta bakmaz: arayüzden gelen **her IPv6 paketini** düşürür.

Betik, yalıtılmış bir ağ isim alanında denendi: dışarıdan yeni bağlantı ve IPv6 ping engellendi, içeriden dışarıya bağlantı çalıştı, `kapat` sonrası eski hâline döndü. Açığın kendisi ve canlı bir görüşme ile test edilmedi. Sorun olursa `kapat`.

## Seviye 4 · Kalıcı çözüm (görüşme bittikten sonra)

**1. Çekirdeği güncelle** (düzeltme dağıtımına gelince). Asıl çözüm budur.

**2. IPv6'yı bağlantı profillerinde kapat** (hemen kopma yapmaz, sonraki bağlanışta geçerli olur):
```bash
sudo bash koruma.sh kalici
```
Yeni bir ağa veya kabloya ilk kez bağlandıktan sonra tekrar çalıştır.

**3. Kalıcı firewall:**
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
```

**4. Servisleri azalt:** `sudo ss -tulpn` ile bak, kullanmadığını `sudo systemctl disable --now SERVIS` ile durdur.

**5. Docker portlarını yerelde tut.** `"5432:5432"` tüm ağa açar ve UFW bunu korumaz:
```yaml
ports:
  - "127.0.0.1:5432:5432"
```
Yalnızca ilgili servisleri yeniden oluştur: `docker compose up -d --no-deps SERVIS`. Yeniden oluşturmak **eski konteyner loglarını siler**; inceleme gerekiyorsa önce `docker logs KONTEYNER > kayit.log`.

**6. Varsayılan parola bırakma.** Geliştirme veritabanı bile olsa (`postgres/postgres` gibi) ağa açıksa herkes deneyebilir.

**7. Dışarıdan doğrula** (ikinci kendi cihazından):
```bash
nmap -sT -p 22,80,445,5432,5901 LAPTOP_IP
```

## Kaynaklar

- [nftables wiki](https://wiki.nftables.org/)
- [Docker: Packet filtering and firewalls](https://docs.docker.com/engine/network/packet-filtering-firewalls/)
- [Debian güvenlik takipçisi: CVE-2026-139281](https://security-tracker.debian.org/tracker/CVE-2026-139281)
