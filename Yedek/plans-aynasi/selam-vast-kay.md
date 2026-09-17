# SAHİCİLİK SALDIRISI → MONEY IN · The Reader için (2026-09-15)

> Reader: *"Allah'ın rahmeti ve bereketiyle get organized, systemized, optimized with all
> of these and build an authenticty ATTAACK! to money IN for The Reader."*
> Önceki içerik ("TAMAMLAMA PLANI") git'te: plans deposu `fb271ca`. Bu plan bir çürütücü
> incelemeden geçti; bulguların her biri koda karşı doğrulandı (biri çürütüldü, §6 notu).

## Context — neden şimdi, ne değişecek

Oyun 2026-09-15 16:48'den beri App Store'da (TR+US, sürüm 1.2 = build 272). Para motoru kurulu
(13 ürün · teklif rayı · sezon bileti · VIP · günlük dönüş) ama **kasaya para girmiyor**:

1. **Para kapısı yarı açık** — canlı sunucu ödemeyi deneme (sandbox) modunda doğruluyor. İki ortamlı
   düzeltme dalda (`6b5eba5`), canlıda değil (21.266–21.267).
2. **Giriş duvarı** — Google/Apple girişi gerçek telefonda **129 denemede 0**; yeni oyuncunun **%31,5'i
   oyuna varamıyor**; misafir ödeyemez, önce hesap bağlar (yalnız e-posta yolu çalışıyor) — runbook §0p.
3. **Kör huni** — son ölçüm 08-16: 40 kurulum → 23 oyuna varan → **3 mağaza gören** → 1 alım. App Store
   indirme sayısını okuyan alet yok. **İlk 10.000 hesaba Temel abonelik ömür boyu hediye** → giriş
   aboneliği fiilen Premium $1.99 (`early-user-reward.service.ts`).
4. **272'deki sahicilik açıkları** — deneme ifşa satırı yok (`subs.trial.line`) · "Güncelle" bağlantısı
   paket adıyla kurulmuş, çalışmaz · değerlendirme isteği hiç çağrılmıyor · paylaşım metni "ilk 10.000
   dolmadan" diyor (kullanılan ~18) · site hâlâ "App Store incelemesinde" diyor · ürün metin belgesi
   sunucunun verdiğiyle çelişiyor (Ultimate 10.000.000 ↔ 225.000 Gold).
5. **Dağınık sistem** — 147 plan dosyası; `PLAN.md` imleci 09-08'de donmuş; sıralama motorunda gelir
   işi yok (F11'in 14 kaleminin 13'ü ÖLÇÜLMEDİ); SIRA-PLANI lansmandan önce yazıldı.

**Saldırı:** vitrinden kasaya kadar oyunun gerçeğini tek kesintisiz çizgi yapmak — her sayı ölçülmüş,
her vaat tutulmuş, kazanılan satın alınandan ayrı, kıtlık sayılabilir. Yeni plan kurulmaz; iş mevcut
sisteme bağlanır ve **ilk gerçek gelire uzaklığa göre** dizilir.

**MONEY IN'in tanımı:** teslim edilmiş bir `isTest=false` satın alma **ve** aynı alımın App Store
satış raporunda görünmesi. (Banka ödemesi Apple'dan haftalar sonra gelir — bu Reader'a söylenir.)

---

## 0 · Açılış karnesi (protokol — `piksel/karne.sh`, bugün koşuldu)

```
① SKİLLER   strategic-marketing 1114 · ai-automation-core 403 (Read ile okundu)
② İMLEÇ     PLAN.md ⟶ İLERLE = T18 Quantum Reforge (09-08) — BAYAT
③ YASA      1 sessiz kayıp > 2 iddia doğruluğu > 3 para > 4 bağ > 5 alet > 6 cila
④ KAYNAK    talep 75 (açık 3) · yüzey 143 · envanter ✅ · runbook 🔴 1 (GitHub org erişimi)
⑤ NÖBET     441 dosya
⑥ SORGU     ✅ soruldu (2026-09-15) — Reader: "Çektim" (sayı verilmedi) · uygulamada `.gunluk-sorgu` damgalanır
```

