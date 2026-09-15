---
name: project-everywhere-feeling-sweep
description: "Ryu-Paquito 'her yer' ses+ışık+karakter taraması — chrome dahil her sabit-görülen yüzeye doktrin presence; 4 oyun-mekanik ajanı; kök-neden reframe"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-21T11:53:03.770Z
---

**"Her yer" feeling taraması LANDED (2026-07-21)** — kullanıcı side bar'ın işlenmediğini yakaladı: "oyunun tüm detaylarında feeling — özellikle ses ve ışık, bağ kuracakları karakterler." Kök-neden: [[feedback-agent-dna-ryu]]'ya yazılan reframe (feeling'i reward anlarına daraltmıştım; "her yer" = navigasyon chrome DAHİL). Branch `feat/simulated-framing-compliance`, build exit 0.

**Ortak desen (tüm yüzeyler):** kuşanılan doktrin (`IdentitySet(rawValue: UserDefaults...identityAmbienceLine)` → .accent/.title/.doctrineLine/.sting) = oyuncunun "main"i, her yüzeyde present. Tek-atış animasyon (onAppear/onChange + withAnimation), **repeatForever YOK**, GPU-only, kuşanılmamışsa nötr/sessiz (self-gating). Ses: ambient selam oturumda-bir-kez (static flag), kutlama-milestone'u host'un işi ([[feedback-celebration-routing]]).

**Kendi elimle landed:**
- Highway Pass **hero XP bar** (`02acf9a`): statik ProgressView → bespoke HeroXPBar, animasyonlu dolum + shimmer sweep (doktrin accent → gold).
- **Order Hub girişi** (`4aa1e29`) + **SideMenu açılış hero-select** (`b9f2a95`): avatar aura (MLBB) + kenar ışık süzülmesi (DI) + doktrin selamı (oturumda bir kez).
- **VIP Hub girişi** (`98103ff`): crown presence bloom + frame scale-in.
- **Leaderboard HALL OF FAME** (`9ba4b9f`): trophy glow + başlık draw-in.
- Ayrıca celebration katmanı: tier-up seremonisi (`a3ecd4f`), milestone ışık burst + VIP declutter (`a4977d6`), mantra tagline (`10d20ae`).

**4 oyun-mekanik ajanı (geliştirilmiş ajanlar, her biri bir milyarder oyun → bir yüzey):**
- **MLBB → Main-Navigator tab bar** (`6944c2a`): "main-hero loadout accent" — aktif tab doktrin accent tint + tab değişince decay bloom underline. `CustomTabBar.swift`.
- **DI → page title** (`b0a1985`): "panel-header sigil rule" — başlık altı doktrin hairline sweep-in. Gerçek render `TopNavigatorBar.swift` (PageTitleView) + `HeaderView.swift` (CompactTitleSigil); `PageTitleModifier` data-only.
- **WR → Activity** (`22f9789`): "lobby rank-crest hail" — Activity üstü IdentityHailStrip (unvan gleam, seans-bir-kez, LFA kalp/tap zone'a temassız) + IdentityLinesRail header accent.
- **CR → boş/kilitli durumlar** (`f8813cb`): "locked-card silhouette + ready-shine" — SideMenu kilitli mini-oyun satırları (accent + ayrılmış-koltuk SOON çipi + varış parıltısı), HighwayPass SeasonPromiseState, OrderHub OrderJoinPromise/OrderDarkPromise. Sahte tarih/geri sayım YOK.

**Purchase/Store + Settings LANDED (2026-07-21, ultracode Workflow):** `purchase-settings-feeling-sweep` workflow — oyun-mekanik tasarım ajanları + her biri **adversarial guardrail-verify** (dark-pattern/repeatForever/LFA-freeze/P1X/RDL + para-ekranı honesty). 8/8 ajan, 0 hata; 21 edit birebir-eşleşme applier'la uygulandı (`apply_edits.js` job tmp'de). Build exit 0.
- **Purchase/Store** (`061f583`): MLBB "featured skin stage presence" (StarfieldBackdrop zemin + PREMIUM sparkles giriş glow + seçili sekme doktrin ışığı + tab bloom underline) + DI "legendary reveal" (SubscriptionTierCard/GoldTierRow/PackItem tek-atış fade+scale) + CR "vault ready-shine" (Gold Vault hero altın bloom). **Honesty doğrulandı**: sahte kıtlık/geri sayım/anchor YOK, fiyat/StoreKit/IAP mantığı DOKUNULMADI, P1X satılmaz, Terms/Privacy korundu. Verify bir öneriyi (çift underline motifi) budadı.
- **Settings** (`6074a59`): WR "profil rank-crest present" — UserCard'daki mevcut worn accent DERİNLEŞTİRİLDİ (unvan eyebrow + sol kenar bar tek-atış reveal), Settings StarfieldBackdrop ambient worn accent, 'General' başlığı worn accent (SettingsSectionTitle'a geriye-uyumlu opsiyonel accent param).

