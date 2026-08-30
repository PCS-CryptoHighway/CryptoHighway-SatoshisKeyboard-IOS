# DURUM.md — Save Point (Görsel Devrim, Test Sunucusu)

**YENİ OTURUM NASIL DEVAM EDER:** Bu dosyayı okudun; şimdi `THE_NEW_READER.md` ve `HUKUM-DEFTERI.md`'yi oku (CLAUDE.md'nin zorunlu sırası). Sonra aşağıdaki AKTİF GÖREV'in SONRAKİ ADIM'ından devam et. Kullanıcı "MONEY-IN" yazdıysa protokol gereği soru sormadan uygula. Her adım bitiminde bu dosyayı güncelle + commit + push.

---

## AKTİF GÖREV
**K28 BİRLEŞİK PLAN v3 (2026-08-30) — "HER ŞEYİ DURMADAN YAP" MODU**

K28: v1 vizyonu + v2 yasaları birleşti; hüküm-bekleme kapısı KALKTI (teslimler durmadan; hükümler geldikçe düzeltilir); CANLIYA DOKUNULMAZ; kopma flaşı kesin emirle geri. TESLİM 1 ✅ (2026-08-30 ~01:1x): TVC sparks bağı → kademe 2+3+4 birden (glifler K24 karakterli + FLAŞ + çizgiler) + uyanış (NewTerminalView overlay) + ufuk zemini (FocusChamber) + bekçi K18 tam listesi (20 iz). Kanıt: `K28-KANIT-birlesik-set.png`. Release TELEFONDA (App installed + Launched); cerrahi geri alındı. **TESLİM 2 ✅ (2026-08-30 ~01:4x): THE READER OYUNDA** — ReaderPresence.swift (kapüşon V2; faz→varlık eşlemesi: idle 0.30/0.90 → omegatsu 0.90/1.12 + lift; RDLMotion.panel geçişi; LivingGlass paused disiplini) + FocusChamber `readerPresence` opt-in param (ZStack katmanı, cfg?.accent) + DojoHome & LFAPlay çağrıları AÇIK (diğer ekranlar bit-for-bit) + vitrin reader sahnesi SEANS PROVASINA çevrildi (faz döngüsü 1.8s, statik epoch). Kanıt: `K28-READER-faz2/faz3-yaklasti.png` (yaklaşma iki karede). Release TELEFONDA; cerrahi geri alındı. **K29 ✅ (2026-08-30 ~02:0x): BAKIŞ TAKİBİ (yönetmen fikri, MLBB paralaksı)** — GazeMotion (CoreMotion 30Hz, giriş-tutuşu nötr referans, ±0.5rad→[-1,1], üstel yumuşatma 0.18; cihaz-only sarmal, RM'de kapalı, onDisappear stop) + ReaderFigure `gaze` paramı (default .zero=bit-for-bit; kapüşon gözbebeği w*0.022/h*0.014 kayma) + figür paralaksı (6/4pt offset). Sim karesi parite kanıtı; his yalnız cihazda. Release TELEFONDA. **K32 ✅ KOD (2026-08-30 ~02:3x): RITUAL çekirdeği** — RitualSigil (sekizgen + 28 gün-yuvası çentik, 7.'ler hafta mührü, merkez sayı; TrueMind streakDays + available kapısı; DojoHome başlık altı, fetchIfStale) + NADİR ONAY (.readerNod: TrueMindViewModel receiveValue'da streak ARTINCA post → ReaderPresence tek-atış 4° baş eğme, reveal+arrive, RM'de kapalı) + vitrin sigil provası (streak:12). Kanıt: `K32-RITUAL-sigil.png`. ⚠ TELEFON KURULMADI (kablo "unavailable" — 02:28); kablo gelince Release reçetesi tek adım. **K33 ✅ (2026-08-30 ~03:0x): ZARF TÖRENİ + SOĞUMA** — RitualSigil.reveal (çentikler sırayla, sayı 0.55-1 bandında; default 1=eski hal) + DojoHome günde-bir tören (ritual.envelopeDay gün-bayrağı; RDLMotion.ceremony — Dōjō'nun tek giriş-ceremony'si) + readerCold zinciri (streak==0 → usta pulseIceDeep %70 karışım + varlık %70; ReaderPresence.cold ← chamber.readerCold ← DojoHome). Sapma kaydı defterde (kart yasası → tören odada). Release TELEFONDA (kilit-açık build + kablosuz install; ilk deneme kilitli telefonda ESKİ binary kurmuştu — yakalandı, düzeltildi). **SIRADAKİ (durmadan): YAMA 3 — THE GATE + ONE LANGUAGE.**

