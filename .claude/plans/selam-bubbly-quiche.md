# GÖRSEL DEVRİM — TAZE PLAN v2 (2026-08-29, K26 sonrası "yeniden deneme")

## Kuzey Yıldızı (değişmez)
> Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. (görsel = kanca; doktrin = asıl ürün; MONEY IN)

## Context — neden taze plan

İlk plan (v1) uygulandı: motor kuruldu, PULSE/zemin/uyanış indi, 26 hüküm turu döndü (K15→K26, tamamı `HUKUM-DEFTERI.md`'de). Sonuç bilançosu:
- **Bulunan tek gerçek beğeni:** İLK VAY (K18) — sayının canlanması + uçan rakamlar + tıklar + şiddet; sonra "biraz vay" kopma flaşı (yokluk testi: gidince üzdü) ve "biraz iyi" şok çizgileri.
- **Büyük ders (K23):** eklemeci refleks İLK VAY'ı kakofoniyle boğdu — "canlıdaki daha iyi" noktasına dek.
- **K26 sıfırlaması:** PBE oyuncu yüzeyi canlı görünümüne bit-for-bit döndürüldü; tüm efekt motoru RAFTA mühürlü bekliyor (`PulseKit.swift` motor + vitrin altyapısı; pulse bekçisi motor modunda).

**Yeni deneme = v1'in tersine, KADEMELİ KÜRASYON:** tek tek ekle, her adımda telefonda hüküm al, sözlükle işle. Yönetmen küratördür; stüdyo uygular-kanıtlar-sorar.

## Yasalar (defterden — planın anayasası)
1. **Hüküm sözlüğü (K24):** "vay be"=dokunulmaz · "biraz vay/iyi"=kalır · "ANLAMLI"=koru+işle, SİLME · nitelemesiz ret=kaldır.
2. **Kakofoni yasası (K23):** an başına ≤1-2 olay; damgasız katman sahneye giremez; "vay değil"e katman ekleyerek cevap YASAK.
3. **Auto-mod yasak (K21):** stüdyo deseni hüküm değildir; ölçek/karakter sıçramaları yönetmen fikrine bağlanır.
4. **Vay anatomisi (K19/K22):** vay = ANA ÖĞENİN dönüşümü + OLAY; doku cilası asla.
5. **Sözlük (K26):** her emir PBE'de; "canlıya al/çevir" = PBE'yi canlı görünümüne döndür. CANLI SUNUCUYA DOKUNULMAZ.
6. Vitrin kapısı (K17): hiçbir görsel, stüdyo kendi gözüyle görmeden telefona gitmez. Önce defter, sonra ekran; küçük sık commit+push.

## KADEMELİ İNŞA — her kademe: kod (raftan geri bağla) → vitrin karesi (kendi gözüm) → bekçi+132 nöbet → kişisel-takım Release reçetesi (DURUM 5. tur) → TELEFON → CEVAPLAR+bildirim → YÖNETMEN HÜKMÜ → sözlükle işle. Hüküm gelmeden SONRAKİ KADEMEYE GEÇİLMEZ.

**Kademe 1 — SAYININ CANLANMASI (minimal çekirdek):**
`TerminalValueCard.swift`'e yalnız: ısı/buz tint (pulseTint; kanon tokenlar `pulseEmber/pulseIce*`), YÖNLÜ yuvarlanma (`numericText(countsDown:)` — K25 canlı-uPnlBar kanonu; artışta yukarı, silmede aşağı), hafif glow+mikro kabarma (`pulseScale = 1.0 + 0.03*m` — bekçi izi), `ValueHeat.measure` şiddeti, `PulseHaptics.tick` parmak tıkları. UÇAN RAKAM YOK bu kademede. Bekçi sahne moduna döner (TVC izleri geri: `pulse_cekirdegi_guard.py` MUHUR'a TVC bölümleri + `for rel in (TVC, PK)` — K18 orijinal listesi).

**Kademe 2 — UÇAN RAKAMLAR:** `sparks` bağı geri (SparkField/SparkCanvas rafta hazır): 2-3 glif, ısı yukarı/buz aşağı, spawn değişen uçtan + K21 aim ölçümü (valueTextWidth deseni), K24 karakterleri (kor kararması + buz ışıltısı gliflerde).

**Kademe 3 — KOPMA FLAŞI:** isBirthFlash parçacığı + 4-kollu yıldız çizimi (K18-e değerleri; rafta hazır).

**Kademe 4 — ŞOK ÇİZGİLERİ:** isShockLine + K21 kuralları (sayı=rakam değeri 0-2→1…9→4; boy=44+20·digits+60m).

**Kademe 5+ (yalnız yönetmen isterse, ayrı hüküm turlarıyla):** uyanış töreni (AwakeningHost overlay bağı — cihaz doğrulaması hâlâ açık) · ufuk zemini (FocusChamber LivingGlassLayer bağı) · rafta olmayan yeni fikirler (önce vitrin varyantı + fotoğraf).

**Geri alma kuralı:** bir kademe nitelemesiz ret alırsa O KADEME sökülür (raf durur), akış yönetmen kararıyla sürer.

## Dosyalar / yeniden kullanılacaklar
- Motor (hazır, dokunma): `CryptoHighway/NewComponents/Pulse/PulseKit.swift` (ValueHeat, PulseHaptics, SparkField/Canvas — raf mühürleri üstünde; kademe bağlandıkça mühür notu güncellenir)
- Sahne: `CryptoHighway/NewComponents/Terminal/TerminalValueCard.swift` (şu an canlı-taban; kademeler buraya bağlanır)
- Bekçi: `tools/numbers/pulse_cekirdegi_guard.py` (kademe 1'de sahne moduna döner; her kademede izler büyür)
- Vitrin: `CHW_VITRIN=1` + CH-Vitrin sim (AD628631…) — senaryo hazır
- Teslim: kişisel-takım Release reçetesi `DURUM.md` 5. tur (entitlements boşalt + 4 StoreKit satırı + cihaz-hedefli build + install/launch + `git checkout --` geri al)

## YAPILMAYACAKLAR (yönetmen kaydı, 2026-08-30 — soruları üzerine mühürlendi)
- **JuiceEngine KURULMAYACAK.** v1 planındaki bu isim hiçbir zaman inşa edilmedi ("her olaya tek merkezden his verecek beyin" bir hayaldi); yapılan tek şey Terminal'e özel küçük his kutusuydu (PulseKit — rafta). Yönetmen açıkça istemedikçe merkezi his sistemi diye bir şey YAPILMAZ.
- **120fps / Info.plist oynaması YOK.** `CADisableMinimumFrameDurationOnPhone` anahtarı CANLININ kendi malı (bakım ekibi 2026-08-24'te ekledi; stüdyo dokunmadı, dokunmaz). Performans ayarı bu planın kapsamı dışıdır.

## Doğrulama (her kademede)
Build 0 hata · vitrin karesinde YALNIZ o kademenin öğesi görünür (fazlası = kakofoni ihlali) · bekçi + 132 nöbet yeşil (`--no-verify` yasak) · telefonda `Launched` · yönetmen hükmü CEVAPLAR+defterde işlenmeden yeni kademe YOK.

## İlk hamle (onay sonrası)
Defter güncellemesi (bu planın DURUM/defter kaydı) → Kademe 1 kodu → vitrin → Release → telefon → "Kademe 1 telefonunda" bildirimi → hükmün.
