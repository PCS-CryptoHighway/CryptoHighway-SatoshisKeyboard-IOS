# DURUM.md — save point (canlı iOS · son güncelleme: 2026-09-15)

> **Yeni oturum buradan devam eder.** Bu dosyayı oku, `AKTİF GÖREV`in altındaki
> `SONRAKİ ADIM`ı al ve yürüt — soru sorma, plan yapma, başla. Adım bitince bu
> dosyayı **aynı turda** güncelle: iş `TAMAMLANANLAR`a taşınır, yeni `SONRAKİ ADIM`
> yazılır; `~/.claude/plans/fazlar/00-INDEKS.md`de alt-fazın `durum` + `kanıt`
> sütunu yazılır; `python3 tools/plan/damgala.py` (sunucu deposu) damgayı tazeler.
> Çalışma dizini: `~/Documents/CryptoHighwayIOS`, dal `feat/simulated-framing-compliance`.
>
> ⚠ **Tek imleç `~/.claude/plans/PLAN.md`de** (`⟶ İLERLE` satırı). Bu dosya onun
> iOS aynasıdır — ikisi ayrışırsa PLAN.md kazanır.

---

## AKTİF GÖREV — GÖRSEL AUTHENTICITY (Reader'ın duran talimatı)

Reader'ın cümlesi: *"renkler uymuyor geometri uymuyor butonlar görsel deneyim
hâlâ bozuk"* · *"ben GÖRSELDEN bahsediyorum, yazılardan ya da işlevden değil"* ·
*"VIP'te her hangi ne içerikse İNŞAAT OLARAK GEOMETRİK İNŞA EDİLMİŞ ANATOMİK
NİZAM VAR"*. Okuma yasası: verilen her örnek bir AÇIDIR, kalem değil.

### BU TURDA İNEN (2026-09-15)

- **📦 TESTFLIGHT 391 ATILDI + ASC DOĞRULAMASI** (21.291): build 390 → 391, sürüm 1.3. Kapılar:
  333 nöbet · entitlements altın · dil temiz · iki bağımsız sayım EŞİT · `build_borcu_guard` muafiyeti
  basıldı. ARCHIVE/Upload/EXPORT SUCCEEDED. 🔴 Betiğin sözüne GÜVENİLMEDİ: ilk `kapi:durum` sorgusunda
  391 listede YOKTU (390/388/387/386 vardı) — "Apple işlememiş" ile "yükleme olmamış" ayırt edilmeden
  hüküm verilmedi; 4 dk sonra yeniden soruldu → **`build 391 VALID geçerli`**. Build'in taşıdığı dört
  düzeltme: deneme ifşası (zaten vardı) · ölü Güncelle düğmesi → `id6758083635` · sahte aciliyet →
  sayılabilir kıtlık + Y2 nöbeti · puan istemi → bağlandı + nöbet + 3 mutasyon. TELEFON BORCU KAPANDI.
  ÖLÇÜLMEDİ: TestFlight gruplarına dağıtım · düzeltmelerin cihazdaki davranışı. YAPILMADI: App Store'a
  sürüm gönderilmedi (mağazada 1.2 READY_FOR_SALE, incelemedeki build 272) — Reader kararı.

- **⭐ PUAN İSTEMİ ÖLÜ KODDU → BAĞLANDI + NÖBET** (21.290): `ReviewPrompt` beş şartıyla ve kendi
  NotificationCenter bağlantılarıyla hazırdı ama `begin()` hiçbir yerden çağrılmıyordu — 12 kazanım
  sayacı 0, istem hiç sorulmamış. AppDelegate'e tek satır kondu. İLK TASARIM ÇÜRÜDÜ: `PnLCelebration
  Overlay`e elle çağrı eklemek `ClosePopDedup`ı tüketip kutlamanın $+5 pop'unu yutardı; ayrıca
  `fromPnL` saf fabrikadır. ÖNCE ÖLÇÜLDÜ: `.positionClosed` 5 yerden, `.achievementCelebrationEnded`
  1 yerden post ediliyor. YENİ NÖBET `puan_istemi_kurulumu_guard.py` (Y1 kurulum kod olarak ·
  Y2 dinlenen her ad gerçekten post ediliyor, ad listesi kaynaktan çıkarılır, arama ÇOK SATIRLI
  çağrıyı görür · Y3 idempotent · VAKUM). KANIT: M0 yeşil · MK1/MK2/MK3 exit=1 ile ısırdı ·
  KONTROL yeşil · geri bire bir. ÖZ-KUSURLAR: kök yolu `parents[1]` (vakum dalı yakaladı) ve
  `.positionClosed` için dar aramayla yanlış "post yok" iddiası (bu oturumda 4. kez).
  ⇒ 1.3'ÜN DÖRT KALEMİ DE KAPANDI. SIRADA: TestFlight 391 (`build_borcu_guard` push'u bloke ediyor).

- **✅ YAYIN GEÇTİ · /health `degraded` → `ok`** (21.289): 21.281 + 21.283 + 21.284 canlıya taşındı.
  Sağlık çıktısı: `status: ok` · `storefront: clean` · `apple: ok/production` · db/firebase/redis ok ·
  iki worker alive · pm2 restart_time 12. 21.283'ün ulaşılabilirlik ayrımı canlıda İŞLEDİ.
  ÖLÇÜLMEDİ: `metrics.cron` taze boot'ta `unknown` (işler henüz koşmadı) · `metrics.request` hâlâ
  `unmeasured` (eski borç). DEĞİŞMEDİ: MONEY IN kanıtsız; kervan rafı boş (ASC ürünü Reader kararı).
- **🧯 TEST KAPISI SEGFAULT'U** (21.287): yayın ilk denemede düştü ama testler kırmızı DEĞİLDİ —
  272 süitin hepsi PASS, heap 5815→6026 MB tırmandı, süreç 8192 tavanında SEGFAULT (exit 139).
  Makine ölçüldü (128 GB, %94 boş); tavan `HEAP_TAVAN` değişkenine bağlandı ve 12288'e çıktı. Tavan
  ESKİDEN İKİ YERDEYDİ (jest bayrağı + rapor metni) — sabitin iki yerde yaşaması bugün ÜÇÜNCÜ kez
  görüldü. ⚠ ERTELEME: kök çözüm sızıntıyı bulmak ya da süiti shard'lamak (ölçüm borcu).
- **🔗 1.3 DÜZELTMELERİ — ÖLÜ DÜĞME + SAHTE ACİLİYET** (21.288): `Settings.swift` "Check for Updates"
  bağlantıyı PAKET ADIYLA kuruyordu (`app/<bundleId>`) → sessizce hiçbir şey yapmıyordu; kimlik
  ASC'den okundu (`id=6758083635`) ve bağlandı, yanlış yorum düzeltildi. Paylaşım metni "İlk 10.000
  dolmadan" diyordu; kıtlık gerçek ve sunucu-sayaçlı ama ~%0,2 doluyken aciliyet YANILTICI → metin
  sayılabilir hâle getirildi (`body` zaten dürüsttü, dokunulmadı). Y2 nöbeti kördü: kalıp eklendi
  (`<sayı> dolmadan` · `before the first <sayı> fill up`, SAYIYA çapalı — "süre dolmadan" meşru).
  KANIT: M0 yeşil (729 dosya · 3027+3027 anahtar) · MK6/MK7 exit=1 ile ısırdı · KONTROL yeşil ·
  geri yükleme bire bir. AÇIK: `ReviewPrompt` ölü kod (hiç çağrılmıyor); `closePosition` geri
  çağrısı kârlılık bilgisi taşımıyor, bağlama için ayrı ölçüm gerek.

- **🚀 TESTFLIGHT 390 YÜKLENDİ · SÜRÜM 1.2 → 1.3 · ASC'DEN DOĞRULANDI** (21.286): build 389→390 arşivi
  geçti ama Apple reddetti — `CFBundleShortVersionString [1.2] must contain a higher version than the
  previously approved version [1.2]` + `Invalid Pre-Release Train. The train version '1.2' is closed`.
  YAYINLANAN SÜRÜMÜN TRENİ KAPANIR; build numarası yetmez. 1.2.1 DEĞİL 1.3 seçildi: 1.2.1 Reader'ın
  düzeltme sürümü kararıdır ve `surum/1.2.1` dalındadır (ölçüldü: 272 · 1.2), bu dal ise 544 kayıt
  önde/yeni içerik. Apple karşılaştırmayı ONAYLANAN sürümle yapıyor ⇒ 1.3 sonrası 1.2.1 hattı açılabilir.
  İkiz atlanmadı (Debug+Release iki yerde 1.3, kalan "1.2;" = 0). Betiğin "✅ yüklendi" sözüne
  GÜVENİLMEDİ (o satır bir kez yalan söylemişti): `npm run kapi:durum` → **`build 390 VALID geçerli
  yüklendi 0.1 saat önce`**; aynı liste 389'u HİÇ göstermiyor ⇒ 12 Eylül'deki 90382 kota reddi de
  doğrulandı. ÖLÇÜLMEDİ: TestFlight gruplarına dağıtım. YAPILMADI: App Store'a sürüm gönderilmedi —
  Reader kararı (mağazada 1.2 READY_FOR_SALE, incelemedeki build 272).
- **🧮 KEŞİF SÜZGECİ TEK KAYNAĞA** (21.285): teslim kapısı "diskte 344, koşan 332, 12 atlandı" deyip
  arşivi durdurdu. Fark GERÇEK DEĞİLDİ: koşucu deseni `$KOD_SUZ` ile (docstring elenerek) arıyor,
  kapı ham `grep` yapıyordu; 344 − 12 `*_mutasyon.py` = 332. Sınıfın ALTINCI ısırığı — desen iki kez
  inceltilmiş (2026-09-11 `#`, 2026-09-12 docstring), ikisi de yalnız koşucuya işlenmişti. Süzgeç
  `tools/ortak/kod-suz.awk`a çıkarıldı; iki araç aynı dosyayı okuyor, bağımsız sayım KORUNDU.
  KANIT: kapı "332 koştu · diskte 332 keşfedildi (iki bağımsız sayım EŞİT)"; elle koşumda 332 nöbet,
  tek kırmızı `build_borcu_guard` (muafiyetli). ÖLÇÜLMEDİ: süzgecin kendi mutasyon sınavı yok.

- **🧪 MUTASYON KOŞUCUSU ONARILDI + GÖREV TAHTASI ÖLÇÜLDÜ** (21.284): tahta beş kalemde bayatmış —
  #60 kodda zaten yapılmış (`ertele()` + ERROR seviyeli `tick_lost/deferred/recovered`), #61 ve #78
  bugün koşuldu ve yeşil (72/72), #63 diskte, #79 karnesi 13/13. Açık olan tek kalem #62'ydi, üç
  kusurla: karne+yedek `/tmp`de (kanıt kalıcı değil · süreç ölse depo bozuk kalır), koşum düz
  `npx jest` (izole kutu zorunlu), yamalarda ÇIPA TEKLİĞİ denetlenmiyor (`ortak-kos.sh` vardı,
  çağrılmıyordu). Üçü onarıldı. Onarım İLK koşuşta kendi kusurumu yakaladı: M6 çıpası 2 yere uyuyordu
  → `CIPA BELIRSIZ`, exit 1 (eksik kanıtla "geçti" demedi). Çıpa uzatıldı. KANIT: M0 31/31 · TUTTU 8 ·
  KACIRDI 0 · ESLESMEDI 0 · geri `cmp` ile bire bir. AÇIK KALDI: #64/#65/#66 (iOS nöbeti · iOS
  mutasyonu · içerik paketi) gerçekten eksik.

