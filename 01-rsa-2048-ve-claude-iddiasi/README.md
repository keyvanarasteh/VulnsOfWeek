# 01 · RSA-2048 kırıldı mı? Claude iddiası

**▶ [Hareketli infografik](infografik.html)** (GitHub kodu gösterir; repoyu indirip tarayıcıda açın)

![01 infografik önizlemesi](../docs/media/01.png)

> **Kısa cevap:** Hayır. 4 Aralık 2026 itibarıyla hiçbir RSA-2048 anahtarı çarpanlarına ayrılmadı. Anthropic'in 30 Kasım 2026'da yayımladığı çalışma **RSA ile ilgili değil**; kuantum sonrası (post-quantum) şifrelerin dayandığı **yapılı kafesler (structured lattices)** üzerine teorik bir saldırı.

Basitten zora dört seviye:

---

## Seviye 1 · Ne oldu?

- Instagram'da dolaşan başlık: *"Anthropic says Claude found a way to crack encryption that protects the internet"* ("Claude interneti koruyan şifreyi kırmanın yolunu buldu").
- Söylenti, Elon Musk'ın "bir yapay zekâ laboratuvarı 2048-bit RSA'yı kırdı" diyen bir X gönderisine cevap vermesiyle büyüdü.
- Gerçekte olan: Anthropic, **henüz yayımlanmamış Claude modelleriyle** bulunan **4 teorik makale** yayımladı. Konu **kafes (lattice) kriptografisi**.
- Anthropic'in kendi ifadesi: bulguların bugünkü güvenlik sistemlerinde **pratik, gerçek dünya sonucu yok**.

| Başlıktaki iddia | Gerçek |
|:--|:--|
| "İnterneti koruyan şifre kırıldı" | Kırılan bir şifre yok, saldırı teorik |
| RSA-2048 | Makaleler RSA'yı hiç ele almıyor |
| Hemen tehlike | Bağımsız heyet: pratikte uygulanamaz |

## Seviye 2 · RSA-2048 nedir, nerede kullanıyoruz?

**RSA**, iki büyük asal sayının çarpımını (n = p × q) çarpanlarına ayırmanın zorluğuna dayanan bir açık anahtar algoritmasıdır. "2048" anahtarın bit uzunluğudur (~617 basamaklı sayı). Klasik bilgisayarla bugün bilinen en iyi yöntemle bile pratikte kırılamaz.

İki işi vardır: **imzalama** (kimlik kanıtı) ve **şifreleme / anahtar taşıma**.

| Nerede | RSA-2048 ne yapıyor? | Not |
|:--|:--|:--|
| **HTTPS (TLS)** | Sitenin **sertifikasındaki imza**. Tarayıcı "bu gerçekten google.com mu?" sorusunu buna bakarak cevaplar. | TLS 1.3'te oturum anahtarı RSA ile **taşınmaz**; ECDHE (X25519) ile üretilir. Yani RSA burada kimlik doğrulama işi görür. Çoğu site RSA-2048 ya da ECDSA sertifika kullanır. |
| **Telegram** | MTProto 2.0'da istemci, sunucuyla ilk "auth key"i kurarken sunucunun **RSA-2048 açık anahtarını** ve 2048-bit Diffie-Hellman kullanır. | Normal (bulut) sohbetler uçtan uca şifreli **değildir**; sunucu içeriği görebilir. Uçtan uca yalnızca "Gizli Sohbet"te var ve o da DH-2048 kullanır. |
| **WhatsApp** | Mesaj şifrelemesinde **RSA yok**. Signal Protokolü kullanır: Curve25519 (eliptik eğri), AES-256, HMAC-SHA256. | Eliptik eğri de kuantum bilgisayara karşı RSA kadar savunmasızdır (bkz. seviye 3). |
| **SSH** | `ssh-rsa` / `rsa-sha2-512` anahtarlar (`~/.ssh/id_rsa`) | Yeni kurulumlar çoğunlukla Ed25519. |
| **VPN** | OpenVPN/IPsec sertifikaları çoğu zaman RSA-2048 | pfSense'de oluşturduğumuz CA ve sertifikalar varsayılan olarak RSA-2048'dir. |
| **E-posta / dosya** | PGP/GPG anahtarları, S/MIME | |
| **Yazılım imzalama** | Paket depoları, sürücüler, Secure Boot, kod imzalama | |
| **Akıllı kart / e-imza** | e-imza kartları, banka kartları (EMV) | |

## Seviye 3 · Kuantum tehdidi: neden herkes RSA'yı konuşuyor?

- 1994'te bulunan **Shor algoritması**, yeterince büyük ve hatasız çalışan bir kuantum bilgisayarda RSA'yı **ve eliptik eğrileri (ECC)** verimli biçimde kırar. Yani WhatsApp'ın Curve25519'u da HTTPS'in X25519'u da aynı risk grubundadır.
- Bugün böyle bir makine yok. Tahminler milyonlar düzeyinde fiziksel kübit gerektiğini söylüyor; Gidney'nin 2025 tahmini RSA-2048 için "bir milyondan az gürültülü kübit, bir haftadan kısa süre".
- **Asıl acil risk: "Şimdi topla, sonra çöz" (Harvest Now, Decrypt Later).** Biri bugünkü şifreli trafiği kaydedip, 10-15 yıl sonra kuantum bilgisayar çıktığında çözebilir. Uzun süre gizli kalması gereken veriler (sağlık, devlet, ticari sır) için tehlike bugünden başlar.
- Çözüm: **Kuantum sonrası kriptografi (PQC)** → [02 · Post-quantum şifreleme](../02-post-quantum-sifreleme/)