---

## 1 · DÜZENLE — tek hat, tek imleç (yeni plan YOK)

Kurallar: `continue-nifty-pnueli.md` dokunulmaz (T14/T19) · `PLAN.md` ≤300 · tek gerçek kaynak
`fazlar/00-INDEKS.md` · yeni `motor:` kimliği yok (K4) · damga yalnız `damgala.py`.

- **Başta (kayıt, ucuz):** hüküm **T27** — Reader'ın cümlesi ve üç cevabı birebir; saldırı T24'ün kalan kalemlerinin
  (görsel kademe · F24 · F21 kalanı · motor) önüne geçer, "tek tek" yöntemi sürer (`HUKUM-DEFTERI.md` ·
  `SIRA-PLANI.md` · `defter-hukumleri.jsonl`) · `PLAN.md` imleci + "AKTİF DALGA — SAHİCİLİK SALDIRISI" ·
  hafıza işaretçisi (`project_sira_plani.md`).
- **Kalem kalem (RİTİM):** her dokunulan iş F11'in mevcut satırına işlenir — 11.5 sandbox · 11.2 dönüşüm
  delikleri · 11.13 KPI · 11.12 raf · 11.14 deneme ifşası · 11.11 kampanya/kelime · 11.4/11.6 kapanış.
- **D0'dan sonra (alet, ağırlık 5):** bayat atıflar (PLAN.md "310 alt-faz"→375 · diskte olmayan üç plan
  dosyası atfı) · karne ② imleci `PLAN.md`den okur.

## 2 · OPTİMİZE — kredi, zaman, dikkat

- Ajan fan-out'u yok (T24); solo betik, tek arka plan işi. Var olan okuyucular: `scripts/funnel-report.ts`
  · `revenue-report.ts` · `d1d7-report.ts` · `first-60s-report.ts` · `read-phase-flags.ts` ·
  `tools/prod-yaz/{acilis-olcumu,giris-ham-sayim,vitrin-oku,etkinlik-oku,telemetri-nabiz-oku}.js` —
  hepsi `prod-kapisi.js` ile "gerçekten canlı mı" sorar.
- Yeni aletler yalnız üç: App Store satış/analitik okuyucusu · uygulama içi ürün metni okuyucusu
  (`kapi:sapma` yalnız uygulama/sürüm metnini okuyor) · günlük skor karnesi.
- Canlı okuma bekçiye takılırsa dolanılmaz → Reader'a tek `!` komutu (T25).

---

## 3 · SALDIRI — sıra (paraya uzaklık)

**Reader kararları (2026-09-15, plan sorusu):** para kapısı → *"İkisini de yap"* · mağaza → *"Düzeltme sürümü 1.2.1"*.
**Uygulama sırası:** D0 (önce `yaz`, sonra site metni düzeltmesiyle `deploy`) → S1 etkinlik devri → S2 1.2.1
hazırlığı → S3 asgari skor karnesi → S4 raf ölçümü → S5 kurulum. D1.1 portal ziyareti Reader'da; gelince öne alınır.

### D0 · PARA KAPISI — ağırlık 1 · F11.5
- **✅ İkisi de onaylı — önce `yaz`, sonra `deploy`** (ikisi de kapıyı tek başına açar; birlikte en sağlamı). `yaz` → `.env` yedeği +
  `APPLE_IAP=production` + `pm2 restart` (eski kodla da çalışır). `deploy` → `scripts/deploy.sh` (dal 81
  kayıt önde; migration yok; iki ortamlı doğrulama sandbox ayarında bile gerçek alımı geçirir).
