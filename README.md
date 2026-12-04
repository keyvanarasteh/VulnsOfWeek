<div align="center">

# VulnsOfWeek

Haftanın güvenlik haberlerini başlıktan kaynağa kadar inceleyen, Türkçe notlar.<br>
Her konu basitten zora dört seviyede anlatılır.

[![Lisans](https://img.shields.io/badge/lisans-MIT-blue?style=for-the-badge)](LICENSE)
[![Konu](https://img.shields.io/badge/konu-5-257de0?style=for-the-badge)](#konular)

</div>

## Konular

| # | Konu | Kısa cevap |
|:--|:--|:--|
| [01](01-rsa-2048-ve-claude-iddiasi/) | **RSA-2048 kırıldı mı? Claude iddiası** | Hayır. Anthropic'in 30 Kasım 2026 makaleleri RSA'yı değil, kuantum sonrası şifrelerin dayandığı yapılı kafesleri ele alıyor ve saldırı pratikte uygulanamaz. RSA-2048'i HTTPS sertifikalarında, SSH'ta, VPN'de ve Telegram'ın anahtar kurulumunda kullanıyoruz; WhatsApp mesaj şifrelemesinde kullanılmıyor. |
| [02](02-post-quantum-sifreleme/) | **Post-quantum şifreleme** | Signal (PQXDH + SPQR) ve iMessage (PQ3) kullanıyor. WhatsApp ve Telegram'da belgelenmiş PQ mesaj şifrelemesi yok. Tarayıcılar ve OpenSSH hibrit ML-KEM'i varsayılan yaptı. |
| [03](03-linux-netfilter-ipv6-bypass/) | **Linux Netfilter IPv6 firewall atlatma (CVE-2026-139281)** | Kritik (9.1). Linux tabanlı firewall'lar, Docker/Kubernetes, OpenWrt etkilenir. pfSense ve OPNsense (FreeBSD + pf) etkilenmez. Çözüm: çekirdek güncellemesi. |
| [04](04-aes-ve-rsa-simetrik-asimetrik/) | **"AES-2048" var mı? AES ve RSA** | Yok. AES yalnızca 128/192/256 bit. RSA-2048 ≈ 112 bit güvenlik, AES-128'den zayıf. Kuantum RSA'yı kırar, AES-256'yı yalnızca yarıya indirir. |
| [05](05-laptop-koruma/) | **Ortak ağda laptop koruması** | Bağlantıyı koparmadan geçici `nftables` kuralı (`koruma.sh`), ardından IPv6, UFW, Docker portları ve parolalar. |

## İnfografikler

Tek dosyalık, internetsiz çalışan hareketli HTML sayfaları. Repoyu indirip tarayıcıda açın.

<table>
<tr>
<td width="50%"><a href="01-rsa-2048-ve-claude-iddiasi/infografik.html"><img src="docs/media/01.png" alt="01 numaralı infografik"></a><br><b>01 · RSA kırıldı mı?</b></td>
<td width="50%"><a href="02-post-quantum-sifreleme/infografik.html"><img src="docs/media/02.png" alt="02 numaralı infografik"></a><br><b>02 · Post-quantum</b></td>
</tr>
<tr>
<td width="50%"><a href="03-linux-netfilter-ipv6-bypass/infografik.html"><img src="docs/media/03.png" alt="03 numaralı infografik"></a><br><b>03 · IPv6 bypass</b></td>
<td width="50%"><a href="04-aes-ve-rsa-simetrik-asimetrik/infografik.html"><img src="docs/media/04.png" alt="04 numaralı infografik"></a><br><b>04 · AES ve RSA</b></td>
</tr>
</table>

## Seviyeler

1. **Ne oldu?** Haber başlığı ve gerçek
2. **Arka plan** Gereken temel kavramlar
3. **Nasıl çalışıyor?** Teknik mekanizma
4. **Derinlik** Kimler etkileniyor, ne yapmalı, tartışmalı noktalar

## Katkı

Hata, eksik kaynak ya da yeni haftanın konusu için issue veya PR açın. Her iddia bir kaynağa bağlanmalı.

## Hazırlayan

**Keyvan Arasteh** · [github.com/keyvanarasteh](https://github.com/keyvanarasteh)

## Lisans

[MIT](LICENSE) © 2026 Keyvan Arasteh
