# DURUM.md — Save Point (Görsel Devrim, Test Sunucusu)

**YENİ OTURUM NASIL DEVAM EDER:** Bu dosyayı okudun; şimdi `THE_NEW_READER.md` ve `HUKUM-DEFTERI.md`'yi oku (CLAUDE.md'nin zorunlu sırası). Sonra aşağıdaki AKTİF GÖREV'in SONRAKİ ADIM'ından devam et. Kullanıcı "MONEY-IN" yazdıysa protokol gereği soru sormadan uygula. Her adım bitiminde bu dosyayı güncelle + commit + push.

---

## AKTİF GÖREV
**YAMA 1.3 (K17) — VİTRİN AVI TAMAM; RELEASE TESLİMİ SIRADA**

K17 hasadı: 3 gerçek bug bulundu-düzeltildi (Timer.publish sıfırlanması, periodic .now donması, 42×shadow render donması), PULSE+glif+zemin GÖZLE doğrulandı (kanıt: CryptoHighwayRaporlari/2026-08-29/K17-KANIT-pulse-glif-zemin.png), gürültü hükümleri yerine getirildi (mor bant ince, ışık kapısı çöpe), uyanış görseli yenilendi (iki satır + akkor→yeşil + tek glow; sim-only Heisenbug nedeniyle görsel doğrulaması cihaz turunda — K17-ek). SIRADA: commit+push → kişisel-takım Release reçetesi → telefona → yönetmenin K18 turu.

K16 işlendi (commit e4c96794; itiraf dahil — K16-a yanlış yorum dersi): uyanışta harf-yakma GERİ + akkor→yeşil harf görseli; kıvılcım DEĞİŞİMİN UCUNDAN + rakam glifi uçuyor (yönetmen fikri); ufuk iki-ton (cyan→mor) + ışık kapısı + geçiş parlaması. RELEASE telefona kuruldu ve BAŞLATILDI (14:1x — "Launched application"); cerrahi geri alındı, repo temiz. Kullanıcı üç maddeyi + FPS'i yeniden test eder → K17 turu (parafrazsız) → düzeltme ya da YAMA 2 (THE READER + RITUAL) ya da BACKLOG'daki 120-stabilite avı. İmza 7 günde ölür → MONEY-IN = 5. tur reçetesi (`-configuration Release`).

## GÜNCEL (5. tur) — PERSONAL-TEAM TESLİM REÇETESİ (7 günde bir imza tazelerken BİREBİR bu):
Hesap: PERSONAL TEAM 8W4KPXA34J ("Intentional Reader"); CB27R6K37R bu Mac'te yok. İmza duvarını aşan ÜÇ geçici adım (build sırasında; sonra GERİ ALINIR, commit'lenmez):
1. `CryptoHighway/CryptoHighway.entitlements` → boş dict yapılır (aps-environment + applesignin çıkar)
2. pbxproj'den 4 StoreKit.framework satırı çıkar (041E1E83/041E1E82 ID'li — IAP yetenek türetimini keser; kod autolink'le derlenmeye devam eder)
3. Build CİHAZ HEDEFLİ olmalı (generic DEĞİL — cihaz kaydı ancak böyle tetiklenir):
   `xcodebuild -project CryptoHighway.xcodeproj -scheme CryptoHighway -configuration Debug -destination 'id=A94F063D-2320-510B-99EB-8BA6FC6898E2' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/chw-gorsel-device" DEVELOPMENT_TEAM=8W4KPXA34J -allowProvisioningUpdates build`
4. Install: `xcrun devicectl device install app --device A94F063D-... .../Debug-iphoneos/CryptoHighway.app` → launch `--terminate-existing com.pcs.cryptohighway.gorsel`
5. GERİ AL: `git checkout -- CryptoHighway/CryptoHighway.entitlements CryptoHighway.xcodeproj/project.pbxproj`
Kısıtlar: Apple-girişi/push/IAP bu kurulumda KAPALI (Google/misafir girişi çalışır); 7 günde imza ölür → bu reçeteyle tazele. Kalıcı çözüm: CB27R6K37R üyesi hesap Xcode>Accounts'a eklenirse bu reçete tamamen gereksizleşir.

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
3. **YAMA 1a:** Terminal keşfi + JuiceEngine iskeleti (his motoru)
4. **YAMA 1b:** PULSE @ Terminal (sayıların fiziği: kazançta ısınma+kıvılcım+crescendo, kayıpta buz/çatlama)
5. **YAMA 1c:** LIVING GLASS v1 (nefes alan arkaplan) + "uyanış" açılışı
6. **YAMA 1d:** 120fps ProMotion + build + simülatör kanıtları + telefona yükleme tarifi → KULLANICI HÜKMÜ
7. **YAMA 2:** THE READER (usta karakteri) + RITUAL (günlük mühür) — Yama 1 hükmünden sonra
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
