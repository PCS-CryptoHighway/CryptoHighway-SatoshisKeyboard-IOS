# DURUM.md — Save Point (Görsel Devrim, Test Sunucusu)

**YENİ OTURUM NASIL DEVAM EDER:** Bu dosyayı okudun; şimdi `THE_NEW_READER.md` ve `HUKUM-DEFTERI.md`'yi oku (CLAUDE.md'nin zorunlu sırası). Sonra aşağıdaki AKTİF GÖREV'in SONRAKİ ADIM'ından devam et. Kullanıcı "MONEY-IN" yazdıysa protokol gereği soru sormadan uygula. Her adım bitiminde bu dosyayı güncelle + commit + push.

---

## AKTİF GÖREV
**YAMA 1 TESLİM EDİLDİ — YÖNETMEN HÜKMÜ BEKLENİYOR** (vay testi)

## SONRAKİ ADIM
Telefona teslim iki yoldan biriyle biter (ayrıntı: CEVAPLAR.md en üst):
(a) Kullanıcı 2 dk'lık Xcode adımı (Accounts + UstaReader + ▶) → İKİ İKON düzeni (ideal), YA DA
(b) kullanıcı `/permissions` ile `xcodebuild*` iznini açıp "MONEY-IN" yazar → Claude canlı-kimlik yolundan (device-deploy.sh deseni; K14-b dersi) teslimi bitirir: generic/platform=iOS build (PRODUCT_BUNDLE_IDENTIFIER=com.pcs.cryptohighway override, DerivedData: chw-gorsel-device) → devicectl install → terminate+launch → bildirim.
Kurulum sonrası: kullanıcı oynar → HÜKÜM verir → HUKUM-DEFTERI'ne tur açılır → düzeltme ya da YAMA 2 (THE READER + RITUAL).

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
- Geçmiş külliyat analizi (886 commit'in hikâyesi + "nasıl tekrarlanır" rehberi) — kullanıcı yön değiştirdi, istenirse ayrı iş
- SOUNDS OF THE READER ticari lisans teyidi — App Store sürümünden ÖNCE şart, test sürümünde gereksiz
- Birleştirme stratejisi (feat → gorsel periyodik merge) — Yama 1 hükmünden sonra düşünülür
- Backend hesap/veri ayrımı (iki uygulama aynı sunucuya bağlanıyor) — sorun yaşanırsa ele alınır