- **🏪 BOŞ_VİTRİN ÖNCELİKLENDİRİLDİ** (21.283): kervan rafının boşluğu bir içerik kararı DEĞİL —
  rafa yalnız `com.cryptohighway.item.<itemCode>` önekli ürün girebiliyor ve bu önek tüm depoda TEK
  dosyada (onu arayan betikte) geçiyor; canlı katalog yalnız `gold_tier_*` · `pack.*` · `sub.*`. Yani
  raf hiçbir veri yazımıyla dolmuyor → ASC'de item başına ürün açılması gerek (READER-EL). Bu yapısal
  ihlal `health.controller.ts:233` (`violations > 0 ⇒ degraded`) yüzünden `/health`i SÜRESİZ kırmızıda
  tutuyor ve kalkanın kendi yazdığı derse göre *"bir sonraki GERÇEK ihlali yutacaktı"*. Kural kalkanın
  `AYRICALIK_YÜKSELTME` emsaliyle ikiye ayrıldı: doldurulabilir raf boşsa İHLAL, doldurulamazsa WARN
  (`storefront.caravanShelf.unfillable`). Muafiyet tarihe değil OLGUYA bağlı — ürün açıldığı gün kural
  kod değişmeden geri döner. KANIT: M0 42/42 · mutasyon 5/5 · komşu 21 süit 187/187 · var olan
  `mutasyon_bos_vitrin_mission_tr.py` 4/4 + SHA bire bir. AYRICA iki öz-kusur kaydedildi: yokluk iddiası
  kapsamsızdı (koşucu `tools/plan/kanit/` altındaydı) ve M4 ilk turda yeşil kaldı (yasa sınanmıyordu →
  C1.1f). ÖLÇÜLMEDİ: değişiklik canlıda değil (yayın gerek) · iOS raf ekranının boş görüntüsü.

- **🎪 ETKİNLİK DEVRİ KANITLANDI** (21.282): yazımdan (18:31Z) sonra ilk `:50` tiki beklendi ve takvim
  okundu (18:53Z) — TOPLAM 6 satır: 3 bitmiş, **3 GELECEK**. Doğanlar: `lfa_tournament_launch--2026-09-18`
  · `trading_cup_launch--2026-09-18` · `double_yield_weekend--2026-09-18`, üçü de `SCHEDULED`, pencere
  **2026-09-18T18:00Z → 2026-09-20T22:00Z**. Okuyucu `devirAnahtari: "bu süreçte açık"` dedi ⇒ değişken
  yalnız dosyada değil KOŞAN süreçte. Satırlar YENİ İÇERİK DEĞİL, üç mevcut tanımın yeni turu (tasarım
  gereği). `EVENTS_ENABLED` açık olduğundan yarın 18:00Z'den itibaren oyuncu takviminde görünür.
  ÖLÇÜLMEDİ: iOS takvim yüzeyinin çizimi · pencere kapanınca ödül dağıtımı (20 Eylül sonrası).

- **✅ DÖRT KOMUT KOŞULDU (Reader izniyle)** (21.281). Sıra: okumalar → yazımlar.
  ① **Bayraklar ilk kez canlıda**: kutu PROD (telemetri 31.399 · kullanıcı 125) · seed 18 / DB 17 ·
  AÇIK 14 · KAPALI 3 (ADS·BOTS·PHOTON) · **DOĞMAMIŞ 1 (TME_STAND_ENABLED)** · sözlüksüz 0.
  ⚠ `EVENT_ROTATION_ENABLED` bayrak değil ORTAM DEĞİŞKENİ — okuyucunun kapsamı dışında (başlıkta yazılı).
  ② **Vitrin uyarısı çözüldü**: `BOŞ_VİTRİN` — kervan rafı **0 kalem, 0 planlı**, 2 kayıt hepsi bitmiş.
  `/health degraded`ın tek sebebi bu; kapatmak içerik/LiveOps kararı.
  ③ **Abonelik TR metni ASC'de**: 4/4 yazıldı, `kapi:urun-metni` ile doğrulandı (sapma 0).
  ④ **Etkinlik devri AÇILDI**: `.env` yedeği + `EVENT_ROTATION_ENABLED=true` + pm2 --update-env.
  İLK TUR ÖLÇÜLMEDİ (iş :50'de koşar; yazım 18:31 UTC).
  🔴 **Aracımın çift sayımı yakalandı**: "18 yerel" derken tekil çift 14'tü (dört aboneliğin en-US satırı
  iki kez). Sebep ÖLÇÜLMEDİ, uydurulmadı. `tekille()` + YASA-6 nöbeti (15/15) + M6 mutasyonu (6/6).