- **Ön kontrol:** `/health` `APPLE_APP_ID` eksik demiyor (production doğrulayıcısı onsuz kurulamaz) ·
  `deploy.sh` başlığındaki iki salt-okur denetim · izole testler + tip denetimi. Canlı adımı bekçi keserse Reader'a tek `!` komutu.
- **Yayına eklenecek:** site + açılış sayfasının bayat "App Store incelemesinde / e-postayla duyacaksın"
  metni (`landing.route.ts`, `site.route.ts`) → canlı mağaza bağlantısı.
- **Kural:** yayın canlıya çıkmadan App Store'a sürüm GÖNDERİLMEZ (Apple incelemesi sandbox'ta satın alır).
- **Ölçüm:** doğrulama çağrısı · mağaza görüntüleme · `isTest=false` alım · ilk teslim · vitrin uyarısı (1).
  Bildirim adresi iki ortamda ayarlı (bugünkü ASC dökümü: `/v3/apple/webhook` V2) — ilk bildirimin
  sunucuya ulaştığı ayrıca ölçülür.
- **Çıkış:** MONEY IN tanımı sağlandı (Context).

### D1 · GİRİŞ DUVARI — ağırlık 1 · F11.2
- **D1.1 (Reader, tek portal ziyareti):** Apple Developer'da Sign in with Apple + dağıtım profilini yeniden
  üret · Firebase'de Google/Apple sağlayıcıları · plist dosyası (yalnız `REVERSED_CLIENT_ID`/özet
  karşılaştırılır, dosya basılmaz).
- **D1.2:** konsol düzeltmesinden sonra 24 saat 272 izlenir. Hata kodları SDK'nın "bilinmeyen" kodları
  (`gid.-1`, `apple.1000`) — büyük olasılıkla yeni yapı gerekir → **1.2.1** (S2).
- **D1.3:** başarı Reader'ın telefonuyla DEĞİL, gerçek App Store oyuncularıyla ölçülür: yalnız 1.2.1 ·
  ≥50 ilk açılış · iptaller hariç Google/Apple başarı oranı · "oyuna varamayan" eşiği yayından önce
  yazılır (taban %31,5). İptal/arıza ayrımı 1a9e76cd ister — 272'de yok, 1.2.1'e girer.
- **D1.4:** misafirin ödeme duvarı kararı ölçümle: bağlama sebebini GERÇEK ödülle söyle (ilk 10.000'e Temel
  abonelik — `LinkAccountSheet.swift` bundan hiç bahsetmiyor) · Apple 5.1.1(v) "satın almak için kayıt
  zorunlu" riski ↔ anonim hesapta alınan Gold'un cihaz kaybında yok olma riski tartılır; hesap bağlama
  duvarı olayı kaynağıyla kaydediliyor mu [ÖLÇÜLECEK — hızlı taramada bulunamadı].

### D2 · SKOR KARNESİ — ağırlık 2 (iddia doğruluğu) · F11.13
- Günlük tek salt-okur karne: kurulum · aktivasyon · D1 · D7 · ödeyen % · oyuncu başı gelir · iade oranı ·
  Gold enflasyonu · giriş duvarı kaybı · mağaza gören oranı — her sayı kaynağıyla, `CEVAPLAR.md`ye.
- **Ödeyen % paydası tanımlanır** (mağaza gören + aktif oyuncu, iki ayrı oran); **Temel hediye
  aboneleri gelirden ve ödeyen sayısından çıkarılır**; sandbox alımları `isTest` ile ayrılır (ölçülür).
- 150 kurulum kilidine süre sınırı: 14. günde eşik altıysa sayılar "eşik altı" etiketiyle basılır.
- **1. gün:** App Store analitik rapor isteği açılır (rapor istek tarihinden itibaren birikir).
- Kıyas (selam-snug-tower KAPI 4): D1 %25/35/45 · ödeyen %1/2-3/5. Tur başına tek değişken.