## Seviye 4 · Anthropic'in makaleleri gerçekte ne gösteriyor?

PQC'nin en çok kullanılan iki standardı, NIST'in **ML-KEM** (anahtar değişimi, eski adı Kyber) ve **ML-DSA** (imza, eski adı Dilithium), **modül kafesleri** denen *yapılı* kafes problemlerine dayanır.

- **Makale 1:** Belirli yapılı kafes problemleri için **yarı-polinom zamanlı (quasi-polynomial) bir kuantum algoritması**. Bu problemler ML-KEM ve ML-DSA'nın dayandıklarını da kapsıyor. Teoride önemli: "Bu problemler kuantuma karşı üstel zorlukta" varsayımına bir çatlak.
- **Makale 2-4:** Kafes problemleri arasındaki bağlantıları ispatlıyor. Anthropic'e göre bunlar **yapısız kafeslere** (ör. FrodoKEM) güveni **artırıyor**. Çalışmaya Lean 4 ile biçimsel ispat da eşlik ediyor.
- **Pratikte neden önemsiz?** 21 üyeli **Cryptography Incident Review Group (CIRG)**, saldırının çalışma süresini "galaktik" buldu: en küçük parametrelerde bile, saldırganın lehine varsayımlarla **2^1000'den çok daha fazla** kuantum işlem. Bu, ML-KEM'e karşı zaten bilinen en iyi saldırılardan **çok daha pahalı**. Bir yorumcuya göre ML-KEM-512 için 2^10.400'ün üzerinde ranklı kafesler gerekiyor.
- **Anthropic'in uyarısı:** Sonuçlar yapılı kafeslere **uzun vadeli güveni azaltıyor**; ileride zayıflık çıkabileceğine dair sınırlı bir işaret.
- **Öneri:** ML-KEM/ML-DSA'yı bırakmaya ya da parametre değiştirmeye gerek yok. CIRG, uzun ömürlü arşivler ve sertifika otoriteleri için desteklenen **en yüksek seviyeyi** (ör. ML-KEM-512 yerine ML-KEM-1024) seçmeyi öneriyor.

**İroni:** Başlık "RSA kırıldı" diyor ama gerçekte biraz sarsılan şey, RSA'nın **yerine geçecek** algoritmaların uzun vadeli teorik güvencesi. RSA-2048 hâlâ klasik bilgisayarlara karşı güvenli, kuantuma karşı ise zaten baştan beri güvensiz kabul ediliyor.

## Kendin dene (Kali)

```bash
# Bir sitenin sertifika anahtarı RSA mı, EC mi?
openssl s_client -connect github.com:443 -servername github.com </dev/null 2>/dev/null \
  | openssl x509 -noout -text | grep -E "Public Key Algorithm|Public-Key"

# SSH anahtarlarının türü
for f in ~/.ssh/*.pub; do ssh-keygen -lf "$f"; done

# Küçük bir RSA'yı "kırmak": iki 32-bit asaldan 64-bit n üret, sonra çarpanlarına ayır
# (anında biter; 2048 bitte aynı işlem klasik bilgisayarla pratikte imkânsız)
python3 -c "from sympy import randprime, factorint; p=randprime(2**31,2**32); q=randprime(2**31,2**32); n=p*q; print(n, factorint(n))"  # pip install sympy
```

## Kaynaklar

- Fortune, [After Musk's RSA rumor, Anthropic says unreleased Claude found a theoretical post-quantum attack](https://fortune.com/2026/12/01/elon-musk-rsa-encryption-rumor-anthropic-claude-post-quantum-lattice-cryptography/) (1 Aralık 2026)
- Forbes, [Anthropic Reveals AI Cryptography Breakthrough—But Says Existing Encryption Remains Safe](https://www.forbes.com/sites/siladityaray/2026/12/01/anthropic-reveals-ai-cryptography-breakthrough-but-says-existing-encryption-remains-safe/)
- Tenable, [Anthropic lattice cryptography FAQ](https://www.tenable.com/blog/anthropics-lattice-cryptography-papers-what-they-mean-for-post-quantum-security)
- CASRAI, [Anthropic Lattice Cryptography & NIST PQC Safety](https://casrai.org/news/anthropic-post-quantum-lattice-cryptography-research-nist-standards-2026) (CIRG değerlendirmesi)
- J. Kearney, [Anthropic's lattice papers: what they show and why deployed cryptography is unaffected](https://kearneyjj.substack.com/p/anthropics-lattice-papers-what-they)
- DataCamp, [Did Anthropic Break Post-Quantum Encryption?](https://www.datacamp.com/blog/anthropic-post-quantum-cryptography-breakthrough)
- C. Gidney, [How to factor 2048 bit RSA integers with less than a million noisy qubits](https://arxiv.org/abs/2505.15917) (2025)
- Telegram, [MTProto Mobile Protocol](https://core.telegram.org/mtproto) · WhatsApp, [Encryption Overview (whitepaper)](https://www.whatsapp.com/security/WhatsApp-Security-Whitepaper.pdf)

> Not: Haberler 1-4 Aralık 2026 tarihli ikincil kaynaklardır. Ayrıntılar için Anthropic'in kendi yazısı ve makaleleri esas alınmalı.