Plan dosyası: `.claude/plans/selam-bubbly-quiche.md` (worktree kopyası; v2 = 26 turun dersleriyle). Model: sıfır noktası=canlı görünüm; KADEMELER tek tek, her kademede vitrin(kendi göz)→bekçi+nöbetler→Release reçetesi→TELEFON→HÜKÜM (sözlükle) → hüküm gelmeden SONRAKİ KADEME YOK. Kademeler: 1) SAYININ CANLANMASI (tint+yönlü yuvarlanma+glow+kabarma+tık; parçacık YOK) → 2) UÇAN RAKAMLAR → 3) KOPMA FLAŞI → 4) ŞOK ÇİZGİLERİ → 5+) yönetmen isterse (uyanış/zemin/yeni fikir vitrinle). ŞU AN: Kademe 1 uygulanıyor.

K26 (2026-08-29 ~20:0x): Yönetmen sözlüğü çözüldü ("canlıya al" = PBE'yi canlı haline döndürmeye dahil et; canlı sunucuya taşıma DEĞİL — canlıya Claude hiç dokunmadı, dokunmaz). PBE oyuncu yüzeyi çatal-noktası (e35f1711) haline checkout edildi: TerminalValueCard/NewTerminalView/FocusChamber/MatrixRain bit-for-bit canlı-taban. PulseKit+vitrin+Reader aletleri depoda hazır; pulse bekçisi MOTOR MODUNDA (11 iz, yalnız PulseKit). Release TELEFONDA (App installed + Launched). SONRAKİ ADIM: yönetmen telefonda canlı-parite kontrolü yapar; sonra "şunu ekle" dedikçe TEK TEK ekleme turları (aday rafları: PULSE canlanma+yön, uçan rakamlar, flaş, çizgiler, uyanış, zemin — hepsi commit tarihinde hazır).

*(Eski aktif görev arşivi: YAMA 1 VAY TURU K18-c→K25 — hüküm defterinde tam)*

K18-c (2026-08-29): Yönetmen Yama 2 geçişini REDDETTİ: "yama 1 bir vaybe hariç olmadı, niye geçiştiriyorsun." İtiraf defterde; YASAK yazıldı (yama atlamak). Reader varyantları RAFA (ReaderFigure.swift + vitrin sahnesi + fotoğraf duruyor; Yama 1 kapanınca döner). VAY PUSULASI: dokunuşa kişisel cevap (K18 formülü) — pasif dekor oyuncunun eylemine cevap verir hâle getirilecek; vizyon aslı: "kazanç büyürken EKRAN ısınır".

**CEPHE 1 İNDİ (2026-08-29 16:2x):** ZEMİN-PULSE BAĞI — PulseWorld (PulseKit §2.5; kayıt+matematik, timer/state yok) + LivingGlassLayer.dunyaTepkisi (sqrt eğrisi, 0.9s sönüm; ilk karede lineer karışım solgun kalmıştı). Vitrin kanıtı: `K18c-KANIT-zemin-isi/buz-vurusu.png`. Commit f6dd64e9 push'lu. Kişisel-takım Release reçetesiyle TELEFONA kuruldu ve başlatıldı; cerrahi geri alındı (git temiz). CEVAPLAR 11. tur yazıldı.

**K18-d (2026-08-29): SESSİZ SAPMA İTİRAFI** — yönetmen yakaladı: plandaki "kayıpta buz" KAZANÇ/KAYIP dili = CryptoMarket'in işi (Terminal'de kayıp yok; oradaki PULSE = yazma hissi, İLK VAY). PULSE @ CryptoMarket (paranın duygusu: kâr ısıtır, zarar dondurur+çatlatır, IT IS GOING TO HURT MORE görselleşir) HİÇ YAPILMAMIŞTI → Yama 1 cephe listesine girdi. SESSİZ SAPMA yasağı deftere.