### D3 · RAF + KIRIKLAR — ağırlık 2-3 · F11.12 · F11.14 · F20.8
- **D3.1 Raf ölçümü** (salt-okur): bayraklar · `starter099` / `founder` / `hpremium.s3` aktif mi · etkinlikler.
  Açma kararı ölçümle ve tek değişkenle. **Genesis** ancak satın alma anında 72 saat penceresini uygulayan
  sunucu testi yazıldıktan sonra (bugün yalnız gösterimde uygulanıyor) ve "ilk 10.000" gerçek sayaçla.
- **D3.2 Metin = verilen:** uygulama içi ürün metni okuyucusu → canlı ASC metni ile sunucu grantları
  (Basic 1.500 · Premium 4.000 · Pro 22.500 · Ultimate 225.000 Gold · Starter 0) hizalanır; 1.2.1
  incelemeye gitmeden önce. Deneme ifşası (3.1.2) 1.2.1'e girer.
- **D3.3 F20.8** aylık çift grant (gerçek delik webhook yolunda): test + ≥2 mutasyon.
- **D3.4** `gold_tier2` 7.500 ↔ inceleme notu 5.000 hizası (`kapi:notlar`).
- **D3.5 Sahte aciliyet:** paylaşım metni "ilk 10.000 dolmadan" → canlı sayı ya da cümle kalkar;
  tanıtım metninde (incelemesiz alan) kıtlık kelimeleri nöbetle yasak.

### S2 · DÜZELTME SÜRÜMÜ 1.2.1 — 14 gün kuralına uyar (yalnız düzeltme)
272'nin kaydından (`93f4f785`) dal; geliştirme dalından (544 kayıt önde) DEĞİL. Seçilerek alınır:
giriş düzeltmesi · 1a9e76cd (giriş sonucu kaydı) · 7e586fd2 (giriş çökmesi) · deneme ifşa satırı ·
güncelleme bağlantısı (`id<APPLE_APP_ID>`) · `ReviewPrompt.begin()` çağrısı · paylaşım metni. TR ekran
görüntüleri + anahtar kelimeler bu sürümle gider (canlı sürümde kilitli). Gönderim kararı Reader'ın (§5).

### D4 · KURULUM — bedava, sahici · F11.11 (D1 ve metin düzeltmelerinden sonra)
Önce teşhis (strategic-marketing §1 DAL A): kıtlık erişimde mi dönüşümde mi — gösterim → sayfa → indirme.
- **Vitrin:** lansman sonrası ilk `kapi:sapma` · TR görsel ve kelimeler 1.2.1 ile · tanıtım metni lansman diline.
- **Değerlendirme isteği:** Apple 5.6.1'e zaten uygun (sistem istemi · 12 kazanım anı · yılda ≤3 · likidasyon
  sonrası yok) — değişmeden bağlanır; ön-istem ya da ödül eklenmesini yasaklayan nöbet.
- **Tutulmayan söz:** site ön kayıtlılara "e-postayla duyacaksın" dedi, gönderici yok → onaylı ön
  kayıtlılara tek, tanıtım içermeyen lansman e-postası (metin SKILL, gönderim `yaz`).
- **In-App Events:** yalnız devrin gerçekten planladığı tarihler için, fiyat yok, gönderim Reader onayıyla.
- **Bildirim:** geri kazanma bildirimi ticaridir → yalnız `MarketingConsent` olanlara. Ticari = fiyat,
  paket, indirim ya da mağaza anan her metin (KVKK/İYS).
- **Reader'ın kendi kanalları:** taslak benden, paylaşan Reader; bağlantılar `?ref=` etiketli.
- **Sonra:** evrensel bağlantı yetkisi · 2-3 Custom Product Page · kazanılmış an paylaşım kartı (SIMULATED)
  · kurucu davet kodu. **Kapanır:** ücretli reklam (gelirden önce) · TestFlight açık link / ön sipariş.
