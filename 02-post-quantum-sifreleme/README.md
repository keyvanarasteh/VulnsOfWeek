# 02 · Post-quantum (kuantum sonrası) şifreleme

**▶ [Hareketli infografik](infografik.html)** (GitHub kodu gösterir; repoyu indirip tarayıcıda açın)

![02 infografik önizlemesi](../docs/media/02.png)

> **Kısa cevap:** Mesajlaşmada kuantum sonrası korumayı herkese açık belgeleriyle gösteren iki büyük uygulama var: **Signal** (PQXDH + SPQR "Triple Ratchet") ve **Apple iMessage** (PQ3). **WhatsApp** ve **Telegram** için kullanıcılara ulaşmış, belgelenmiş bir PQ mesaj şifrelemesi yok (Aralık 2026). HTTPS ve SSH tarafında ise hibrit PQ anahtar değişimi zaten varsayılan hâle geldi.

---

## Seviye 1 · Fikir

- Bugünkü açık anahtar şifreleri (RSA, eliptik eğriler) kuantum bilgisayara karşı savunmasız → [01](../01-rsa-2048-ve-claude-iddiasi/).
- **PQC**, kuantum bilgisayarın da hızlıca çözemeyeceği düşünülen matematik problemlerine dayanan yeni algoritmalar demek. Kuantum bilgisayar gerektirmez; bugünkü telefonda ve sunucuda çalışır.
- Simetrik şifreler (AES-256) ve özet fonksiyonları (SHA-256) zaten büyük ölçüde dayanıklı. Değişmesi gereken kısım **anahtar değişimi** ve **imza**.

## Seviye 2 · Standartlar (NIST, Ağustos 2024)

