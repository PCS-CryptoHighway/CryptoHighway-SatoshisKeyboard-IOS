---
name: project_realizepop_unified_feedback
description: "Kanonik RealizePop feedback dili — oyundaki HER görsel feedback = Pro'daki $+5 pop'unun birebir aynısı"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-24T04:28:37.525Z
---

Kullanıcı vizyonu (kilitli): **oyundaki her görsel feedback = Pro sayfasında pozisyon kapatınca ortada çıkan "$+5" realize pop'unun BİREBİR aynı animasyonu.** "design dili/varyant" DEĞİL — aynı bileşen, aynı animasyon. "Tek dil authentic, bağ-kurucu minimalist." [[project_ryu_effect_vision]]'a ait.

**Kaynak & motor:** `Components/Animations/PnLCelebrationOverlay.swift` artık kanonik "RealizePop" motoru (FAZ-1 landed, commit 853b916). Tek gerçek animasyon kaynağı `RealizePopView`: tam-ekran accent flash (.softLight) + merkez monospace .black hero + spring pop (0.5→maxScale overshoot→settle 1.0) + rise/fade (offsetY −30, t=0.8) + .massive worn finisher sweep (.plusLighter, tek atış, repeatForever YOK). Renk = kuşanılan doktrin accent'i (kayıp/hata=kırmızı).

**API:** `.realizePop` bildirimi + `RealizePayload(heroText, subtitle?, header?, amount?/magnitude?, tone(.gain/.loss), accent?, sound(.silent/.confirm/.pnlGain/.pnlLoss), duration?)`. Host `RealizePopHost` (MainTabView mount) hem `.positionClosed` (PnLClosePayload→spec, $+5 BİREBİR korunur) hem `.realizePop` dinler. Süperseding dismiss token → yüksek-frekans güvenli. Omegatsu exclusion queue korunur.

**Faz durumu (build 168 telefonda, kullanıcı kalibrasyonu bekliyor):**
- **F1 LANDED (853b916):** kanonik motor.
- **F2 LANDED (065e5d9):** BalanceDeltaWatcher +P1X/+GOLD üstten toast → merkez pop (leading-throttle+coalesce window 1s → strobe yok); .reward ses kutbu; Streak Executed (.medium) + Showcase Set (.subtle, worn accent otomatik). Pasif harvest/sell/grant bakiye artışıyla otomatik pop alır.
- **F3 LANDED (155eb50):** LFA combo TAM $+5 (kullanıcı: "her şey, istisna yok"). Büyük combo sayacı tier.fillGradient KALDIRILDI → worn accent + .black + glow (radius min(tier.glowRadius,8) cap); tier label worn accent; +N floating FCT KALDIRILDI → DamageBurstEmitter throttle'lı (window 0.28s) merkez .realizePop; LFAPlayView + InstantComboView iki yüzey. Tap-zone gesture'a temassız.