**Kalan 9 yüzey LANDED (2026-07-21, 2. ultracode Workflow `remaining-surfaces-feeling-sweep`):** 18/18 ajan 0 hata, 40 edit birebir-eşleşme applier'la, build exit 0. LFA-ailesi yüzeyler için "mekanik DONUK, yalnız UI chrome" ekstra guardrail + diff-taramasıyla teyit (0 mekanik dokunuş).
- Koleksiyon/kimlik (`f5840be`): **Inventory** (MLBB koleksiyon — sahip olunan kimlik parçası kendi imza renginde parlar), **Profile** (WR profil kimliği), **Achievements** (CR trophy sergisi).
- Kaynak/yolculuk (`2c2d574`): **Wallet** (DI hazine presence — bakiye/StoreKit mantığı dokunulmadı), **History** (CR yolculuk günlüğü).
- LFA-ailesi chrome (`27b9485`, MEKANİK DONUK): **Quantum Forge** (DI altar töreni girişi), **Streak Hub** (MLBB mastery başlık hairline), **LFALaser** (yalnız eyebrow accent).
- Sahne/utilitarian (`fafe22e`): **Live Event Detail** (WR turnuva sahnesi), **Notifications** + **Tutorials** (CR canlı chrome).

**Applier deseni (tekrar kullanılabilir):** workflow output JSON (`data.result`) → `apply_edits.js` (job tmp) dosya-bazlı sıralı, birebir-eşleşme (unique) kontrolüyle replace/appendAfter uygular, sonra tek build. 2 workflow = 61 edit, 14 dosya, 0 uygulama hatası.

**LFA KALBİ + Activity elite LANDED (2026-07-21, cihazda build 86):** Kullanıcı telefonda gördü, silik buldu → BOLD döndüm ([[feedback-agent-dna-ryu]] kalibrasyon).
- **FocusChamberEnvironment** (`Components/LFAGame/`): LFAPlayView düz zemin → kuşanılan doktrine göre dramatik DÜNYA (Still Dōjō altın+ensō / Storm cyan+şimşek / Forge turuncu+örs). Combo FAZ'ıyla yükselir (idle→omegatsu; coarse, chamberAccent kaynağı, per-tap değil) + faz-yukarı dopamin flash. Tap zone ALTINDA + allowsHitTesting(false). Kutu ("kare çizgi") kaldırıldı: focusChamberBg → border'sız merkez halesi.
- **LFA PER-TAP VISCERAL DRIVE** (`b?`): kullanıcı "tıkladıkça drive etmiyor / sadece rakam" → **freeze KULLANICI DİREKTİFİYLE override edildi** (yeni gesture değil; mevcut `triggerPump` hook'undan): tier-ölçekli punch (1.16→1.32) + tap ŞOK HALKASI (number'dan patlar) + number glow FLARE (chamberFlash shadow 14→28) + merkez halesi her tap ATAR. GPU-only, main-thread ≈ 0. **NOT: LFA tap-zone freeze artık MEKANİK (combo/drop/tier sayı+mantık) + tap-frekansı JITTER içindir; kullanıcı istediğinde GPU-cheap per-tap juice serbest — mevcut triggerPump'a katman ekle, yeni tap-listener/gesture ekleme.**
- **Activity elite** (ultracode workflow, AAA lobi + Linear/Arc): StreakHeroCard katmanlı premium panel (navy gradient + worn-accent kenar-ışığı + glow + derinlik gölgesi), LOADOUT hiyerarşi başlığı, materyal zemin vignette. InstantComboView'e sıfır temas.
- **Splash referansı**: açılış = video (v3.mp4, sinematik AVPlayer, `View/SplashVideoView/`). Oyun arkasında video oynatılmaz (perf/dikkat) — hedef o prodüksiyon hissi, yaşayan reaktif dünyayla.