- **🧱 KÖR NÖBET PUSH'U KESİYORDU — ÇAPA SAYIDAN İÇERİĞE** (21.280): `build_borcu_guard` son build
  çıpasını `git log -200` penceresinde arıyordu; `chore(build): TestFlight 388` TAM 201 kayıt geride
  kalmıştı (üçüncü taşma; 2026-09-14'te 60→200 yapılmıştı). Körlük masum değildi: vakum dalı erken
  döndüğü için nöbet **T21**'e ("TestFlight borcu RAPORLANIR ama BLOKLAMAZ") hiç varamıyor, belge
  commit'lerini bile çeviriyordu. Pencere büyütülmedi; çapa İÇERİĞE taşındı, mesafe bilgi satırı oldu,
  vakum sınavı korundu. Onarım sonrası hüküm: **✅ TELEFON BORCU YOK** (son kod `563a8803` telefonda,
  build 389 içeriyor); TestFlight 388 — 389 yüklenmedi, T21'e göre DURUM. Nöbetin MB1/MB2/MB3 kaydı
  vardı ama KOŞUCUSU yoktu → `build_borcu_mutasyon.py` yazıldı: **3/3** + kontrol + taban yeşil.
  🔴 Kendi sözüm düzeltildi: ara raporda "101 kayıt borç" demiştim — o kör nöbetin imasıydı.
- **🚀 YAYIN İNDİ** (21.278 + 21.279 canlıya): Founder pencere kapısı ve prod bayrak okuyucusu sunucuda;
  DEPLOY OK · `/health` 15:12Z `apple {ok, production}` · degraded'ın tek sebebi vitrin uyarısı (1).

- **🗂 RAF TABLOSU + PROD BAYRAK OKUYUCUSU** (21.279): `docs/raf-tablosu-2026-09-17.md` — Apple 11/11
  APPROVED (`kapi:asc`) · ürün metni sapma 0 (`kapi:urun-metni`) · paket rafı TOHUMDAN (`starter_499` tek
  açık; `genesis_founder` kapalı, pencere 72s). 🔴 Bayrakların canlı durumu bugüne dek ÖLÇÜLEMİYORDU:
  `read-phase-flags.ts` prod kullanımında `tsx` istiyor, bu depoda sunucuda tsc/tsx YASAK ⇒ aracın VARLIĞI
  ölçümün yapılabilirliği değildir. Düz-JS `tools/prod-yaz/bayrak-oku.js` kuruldu: prod kapısı + listeyi
  `dist`ten alır + vakum kapısı + üç sınıf AYRI (DOĞMAMIŞ ≠ KAPALI · KISMİ ≠ AÇIK · SÖZLÜKSÜZ görünür).
  Kanıt: **13/13** nöbet · **5/5** mutasyon + kontrol · `tsc` temiz.
  ÖLÇÜLEMEDİ: canlı bayraklar + prod DB paket aktiflikleri — alet bir sonraki yayınla iner, komut CEVAPLAR'da.

- **⏳ FOUNDER 72s PENCERESİ ÖDEME KAPISINA KONDU** (21.278): pencere YALNIZ teklif rayında uygulanıyordu
  (`store-offer.service.ts` `now >= windowEndsAt`); `purchase.service.ts` PACK dalı yalnız `pack.active`
  bakıyordu ⇒ paket açılsa, penceresi dolmuş oyuncu satın alabilirdi = **sahte kıtlık**. Risk latentti
  (`genesis_founder active=false`). Saf çekirdek `src/features/purchase/founder-window.ts`; red `packInactive`
  reddinin ardına, yani **restore dönüşünün ALTINA** kondu (2026-08-10 dersi). Sınır anı teklif rayıyla
  birebir (`>=`); 0/negatif saat "pencere yok" sayılır. Yeni hata kodu icat edilmedi (410 ·
  PRODUCT_NOT_DELIVERABLE + `purchase.founderWindow.closed` logu). Kanıt: **11/11** nöbet · **5/5** mutasyon
  + kontrol (M5 kapıyı söker → kırmızı) · komşu süitler 7/7 · `tsc` temiz.
  AÇIK: katalog ucu hâlâ pencereyi süzmüyor (bugün zararsız — kartı çizen yüzey teklif rayı).

- **🇹🇷 ABONELİK TR METNİ HAZIR — yazım PARK-READER** (21.277): `scripts/asc-abonelik-tr-metni.ts`
  (salt-okur varsayılan; `ALLOW_WRITE=1` olmadan tek PATCH/POST çıkmaz) + `npm run kapi:abonelik-tr`.
  Metin kurallardan geçmeden ağa çıkmaz: açıklama ≤55 (ölçülmüş Apple sınırı) · ad ≤30 · SAYI YASAK
  (merdiven değişince yalanlaşmasın) · ad çevrilmez. Ön kontrol: 4 abonelik, 4'ünde de TR YOK; metinler
  48/37/42/40 karakter. Kanıt: süit **20/20** · mutasyon **5/5** + kontrol · tsc(scripts) temiz.
  🔴 Mutasyon ilk turda GERÇEK boşluk buldu: sınır iddiaları sabitin KENDİSİNE dayanıyordu (55→500'de
  yeşil kaldı) → ölçülmüş sayı literal çivilendi. Aynı gün ikinci kez "kendi kendine bakan iddia".

- **🔍 CANLI ÜRÜN METNİNİ OKUYAN GÖZ KURULDU** (21.276): `scripts/asc-urun-metni-oku.ts` +
  `npm run kapi:urun-metni` (salt-okur; ÖLÇÜLEMEDİ ≠ SAPMA YOK, çıkış 0/1/2). Mevcut kapıların hiçbiri
  metnin İÇERİĞİNİ okumuyordu. **İlk canlı ölçüm: 10 yerel · uyumlu 4 · atıf 2 · sayısız 4 · SAPMA 0** —
  44× yanlış beyan mağazaya HİÇ çıkmamış (artık kanıtlı). Yasa ilk koşumdaki YALANCI KIRMIZI ile dörde
  çıktı (SAYISIZ·UYUMLU·ATIF·SAPMA). Nöbet aracın iki çelişkisini de yakaladı: tepede `token()` ve import'ta
  `main()` → tembel token + `require.main === module`. Kanıt: 10/10 süit · **5/5 mutasyon** + kontrol ·
  `tsc -p tsconfig.scripts.json` temiz.
  🔴 **YENİ BULGU (kapatılmadı):** dört aboneliğin de yalnız `en-US` yerelleştirmesi var — TR oyuncu
  İngilizce görüyor. ASC yazımı ⇒ Reader kararı.

- **💣 VAADİN ÜÇÜNCÜ YÜZEYİ NÖBETSİZDİ — ASC ürün metin belgesi 44× yanlış beyan ediyordu** (21.275).
  `docs/asc-product-metadata.md` 2026-08-12'de donmuş (merdiven değişimi 08-17): dört kademenin sekiz
  Gold vaadi de yanlıştı, iki dilde 16 satır (Ultimate 10.000.000 ↔ sunucu 225.000). Canlıya çıkmamıştı
  (08-17'de açıklamalar sayısız metinlerle değişmiş) ama belge ASC'ye ELLE kopyalanıyor ⇒ tuzaktı.
  16 satır düzeltildi + tek-kaynak notu + `store-promise-parity`e **ASC BELGESİ** bloğu (ürün kimliği ve
  başlık metniyle çapalı, EN/TR lock-step, belge yoksa KIRILIR). Kanıt: 58/58 süit · **4/4 mutasyon** +
  kontrol yeşil · `tsc` temiz · `kapi:asc` mutabakatı temiz (11/11 APPROVED).
  ÖLÇÜLEMEDİ: canlı ASC açıklama metni — ön kontrol bekçiye takıldı, Reader'a `!` komutu verildi.

- **📊 GÜNLÜK SKOR KARNESİ (salt-okur) KURULDU** (21.274): `tools/prod-yaz/gunluk-karne.js` — saf çekirdek
  (`karneMetni`/`oran`/`arizaMi`) + IO kabuğu; kanonik huniyi derlenmiş `dist`ten çağırır (sunucuda tsc/tsx
  yasak), üstüne yalnız iade + hediye ayrımı + kutu kimliği ekler. Yasalar: ölçülemeyen ADIYLA söylenir
  (PAYDA YOK / EŞİK ALTI; '—' ve '%0' yasak) · her sayaç sıfırsa ARIZA (çıkış 1) · hediye gelir değil ·
  her sayı kaynağıyla. Kanıt: `tests/ops/gunluk-karne.test.ts` 19/19 · mutasyon **8/8** + kontrol yeşil
  (`tools/nobet/gunluk-karne-mutasyon-karnesi.txt`) · `tsc --noEmit` temiz.
  **ÖLÇÜLMEDİ: canlıda hiç koşmadı** — alet bir sonraki yayınla sunucuya iner; koşum Reader'ın `!` komutu.

- **⏸ S2 (1.2.1) PARK-READER — Reader durdurdu** (21.273): *"1.2.1 hazırlığına geçme fable 5.1 ile plan
  yapıcaz, yeni içerikler var çünkü."* Duran iş korunuyor: dal `surum/1.2.1` (taban `93f4f785` = build 272,
  2026-08-28) + kayıt `c0a88402` (çökme düzeltmesi 7e586fd2 aktarıldı; tek çakışma düzeltmeden değil arada
  eklenen `handleFailure(_:from:)` imzasındandı — 272'nin imzası korundu). Geçici ağaç kaldırıldı.
  **Derleme yok, gönderim yok.** 272 ölçümü: 547 kayıt geride · deneme ifşası 0 · güncelleme bağlantısı
  paket adıyla (bozuk) · ReviewPrompt çağrısı 0 (ölü kod) · paylaşım satırı yok. Sıradaki: D2/S3 skor karnesi.

- **⏸ S1 ETKİNLİK DEVRİ → PARK-READER** (21.272). Ölçüm tekrar edilmedi (09-10 kanıtı): canlı `.env`de
  `EVENT_ROTATION_ENABLED` YOK · 3 tanım (hepsi ENDED, 08-28/08-30) · devir işi karanlık ve karanlığını
  loga yazıyor. Açılış = prod yazımı + bayrak ⇒ READER-EL; tek `!` komutu CEVAPLAR'da. Sıra durmadı →
  **S2 (1.2.1)** başladı; taban `93f4f785` (build 272) ve düzeltme kayıtları (`1a9e76cd`, `7e586fd2`)
  doğrulandı. Canlı sürüm 1.2 · geliştirme dalı 389.

- **✅ YAYIN İNDİ — iki ortamlı doğrulama + tazelenen site metni canlıda** (21.271, 2026-09-17).
  Test kapısı: kırmızı 6 = taban (geçen 5011); deploy hüküm nöbetleri 10+14 vaka temiz; S1–S6 tamam,
  DEPLOY OK. Canlı `/health` 13:31Z: `apple {ok, production}` · db/firebase/redis/worker'lar ayakta.
  `degraded` sebebi Apple değil vitrin ihlali (1). Sayfa EN "Live on the App Store" + TR "App Store'da
  yayında" + mağaza bağlantısı. ÖLÇÜLMEDİ: kodun canlıda ÇALIŞTIĞI — ilk `isTest=false` alımın TESLİMİ
  bekleniyor (D0.3).
- **🔧 Yayını tutan beş çürük nöbet onarıldı** (21.270). 21.238'de hareket süreleri isimlenince
  (`0.14` → `stateSuresi`) sunucudaki dört ayna iddiası sessizce boş okumaya başlamıştı; bot kalkanı da
  fonksiyonun içinden argümana taşınmıştı. Çapa metinden KİMLİĞE taşındı. Mutasyon ilk turda bir yalan
  yakaladı: kalkan dosyada iki kez okunuyor, "var mı" sorusu ikincisine takılıyordu → iddia SAYIMA
  çevrildi. Karne 3/3 + kontrol yeşil (`tools/nobet/rdl-ayna-mutasyon-karnesi.txt`).

- **💰 PARA KAPISI AÇIK — canlı `apple.env=production`** (21.269, 2026-09-17 13:00Z `/health`).
  Ayar koşullu tek komutla çevrildi (APPLE_APP_ID kapısı komutun içinde), `.env` yedeklendi, pm2
  yeniden başlatıldı. Yan etki: iki ortamlı doğrulama yayına inene dek sandbox alımları düşer →
  yayın aynı turda koşuyor. Site metni tazelendi (landing + kurucu sayfası iki dilde; mağaza
  bağlantısı) — `tests/app` 8 süit/87 test, tsc temiz, commit `c54798f`. ÖLÇÜLEMEDİ: vitrin
  ihlali (1) içeriği — canlı okuma izin bekçisinde; Reader'a `!` komutu verildi. T27: saldırı
  sırası SIRA-PLANI'nın kalanının önünde.

- **🔥 KÜL RAFI — bekleyen mantra parçası TEK BAŞINA UYGULANMAZ** (21.268). Profil kartı
  `MANTRAS EARNED x/N` paydası `earnable.count` — yolsuz satır kazanılamayan 6. mantra vaat eder;
  kül yalnız SPLIT'le doğar, SPLIT eylemi + kül sayacı YOK (şema · uç · iOS 0). Nöbet Y8 +
  MA10/MA11/MK3/MK4; eski MA2/MA5/MA8 b24ee52'den (09-11) beri no-op'tu → çıpa anahtara/kimliğe,
  karne 15/15. Üreteç başlıkları bayat "SPLIT PARK" cümlesinden arındı. Düzeltilen iddialar: 21.265
  "kül rafı kod yaması bekliyor" · ekrandaki "Gold kopyaları sayılır".

- **💳 İKİ ORTAMLI SATIN ALMA DOĞRULAMASI — kod dalda, canlıda değil** (21.267 · sunucu
  `asc-gonderim-kapisi` 6b5eba5). Önce ayardaki ortam; imzası doğrulanmış yük ortam/kimlik
  gerekçesiyle reddedilirse öteki ortam; yalnız 404 öteki StoreKit ucuna. Bulgu: production
  doğrulayıcı sandbox bildirimini KİMLİK hatasıyla reddeder (kütüphane `appAppleId`yi ortamdan
  önce sorar). Kanıt: nöbet 29/29 · komşu 121/121 · tsc temiz · mutasyon 11/11 + 3 kontrol.
  PARK-PROD: ① `APPLE_IAP=production` ("yaz") ② deploy (80 commit + bu; migration yok; kısmi
  deploy çitin dışında).

- **🔴 PARA KAPISI YARI AÇIK — sunucu satın almayı hâlâ sandbox'ta doğruluyor** (21.266).
  Canlı `/health`: `apple.env=sandbox` (not: "App Store yayınında production olmalı").
  Oyun 16:48'den beri mağazada · `kapi:asc` 13/13 temiz · iOS `finish()` yalnız sunucu
  onayından sonra (para kalıcı kaybolmaz, teslim gecikir). Çare 1 (PARK-PROD, Reader
  "yaz"): `yayin-gunu.sh` adım 4 — `.env` yedeği + `APPLE_IAP=production` + pm2 restart.
  Çare 2 (solo, SIRADAKİ İŞ): iki ortamlı doğrulama (`INVALID_ENVIRONMENT`/404'te öteki
  ortam) — runbook'un "tek adım"ı TestFlight + App Review sandbox satın almalarını kırardı;
  aynı webhook iki ortamı birden alıyor. ÖLÇÜLEMEDİ: canlı günlük (vitrin ihlali 1 ·
  bugünkü düşen denemeler) — izin bekçisi "Production Reads" gerekçesiyle kesti.

- **700 dolarlık üretim hattının hesabı + tam envanter** (21.265). 237 ajan: bitti %71,5 ·
  düştü %9,7 (102'si 0 token) · yarıda %18,8 (yazdıkları 135 dosyanın 125'i duruyor).
  30 üretimin 22'si ekranda · 5'i eski ekranın içinde · 1 kod yaması bekliyor · 2 yalnız
  sunucu; hiçbiri mağaza sürümü 272'de değil. Envanter: `ENVANTER.md` +
  `scripts/envanter-uret.py` + https://claude.ai/artifact/3Q5vxDDfyKq8h5iumHFVcC. Ölçüm hatalarım (aynı gün
  düzeltildi): matris v1 şişkin 24 · v2 5 sahte "girişsiz" · envanter v1 nöbet 361 / aday
  51 / alt-faz 617. Ham raporlar + betikler: `~/.claude/plans/fazlar/kanit/f21-hesap-2026-09-15/`.

- **🟢 OYUN APP STORE'DA — "henüz görünmüyor" cümlem en yavaş kapıdan okunmuştu**
  (21.263). Reader: *"onaylanmış bir şeyi ben appstore'a neden koyamıyorum?"*
  Koymasına gerek yoktu — 16:48'de koymuştu. Dört kapı ayrı ölçüldü (18:11–18:17):
  sayfa TR+ABD HTTP 200 · paket adıyla sorgu TR 1 · ABD 1 (Free, 1.2) · adla
  arama TR bulur / ABD henüz bulmaz · numarayla sorgu ikisinde de hâlâ 0. ASC tam
  döküm (yalnız GET, çıkış 0): 1.2 `READY_FOR_SALE` · `downloadable` · aşamalı
  yayın yok · 175 ülkede yayın tarihi bugün · ileri tarih 0 · "removed from sale"
  şeridini destekleyen kayıt 0. DERS: tek kapının sıfırı mağazanın değil o kapının
  hâli; `asc-reach-report.ts`e canlı mağaza satırı eklenecekse soru paket adıyla
  sorgu + sayfa olur, numarayla sorgu değil.

- **Kendi tazelik kapım bir kez yanlış alarm verdi** (21.260). 21.258'in kapısı
  "ikili BU build başladıktan sonra mı yazıldı" diye soruyordu; temiz ağaçtan
  yeniden kurulumda build GEÇTİ ama kapı "BAYAT" deyip kurmadı. Ölçüldü: ikili
  16:54:17 · kaynak 16:51:47 · build günlüğü 0 derleme, 0 bağlama → derleyici
  "güncel" dedi, ikiliyi yeniden bağlamadı; ikili güncel kaynağı zaten taşıyordu.
  Kapı "build düştü, eski .app duruyor" ile "build geçti, iş yoktu"yu karıştırıyordu.
  Soru derleme aracının kendi sorusuna çevrildi: **ikiliden yeni Swift girdisi var
  mı?** Kapsam sınırı yazıldı (Metal/görsel/metin ölçülmez). Sınav
  `scripts/tazelik-kapisi-sinavi.sh` **6/6 + K0** — bizi yakalayan durumu birebir
  yeniden üretiyor (eski kapı reddeder, yeni geçirir). Sınavın kendi K0'ı da ilk
  koşuda yanıldı (`grep` tireyle başlayan metni seçenek sandı); `grep -e` ile
  düzeldi ve K0'ın gerçekten kırmızı olabildiği ayrıca kanıtlandı.
  DERS: mutasyonum hayal ettiğim durumu sınamıştı, gerçeğin ürettiğini değil.

- **🟢 ZİNCİR AÇILDI — Mac yeniden başlatıldı** (21.257). 21.248'in teşhisi bir
  TAHMİNDİ; tek çare dördünü birden çözünce HÜKÜM oldu: `whoami` → `ustareader` ·
  sunucu deposu gönderildi (`rev-list` 0) · Metal indi ve GERÇEK gölgelendiriciyi
  derledi (9504 baytlık `.air` — indirmenin çıkış kodu değil çıktı ölçüldü).
  Sunucu: `perf-tarihce` + `perf-alanlar` kaydedildi ve gönderildi (`8f6e89d`,
  salt okur, sır basmaz — ikisi de grep ile sınandı).

- **Kurulum betiği BAYAT uygulamayı kuruyordu** (21.258). Build adımı
  `xcodebuild | grep` idi — boru çıkış kodunu yuttu; sonra kapı yalnız ".app VAR
  mı" diye sordu, VARDI ama önceki build'den kalmaydı. Cihaz "imza doğrulanamadı"
  dedi; ASIL sebep (derleme düştü) gömülüydü. Çare: çıkış kodu doğrudan +
  TAZELİK kapısı (`-nt` çıpası). Mutasyon 2/2; ve gerçek hayatta İKİ yönde de
  doğrulandı: düşüşte "kurulum DENENMEDİ", başarıda "ikili bu build'de yazıldı".

- **Xcode 27 ana ekranı derleyemiyordu** (21.259). Kod değişmemişti — dosya build
  389 ile bayt bayt aynıydı. Hata önce 834'te çıktı, iki kapanış metoda
  taşınınca **906'ya kaydı**: tek bir ağır nokta değil, `var body`nin ~50
  halkalı TEK ifadesinin toplam yükü. Zincir yerel `let` duraklarıyla **beş
  ifadeye** bölündü; kod `var body`den ÇIKARILMADI (kökü izleyen nöbetlerden
  `sayfa_kenari` özellikle `var body`yi okuyor — taşımak onu kör ederdi).
  Doğrulama: modifier 44 = 44 · kökü izleyen 5 nöbet önce/sonra birebir AYNI ·
  **BUILD SUCCEEDED** · telefonda.

  🟡 AÇIK ALET BORCU: `device-deploy.sh` KİRLİ ağacı kaydetmiyor. Bu kurulum
  kaydedilmemiş değişikliklerle derlendi ama defter kaynağı `b05131a1` yazdı —
  ikilide o kayıttan fazlası vardı. Bu yüzden sıra: KAYDET → kayıtlı ağaçtan
  YENİDEN KUR → gönder.

- **🔴 TEK NOKTADAN KİLİT — makinenin ad çözümü kapalı.** Dört ayrı arıza gibi
  görünen şey tek kök nedendi (hüküm 21.248): grup adı çözülüyor, KULLANICI adı
  çözülmüyor (`id -un` → `501`); ham DNS çalışıyor, sistem çözümleyicisi
  çalışmıyor. Zincir: **ad çözümü kapalı → Metal araç zinciri inemiyor →
  build alınamıyor → telefon eski kodu taşıyor → `build_borcu` KIRMIZI →
  push da yapılamıyor.** Hepsi ONE şeyden. Kod sağlam.
  `scripts/teslim-bekle.sh` arkada bekliyor: ağ açıldığı an kurar ve gönderir.
  Reader'ın terminalinden tek satır da çalışır:
  `! git -C ~/Documents/CryptoHighwayIOS push origin HEAD`

- **METİN KADEMESİ ADLANDIRILDI + MANDALLANDI** (21.251→21.255). Reader'ın
  duran görsel talebine ölçümle dönüldü. `uyum_okunurlugu_guard` yeşildi ama
  kapsamı ÜÇ noktaydı; alan ölçüldü ve **altı düzeltme** aldı:
  1548 (elle grep yanlış) → 2224 ham → 1149 metin → 638 eşik altı →
  550 (şekil elendi: "en düşük 20"nin yirmisi kart zemininin KENDİSİYDİ) →
  485 (gölge elendi: VIP'in oyma DNA'sı) → **312 → 310** (punto okunup her yer
  KENDİ eşiğiyle yargılandı).
  Sonra ÜÇE ayrıldı: **250 taşıyıcı** · 11 kasten sönük kilitli durum ·
  49 ikon. Ve asıl bulgu: 250'nin %94'ü **dört α değerinde**, %98'i beyaz
  ailesinden — yani adı olmayan tek bir kademe 250 kez elle yazılmış.
  Ölçüm kilit soruyu çözdü: **okunurluk ile hiyerarşi çelişmiyor** (α=0.62 →
  7.62 kontrast, birincilin 2.52× altında).
  ⇒ `metinBirincil` / `metinIkincil` / `metinUcuncul` adlandırıldı +
  `metin_kademesi_guard` mandalı (taban 254, yalnız düşer) + mutasyon **5/5**.
  Geniş göç YAPILMADI: 250 yeri tek hamlede çevirmek ölçülmemiş zeminlerde
  yanlış sonuç verir. 🟡 Bu bir TON kararı — yetkisi bende, **vetosu sende**.

- **Kilitli eşya etiketi düzeltildi** (21.253, İKİZ iki dosya). `"UNFORGED"`
  6 punto · kontrast 2.18 · ve gömülü İngilizce (anahtar vardı ama YORUMDAYDI —
  Türk oyuncu çeviremiyordu). 7 punto · α 0.5 (**5.30**) · `item.unforged`
  (TR: DÖVÜLMEMİŞ). Kilitlilik hissi bozulmadı: o sinyali İKON taşıyor.

- **Alet borcu kapandı** (21.244 → 21.250). Nöbetler artık "kod düştü" ile
  "ALET YOK" arasını ayırıyor; süit derleyiciyi GERÇEK kaynakla sınayıp
  sonucu EN ÜSTTE söylüyor. Bugün aynı ders üç kez çıkmıştı.

- **🗺 BİLGİ HARİTASI ÇIKARILDI + iki yedeksizlik kapatıldı** (hüküm 21.246).
  Reader: *"hepsi aynı klasörde mi? ilk günden bu güne dağınık mı?"*
  Ölçüm: bilgi **beş adreste** ve **yapı tutarlı** (her adreste aynı dört motor
  dosyası) — dağınıklık YOK. Ama koruma delikliydi:
  · `~/.claude/plans` bir depoydu ama **19 gündür kayıt sessizce düşüyordu**
    (yazar kimliği tanımsız) — `defter-hukumleri.jsonl` **931 hüküm** dahil
    27 dosya hiç girmemişti. Kimlik yazıldı, 140 dosya sürümde (`fb271ca`).
  · `CryptoHighwayIOS-gorsel/` ve `CryptoHighwayRaporlari/` **hiç depo değildi**;
    içlerinde canlı defterde OLMAYAN **43 kurucu hüküm başlığı** (Tur K1…K37 ·
    YASAKLAR · DOKUNULMAZLAR) + altı kanıt karesi vardı. 52 bilgi dosyası
    `Arsiv/2026-08-yetim-defterler/` altına alındı; kod kopyalanmadı; kaynak
    klasörler **silinmedi** (21.137).
  🔴 **AÇIK:** `~/.claude/plans`in **uzak sunucusu yok** — bugünkü kayıt
  yanlışlıkla silmeye karşı korur, **disk arızasına karşı korumaz**. Bunu
  kapatan tek şey Reader'ın açacağı özel bir depo (~44 MB).
  🟡 **KARAR SENDE:** 43 kurucu hüküm canlı deftere birleştirilsin mi
  (A) yoksa arşivde mi kalsın (B — bugün uygulanan)? `Arsiv/…/OKU-BENI.md`.

- **Cihaz tespiti düzeldi** (hüküm 21.245). `device-deploy.sh` telefonun
  **identifier**'ını `devicectl`in metin tablosunda arıyordu; o tablo
  **udid** basar. ⇒ Telefon BAĞLIYKEN "Cihaz LİSTEDE YOK" dendi ve teslim hiç
  koşmadı. Tespit artık JSON alanından (`identifier` VEYA `udid`), durum
  `tunnelState`ten. Doğrulandı: `connected`.
  🔴 **YENİ ENGEL:** Xcode 27 güncellemesi **Metal araç zincirini** kaldırmış;
  oyunun gölgelendiricisi (`LivingGlass.metal`) onsuz derlenmiyor →
  `xcodebuild -downloadComponent MetalToolchain` koşuyor. Bitince teslim
  yeniden denenir ve `build_borcu_guard` açılır.

- **Beyan sayfa sonunda — beş çağrı yerinin beşi.** Activity'de düzeltilen tek
  yer SINIFA yayıldı; Pro'da beyan `ScrollView`in DIŞINA düşmüştü (parantez
  sayımı modifier kapanışlarını yutuyordu), sınır artık desenle bulunuyor.
  Reader kararı `compliance_metin_guard`a tarihi+cümlesiyle KAYDEDİLDİ (susturma
  değil: her koşuda adıyla basılıyor).
