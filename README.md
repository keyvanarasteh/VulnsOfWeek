<div align="center">

# VulnsOfWeek

Haftanın güvenlik haberlerini başlıktan kaynağa kadar inceleyen, Türkçe notlar.<br>
Her konu basitten zora dört seviyede anlatılır.

[![Lisans](https://img.shields.io/badge/lisans-MIT-blue?style=for-the-badge)](LICENSE)
[![Konu](https://img.shields.io/badge/konu-4-257de0?style=for-the-badge)](#konular)

</div>

## Konular

| # | Konu | Kısa cevap |
|:--|:--|:--|
| [01](01-rsa-2048-ve-claude-iddiasi/) | **RSA-2048 kırıldı mı? Claude iddiası** | Hayır. Anthropic'in 30 Kasım 2026 makaleleri RSA'yı değil, kuantum sonrası şifrelerin dayandığı yapılı kafesleri ele alıyor ve saldırı pratikte uygulanamaz. RSA-2048'i HTTPS sertifikalarında, SSH'ta, VPN'de ve Telegram'ın anahtar kurulumunda kullanıyoruz; WhatsApp mesaj şifrelemesinde kullanılmıyor. |
| [02](02-post-quantum-sifreleme/) | **Post-quantum şifreleme** | Signal (PQXDH + SPQR) ve iMessage (PQ3) kullanıyor. WhatsApp ve Telegram'da belgelenmiş PQ mesaj şifrelemesi yok. Tarayıcılar ve OpenSSH hibrit ML-KEM'i varsayılan yaptı. |
| [03](03-linux-netfilter-ipv6-bypass/) | **Linux Netfilter IPv6 firewall atlatma (CVE-2026-139281)** | Kritik (9.1). Linux tabanlı firewall'lar, Docker/Kubernetes, OpenWrt etkilenir. pfSense ve OPNsense (FreeBSD + pf) etkilenmez. Çözüm: çekirdek güncellemesi. |
| [04](04-aes-ve-rsa-simetrik-asimetrik/) | **"AES-2048" var mı? AES ve RSA** | Yok. AES yalnızca 128/192/256 bit. RSA-2048 ≈ 112 bit güvenlik, AES-128'den zayıf. Kuantum RSA'yı kırar, AES-256'yı yalnızca yarıya indirir. |

## Seviyeler

1. **Ne oldu?** Haber başlığı ve gerçek
2. **Arka plan** Gereken temel kavramlar
3. **Nasıl çalışıyor?** Teknik mekanizma
4. **Derinlik** Kimler etkileniyor, ne yapmalı, tartışmalı noktalar

## Katkı

Hata, eksik kaynak ya da yeni haftanın konusu için issue veya PR açın. Her iddia bir kaynağa bağlanmalı.

## Lisans

[MIT](LICENSE)