**K18-e (2026-08-29 17:0x): TERMİNAL ÖNCE — "vay değil = iş emri" yasası.** Kıymık (2) + doğuş (4) yeniden doğdu: KOPMA FLAŞI (4 kollu köşeli yıldız, 0.14s, doğuş anı görünür), az-ama-iri parça (4+8m; koni sıkı ±0.45/±0.35), kor türbülans+sönerken kararma/küçülme, buz uç glint'i. Vitrin kanıtı: `K18e-KANIT-kopma-flasi-koz-zemin.png` (POSTER: flaş+kor+közleşen zemin), `K18e-KANIT-buz-kirilmasi.png`. Release TELEFONDA (App installed + Launched); cerrahi geri alındı. Dokunulmazlar (1/3/5/6) el sürülmedi.

**K19 (2026-08-29 17:1x): İDRAK TESTİ + KULVAR DEĞİŞİMİ.** Hüküm: flaş "biraz vaybe"; kıymık/kor/glint vay değil; "yuvarlakla köşeliyi ayırt edemiyorum" → DERS YASALAŞTI: VAY=OLAY, doku cilası vay üretmez (YASAKLAR'da). İşlendi: soyut kıymık ikincil (3+5m, küçük), ŞOK ÇİZGİLERİ eklendi (vuruş ucundan 2-3 çakan keskin ışık, 0.22s, easeOut boy + incelen sönüş), glif sayısı şiddet-ölçekli (2+m*3 — "sayıdan kopan sayıdır"). Flaşa ve dokunulmazlara (1/3/5/6) DOKUNULMADI. Kanıt: `K19-KANIT-sok-cizgileri-olay.png` (flaş+çizgiler+glif merdiveni+köz zemin tek karede), `K19-KANIT-rakam-enkazi-buz.png`. Release TELEFONDA; cerrahi geri alındı.

**K20 (2026-08-29 17:3x): ŞİDDET SAHNEYE ÇARPTI.** Hüküm "vay be değil ama şok çizgileri biraz iyi gibi" → iki hamle: (1) PulseShake (GeometryEffect; sönümlü çift-eksen, m>0.3 eşiği, reveal tetikli, reduceMotion saygılı) — sayı vuruşta SARSILIYOR (fotoğrafla kanıtlanamaz; his cihazda); (2) şok çizgileri 2× (size 120+200m, thick 4.2, devde 4 çizgi). Kanıt: `K20-KANIT-rakam-enkazi-isi.png`. Release TELEFONDA; cerrahi geri alındı. Dokunulmaz izler + flaş el sürülmedi.

**K21 (2026-08-29 18:0x): BEŞ PARÇA.** (1) AUTO MOD yasağı (stüdyo deseni ≠ hüküm); (2) AİM düzeltildi — spawn-x gerçek piksel ölçümünden (valueTextWidth + tek-karakter payı; 7 basamakta kanıtlı: `K21-KANIT-aim-duzeldi-kristal.png`); (3) yönetmen fikri: çizgi boyu BASAMAKLA (44+20×digits+60m); (4) yönetmen fikri: çizgi sayısı RAKAM DEĞERİNDEN (1+min(3,d/3)); (5) yuvarlak/kristal karşılaştırması: SparkStil anahtarı (oyun yolu daima kristal; vitrin CHW_SPARK_STIL=yuvarlak), iki kare + stüdyo hükmü (KRİSTAL — marka köşeli, P1X akrabası, ton ayrımı okunur) CEVAPLAR 16. turda; son söz yönetmende. Release TELEFONDA; cerrahi geri alındı.

**K22 (2026-08-29): PLAN MODU + RADİKAL TUR ONAYI.** "Vay be dedirtmedi" + plan jesti → onaylı plan (worktree `.claude/plans/selam-bubbly-quiche.md`): soyut kıymık ÇÖPE; SAYI HAYALETİ (RealizePop yüksel/sön kanonu: spring(0.3,0.6) pop, -30pt rise, easeIn(0.4) söniş); SAYININ ÜSTÜNDE OLAY (ısıda mask'lı kor süpürmesi — offscreen_census kırarsa mask'sız şerit yedeği; buzda çatlak izi); PulseShake'e screenShakeOn kapısı. Keşif raporu bulguları: RealizePop TAM anatomisi + Terminal vuruşunda ses YOK (bilinçli) + screenShakeOn ayarı mevcut. AKTİF: uygulama.

**K22 UYGULANDI (2026-08-29 18:5x):** Soyut kıymık + SparkStil ÇÖPE; SAYI HAYALETİ (ghostText parçacığı; ısıda yukarı+1.12 büyüme+közleşme, buzda düşüş; RealizePop kanonu) ✅ vitrin kanıtlı; KOR SÜPÜRMESİ (plusLighter şerit — mask'sız yol; harflerde akıyor) ✅ kanıtlı; BUZ ÇATLAĞI (CrackOverlay: koyu kontur+buz çizgi+kavşak elmasları; ilk 1.1px sürüm görünmezdi → 2.8+1.4 çift stroke) ✅ debug-sabitleme karesiyle kanıtlı, sönüş geri açıldı; PulseShake'e screenShakeOn kapısı ✅. Kanıtlar: `K22-KANIT-vurus-anatomisi/hayalet-dusus/buz-catlagi.png`. Release TELEFONDA; cerrahi geri alındı. SIRADA: yönetmenin K23 VAY TESTİ — aşılmazsa kulvar kapanır, yeni yol BİRLİKTE aranır.

**K23 (2026-08-29 19:1x): KAKOFONİ HÜKMÜ + İLK VAY'A DÖNÜŞ.** "Canlıdaki daha iyi, o derece kötüleştirdin" → itiraf + KAKOFONİ YASASI (an başına ≤1-2 olay; "vay değil"e katman ekleyerek cevap YASAK). Yönetmen seçimi: İLK VAY'a dön → K18-sonrası HER katman söküldü (flaş, şok çizgileri, PulseShake, PulseWorld zemin bağı, hayalet, süpürme, çatlak, kıymık zaten ölüydü). Kalan çekirdek: canlanma + 2-3 uçan glif + tık + şiddet + aim tamiri. Bekçi 20/20 iz yeşil; vitrin karesi `K23-KANIT-sade-cekirdek.png`; Release TELEFONDA; cerrahi geri alındı. SIRADA: yönetmenin sade-çekirdek hükmü; eklemeler ancak TEK TEK ve yönetmen isteğiyle.

**K24 (2026-08-29 19:2x): HÜKÜM SÖZLÜĞÜ + ANLAMLILAR GERİ.** "Anlamlı=koru ve işle" yasası + yokluk testi (flaş gidince üzülme). Geri: kopma flaşı (K18-e aynen), şok çizgileri (K21 kuralları, digits paramı geri), kor hikâyesi→GLİFLERDE (sway+kararma), buz ışıltısı→GLİFLERDE (glint nabzı). Geri gelmeyenler (nitelemesiz): kıymık, hayalet, süpürme, çatlak, sarsıntı, zemin bağı — istek üzerine döner. Bekçi 20/20; vitrin karesinde kararan kor glifleri doğrulandı; Release TELEFONDA; cerrahi geri alındı. SIRADA: yönetmenin denge hükmü.

**K25 (2026-08-29 19:4x): YÖN + CANLI-TABAN GÜVENCESİ.** rollsDown state + `numericText(countsDown:)` (canlı uPnlBar kanonu): artışta yukarı, silmede aşağı yuvarlanma. Bekçi izi estimate satırında yaşıyor (20/20 yeşil). Canlıya karşı diff ölçümü: silinen canlı davranışı SIFIR (yalnız 2 satır koruyarak genişletildi — CEVAPLAR 20. turda kanıt). Release TELEFONDA; cerrahi geri alındı.

**YAMA 1 CEPHE LİSTESİ (vay olana kadar; Terminal içi işler ÖNCE — K18-e yasası):**
1. ~~Zemin-PULSE bağı (Terminal)~~ ✅ telefonda; hüküm açık
2. ~~Kıymık (2) + doğuş (4): K18-e iri-parça turu → K19 OLAY kulvarı (şok çizgileri + rakam enkazı)~~ ✅ telefonda; hüküm açık
3. **PULSE @ CryptoMarket** — kazanç/kayıp fiziği (planın asıl maddesi; K18-d). Keşif: PositionsViewModel/PnlStatsViewModel/RealTimeViewModel + uPNL yüzeyi; RealizePop DOKUNULMAZ (an kutlaması), PULSE sürekli akışın fiziği; brandRed yalnız kayıp dili — burada MEŞRU bölge.
4. UYANIŞ vay varyantları — izole prova sahnesi (`CHW_VITRIN_SAHNE=uyanis`), fotoğraf/video → yönetmen seçer
5. 120-akıcılık avı (BACKLOG reçetesi)

K18 (2026-08-29): **İLK VAY GELDİ** 🏆 — "vay be dedirten tek şey Terminal'deki rakamların yaşattığı deneyim." Teyitli kapsam: 1-canlanma, 3-uçan glifler, 5-tıklar, 6-şiddet DOKUNULMAZ (kıymık şekli + spawn-yeri DEĞİL — "2 ve 4 vay be değil"). Koruma dikildi: HUKUM-DEFTERI DOKUNULMAZLAR mührü + `tools/numbers/pulse_cekirdegi_guard.py` (20 iz, iki yönlü kanıtlı: bozunca madde adıyla kırmızı). K18-b freni: hüküm turu planı iptal etmez, yön SORULMAZ — plan yolu: YAMA 2.

**YAPILDI (Yama 2 açılışı, 2026-08-29 16:0x):** ReaderFigure.swift (3 varyant: siluet/kapuson/muhurGoz — kanon DNA, Canvas, tek saat, shadow'suz, readerInk tokenı kanona eklendi) + VitrinView Reader sahnesi (`CHW_VITRIN=1` + `CHW_VITRIN_SAHNE=reader`). Vitrinde 3 tur: 2 iç-düzeltme (ışın eteği inceldi/gövde altına alındı; V2 omuz bitişik+görünür; V3 iç halka çöpe) → final karesi `CryptoHighwayRaporlari/2026-08-29/YAMA2-VARYANTLAR-the-reader.png`. CEVAPLAR 10. tur yazıldı.

**SONRAKİ ADIM:** Yönetmenin K19 hükmü bekleniyor (V1/V2/V3 beden seçimi — CEVAPLAR 10. tur). Seçim gelince: seçilen varyant THE READER bileşenine dönüşür (duruş/yaklaşma/nadir onay davranışları + seans ekranlarına iniş), ardından RITUAL tasarımı. Hüküm beklerken başka iş AÇILMAZ (K18-b: acele etme). NOT: K17 uyanış cihaz doğrulaması hâlâ açık; Reader teslimiyle aynı telefon turunda görülecek. Vitrin sim'i (CH-Vitrin AD628631) Yama 2 boyunca YAŞAR; Yama 2 kapanınca silinir.

K16 işlendi (commit e4c96794; itiraf dahil — K16-a yanlış yorum dersi): uyanışta harf-yakma GERİ + akkor→yeşil harf görseli; kıvılcım DEĞİŞİMİN UCUNDAN + rakam glifi uçuyor (yönetmen fikri); ufuk iki-ton (cyan→mor) + ışık kapısı + geçiş parlaması. RELEASE telefona kuruldu ve BAŞLATILDI (14:1x — "Launched application"); cerrahi geri alındı, repo temiz. Kullanıcı üç maddeyi + FPS'i yeniden test eder → K17 turu (parafrazsız) → düzeltme ya da YAMA 2 (THE READER + RITUAL) ya da BACKLOG'daki 120-stabilite avı. İmza 7 günde ölür → MONEY-IN = 5. tur reçetesi (`-configuration Release`).

## GÜNCEL (5. tur) — PERSONAL-TEAM TESLİM REÇETESİ (7 günde bir imza tazelerken BİREBİR bu):
Hesap: PERSONAL TEAM 8W4KPXA34J ("Intentional Reader"); CB27R6K37R bu Mac'te yok. İmza duvarını aşan ÜÇ geçici adım (build sırasında; sonra GERİ ALINIR, commit'lenmez):
1. `CryptoHighway/CryptoHighway.entitlements` → boş dict yapılır (aps-environment + applesignin çıkar)
2. pbxproj'den 4 StoreKit.framework satırı çıkar (041E1E83/041E1E82 ID'li — IAP yetenek türetimini keser; kod autolink'le derlenmeye devam eder)
3. Build CİHAZ HEDEFLİ olmalı (generic DEĞİL — cihaz kaydı ancak böyle tetiklenir):
   `xcodebuild -project CryptoHighway.xcodeproj -scheme CryptoHighway -configuration Debug -destination 'id=A94F063D-2320-510B-99EB-8BA6FC6898E2' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/chw-gorsel-device" DEVELOPMENT_TEAM=8W4KPXA34J -allowProvisioningUpdates build`
4. Install: `xcrun devicectl device install app --device A94F063D-... .../Debug-iphoneos/CryptoHighway.app` → launch `--terminate-existing com.pcs.cryptohighway.gorsel`
5. GERİ AL: `git checkout -- CryptoHighway/CryptoHighway.entitlements CryptoHighway.xcodeproj/project.pbxproj`
Kısıtlar: Apple-girişi/push/IAP bu kurulumda KAPALI (Google/misafir girişi çalışır); 7 günde imza ölür → bu reçeteyle tazele. **K32-ek (2026-08-30): KABLO ŞART DEĞİL** — telefon aynı Wi-Fi'de ve UYANIKKEN devicectl kablosuz kurar (kanıt: RITUAL teslimi Wi-Fi'den indi; yönetmen buldu). "unavailable" görünüyorsa telefon uykudadır: yönetmenden ekranı açmasını iste. Kalıcı çözüm: CB27R6K37R üyesi hesap Xcode>Accounts'a eklenirse bu reçete tamamen gereksizleşir.

## SONRAKİ ADIM — İKİ İKON YOLU AKTİF (2026-08-29, 4. tur)
Durum: KABLO TAKILI (devicectl: "connected") ✅ · Xcode gorsel projesiyle AÇIK ✅ · kullanıcıya tek iş bırakıldı: Xcode > Settings > Accounts > + > Apple ID (talimat CEVAPLAR.md 4. tur + bildirim gitti).
**Kullanıcı "ekledim" yazınca (ya da MONEY-IN):**
1. `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`
2. `xcodebuild -project CryptoHighway.xcodeproj -scheme CryptoHighway -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/chw-gorsel-device" -allowProvisioningUpdates build` — kimlik .gorsel KALIR (pbxproj'deki hali; override YOK — güvenlik freni dersi K14-b); hesap artık görünür olduğundan profil+cihaz kaydı otomatik üretilir
3. Build yeşilse: `xcrun devicectl device install app --device A94F063D-2320-510B-99EB-8BA6FC6898E2 "$HOME/Library/Developer/Xcode/DerivedData/chw-gorsel-device/Build/Products/Debug-iphoneos/CryptoHighway.app"` (kurulum hatası teşhis tablosu: scripts/device-deploy.sh)
4. `xcrun devicectl device process launch --device A94F063D-... --terminate-existing com.pcs.cryptohighway.gorsel`
5. PushNotification: "İKİ İKON TELEFONDA — CH Görsel'i aç, vay testine başla" + CEVAPLAR.md güncelle + bu dosyada teslim mühürle + commit + push
Kurulum sonrası: kullanıcı oynar → HÜKÜM → HUKUM-DEFTERI'ne tur → düzeltme ya da YAMA 2.

## GÖREV LİSTESİ (sıralı)
1. ~~Test sunucusu kurulumu (worktree + feat/gorsel-deneyim)~~ ✅ 2026-08-29
2. ~~YAMA 0 — MOTOR: anayasalar + defterler + kimlik + push~~ ✅ 2026-08-29 (commit 242b61aa, origin'de)
3. ~~YAMA 1a+1b — PulseKit (ValueHeat/PulseHaptics/SparkField) + PULSE @ TerminalValueCard~~ ✅ 2026-08-29 (commit 9b6018b5; build YEŞİL)
4. ~~YAMA 1c — LIVING GLASS (Metal shader + nötr oda) + UYANIŞ töreni (üç duyu tam)~~ ✅ 2026-08-29 (commit d306cea2; build YEŞİL; 131/131 nöbet GEÇTİ; Metal Toolchain kuruldu)
5. ~~YAMA 1d — Kanıt (simülatör video+ekran, rapor klasöründe) + teslim raporu + kablosuz teslim denemesi~~ ✅ 2026-08-29 (kanıt sınırı: oyun içi görüntü telefonda; imza duvarı K14)
6. ~~Hüküm turları K15→K16→K17→K18: düzeltmeler + vitrin yöntemi + İLK VAY mührü/nöbeti~~ ✅ 2026-08-29
7. **YAMA 1 VAY TURU (AKTİF, K18-c):** zemin-PULSE bağı → uyanış vay varyantları → 120-akıcılık; her cephe vitrin kanıtı + yönetmen hükmüyle kapanır
8. **YAMA 2 (RAFTA):** THE READER + RITUAL — Yama 1 vay testi geçince açılır (Reader'ın 3 aday bedeni hazır bekliyor: `YAMA2-VARYANTLAR-the-reader.png`)
8. **YAMA 3:** THE GATE (gri dünya mekaniği) + ONE LANGUAGE (tek görsel dil) — Yama 2 hükmünden sonra

## TAMAMLANANLAR
- 2026-08-29: Plan onaylandı (plan dosyası: `~/.claude/plans/selam-bubbly-quiche.md` — vizyonun tam metni ayrıca `VIZYON-GORSEL.md`'de)
- 2026-08-29: Test sunucusu kuruldu — `CryptoHighwayIOS-gorsel` @ `feat/gorsel-deneyim` (kaynak: feat/simulated-framing-compliance @ e35f1711, build 272). Canlı sunucu doğrulandı: git status temiz, bakım ekibi etkilenmedi.
- 2026-08-29: Global anayasa (`~/.claude/CLAUDE.md`) + motor şablonu (`~/.claude/MOTOR-SABLONU.md`) kuruldu — kullanıcının diğer 3 aktif oturumu şablonla kendi projelerine motor kurabilir ("Oku ve bu projeye kur: ~/.claude/MOTOR-SABLONU.md").

## BACKLOG (işi bölmez, sırasını bekler)
- **120 STABİLİTE AVI (K16-d):** Release'te 70-80 fps; tam 120 için mevcut oyun yükü dahil derin perf turu — Instruments + perf_sample + hitch tabanı (npm run perf:taban), chamber/LFA prod vakalarıyla birlikte. Yönetmen isterse YAMA 2 öncesi ayrı tur.
- Geçmiş külliyat analizi (886 commit'in hikâyesi + "nasıl tekrarlanır" rehberi) — kullanıcı yön değiştirdi, istenirse ayrı iş
- SOUNDS OF THE READER ticari lisans teyidi — App Store sürümünden ÖNCE şart, test sürümünde gereksiz
- Birleştirme stratejisi (feat → gorsel periyodik merge) — Yama 1 hükmünden sonra düşünülür
- Backend hesap/veri ayrımı (iki uygulama aynı sunucuya bağlanıyor) — sorun yaşanırsa ele alınır