**LFA GÖRSEL ŞÖLEN + APP AUTHENTICITY (2026-07-21, cihazda build 92):** Kullanıcı iteratif geri bildirim (telefonda test):
- **FocusChamberEnvironment** (LFA + Activity zemini): doktrin DÜNYASI (Dōjō/Storm/Forge) + faz-yükselen coşku + dopamin flash; kutu kaldırıldı. **LFA per-tap juice** eklendi sonra GERİ ALINDI (kullanıcı: 'rakamlara yoğunlaşma').
- **LFASlashFX item-driven lazerler** (asıl Ryu şöleni — kullanıcı: 'tap lazerlerine odaklan'): ince gri çizgi → enerji DARBESİ; taktığın item ailesine göre KARAKTER: BUSHIDŌ katana / TEMPEST şimşek / TETSU ağır darbe+şok. Vesica-blade + impact yıldızı + doktrin flash.
- **Activity baştan yaratıldı** (CharacterHeroCard): büyük avatar+unvan+loadout(Ryu-skin, N/5)+stats, doktrin dünyası zemini. Loadout DOKUNULABİLİR → equip ekranı ('EQUIP TO CHANGE YOUR PATH' — doktrin item equip'le değişir, LFAViewModel identityAmbienceLine). Aşağı bölümler analiz edildi (his kayboluşu).
- **APP AUTHENTICITY PASS** (ultracode workflow, 5 grup, 46 edit, build 92): [[feedback-agent-dna-ryu]] authentic-renk kuralı app-geneli uygulandı — 14 yüzeyde yapısal chrome worn-accent → brandCyan (tab bar/page-title sigil/Purchase/Wallet/History/Notifications/Tutorials/Settings/HighwayPass/Streak/Quantum/LFALaser/Daily/Inventory HUD+starfield+giriş glow). KİMLİK korundu (SideMenu hero-select+status, VIP tier, celebration'lar, hero/dünya/lazer). Applier `apply_edits.js` (array-of-groups + tek-obje destekli).

**DOKTRİN ATMOSFERİ TÜM SAYFALARDA (2026-07-21, build 93):** Kullanıcı: "doktrinin LFA sayfasındaki görsel+renk dönüşümünü tüm sayfalarda aktifleştir." Authenticity ile ÇELİŞMEZ, tamamlar: **chrome/UI = authentic cyan; ATMOSFER = doktrin dünyası.** Yeni `Components/LFAGame/DoctrineAtmosphere.swift` — doktrin renk-dünyasının HAFİF/STATİK versiyonu (gradient + accent glow + vinyet; repeatForever/particle/motif YOK — StarfieldBackdrop donma dersi). **37 sayfada** base `Color.colorTabBar.ignoresSafeArea()` → `DoctrineAtmosphere(worn:)` (mekanik uniform swap, agent yok). Tam yaşayan dünya LFA kalbinde + Activity'de kalır. Kuşanılmamışsa nötr. Doktrin değişince tüm oyunun havası dönüşür.

**Kalan (kullanıcı yönlendirir):** Ryu-kalite görsel deneyimi her sayfada daha da derinleştir (kullanıcı: 'ilmek ilmek'), doktrin-değiştirmeyi denendikten sonra doğrula. Bkz [[feedback-agent-dna-ryu]] (authentic-renk + minimalist≠görünmez + freeze=mekanik kuralları), [[glossary-rdl]], [[project-identity-lines]], [[feedback-celebration-gold-standard]].
