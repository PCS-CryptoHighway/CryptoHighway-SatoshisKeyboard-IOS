# M1-A · Nöbet sınıflaması — kalan 4 kırmızı

**2026-09-21 · `sk` @ `bef8b268` · `tools/nobetler.sh`: 334 nöbet, 4 kırmızı**

Yol: **73 → 22 → 7 → 4**.
73→22 körlüğün kaldırılmasıydı (eski ajanın ev dizinine mutlak yollar,
`kusak-0` worktree'si). 22→7 ölçüm defterlerinin bu hesaba gelmesiydi
(`M0/defter-kopyala.sh`, Reader koştu: 14/14). 7→4 iki düzeltme:
`ContentPacks` üreteçlerindeki son mutlak yollar (ba313a21) ve vakum
mandalının 6→5 düşmesi (bef8b268).

Aşağıdaki 4'ünden **hiçbiri ürün kodunda bir ihlal değil.** Üçü karar,
biri henüz üretilmemiş ölçüm.

---

## 1 · `anayasa_kapi_kaydi_guard` — ⏸ **Reader'a sorulacak (LFA)**

Kalan tek kayıt: **GEREK-0697** — *"LFA mekanikleri DONUK'tur: combo, drop
oranları, tier eşikleri, quantum, faz süresi, cap, şelale."*

Anayasadaki kayıt: `mevcutKapi: "YOK — feedback_lfa_locked doktrini yazılı
ama OTOMATİK kapı yok (2026-09-08: kendi içinde 'kapı YOK' diyen bir 'VAR'
kaydıydı, düzeltildi)"`. Nöbet ise bir kapı buluyor: `kapi_iddiasi_kapisi.py`.

**Neden kendiliğimden çevirmedim:** kayıt LFA'nın donukluğunu anlatıyor ve
2026-09-08'de bir ajan bu kaydı tam olarak bu yönde *bilerek* düzeltmiş.
LFA dokunulmaz listesinde. "Kapı var" demek, donukluğun otomatik korunduğunu
iddia etmektir; `kapi_iddiasi_kapisi.py`nin gerçekten LFA sabitlerini koruyup
korumadığı ölçülmeden bu iddia yazılamaz.

**Beş kardeş kayıt güncellendi** (GEREK-0030 · 0123 · 1378 · 2932 · 3691):
nöbetin kendisi kapıyı gösterdi (`hukuki-sayfa-kapisi.test.ts`,
`kapi_iddiasi_kapisi.py`), kayıt "YOK" diyordu. Yedek:
`~/.claude/plans/piksel/anayasa.json.yedek-2026-09-21-m1a`.

**Karar gerekiyor:** (a) `kapi_iddiasi_kapisi.py`nin LFA sabitlerini ölçtüğü
doğrulanır ve kayıt güncellenir; (b) kapı LFA'yı kapsamıyorsa nöbetin
eşleştirmesi düzeltilir; (c) M1-B'de LFA'ya özel bir donukluk kapısı yazılır
ve kayıt o zaman değişir.

---

## 2 · `build_borcu_guard` — **2.0'da geçersiz (istisna gerekiyor)**

Diyor ki: *"TELEFON BORCU — oyuncuya inmemiş kod var · ⇒ CURRENT_PROJECT_VERSION'ı
**398** yap, arşivle, yükle."*

Kapı 1.3 trenine yazılmış ve kendi metni bunu söylüyor: TALEP-52/T16 —
"kod inince build ATILIR, BEKLETİLMEZ". İki yerde 2.0 ile çelişir:

1. **398 numarası koruma kuralı 3'ü çiğner:** 2.0 treninin numaraları
   **2001'den** başlar, 1.3'ün 39x'leriyle çakışmaz.
2. **2.0'ın ilk telefon karnesi M1-B5'tir** (Reader planı). Her commit'i
   TestFlight'a atmak bugün yanlış iş.

Kapının kendi istisna yolu (`cihaz_ulasilamaz() and teslim_edildi()`) bu
duruma uymuyor: ortada teslim edilmiş bir 2.0 build'i yok.

**Önerim (Reader onayı ister):** kapıya dar ve **kendiliğinden kapanan** bir
istisna: *2.0 treni henüz ilk build'ini atmadıysa* (ağaçta `TestFlight N`
commit'i yok, N ≥ 2000) borç doğmaz; ilk 2.0 build'i atıldığı an kural
normale döner. Böylece istisna kalıcı bir delik olmaz — kendi koşuluyla
ölür. Gerekçe kapının içine yazılır.

---

## 3 · `kapi_damgasi_kanitli_guard` — ⏸ **Reader'a sorulacak (güvenlik ayarı)**

İki kanıt yolu boş: **GEREK-1295** damgası `settings.json` ve
`CryptoHighwayServer/.claude/settings.json` dosyalarını gösteriyor; ikisi de
bu ağaçlarda yok (`.claude/` versiyonlanmıyor, makineye özel).

Kuralın kendisi bir **güvenlik** kuralı: *"Otomatik/turbo komut çalıştırma
kapalı tutulmalı; agent'a okumadan yıkıcı terminal komutu çalıştırma izni
verilemez."*

**Neden kendiliğimden yapmadım:** düzeltme iki repoda `.claude/settings.json`
oluşturmak demek — yani ajanın izin ayarlarını yazmak. Güvenlik ayarı
kullanıcının; ajan kendi kapısını kendi yazmaz.

**Karar gerekiyor:** (a) Reader iki repoda ayar dosyasını kurar, damga kanıtlı
hâle gelir; (b) damga "KAPI YOK"a çekilir (dürüst ama kural korumasız kalır).

---

## 4 · `kare_uyumu_guard` — **henüz ölçülemez (M1-B5)**

`karne/probe` altında kare yok. Kareler depoyla gelmez: `.gitignore` `karne/*`
diyor, onları uygulamayı `-uiProbe` ile koşturan üretir. Taze klonda bu nöbet
tanımı gereği kırmızıdır.

**Ne ihlal ne istisna: üretilmemiş ölçüm.** Kareler M1-B5'in ilk karnesinde
doğar; o güne kadar "ölçülemedi" yazılır, yeşil sayılmaz.

---

## Hüküm

Ürün kodunda **sıfır** ihlal. Dört kırmızının üçü karar (biri LFA, biri
güvenlik ayarı, biri 2.0 tren kuralı), biri M1-B5'te doğacak ölçüm.
`pre-push` kapısı bunları bilmiyor ve bilmemeli: kapı kırmızıyı kırmızı
sayar. `--no-verify` kullanılmadı (Reader kararı 2026-09-20).