- **Pro aksiyon şeridi kanona çekildi** (indeks 21.213). Ölçüm: `brandCyan` 162°
  ↔ `brandGreen` 160° — iki derece; "kırmızı→cyan→yeşil" gözde
  "kırmızı→yeşil→yeşil"di ve REALIZE zone'u LONG'un rengini giyiyordu. Yön artık
  EYLEMİN malı (Terminal grameri), sınırı GEOMETRİ çiziyor. `kare_uyumu_guard`
  5 → 4: **mandal yükseltilmedi, bileşen kanona çekildi.**
- **`cizim_adi_guard` doğdu** (indeks 21.212). `kare_uyumu_guard`ın yazılı kör
  noktası ölçüldü: takma adla kurulmuş gradyanı okuyamayınca "okuyamıyorum"
  demiyor, EN YAKIN BAŞKA token'ı basıyordu (`pro` karesinde olmayan bir HATA
  rengi). 16 gradyan · 6 dosya çizim yerinde adlandırıldı; yasa + vakum + 2
  mutasyon (kırmızı) + 2 kontrol (yeşil).
- **Mühür dersi** (indeks 21.214). Temizlik betiğim MÜHÜRLÜ bir ölü bağı sildi,
  `altin_yasasi_guard` "KAYIP ÇAPA" diye yakaladı; geri kondu. Aynı dönüşüm
  Günlük Görev kartındaki iki altın kullanımını sayaçta GÖRÜNÜR yaptı
  (0,0,1 → 0,2,1) — sınıflandırma değişmedi, çünkü çapanın kendi gerekçesi o iki
  kullanımı zaten adıyla yazıyordu.