- **F4 LANDED (1435202, build 169):** "her şeye uygula" sweep — 9-yüzey workflow (analiz+adversarial verify, wf_edd04389). 6 zaten ALREADY_UNIFIED (omegatsu chain / market-attack / purchase-ascension / forge / order-contribution / daily — önceki Ryu dalgaları worn-accent+one-shot). Uygulanan: drop-locked banner (brandCyan→worn accent tek binding), tradeSuccess sheet (item obje KORUNDU + $+5 açılış: worn accent + icon spring + softLight flash 0.15 + hero glow), achievement (softLight açılış flash worn/kategori-fallback, milestone 0.35/normal 0.22), Signal execute (VM tek aksiyon-farkında kaynak: pozitif→merkez pop, no-op→nötr pill; Signal.swift duplikat pop kaldırıldı; başarıda kırmızı-uyarı ikonu bug'ı düzeltildi), order created (modal statusSheet→"ORDER CREATED" merkez pop).
- **SHAKE FIX (build 170, final):** kullanıcı NET: "SADECE omegatsu siyah çizgisi + beyaz animasyonu shake olmayacak; diğer HER ŞEY omegatsu arkasında shake olmalı eskisi gibi." **DERS: bir kez fazla düzelttim** — LFA/genel screenShake'i kısmıştım (screenShakeOnMassive flag), kullanıcı geri istedi → flag SİLİNDİ, .massive pop yine screenShake atar (dünya sarsılır). Tek doğru fix: **LFAOmegatsuResultHost `.traumaShake()` DIŞINA (MainTabView body sonu overlay) taşındı** → MUGETSU siyah signature stroke (LFAOmegatsuResultHost:156) + beyaz tier flash SABİT kalır, arka plan (LFA ekranı) sarsılır. "Laser Focus Again" odağı. **DESEN: shake-bağımsız kalması gereken overlay'i .traumaShake()'ten SONRA mount et (leaf, root anchor yok → freeze-safe); geri kalan her şey traumaShake içinde kalıp sarsılmaya devam eder.**

Bilgi/hata pill'leri DOKUNULMAZ (equip failed, insufficient, early-supporter instructional, mantra contemplative — genuinely farklı moment).

**OTURUM SAĞLAMLAŞTIRMA (build 178, wf_50bfbd8b):** 36 dosya/5-boyut adversarial doğrulama — perf-120hz / çift-efekt / freeze-runtime / görsel-doğruluk 4 boyut TERTEMİZ (runtime crash/freeze/perf-stacking/çift-flash-sting/görsel-bozukluk YOK). Tek fix: AchievementCelebrationOverlay milestone 16-ışın patlaması EffectsSettings.flashesOn ile gate'lendi (Low Power tam kapatsın). FpsDebug.on true→false (dev FPS overlay kapatıldı). leaderboard authVM = uygulama-geneli root env object, crash yok doğrulandı.

**GÖRSEL EFEKT AYARLARI (f618145, build 171):** kullanıcı "tüm efektleri ayarlardan aç/kapa + 5 kalite preset". `Utils/EffectsSettings.swift` — `EffectQuality` (lowPower/balanced/medium/max/ultra; her biri toggle kombinasyonu + intensity çarpanı 0.5/0.7/0.85/1.0/1.3) + fire-time senkron UserDefaults okuma (`EffectsSettings.screenShakeOn/popsOn/flashesOn/glowOn/slashOn/ambientOn/.intensity`). Set edilmemişse default HEPSİ AÇIK, intensity 1.0 (mevcut kullanıcı sıfır değişim). Settings.swift "Visual Effects" bölümü: kalite menü picker + 6 bireysel toggle (@AppStorage `fx.*` anahtarları; picker onChange → `EffectsSettings.apply(q)`). **Gate'lenen kaynaklar:** TraumaShakeModifier (shake), RealizePopHost.present (pop), RealizePopView flash/finisher + achievement flash + tradeSuccess flash (flash), RealizePop hero glow + LFA combo glow (glow), LFASlashOverlay.spawn (slash), focusChamberAura + chwEmblem (ambient). **KURAL: yeni görsel efekt eklerken EffectsSettings.xxxOn ile gate + intensity çarpanı uygula** (Low Power gerçek şarj/fps kazancı vermeli). Not: kaldırılan `fx.celebrations` toggle (celebration flash'ları zaten flashesOn'a bağlı).

[[feedback_lfa_locked]] + [[feedback_lfa_tapzone_gesture]] + [[feedback_performance_budget]] korundu.

**Kritik ayrım:** her info/hata toast'ı center pop OLMAZ (clutter, minimalist ihlali) — yalnız ödül/onay/an feedback'i route edilir. Yanlış deneme geri alındı: LFA +N'i floating tutup worn-accent vermek (901fb8a) YANLIŞTI, revert edildi (f328e9d) — kullanıcı literal $+5 istiyor, varyant değil.