- **Çıkış:** gösterim → indirme oranı · TR/US ayrımı · `?ref` kaynaklı kurulumlar, her kanal eşiğiyle.

### D5 · TEKRAR — ilk gelir sinyalinden sonra
Haftalık etkinlik devri · günlük dönüş · sezon bileti. Geri dönüş teklifi, davet, ödüllü reklam (AdMob)
gelirle kilitli. **389'daki F21 içeriği 09-29'dan sonra ve ancak skor tabanı alındıktan sonra.**

---

## 4 · ÇİTLER — sahicilik yasası

- Para etiği: P1X satılmaz · loot box yok · Quantum Reforge %100 · sahte kıtlık yok · pay-to-win imkânsız.
- Oyuncuya giden her sayı ölçülmüş; kıtlık sayılabilir ve kodda uygulanıyor; deneme şartları açık.
- 272 kullanımdayken **minimum sürüm yükseltilmez** (zorunlu güncelleme ekranında düğme yok, bağlantı bozuk).
- Yayın canlıya çıkmadan mağazaya sürüm gönderilmez. Temel hediye aboneleri gelir sayılmaz.
- KVKK/İYS: izinsiz ticari mesaj yok. Sırlar ve plist içeriği basılmaz. Reader'a telefon görevi verilmez.
- "İlk 14 gün yeni özellik yok" asistanın yazdığı plan kuralıdır (hüküm değil) — Reader değiştirebilir.
- Canlı yazım `yaz` ile · bekçi dolanılmaz · LFA donuk · tap zone'a jest yok · TestFlight kararla (T21).

## 5 · READER'IN ELİ — tek blok (T20)

1. ✅ **`yaz` + `deploy` ONAYLANDI** (2026-09-15: *"İkisini de yap"*) — D0
2. **Tek portal ziyareti:** Apple Developer (Sign in with Apple · dağıtım profili · ileride Associated
   Domains) + Firebase (Google/Apple sağlayıcıları, plist) — D1.1, runbook §0p
3. ✅ **Mağaza: 1.2.1 düzeltme sürümü** (2026-09-15) — S2; gönderimden önce kısa haber · 389 09-29 sonrası, taban alınınca · In-App Event gönderimi — D4
4. **Canlı yazımlar (ölçümden sonra, tek tek):** paket aktivasyonu D3.1 · ASC ürün metni hizası D3.2 ·
   ön kayıt e-postası D4
5. Kendi kanallarında paylaşım (taslak benden) · gerekirse satış raporu yetkili ASC anahtarı ·
   GitHub org erişim denetimi (runbook 15) · ileride AdMob

## 6 · Doğrulama — uçtan uca

- **D0:** `/health` apple.env doğru · yayın hükmü ✅ · MONEY IN tanımı: teslim edilmiş `isTest=false` alım +
  App Store satış raporunda aynı alım.
- **D1:** 1.2.1'de ≥50 ilk açılış · iptaller hariç Google/Apple başarı oranı · varamayan oranı yazılı eşiğin altında.
- **D2:** günlük karne dosyası; her sayı kaynağıyla; paydalar tanımlı; Temel hediyeler hariç.
- **D3:** raf tablosu + gerçek hesapla uçtan uca kare · metin ↔ grant paritesi · Genesis pencere testi ·
  F20.8 test + mutasyon.
- **D4:** gösterim → indirme · TR/US · `?ref` kurulumları · nöbet: kıtlık kelimesi tanıtım/paylaşım/bildirimde 0.
- **Düzen:** T27 üç defterde · `indeks_kapisi.py` 5/5 + taze damga · karne ② yeşil · hafıza işaretçisi.
- **Her kalem:** `npm run test:izole` · `bash tools/nobetler.sh` kırmızı 0 · commit + push (`rev-list --count` 0).
- *Çürütücü incelemenin çürütülen iddiası:* "bildirim adresi doğrulanmamış" — bugünkü ASC dökümünde
  iki ortam için de ayarlı.