Kanıt: `bash tools/nobetler.sh` → **322 nöbet, kırmızı yok** · derleme temiz ·
`karne/probe/pro.png` + `pro-alt.png` yeniden alındı.

- **Üst navigatör kayıyor — 14 sayfa** (indeks 21.215). VIP ölçüldü: onun SABİT
  üst şeridi YOK. Sınıf sayıldı: 27 sayfada şerit donmuştu. 14'ü çözüldü
  (Ayarlar'da üç kat, Pro'da iki kat üst üste biniyordu — *"kocaman kalın
  çerçeve"*). 13'ü DOKUNULMADAN bırakıldı, sebepleri adıyla yazılı: 3 sohbet
  (ters liste + besteci) · 3 yazılı sticky kararı · 1 sekme seçici · 6 dallanma.
- **Mandal 4 → 5, gerekçesiyle** (indeks 21.216). Kare sayısı 80 → 81: `activity-alt`
  İLK KEZ ölçüldü. Gerileme değil KAPSAM genişlemesi — ve kare AKLANMADI, borç
  olarak yazıldı.

- **Hub anatomisi nöbete dönüştü** (indeks 21.217 · 21.218). Bölümün 2026-05-03
  sözleşmesi bir YORUMDA yaşıyordu; o tarihten sonra giren ÜÇ kart köşe ayracını
  taşımıyordu. `hub_anatomisi_guard` doğdu — kart listesini KAYNAKTAN okuyor,
  hub sessizce büyüyemiyor. Üç karta oyunun kendi `holoFrame`i takıldı (6/6).
  ⚠ ÖLÇÜM BENİ ÇÜRÜTTÜ: "dört kart dört ayrı dil" hipotezim yanlıştı; iki fark
  da tarihli KARARDI. Çürütme hükme yazıldı.
  ⚠ Aynı gün yazdığım iki hüküm çelişti (gradyan CTA ↔ 21.213); yasa daraltıldı,
  gerekçesi nöbetin içinde.

- **Hareket tekleşti — 136 çağrı** (indeks 21.219 · 21.220). Ölçüm: kanonda 6
  hız, oyunda 38. Yalnız AYNI EĞRİ + oransal ≤%15 yakın süreler token'a bağlandı
  (en büyük kayma ±%14 = 30–50 ms). Kalan 351 çağrı (74 ayrı eğri-süre çifti)
  DOKUNULMADI — tasarım kararı, yeniden adlandırma değil.
  🔴 İKİ ESKİ KUSUR GÖRÜNÜR OLDU VE KAPANDI: Reduce Motion 134 yerde yok
  sayılıyordu (ham süre hem kapıdan hem nöbetten kaçıyordu) · yan menü "tören"
  taşıyordu (`ceremony` bir KUTLAMA ölçüsü; menü açılışı VARIŞ → `arrive`).
  Mandallar: 383→265 · 41→38 süre · kanon 158→294 · RDL 480→343 · hex 176→164.

- **Butonlar sınıflandırıldı** (indeks 21.221). 22 çıplak tuşun 3'ü gerçek kusurdu
  (hata ekranlarında KURTARMA tuşu düz metin gibi duruyordu) ve kanonun basamağına
  bağlandı; mandal 22 → 19. Kalan 19 nöbetin başlığına ADIYLA yazıldı: 7'si zaten
  doğru hâli (hukuki metin bağı · glif tuşları), 5'i mühürlü/ölü (MineRift ×4 ·
  çağrısız tip), 4'ü canlı ve sırada.

- **Kap dili — numune ekipman sayfası** (indeks 21.222). O ekranda 8 kap vardı,
  kanonik kabuk çağrısı SIFIR; üç kap kanonun DEĞERLERİNİ elle kopyalıyordu
  (`.colorBlack.opacity(0.2)` = `kartZemini` · kenar 0.18 = `accentBorder()`).
  Kopyalamak benimsemek değil: kanona eklenen dövülmüş bizote o sayfaya HİÇ
  ulaşmamıştı. 2 kap kanona çekildi, mandal 140/46 → 139/48.
  ⚖ Üçüncüsü bilerek bırakıldı: kenarı bir DURUM sinyali (dolu/boş) ve kanonun
  tek-kenarı onu silerdi.
  ⚠ DAĞILIM ÖLÇÜLDÜ: 163 dolgunun %83'ü TEK SEFERLİK → mesele birleştirme değil
  BENİMSEME; ekran ekran numuneyle yürür.

- **🔴 PLANIN PERF BÖLÜMÜ BAYATTI — DÜZELTİLDİ** (indeks 21.223). Plan "taban yok,
  Reader 2 dakika gezsin" diyordu; taban 2026-09-10'da ALINMIŞ (build 360, 69
  örnek, telemetriden — Reader'a görev verilmemiş). Gerçek engel başka:
  **kapı iki yarısıyla kırmızı** (min fps 107 < 110 · takılma 14,5 > 5 ms/s).
  Tabanın işaret ettiği sıradaki iş (PK-teknik-02) de 2026-08-22'de kapanmış,
  `kok_gozlem_guard` çiviliyor. ⇒ Kalan sebep HENÜZ ADLANDIRILMADI ve tahminle
  adlandırılmayacak: HUD'un `hitchNerede` kanalı kodda, sonraki oyun oturumunun
  örnekleri adresi verecek. ⚠ KURAL: kapı kırmızıyken kare başına iş EKLENMEZ —
  altı park efekti + `scrollTransition`/`visualEffect` kapalı kalır; maliyetsiz
  standartlar (`contentMargins` · `privacySensitive` · `textSelection`) ayrı.

- **Sürekli kare avı — hipotez ÇÜRÜDÜ, disiplin ÇİVİLENDİ** (indeks 21.224).
  Takılmanın şüphelisi 21 kare-kadanslı katmandı; ölçüm hepsinin zaten kapılı
  olduğunu gösterdi (8 `.countdown` · 13 `.animation`, hepsi tavanlı/duraklatmalı;
  10 `repeatForever`, hepsi yaşam döngüsü kapılı). Bu cephede av yok — YAZILDI.
  `surekli_kare_guard` doğdu (S1/S2 + vakum + mutasyon 3 kırmızı / 3 kontrol),
  nöbet kendi sınırını her yeşilde basıyor: "takılma ÇÖZÜLMEDİ".
  ⚠ Mutasyon nöbetin KENDİ kusurunu yakaladı: kapı araması sınırsızdı
  (`zZonDisappear` = `onDisappear`) — alt dize tuzağının ÜÇÜNCÜ yüzü, `\b` ile çivilendi.

- **Kap numunesi ② — Pro kökü** (hüküm 21.222'nin uygulaması). 8 kap, kanonik
  kabuk SIFIR; beş dolgunun DÖRDÜ `.colorBlack.opacity(0.2)` = `kartZemini`,
  elle yazılmış. Üçü (grafik kartı · pozisyon satırı · hepsini-kapat kartı)
  kanona çekildi; dördüncüsü boş-durum yer tutucusunda, farklı yapı, bırakıldı.
  Mandal 139/48 → 139/51.

- **Kap numunesi ③ + sınıflandırıcı dersi** (indeks 21.225). `.colorBlack.opacity(0.2)`
  (= elle yazılmış `kartZemini`) araması: ilk desen 2 buldu, HAM sayım 71 —
  dördüncü vakum. v2 hesabı kapattı (59 = 3+1+55) ama 55'lik kovayı ADLANDIRMADAN.
  Açınca: 26 metin tinti (kap değil) + 21 dolgu AMA ŞEKLİ ÖNCEKİ SATIRDA —
  deponun KAYITLI bitişiklik tuzağı (`kap_malzemesi.py` 679'un 23'ünü görmüştü).
  2 kart kanona çekildi (mandal 139/51 → 139/53); 1'i bırakıldı (zemin ayrı
  `some View` değişkeni — kabuk oturmaz, sebebi dosyada).
  🔴 BORÇ: 21 `.fill(` sınıflandırılmadı — bitişiklik varsayımı taşımayan
  ayrıştırıcı ister.

- **Kap borcu ÖDENDİ + prob rotası düzeltildi** (indeks 21.226). Ayrıştırıcı
  bitişiklik varsayımı olmadan yeniden yazıldı (iç parantez tuzağı — sekizinci
  yüz; alet "şekil bulunamadı 20" diye İTİRAF bastı, sessizce düşürmedi).
  20 çıplak kaptan 16'sı kanona çekildi (13 dosya); kanonik kabuk 53 → 69.
  4'ü katman biçimi + 1'i durum-kenarlı → sebepleriyle bırakıldı.
  🔴 VE KENDİ KANITIM YALAN SÖYLÜYORDU: sekme yeniden dizilince `.main`
  Activity oldu ama prob rota tablosu güncellenmedi — `sim-probe terminal`
  sessizce ACTIVITY karesi üretiyordu. Rota `router.navigateToTerminal(.item)`
  oldu, kare doğrulandı; tablonun tamamı okundu, başka bayat rota yok.

- **🔴 ALTI YOL SESSİZCE YANLIŞ EKRANA GİDİYORDU** (indeks 21.227). Sekme
  dizilişi değişince `.main` Terminal olmaktan çıktı; Terminal'e giden altı yol
  o turda okunmadı ve HİÇBİRİ HATA VERMEDİ — "başarıyla" Activity açıyorlardı:
  doktrin hattı tap'i · kimlik töreni Merchant kapısı · TrueMind ctaRoute ·
  **push bildirimi `/terminal`** · Market→Silkroad dönüşü · ölçüm probu.
  Kusuru BEN açtım, o turda fark etmedim; kendi kanıtımı doğrularken yakalandı.
  Altısı da `navigateToTerminal(.item)`e bağlandı + `terminal_rotasi_guard`
  doğdu (T1/T2 + vakum + mutasyon). ⚠ Mutasyon nöbetin KENDİ kusurunu yakaladı:
  T2'nin "var mı" sınavı sınırsızdı — alt dize tuzağının DÖRDÜNCÜ yüzü.

- **Aynı tarama öteki sekmelere** (indeks 21.228). İki bulgu: (a) bir yorum TERS
  yönde bayatlamış — *"Activity bir sekme değil"* diyordu, Activity artık ORTA
  SEKME; davranış doğru, ANLATIM yanlıştı. (b) "kanonik iki-alan deseni" kuralı
  DÖRT dosyada yazılı ama İKİ push deep-link'inde (`/pro` · `/lfa`) tek alan
  yazılıyordu → sonraki push'lar GÖRÜNMEZ yığına düşüyordu. İkisi de düzeltildi;
  sınıf sayıldı: 18 atamanın hepsi eşli, TEK ALAN 0.

