# 04 · "AES-2048" var mı? AES ve RSA, simetrik ve asimetrik şifreleme

**▶ [Hareketli infografik](infografik.html)** (GitHub kodu gösterir; repoyu indirip tarayıcıda açın)

![04 infografik önizlemesi](../docs/media/04.png)

> **Kısa cevap:** **AES-2048 diye bir şey yok.** AES anahtarı yalnızca **128, 192 veya 256 bit** olabilir. "2048" sayısı **RSA-2048**'den geliyor. AES ile RSA farklı türden şifreler ve bit uzunlukları doğrudan karşılaştırılamaz: **RSA-2048 ≈ 112 bit** güvenlik sağlar, yani **AES-128'den bile biraz zayıftır**.

---

## Seviye 1 · İki tür şifre

| | **Simetrik** (AES) | **Asimetrik** (RSA, eliptik eğri) |
|:--|:--|:--|
| Anahtar | Tek anahtar, şifreleyen ve çözen aynı | Anahtar çifti: **açık** anahtar + **gizli** anahtar |
| Benzetme | Kasa: aynı anahtarla kilitlenir, aynı anahtarla açılır | Posta kutusu: herkes yarıktan mektup atar (açık anahtar), yalnızca sahibi kapağı açar (gizli anahtar) |
| Hız | Çok hızlı (işlemcilerde donanım desteği var: AES-NI) | Yüzlerce-binlerce kat yavaş |
| Görev | **Verinin kendisini** şifrelemek | **Kimlik kanıtlamak** (imza) ve **simetrik anahtarı güvenle ulaştırmak** |
| Sorun | Anahtarı karşı tarafa nasıl güvenle ulaştıracağız? | Büyük veriyi şifrelemek için fazla yavaş |
| Anahtar boyutları | 128 / 192 / 256 bit | RSA: 2048 / 3072 / 4096; eliptik eğri: 256 / 384 / 521 |

## Seviye 2 · İkisi birlikte çalışır: hibrit şifreleme

Gerçek hayatta neredeyse her sistem ikisini birlikte kullanır. Asimetrik şifre "kim olduğunu" kanıtlar ve ortak bir anahtar üretir; asıl veri AES ile şifrelenir.

```
HTTPS bağlantısı
1. Sunucu sertifikasını gösterir        → RSA-2048 / ECDSA imzası  (asimetrik: kimlik)
2. İki taraf ortak sır üretir            → X25519 (+ ML-KEM)       (asimetrik: anahtar anlaşması)
3. Sayfanın kendisi şifrelenir           → AES-128/256-GCM          (simetrik: veri)
```