| Standart | Eski adı | İşi | Dayandığı problem |
|:--|:--|:--|:--|
| **FIPS 203 · ML-KEM** | Kyber | Anahtar değişimi (KEM) | Modül kafesleri (yapılı) |
| **FIPS 204 · ML-DSA** | Dilithium | Dijital imza | Modül kafesleri (yapılı) |
| **FIPS 205 · SLH-DSA** | SPHINCS+ | Dijital imza | Yalnızca hash fonksiyonları |
| HQC (2025'te seçildi) | | Yedek KEM | Kodlama teorisi |

Seviyeler: ML-KEM-512 / 768 / 1024 (yaklaşık AES-128 / 192 / 256 düzeyi).

## Seviye 3 · Hangi uygulama, nasıl?

### Mesajlaşma

| Uygulama | PQ var mı? | Nasıl? |
|:--|:--|:--|
| **Signal** | ✅ Evet | **PQXDH** (Eylül 2023): ilk anahtar anlaşmasına X25519'un yanına Kyber/ML-KEM eklendi. **SPQR / Triple Ratchet** (Ekim 2025): konuşma sürerken de anahtarlar ML-KEM-768 ile yenileniyor; klasik Double Ratchet'ın yanına üçüncü bir "kuantum sonrası" çark. Kullanıcıdan işlem gerektirmiyor. Mart 2026 haberlerine göre sunucu tarafında zorunlu hâle getirilmeye başlandı. |
| **iMessage** | ✅ Evet | **PQ3** (iOS 17.4, Mart 2024): ilk anahtar değişimine ve düzenli yeniden anahtarlamaya kuantum sonrası anahtar materyali ekliyor. Yalnızca iMessage (mavi balon); SMS/RCS kapsamda değil. |
| **WhatsApp** | ❌ Belgelenmiş değil | Signal Protokolü'nün klasik hâlini kullanıyor (Curve25519). Meta'nın 2024'teki PQ çalışması **anahtar şeffaflığı** (sunucu tarafı) ile ilgili, mesaj şifrelemesiyle değil. Mesajlar için hangi PQ parametresini kullandığına dair kamuya açık belge yok. |
| **Telegram** | ❌ Hayır | MTProto 2.0: RSA-2048 + DH-2048. Bulut sohbetler zaten uçtan uca şifreli değil. |
| Diğerleri | Kısmi | Threema ve Signal grup sohbetleri için PQ tasarım üzerinde çalışıyor; Delta Chat PQ'yu desteklediğini ama henüz göndermede kullanmadığını söylüyor. |

**Ortak eksik:** Signal ve iMessage **gizliliği** (şifrelemeyi) kuantuma karşı korur, ama **kimlik doğrulama imzaları** hâlâ klasik. Bu "şimdi topla, sonra çöz" saldırısını engeller; çünkü kimlik sahteciliği için saldırganın kuantum bilgisayarı konuşma **sırasında** elinde olmalı.

### Web ve sistem

| Nerede | Durum |
|:--|:--|
| **HTTPS (Chrome, Edge, Firefox, Safari)** | Hibrit **X25519MLKEM768** anahtar değişimi varsayılan (Chrome 131'den beri; Chrome 124'te Kyber ile başladı). Cloudflare, Google gibi büyük sunucular destekliyor. Sertifika imzaları hâlâ RSA/ECDSA. |
| **OpenSSH** | 9.0'dan beri `sntrup761x25519-sha512`, 10.0'dan beri **`mlkem768x25519-sha256`** varsayılan anahtar değişimi. |
| **VPN** | WireGuard'ın kendisi klasik; PQ için ek ön-paylaşımlı anahtar (PSK) ile çözümler var (ör. Mullvad, Rosenpass). |

## Seviye 4 · Neden "hibrit"? Ve Anthropic'in makaleleri neyi değiştirdi?

- **Hibrit** = klasik (X25519) **ve** PQ (ML-KEM) anahtarları birlikte kullanılır, ortak sır ikisinden türetilir. Saldırganın **ikisini birden** kırması gerekir. Böylece:
  - ML-KEM'de ileride bir zayıflık çıksa bile, en az bugünkü X25519 kadar güvendesin.
  - Kuantum bilgisayar X25519'u kırsa bile ML-KEM korur.
- Anthropic'in 30 Kasım 2026 makaleleri ([01](../01-rsa-2048-ve-claude-iddiasi/)) tam olarak bu temkinin neden doğru olduğunu gösteriyor: ML-KEM/ML-DSA'nın dayandığı **yapılı kafeslere** teorik bir kuantum saldırısı, ama pratikte kullanılamayacak kadar pahalı. Çıkarımlar:
  1. Hibrit yaklaşım doğru tercihti; bırakmaya gerek yok.
  2. Uzun ömürlü gizlilik için yüksek seviye (ML-KEM-1024) seç.
  3. Algoritma çeşitliliği önemli: hash tabanlı **SLH-DSA**, kod tabanlı **HQC**, yapısız kafes **FrodoKEM** yedek olarak değer kazanıyor.
  4. **Kripto çeviklik (crypto-agility):** Sistemlerin algoritmayı kolayca değiştirebilecek şekilde tasarlanması.

## Kendin dene (Kali)

```bash
# Tarayıcının PQ kullanıp kullanmadığını görmek: Cloudflare'in test sayfası
xdg-open https://pq.cloudflareresearch.com

# OpenSSL 3.5+ ile ML-KEM hibrit grubu deneyerek bağlan
openssl version
openssl s_client -connect cloudflare.com:443 -groups X25519MLKEM768 </dev/null 2>/dev/null | grep -i "group\|Temp Key"

# OpenSSH'in desteklediği anahtar değişimleri
ssh -Q kex | grep -Ei "mlkem|sntrup"
```

## Kaynaklar

- NIST, [FIPS 203 / 204 / 205 duyurusu](https://www.nist.gov/news-events/news/2024/08/nist-releases-first-3-finalized-post-quantum-encryption-standards) (Ağustos 2024)
- Signal, [The PQXDH Key Agreement Protocol](https://signal.org/docs/specifications/pqxdh/) · [Signal Protocol and Post-Quantum Ratchets (SPQR)](https://signal.org/blog/spqr/)
- Apple Security Research, [iMessage with PQ3](https://security.apple.com/blog/imessage-pq3/)
- PostQuantumSecurity.org, [Which Messengers Are Already Quantum-Safe?](https://www.postquantumsecurity.org/publications/pqc_messengers.html)
- Text Securely, [Post-quantum messaging in 2026](https://textsecurely.com/posts/post-quantum-messaging-2026-standards-apps/)
- The Machine Herald, [Signal Begins Enforcing Its Post-Quantum Triple Ratchet](https://machineherald.io/article/2026-03/31-signal-begins-enforcing-its-post-quantum-triple-ratchet-as-the-first-messaging-app-to-offer-continuous-quantum-resistant-encryption/) (Mart 2026)
- OpenSSH, [Post-quantum cryptography](https://www.openssh.com/pq.html)
- Tenable, [Anthropic lattice cryptography FAQ](https://www.tenable.com/blog/anthropics-lattice-cryptography-papers-what-they-mean-for-post-quantum-security)