- **Push varış aynası nöbete dönüştü** (indeks 21.229). Yönlendiricinin kendi
  yorumları AYNI kusurun ÜÇ olayını kaydediyor (`/friends` · `/inventory` ·
  `/lfa`), üçü de KAZARA bulunmuş; mekanizma her seferinde `default: break`.
  Bugün ayna TAM (sunucu 8 yol · iOS 10 kapı) ama bu rastlantı, güvence değil.
  `push_varisi_guard` doğdu (P1/P2/P3 + V1/V2/V3, AYNA desenini gun_defteri'nden
  alarak sunucu şablon dosyasını okur); mutasyon 3 kırmızı + 2 kontrol, sınav
  İKİ depoya yazıp geri alıyor — koşum sonrası ikisi de temiz.

- **🔴 YÖN DÜZELTMESİ — VIP KANONU HİÇ ÇAĞIRMIYOR** (indeks 21.230). Kabuk
  benimseme sıralamasında `VIPStatusView`: 12 kap, kanonik kabuk SIFIR. Reader'ın
  referans sayfası, çektiğim kanonu kullanmıyor. VIP'in kendi dili ölçüldü:
  kenarın 5/5'i KARTIN KENDİ AKSANI, 2/5'i DURUM taşıyor; dolgunun 3/6'sı yine
  kartın aksanı. Kanon ise herkese aynı nötr dolgu + SABİT turkuaz kenar veriyor.
  ⇒ VIP'te kenar KARTIN, kanonda MARKANIN. Yetenek kanonda VAR (`accent:`) ama
  69 çağrının 7'si kullanıyor.
  ⚠ KOD DEĞİŞTİRİLMEDİ ve "19 çağrı" listem ÇÜRÜTÜLDÜ: araç dosya-kapsamlı, iki
  nokta kontrolü yanlış çıktı. Kapsam-duyarlı okuma ayrı tur ister; olmayan
  kimliği karta takmak kimliği anlamsızlaştırırdı.