| Nerede | Asimetrik kısım | Simetrik kısım |
|:--|:--|:--|
| HTTPS (TLS 1.3) | RSA/ECDSA sertifika + X25519 | AES-GCM veya ChaCha20-Poly1305 |
| WhatsApp / Signal | Curve25519 (+ Signal'de ML-KEM) | AES-256 (CBC + HMAC-SHA256) |
| Telegram (MTProto 2.0) | RSA-2048 + DH-2048 | AES-256-IGE |
| SSH | Ed25519/RSA + X25519/ML-KEM | AES-GCM/CTR veya ChaCha20 |
| VPN (pfSense'te OpenVPN) | RSA-2048 sertifikalar | AES-256-GCM |
| Disk (LUKS, BitLocker) | Yok (parola → anahtar) | AES-XTS |

## Seviye 3 · Neden RSA 2048 bit, AES 256 bit?

**Bit sayısı iki şifrede farklı şey ölçer.**

- **AES:** Bilinen en iyi saldırı anahtarları tek tek denemek (kaba kuvvet). 128 bit = 2^128 deneme. Bu sayı evrendeki yıldız sayısından çok daha büyük.
- **RSA:** Anahtarları tek tek denemeye gerek yok. Açık anahtardaki `n` sayısını **çarpanlarına ayırmak** yeterli ve bunun için kaba kuvvetten çok daha hızlı bir yöntem var (Genel Sayı Cismi Eleği, GNFS). Bu yüzden aynı güvenlik için çok daha uzun anahtar gerekir.

**Eşdeğer güvenlik** (NIST SP 800-57):

| Güvenlik seviyesi | Simetrik (AES) | RSA / DH | Eliptik eğri |
|:--|:--|:--|:--|
| 112 bit | (3DES) | **2048** | 224 |
| 128 bit | **AES-128** | 3072 | 256 (X25519, P-256) |
| 192 bit | AES-192 | 7680 | 384 |
| 256 bit | **AES-256** | 15360 | 512+ |

Çıkarımlar:
- RSA-2048 → yaklaşık 112 bit. NIST 2030'dan sonra 112 bitlik seviyeyi yeni kullanımlar için yeterli saymıyor.
- AES-256'ya denk RSA için **15360 bit** gerekir; bu pratik değil. Bu yüzden yeni sistemler eliptik eğriye (256 bit ile 3072 bitlik RSA kadar güvenli) geçti.
- Çarpanlara ayırma rekoru (RSA-250, 829 bit, 2020) 2048 bitin çok uzağında.

**AES'in içi kısaca:** Belçikalı kriptograflar Daemen ve Rijmen'in **Rijndael** algoritması, 2001'de standart oldu (FIPS 197). Veriyi **128 bitlik bloklar** hâlinde işler. Anahtar uzunluğuna göre 10 / 12 / 14 tur boyunca bayt değiştirme (S-box), satır kaydırma, sütun karıştırma ve tur anahtarı ekleme adımlarını uygular. Asıl Rijndael 128-256 arası başka blok ve anahtar boyutlarına izin verir, ama standart AES yalnızca 128/192/256 bitlik anahtarları alır. 2048 bitlik bir sürümü hiç olmadı.

## Seviye 4 · Kuantum bilgisayar ve kullanım hataları

### Kuantum etkisi çok farklı

| | Saldırı | Etkisi | Ne yapmalı? |
|:--|:--|:--|:--|
| **RSA, eliptik eğri** | **Shor algoritması** | **Tamamen kırılır.** Anahtarı uzatmak işe yaramaz. | Kuantum sonrası algoritmalara geçiş (ML-KEM, ML-DSA) → [02](../02-post-quantum-sifreleme/) |
| **AES** | **Grover algoritması** | Arama karesel hızlanır, güvenlik kabaca **yarıya** iner. AES-256 ≈ 128 bit kalır. Grover'ın paralelleşmesi de zordur. | **AES-256** kullan. Başka bir değişiklik gerekmiyor. |

Kuantum sonrası çalışmalarda bu yüzden AES değil, RSA ve eliptik eğrilerin yerine geçecek algoritmalar konuşuluyor. Anthropic haberi ([01](../01-rsa-2048-ve-claude-iddiasi/)) de AES'i değil, RSA'nın yerine geçecek kafes tabanlı algoritmaları ilgilendiriyor.

### Gerçek saldırılar genelde AES'i değil, kullanımını hedefler

AES-128 bile matematiksel olarak kırılmadı. Sorunlar hep yanlış kullanımdan çıkar:

| Hata | Ne olur? |
|:--|:--|
| **ECB modu** | Aynı düz metin blokları aynı şifreli bloğa dönüşür; desen görünür kalır (meşhur "ECB penguen" görseli). |
| **GCM'de aynı nonce'u tekrar kullanmak** | Anahtar akışı sızar, mesajlar ve kimlik doğrulama bozulur. |
| **Kimlik doğrulamasız şifreleme** (yalın CBC) | Padding oracle saldırıları (ör. POODLE, Lucky13). AES-GCM gibi doğrulamalı modlar tercih edilir. |
| **Zayıf parola → anahtar** | Anahtar 256 bit olsa da parola "123456" ise kaba kuvvet parolaya yapılır. Argon2/PBKDF2 gibi yavaş türetme fonksiyonları kullanılır. |
| **Yan kanal** | Zamanlama ve önbellek ölçümleriyle anahtar sızıntısı. AES-NI donanım talimatları bunu büyük ölçüde engeller. |

## Kendin dene (Kali)

```bash
# AES yalnızca 128/192/256 kabul eder:
openssl enc -list | grep -i aes-
openssl enc -aes-2048-cbc 2>&1 | head -1     # → bilinmeyen şifre hatası

# Dosyayı AES-256-CBC + PBKDF2 ile şifrele / çöz (openssl enc GCM desteklemez; parola sorar)
echo "gizli not" > not.txt
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -in not.txt -out not.enc
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -in not.enc

# RSA-2048 anahtarı üret ve "n" sayısının uzunluğuna bak
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out rsa.pem
openssl pkey -in rsa.pem -noout -text | head -3

# Hız farkı: AES ile RSA
openssl speed -evp aes-256-gcm -seconds 1 2>/dev/null | tail -2
openssl speed rsa2048 -seconds 1 2>/dev/null | tail -2

# İşlemcin AES-NI destekliyor mu?
grep -m1 -o -w aes /proc/cpuinfo
```

## Kaynaklar

- NIST, [FIPS 197: Advanced Encryption Standard (AES)](https://csrc.nist.gov/pubs/fips/197/final) (anahtar boyutları 128/192/256)
- NIST, [SP 800-57 Part 1 Rev. 5: Recommendation for Key Management](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final) (eşdeğer güvenlik tablosu)
- NIST, [SP 800-131A Rev. 2: Transitioning the Use of Cryptographic Algorithms](https://csrc.nist.gov/pubs/sp/800/131/a/r2/final)
- NIST, [IR 8547: Transition to Post-Quantum Cryptography Standards](https://csrc.nist.gov/pubs/ir/8547/ipd) (RSA/ECC'nin emekliye ayrılma takvimi)
- L. Grover, [A fast quantum mechanical algorithm for database search](https://arxiv.org/abs/quant-ph/9605043) (1996)
- P. Shor, [Polynomial-Time Algorithms for Prime Factorization and Discrete Logarithms on a Quantum Computer](https://arxiv.org/abs/quant-ph/9508027) (1994)
- Boudot ve diğ., [RSA-250 çarpanlarına ayrıldı](https://lists.gforge.inria.fr/pipermail/cado-nfs-discuss/2020-February/001166.html) (2020)
