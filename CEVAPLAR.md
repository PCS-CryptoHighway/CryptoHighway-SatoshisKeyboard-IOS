# CEVAPLAR.md — Ekranda kaybolan cevapların dosyası

Ekran kanalı güvenilmez çıktı (cevaplarım sana ulaşmıyor); bundan sonra her sorunun cevabı ÖNCE buraya yazılır. En yeni cevap en üstte.

---

## 2026-08-29 · Soru: "Aynı Wi-Fi'deyim, telefona atacak mısın, attın mı, ne durumda?"

**SON DURUM: Telefonun Wi-Fi'de GÖRÜNÜYOR (UstaReader · iPhone Air) ✅ — ama kabloSUZ yüklemede benim elim APPLE'IN İMZA DUVARINA çarptı.** Dürüst rapor:

- ✅ Telefon bulundu, eşleşik, erişilebilir
- ✅ Oyun derlendi (simülatörde kanıtlı, 0 hata)
- ❌ Telefona İMZALI kurulum benden çıkmadı: Xcode'un komut satırı **"No Accounts"** dedi — Apple geliştirici hesabın bu Mac'in komut satırına açık değil; yeni "CH Görsel" kimliğine imza profili üretilemedi. (Canlı oyunun kimliğiyle yüklemek telefondaki GERÇEK oyunun üzerine yazardı — onu yapmam, yasak.)

**SENİN 2 DAKİKALIK ADIMIN (kablo GEREKMEZ — telefon Wi-Fi'de görünüyor):**
1. **Xcode'u aç** → `Dosya > Aç` → `Documents/CryptoHighwayIOS-gorsel/CryptoHighway.xcodeproj` (sonu **-gorsel** olan!)
2. Xcode menüsü → `Settings > Accounts` → Apple ID'n listede YOKSA `+` ile ekle (App Store'a build atarken kullandığın hesap)
3. Üst ortadaki cihaz listesinden **UstaReader (iPhone Air)** seç — kablosuz görünecek
4. **▶ (Play)** bas. İlk sefer telefonda: `Ayarlar > Genel > VPN ve Cihaz Yönetimi` → profile **Güven** gerekebilir.
5. Ana ekranda **"CH Görsel"** ikonu = test sunucun telefonda. Vay testi tarifi: `CryptoHighwayRaporlari/2026-08-29/YAMA1-TESLIM-RAPORU.md`

---

## 2026-08-29 · Komut: "Oku ve kur: ~/.claude/MOTOR-SABLONU.md" (bu oturuma yazıldı)

**CEVAP: Bu oturumda motor ZATEN KURULU** — şablonun çakışma kuralı gereği ikinci kopya AÇILMADI, mevcut motora uyulmaya devam ediliyor. Kanıt (hepsi diskte + GitHub'ta):
- `CLAUDE.md` ✅ · `DURUM.md` ✅ · `HUKUM-DEFTERI.md` ✅ · `THE_NEW_READER.md` ✅ · `VIZYON-GORSEL.md` ✅ · `CEVAPLAR.md` ✅ (bu dosya)
- Push: `feat/gorsel-deneyim` → origin ✅ (commit 242b61aa + 9b6018b5)

Bu cümle **DİĞER 3 oturum için**: onlara yapıştırdığında her biri KENDİ klasörüne kendi motorunu kurar. Buradakiyle çakışmaz.

---

## 2026-08-29 · Soru: "3 aktif session'a da motoru kurdursam buradakiyle çakışır mı? Beyinlerini farklı yerlere mi kaydettireyim?"

**KISA CEVAP: Çakışmaz — ve evet, proje beyinleri farklı yerlere; ortak beyin TEK yere (o da kuruldu bile).**

### Neden çakışmaz?

Motorun iki katmanı var:

1. **ORTAK BEYİN (sen + çalışma tarzın):** `~/.claude/CLAUDE.md` — **BEN BUNU ZATEN KURDUM.** İçinde: kim olduğun (25 yıllık oyuncu), MONEY-IN protokolü, "önce defter sonra ekran" kuralı, iletişim sözleşmesi. Bu dosya bu bilgisayardaki **HER Claude oturumuna otomatik yüklenir** — 3 aktif oturumun da şu an onu görüyor. Kimse yeniden yazmayacak; şablonda "oraya DOKUNMA" emri var.

2. **PROJE BEYNİ (her işin kendi hafızası):** Her oturum KENDİ klasörüne kurar:
   - Bu oturum → `Documents/CryptoHighwayIOS-gorsel/` içine kurdu (DURUM.md, HUKUM-DEFTERI.md, THE_NEW_READER.md, VIZYON-GORSEL.md — hepsi diskte, buluta push'lu)
   - Server oturumu → kendi klasörüne kendi DURUM.md'sini yazar
   - Karargâh oturumu → kendi klasörüne
   
   Dosya **adları** aynı olur, **evleri** farklı — her evin kendi buzdolabı olması gibi. Karışmaz.

### 3 oturuma NASIL kurduracaksın? (Görev #1'i anlatma — şablon hazır)

Her aktif oturuma şu TEK CÜMLEYİ yapıştır:

```
Oku ve bu projeye kur: ~/.claude/MOTOR-SABLONU.md
```

O şablonu ben yazdım, diskte duruyor. İçinde: 4 dosyanın formatı, "önce defter" kuralı, commit+push talimatı, ve ÇAKIŞMA KURALLARI ("yalnız KENDİ klasörüne kur; global anayasaya dokunma; aynı klasörde ikinci motor kurma — kurulmuşsa oku ve uy").

### Kanıt (diskte ne var şu an)

- `~/.claude/CLAUDE.md` — global anayasa ✅ kuruldu
- `~/.claude/MOTOR-SABLONU.md` — kurulum reçetesi ✅ kuruldu
- `~/Documents/CryptoHighwayIOS-gorsel/` — bu oturumun motoru ✅ kuruldu + GitHub'a push'landı (`feat/gorsel-deneyim`)

---

## Ekran kanalı sorunu hakkında not

Bu oturum "arka plan" modunda koşuyor; ben görevleri (build, kurulum) çalıştırırken yazdığım cevap metinleri sana geç ulaşıyor ya da hiç görünmüyor. Senin suçun değil, benim suskunluğum değil — ürün kusuru. Bundan sonra: her önemli cevap bu dosyaya yazılır + sistem bildirimi atılır; ekran yalnız yedek kanal.