- **KENAR KİMLİĞİ MANDALA ÇEVRİLDİ** (indeks 21.231 · 21.230'un borcu kapandı).
  Kapsam-duyarlı okuma (çağrıyı çevreleyen ÜYE gövdesi) çürüyen "19 aday"ın
  yerine gerçeği koydu: **8 veren · 5 gerçek aday · 56 nötr**. Beş adayın dördü
  aynı desendi (eşya seçim satırı, elinde `tier`), beşincisi zaten DURUM rengi
  hesaplıyordu (`pnlColor`). Beşi de VIP'in diline çekildi → **13/69 veren,
  GERÇEK ADAY 0**. Sonra `kenar_kimligi_guard` yazıldı (mutasyon 4/4) — mandal
  geri kaymasın diye. **327 nöbet, kırmızı yok.**
  ⚠ VAKUMUN ONUNCU YÜZÜ, kendi aracımda: düzelttiğim çağrıları çok satırlı
  yazdım, desen tek satır okuyordu, toplam 68→64 düştü ve araç "0 aday" dedi.
  Cevabın bir kısmı düzeltme, bir kısmı KÖRLÜK. DOTALL + ham/desen karşılaştırma
  kapısı (K0b) eklendi; aynı körlük önceki turun "7 veren" sayısını da bir eksik
  göstermiş (gerçek 8).
  ⚠ İKİNCİ KÖRLÜK: yeni nöbet BOŞ AĞAÇTA yeşil yandı; `nobet_vakum_kapisi
  --strict` mandalı kırdı. Taban YÜKSELTİLMEDİ, nöbet düzeltildi (K0a).

- **GEOMETRİ = HİZA · SAYFA KENARI MANDALI** (indeks 21.233). Alfabe hipotezi
  ÇÜRÜDÜ (9 köşe değeri, %88'i ilk üçte — nizamsızlık YOK). Gerçek kusur HİZA:
  39 sayfanın 32'si 16pt, 5'i 20pt, 1'i 24pt. Altısı 16'ya çekildi → **38/39**.
  Sapanların dördü Reader'ın adını verdiği aile: EKİPMAN · FORGE ×2 · KİMLİK.
  Nöbet `sayfa_kenari_guard` (S0 vakum · S1 kanon 16pt) · mutasyon **5/5** ·
  **328 nöbet kırmızı yok** · BUILD SUCCEEDED.
  ⚠ Kapsam dışı ve YAZILI: kenardan kenara 14 sayfa (karar) · negatif pay ·
  arkasında `.background(` olan pay (kutu iç payı — TİP kuralı, dosya muafiyeti
  değil).
  ⚠ Kapsam dersi ÜÇÜNCÜ kez: dosya-kapsamlı ilk okuma 8 değer gösterdi, içinde
  uPnL şeridi vardı; sayfanın KENDİ gövdesine inince gerçek 3 çıktı.
  ⚠ Mutasyon yeşil kaldı — sebebi NÖBET değil SINAV: çapa 5 kez geçiyordu,
  `replace(…,1)` içerideki satırı değiştirdi, no-op oldu. Çapa artık girintisini
  taşıyor + benzersizliği doğrulanıyor.

- **DOLGU YARISI ÖLÇÜLDÜ, EKSİK ÇIKMADI** (indeks 21.232). VIP'in dolgusu
  AİDİYET söylüyor (`tierRung`: `here ? accent.opacity(0.12) : .clear`), kenarı
  KİMLİK. Oyunda "içinde olduğun hâli söylemeyen yüzey" arandı: ham 38 →
  sınıflandırmayla 13 → okumayla 6 → ELLE DOĞRULAMAYLA **0**. Altısı da yanlış
  adaydı; aidiyet dili zaten her yerde konuşuyor, yer yer VIP'ten ZENGİN
  (`matchedGeometryEffect`). KOD DEĞİŞTİRİLMEDİ, NÖBETE ÇEVRİLMEDİ (ihlal 0 +
  sezgisel sınıflandırma = yanlış kırmızı riski).

- **TUŞLAR — NÖBETİN ÜÇ KÖRLÜĞÜ · 19 → 7** (indeks 21.234). Reader'ın listesindeki
  üçüncü kalem. Sayaç ölçüldü, üç körlük bulundu: ① `govde()` kuyruk taşması
  (körlemesine +200 karakter, hep KARDEŞ içerik) ② ATA ÜSLUBU (kapsayıcının
  `.buttonStyle`ı mirastır; `ActionButton` bunu BİLEREK yapıyor) ③ alt-dize
  tuzağı (`Label\(` ↔ `.accessibilityLabel(`). **19 → 13 ölçüm düzeltmesi.**
  ⚠ SAF KAZANÇ DEĞİLDİ: aynı kuyruk DÖRT GERÇEK KUSURU DA gizliyormuş.
  Sonra altı canlı tuş onarıldı → **13 → 7**: ucuncul (StreakGuardPrePrompt
  "Sonra" — 32pt, 44pt eşiğinin ALTINDA, canlı izin diyaloğu · his EKLENMEDİ) ·
  FightBout "kapıya dön" · ikincil (SignalHistorySection "tekrar dene", ÜÇÜNCÜ
  nüsha) · basış (QuantumForge kartı · Wallet açacı · Terminal "Set").
  Kalan 7 açık kusur DEĞİL: MineRift ×4 ölü rota · CustomTextButton ölü tip ·
  PurchaseScreen ×2 hukuki METİN BAĞI.
  **BUILD SUCCEEDED · 328 nöbet kırmızı yok · mutasyon 6/6.**
  ⚠ İki araç iki gerçek üretti (nöbet 13, kopya 14) → sınıflandırma nöbette
  TEK fonksiyona (`sinifla`) toplandı.
  ⚠ M3 yeşil kaldı, sebebi İYİ HABER: merdivenin benimseyeni büyüdüğü için
  "çağrısız merdiven" tek dosyalık düzenlemeyle kurulamıyor; sınav yenilendi.
  ⚠ Mandal notu DÜRÜSTLEŞTİRİLDİ: 19→13 ÖLÇÜM, 13→7 ONARIM — ayrı yazıldı.

- **SESSİZ ≠ GÖRÜNMEZ · KARE KONTRASTI ALETİ** (indeks 21.235). Reader'ın "olmamış"
  dediği Pro sayfasına nihayet BAKILDI (sim-probe + alt-kare).
  ⚠ İlk okuma YANLIŞ: "alt bar kesiyor" sandım, ALT kare dibin TEMİZ olduğunu
  gösterdi (yüzen bar içeriğin üstünden geçer — normal).
  GERÇEK kusur: `MarketProvenanceLine` fısıltı şeridi **2.58 : 1** — WCAG'ın
  İRİ metin eşiği 3.0'ın bile ALTINDA, para yolundaki kartta.
  Niyet ("baskı yok") DOĞRU ve korundu; kusur DEĞERDEYDİ.
  Ölç–değiştir–ölç: **2.58 → 4.42 (0.55) → 4.80 (0.58)** ✅
  ALET: `tools/numbers/kare_kontrasti.py` — saf Python PNG çözücü + WCAG.
  Keşif deseni BİLEREK kırıldı (nöbet değil, argüman isteyen okuma aleti).
  ⚠ SINIF ÖLÇÜLDÜ, TOPLU DEĞİŞTİRİLMEDİ: 1147 renk çağrısının 368'i opaklık
  < 0.45, 203'ü bir METNİN zincirini başlatıyor. **203 bir kusur sayısı DEĞİL
  bir OKUMA LİSTESİ** — kontrast zemine bağlı, zemin ancak KAREDE görünür.
  **328 nöbet kırmızı yok · BUILD SUCCEEDED.**

- **🟡 AÇIK ÖLÇÜM BORCU — "SIMULATED" damgası** (indeks 21.236). `--tara` modu
  Pro'da eşik altı 11 kutuyu grafiğin içinde topladı (Apple 3.1.5(a) filigranı).
  Nokta ölçümü 2.68:1 dedi AMA **o sayı kirli**: bant turuncu fiyat çizgisiyle
  çakışıyor, "mürekkep" filigranın değil ÇİZGİNİN olabilir.
  **KOD DEĞİŞTİRİLMEDİ.** Kapanış yolu (ikisi de SOLO): (a) fiyat çizgisi
  olmayan hâlde kare, (b) filigranı tek başına çizen önizleme karesi.
  ⚠ Uyum BOŞLUĞU değil OKUNABİLİRLİK sorusu: simülasyon iddiasının iki açık
  taşıyıcısı daha var (kart tepesindeki rozet + dipteki tam metin), ikisi de
  karede okunuyor.

- **🔴 SİMÜLASYON BİLDİRİMİ EŞİĞİN ALTINDAYDI — ÜÇÜ DE** (indeks 21.237).
  🔴 **21.236'daki bir cümlem YANLIŞTI ve düzeltildi**: "rozet ve dip uyarı açıkça
  okunuyor" demiştim — GÖZLE iddia, ölçüm DEĞİL.
  Ölçüm: filigran **1.23** · rozet **2.53** · dip uyarı **1.86** (eşik: normal
  4.5 / iri 3.0). Üçü de altında.
  UYGULANDI: rozet 0.45 → 0.58 (türetme: kapsül dolgusu zemini açıyor, rozetin
  KABI kontrastını düşürüyormuş; yeni ~5.15:1) · dip uyarı 0.28 → 0.46 (4.62:1).
  UYGULANMADI + gerekçesi KODUN YANINDA: filigran. 3.0 için α 4 KATINA çıkmalı;
  o da grafiği okunmaz yapardı. ⇒ Filigran artık kayıtta TAŞIYICI değil DOKU.
  ⚠ ARACIN SINIR NOTU DÜZELTİLDİ: "üst sınır" YANLIŞ — küçük metinde (8-10pt)
  kare ölçümü kontrastı OLDUĞUNDAN DÜŞÜK gösterir (ALT sınır). Kanıt: rozet
  karede 2.53, jetonlardan 3.42. ⇒ iri metinde KARE, küçük metinde TÜRETME.
  **BUILD SUCCEEDED.**

- **OKUNABİLİRLİK TARAMASI ÜÇ ANA EKRANDA — SİSTEMİK DEĞİLMİŞ** (21.237 turu).
  `kare_kontrasti.py --tara` üç ekranda koşuldu:
    Pro       → kusur GERÇEK ve uyum metinlerinde toplanmış (düzeltildi)
    LFA       → 6 kutu, hepsi TEK ve komşusuz; ikisi (y≈741/754) devre dışı
                düğmeler (ULTI · ONE kilitli, TAP ATTACK aktif) — WCAG devre
                dışı denetimleri kontrast kuralından MUAF tutar ⇒ doğru hâli bu
    Activity  → 2 kutu, ikisi de tek/komşusuz (doku gürültüsü)
  ⇒ Bir metin satırı yan yana BİRKAÇ kutuya yayılır; TEK kutu metin değildir.
  ⇒ SONUÇ: okunabilirlik sorunu oyun geneline yayılmış DEĞİL — bilerek
    sönükleştirilmiş uyum metinlerinde toplanmıştı ve orası kapandı.

- **🔴 ADLANDIRILMAMIŞ OLAN DENETLENEMEZ — 24 isim, 22 gizli RM ihlali** (21.238).
  Ölçüm: ham sürelerin en çoğu 0.3 (46) ve 0.35 (29), İKİSİ DE kanonda YOK.
  Sebep: tempo kanonda VAR (`panel` spring 0.34) ama YALNIZ YAY olarak —
  eğri isteyen ham sayı yazıyordu. **Kanon eksik olduğu için ihlal ediliyordu**
  (VIP bulgusunun aynı şekli).
  EKLENDİ: `settleSuresi = 0.34` (panelin KENDİ temposu, yeni tempo İCAT YOK)
  + `settle = .easeOut(...)`. ÇEVRİLDİ: yalnız 0.35 grubu (24 yer · %3, algılanamaz).
  ÇEVRİLMEDİ: 0.3 grubu (45 yer · %13 = FEEL değişikliği; hisseden Reader'dır).
  🔴 ASIL BULGU: isim verilir verilmez `reduce_motion_kapisi_guard` kırmızı yandı —
  kırılma DEĞİL AÇIĞA ÇIKARMA. 22 çağrı "Hareketi Azalt"ı ZATEN yok sayıyordu;
  nöbet yalnız `RDLMotion.` taşıyanları denetlediği için ham olanları GÖREMİYORDU.
  Bugün İKİNCİ kez aynı şekil (tuş nöbetinin kuyruk taşması — 21.234).
  KAPI: 17 `travel: true` · 5 `travel: false`, bayrak GÖVDEDEN okundu; güvenli
  varsayılan `true` (şüphede oyuncuya AZ hareket gider).
  **kanon 565 → 633 · ham 264 → 242 · 329 nöbet kırmızı yok · BUILD SUCCEEDED.**

- **🔴 NÖBETİN YEŞİLİ KAPSAMI KADARDIR — animasyonların %59'u RM'yi yok sayıyordu**
  (21.239). 21.238'deki 22 gizli ihlalden sonra GERÇEK sayı soruldu:
  **404 çağrının 239'u (%59) `honest`/`akici` kapısından geçmiyordu.**
  Nöbet yalan söylemiyordu — kapsamını cümlesinde yazıyor; ama o cümle bir
  dipnot değil HÜKMÜN KENDİSİ.
  UYGULANDI: 179 çağrı bağlandı (159 `travel: true` · 20 `false`) → **%41 → %87**.
  ⚠ BEDELİ SIFIR ve bu KODDAN: `honest()` hareket açık + RM kapalıyken
  animasyonu AYNEN döndürür. Varsayılan oyuncu için değişiklik YOK.
  KANIT: Activity karesi önce/sonra birebir aynı tarama (2 kutu, aynı oran).
  🔒 ELLENMEYEN 44: `Components/LFAGame/**` + `LFAPlayView.swift` — tap zone
  geçmişinde İKİ revert var, mekanik tur oraya girmez. AÇIK KALEM.
  ⚠ 9 çağrı desen çözülemediği için atlandı — sayı gizlenmedi.
  ⚠ KENDİ HATAM: yamalayıcı KAPININ KENDİSİNİ sardı (`akici()` gövdesi),
  derleme düştü, geri alındı. **Bir kapı kendini geçemez.**
  **BUILD SUCCEEDED · 329 nöbet kırmızı yok.**

- **BİR NÖBET NE ÖLÇTÜĞÜNÜ SÖYLEMEDEN "TEMİZ" DİYEMEZ** (21.240). Aynı kusur bugün
  ÜÇ kez gerçek hata sakladı (21.234 tuş kuyruğu · 21.239 RM kapsamı · + kendi
  ölçüm aracımın çok satırlı `print(` körlüğü).
  ÖLÇÜM: **361 nöbet · 146 (%40) sayı basıyor · 157 (%43) basmıyor · 58 farklı biçim.**
  NÖBET: `tools/yesil_kapsami_guard.py` (Y0 vakum · Y1 mandal, taban 157) ·
  mutasyon **4/4** (artış→kırmızı · düşüş→mandal sıkılır · nöbetsiz ağaç→kırmızı).
  ⚠ 157 dosya TOPLU DEĞİŞTİRİLMEDİ: her nöbetin ne sayacağı KENDİ konusuna bağlı;
  mekanik sayı eklemek "ölçtüm" yalanı üretirdi. Mandal geri kaymayı durdurur.
  ⚠ Vakum tabanı 5 → 6, gerekçesiyle aynı commit'te (konusu `tools/`, emsali
  `nobet_strings_capasi_guard`).
  🔴 KENDİ HATAM: bugünkü DÖRT mutasyon koşucusunun docstring'i keşif desenini
  ALINTILIYORDU → biri NÖBET sanıldı. Yorum kodu taklit eder. Dördü düzeltildi.
  **330 nöbet kırmızı yok.**

- **🔴 READER BULDU: İÇ İÇE KAYDIRMA — Sinyal tek başına kayıyordu** (21.241).
  *"merge ettiğin sinyal sayfası bazen tüm activity sayfasından bağımsızmış
  gibi tek başına kayabiliyor."* SEBEP: `gomulu` bayrağı ÜÇ şeyi koruyordu
  (GeometryReader · zemin · refreshable) ama KAYDIRMA KABINI korumuyordu.
  `scrollContent()` KOŞULSUZ `ScrollView` kuruyordu (Signal:118) ve
  ActivityView:100'de ikincisi vardı → parmak hangisine düşerse o yakalıyordu.
  ("BAZEN" demesinin sebebi bu.)
  DÜZELTME: `kaydirmaKabi` — gömülüyken kap KURULMAZ; ⚠ kabı kaldırmak yetmez,
  `ScrollView`in 8 üst-düzey çocuğa verdiği ÖRTÜK DİZİLİM de varsayılan
  boşluklu `VStack` ile korunur (yoksa kusur düzelirken yerleşim bozulurdu).
  NÖBET: `gomulu_kaydirma_guard` (G0 vakum · G1 yasa) · mutasyon **5/5**.
  🔴 M1 sınavın kalbi: KUSURUN KENDİSİ geri kondu → nöbet KIRMIZI yandı.
  **BUILD SUCCEEDED · 331 nöbet kırmızı yok · Activity karesi temiz.**

- **KAPSAM TARAMASI — Sinyal kusurunun DÖRT nüshası daha** (21.242).
  21.241'den hemen sonra sınıf tarandı (101 kap · 439 View tipi): 7 aday,
  3'ü dikey-içinde-dikey. ① Signal ✓ düzeltilmişti ② LFAItemEquipSection —
  kabı `.sheet` içinde + `.presentationContentInteraction(.scrolls)`, DOĞRU ✓
  ③ **ProfileItem — DÖRT bölüm** (tradeAsk·inventory·friends·notifications)
  `Profile`ın dikey kabının İÇİNDE kendi dikey kabını kuruyordu; içerik
  `.prefix(3)` ile SINIRLI, yükseklik sınırı YOK ⇒ hiç kaydırmıyor ama jesti
  kuruyor. Dördü de söküldü (`LazyVStack` kaldı, görüntü DEĞİŞMEZ).
  NÖBET GENİŞLEDİ: G2 = bayraktan BAĞIMSIZ genel sınıf (140 kap-içinde-tip).
  Muafiyetler yazılı: yatay kap · perde içeriği · gömme bayrağıyla koşullu.
  Mutasyon **6/6** (M4 tam bu sınıfı sınar).
  ⚠ İki kendi hatam: (a) G2 üye adını satırın SON kelimesi sanıyordu →
  LFAItemEquipSection haksız kırmızı; ad artık yakalama grubundan alınıyor.
  (b) M4 çapası dört bölümde geçiyordu → sınav KENDİ GEÇERSİZLİĞİNİ bildirdi
  (benzersizlik kapısı çalıştı), çapa bölüme özgü hâle getirildi.
  **BUILD SUCCEEDED · 331 nöbet kırmızı yok.**

- **🔴 KASMA ÖLÇÜLDÜ — BACKEND AKLANDI, ADRES TERMINAL** (21.243 · READER SORDU).
  YENİ ALET `scripts/perf-tarihce.ts|.sh` (salt okur): tabanı yargılayan ve yeri
  söyleyen aletler vardı, **ZAMANI söyleyen yoktu**.
  TARİHÇE: son YEŞİL gün **1 Eylül** (118 fps · 0,9 ms); 31 Ağu da yeşil
  (116 · 3,4 · 549 örnek). 10 Eyl 110·14,0 · 11 Eyl 101·5,3 · 13 Eyl 95·5,7.
  ADRES: hitch'in **%78'i `tab.main_diger`** (Terminal · İSİMSİZ), **%2,2'si
  `tab.main_fiyat`** ⇒ **CANLI FİYAT AKLANDI, backend sebep DEĞİL.**
  KARE YÜKÜ: Terminal ağacı 59 `@EnvironmentObject` · 7 `repeatForever` ·
  2 `TimelineView(.animation)` · 1 `Canvas`. En ağır kalem
  `FocusChamberEnvironment` — **BEŞ ekranda** monte (Terminal ×2 · Activity ·
  Dōjō · LFAPlay), Terminal'e 25 Ağu'da indi; 11 Eyl'de iki kare katmanı daha.
  ⚠ TEK COMMIT SUÇLANAMAZ: aynı build 272, 29 Ağu'da 96 fps / 31 Ağu'da 116 fps
  ⇒ varyansın büyüğü OTURUM (süre · ısı · ekran).
  ⚠ KOD ÖZENSİZ DEĞİL: katman ambientOn+ReduceMotion+LowPower+maxFPS kapılı,
  cam 30 fps sınırlı, iş GPU'da. Kusur ihmal değil **BİRİKİM**.
  🔴 KENDİ ÖLÇÜMÜM ÜÇ YERDEN YANLIŞTI (ilk tablo 4-10 kat şişikti): `dbg`
  okunmadı (Debug karıştı) · `faz` okunmadı (açılış ısınması karıştı) ·
  `hitchMsPerSec` eşik sanıldı (o EN KÖTÜ 0,5 sn penceresi; eşik `hitchOrt`a
  uygulanır — FPSCounterHUD:395-397). Üçü de düzeltildi.
  **AÇIK BORÇ:** hitch'in %78'i hâlâ İSİMSİZ. `YayinIzi` damgası 13 Eyl'de
  eklendi ama sonrasında Release örneği DÜŞMEDİ. Kapanış: HUD açık tek oturum
  (Reader'a ölçüm görevi YOK — yalnız oynaması yeter).

### SONRAKİ ADIM

0. **🔴 TELEFON BORCU — cihaz `unavailable`.** `d22bef56` ve sonrası yerelde;
   push `build_borcu_guard` ile bilerek kilitli. Bekleyen taraf BEN'im (Reader'a
   telefon görevi yasak). Cihaz görününce kurulum + push kendiliğinden tamamlanır.
1. **🔴 READER KARARI BEKLİYOR — iniş sayfasının PALETİ.** İnşa tekleşti, palet
   tekleşmedi: `activity-alt` hâlâ 6 renk ailesi (LFA moru · Market turkuazı ·
   Günlük altını · Dōjō yeşili · marka turkuazı · nötr). Soru CEVAPLAR.md'de
   soruldu: iniş sayfası altı hedef kimliği taşımalı mı, yoksa hepsi tek renkte
   durup yalnız GİRİLEN yer mi renklensin? Ürün kararı — ÖLÇÜM değil.
2. **Kalan 13 donmuş şerit** — tek tek okunacak (betikle değil).
3. **Hiç açılmamış platform standartları** (ölçüldü): `scrollTransition` 0 ·
   `visualEffect` 0 · `contentMargins` 0 · `toolbarTitleDisplayMode` 0 ·
   `toolbarBackground` 0 · `containerRelativeFrame` 0 · `privacySensitive` 0 ·
   `textSelection` 0. `navigationTransition(.zoom)` 2 · `matchedTransitionSource` 1
   (anatomi spec'i "EV → ODA kart büyüyerek" diyor).
4. Mandallı borçlar: 383 ham animasyon · 41 süre · 22 çıplak metin tuşu ·
   140 kart malzemesi · 12 kademe-rengi metin yüzeyi.

---

## PARK — İLK DALGA ① F25 · GERÇEK REKABET (iOS yarısı)

Reader'ın cümlesi: *"leaderboards çalışmıyor, insanlar gerçek rekabet haline giremiyor,
saliselik güncellenmesi ve gerçekten çalışması gerekiyor, üstelik ödülleri de gelmiyor,
ne ödül alacaklarını bile bilmiyorlar … görsel deneyim çok kusurlu"*

### SONRAKİ ADIM

**F25 — CİHAZ TURU ("telefona attım, bak" ⏸ → "ilerle" → TestFlight düz build).**
Sim kareleri alındı (2026-09-04, `karne/f25/`): **25.3 İNMİŞ(sim)** — ödül şeridi ekranda
(*"ŞÖHRET SALONU · Bu tahta satın alınamaz · NE KAZANIRSIN 1 APS_MASTER · 2-3 300 Gold ·
4-10 100 Gold"*) · 25.5 AÇIK (hat seçici var, listede kaç hat — seçici kapalı, ölçülmedi) ·
25.1 AÇIK (kımıldama tek karede kanıtlanamaz).
1. `bash scripts/device-deploy.sh` (iPhone Air uyanık + kilit açık) → Reader LeaderBoard'a bakar:
   (a) hat seçicide kaç tahta var (25.5), (b) LFA'da tap atınca sıra kımıldıyor mu (25.1),
   (c) ödül şeridi (25.3 cihaz karesi).
2. Reader **"ilerle"** → `bash scripts/testflight.sh` (düz build; 272 IN_REVIEW'da kalır).
3. Copy borcu **25.14**: ödül önizlemesi `APS_MASTER` ham kodu basıyor → `Item.name` (EN+TR).
⚠ Probe tohumu düzeltildi: `policy.seenVersion` yüksek yazılır (disclaimer'ın meşru
yeniden-onay perdesi ölçüm koşusunu kesiyordu) — yalnız DEBUG + `-seedProbeDefaults`.

Sunucu yarısı (F25.2 ödül teslimi prod sayımı) `kusak-0` oturumunda, PLAN.md imlecinde.

## GÖREV LİSTESİ — iOS'a düşen alt-fazlar (PLAN.md İLK DALGA sırası)

| # | Alt-faz | Ne | Ağırlık |
|---|---|---|---|
| 1 | 25.1 · 25.3 · 25.5 | cihaz kareleri (yukarıda) | 1 |
| 2 | 25.6 → 25.9 | ÜSTÜNDEKİ İNSAN (fark tık cinsinden, tapınca kımıldar) · GEÇİLME ANI (brandRed meşru, satış YASAK) · RAKİP ("bu hafta üçüncü kez", bot YASAK) · KAPANIŞ TÖRENİ (mühür sunucudan) | 1-4 |
| 3 | 11.14 | 7 GÜNLÜK DENEME: `Product.subscription.introductoryOffer` okunur · 3.1.2 ifşası · `.storekit` ×2 paritesi · ölü vaat dizesi kalkar (10 PK) | 1 |
| 4 | 20.4 | çöküş üç katman — crash-free altyapısı sıfır; üçüncü taraf SDK YASAK | 1 |
| 5 | 18.1 · 18.2 | yaş kapısı 17+ · hesap silme asimetrisi (iOS yarısı) | 1+3 |
| 6 | 11.7 | ön kayıt iOS istemcisi (backend 654 satır hazır, iOS'ta 0 çağrı) | 3 |
| 7 | 1.1 → 1.10 | görünürlük: CODEX 41 silüet · quest ışınlanma · Live Events rafı · combo/streak merdiveni sicili · VIP vitrini | 4 |
| 8 | 7.1 | kabuk katmanının dokunuş sağırlığı — anatomi worktree'sinde ölçülür, kök `MainTabView` ailesi burada | 1 |

## TAMAMLANANLAR (31 Ağu — bu hatta inen, commit kimliğiyle)

`541718aa` sıralamada ödül görünür + tahta canlı · `eedee120` sıralama anında canlı (Timer
söküldü, WS) · `f2f1bbae` + `26a0d782` AC-1 sayılmayan koşunun sebebi ekranda
(**kanıt: `karne/probe/ac1-cadence.png` · `ac1-pace.png` — indekste 25.10 İNMİŞ(sim)**) ·
`388c9299` probe LFA sekmesi · `e3625e93` ios_sozlesme_guard worktree kapsamı ·
`8fbad67b` ARK şeridi (makro ark) · `92dbf6a5` TME tören anı · `ab063810` T10 adlandırma satırı ·
`0655dae6` + `5b11fb19` LFA tap outbox (**başka oturum** — `86a3c33f`, ana klasör; "Plan §61"
belgesi diskte yok).

⚠ Bunların **yalnız 25.10'u** indekste kanıtlı; kalanı `ÖLÇÜLMEDİ` — sıradaki turda kare/ölçümle damgalanır.

## ARA KALEM — DROP ORANI 100 KAT ŞİŞİKTİ (2026-09-09, kapandı)

**Kusur:** sunucu `BASE_DROP_RATES.Basic = 1.00` ve birim YÜZDE
(`lfa.waterfall.ts` → `Math.random() * 100`), yani taban **%1,00**. Yanındaki
`// 100%` yorumu kodu taklit ediyordu ve iki ekran o yorumu okumuş gibi
yazıyordu: **paywall** (`LFADropRatesSection` → "Common … 100%") ve **el
kitabı** (`LFATutorialView` → "100%."). Doğru olan tek ekran (`StreakHubView`
→ `dropTiers Basic 1.00`) ödeme kararının verildiği ekran DEĞİLDİ. Paywall
tablosunun kendi toplamı **%100,11** ediyordu — bir olasılık tablosu %100'ü
aşamaz.

**İkinci ve daha sessiz kusur:** Σ taban = %1,11079 ⇒ vuruşların **%98,88921**'i
BOŞ döner ve bu sayı oyunun hiçbir yüzeyinde yazmıyordu (kapsam: tüm .swift +
EN/TR tabloları + ContentPacks + AppStoreSubmission → 0 açıklama). T10:
zorluk gizlenemez.

**Yapılan (yalnız EKRAN — sunucuya DOKUNULMADI):** paywall + el kitabı `1.0%`
yazıyor · kademe adı kanonikleşti (`Common` → `Basic`) · dört yüzeye de
"hiçbiri %98,9" satırı kondu (paywall tablosu · el kitabı · streak kartı ·
abonelik rehberi modalı) · EN+TR aynı turda · el kitabının oran cümle-anahtarları
nokta-anahtara taşındı (strings_doctor C4 720 → 718).

⚠ **Sunucu sayısı DEĞİŞTİRİLMEDİ ve değiştirilemez:** LFA mekaniği anayasa ile
DONUK, değer `tests/lfa/lfa-freeze.test.ts` + `tests/lfa/serelti-davranisi.test.ts`
ile çivili. "Ayrışmada suçlu backend'dir" kuralı bu vakanın İSTİSNASIDIR —
`Basic`i 100 yapmak her Omegatsu'ya garantili Gold/Scroll musluğu açardı.

**Nöbet:** `tools/numbers/drop_merdiveni_aynasi_guard.py` (YENİ) — 5 yasa
(Y1 ayna · Y2 hiçbiri satırı · Y3 toplam ≤ %100 · Y4 kanonik ad · Y5 iki dil).
M0 yeşil · 4 mutasyon (her biri kendi yasasını kırdı) · 1 kontrol yeşil kaldı.
Kanıt: bu turun mutasyon karnesi; `tools/nobetler.sh` diskten keşfettiği için
ayrı kayıt dosyası düzenlenmedi.

## BACKLOG (gizlenmiyor)

- **WS saniyede bir kopup bağlanıyor** (outbox commit'inin kök nedeni) — sunucu tarafında mı, ölçülmedi → F19/F20 alt-faz adayı; outbox bir yama, kök neden değil.
- iOS sözleşme borcu: `evidence` · `askKind` (19.8).
- `SittingArc.swift` mikro ark (makro indi) — 6 · cila.
- DM gelen kutusu canlı rozet — indi mi, kare yok.
- Motor ikinci yarısı: `CryptoHighwayIOS-anatomi` (F0.8) — bu oturum kurar, çakışma yok (anatomi ajanı aktif değilse).
- 7 unindexed commit (yukarıda) → alt-faz damgası.
