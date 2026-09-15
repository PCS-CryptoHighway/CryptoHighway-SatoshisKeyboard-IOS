---
name: project_mlbb_experience
description: "MLBB × Ryu × zihin-eğitimi bağımlılık deneyimi — LFA dojo (juice) → CryptoMarket \"it hurts more\" köprüsü; plan onaylı, dalga dalga"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-24T11:29:23.670Z
---

Kullanıcı vizyonu (2026-07-24, netleştirdi): **MLBB (Mobile Legends) milyonları bağımlı etti** — tırmanan dramlı geri bildirim (Double→Savage→Legendary), vuruş ağırlığı, MVP/zafer/yenilgi seremonileri. Aynı bağımlılık-yapıcı hissi CryptoHighway'e getir AMA **gerçek zihin eğitimi** için: **LFA** dojo (MLBB kadar bağımlılık-yapıcı → insanlar eğitim İSTESİN) → disiplin **CryptoMarket + Terminal**'de test → **"it is going to hurt more"** (gerçek kayıp oyundan ağır). Görsel deneyim = köprü. Plan: `~/.claude/plans/continue-nifty-pnueli.md` (ONAYLI).

**TEŞHİS (6-sütun MLBB haritası wf_f2cf17ef-a5c, 27 fırsat):** bağımlılık MAKİNESİ ZATEN VAR (ComboTier 11 tier, SessionHeatTracker band, Omegatsu, RealizePop, TraumaShake) ama oyun SESSİZCE tırmanıyor + CryptoMarket SESSİZCE kaybediyor. Yeni sistem YOK; var olanı duyulur/görünür yap.

**İSİM (kritik, [[glossary_naming]]):** LFA=dojo · **CryptoMarket**=kaldıraçlı trading/likidasyon (CryptoView, PnLCelebrationOverlay — "the hurt" BURADA) · **Terminal**=Gold↔item pazarı (NewTerminalView — likidasyon YOK).

**Dalga durumu:**
- **Dalga 1 LFA (build 191, 5fabbb0):** kill-streak announcer merdiveni (handleComboTierChange tier-UP → SFX/haptik escalation + MASSIVE+ merkez .realizePop tier bannerı, primal+ world-shake); FocusChamber "held breath" anticipation (canOmegatsu && !isOmegatsuActive → glow dim + vignette sıkışma, snap release). LFA-freeze korundu (value-türevi/state-driven, per-tap DEĞİL).
- **Dalga 2 CryptoMarket THE HURT (build 192, 2f9cf10):** PnLCelebrationOverlay elle-reconcile (compliance-hassas): risk-ölçekli hurtShake=min(0.72,0.45+|pnl%|/300) YALNIZ likidasyon (disiplinli kayıp sarsmaz); dürüst ders satırı ("Leverage cuts both ways — the dōjō was for this"); kazanç heat-band transfer (SessionHeatTracker.bandLabel, registerWin fromPnL'e alındı band-timing için). Kalibrasyon=RİSK-ÖLÇEKLİ (onaylı).

- **Dalga 3 (build 193 749b44a + 194 e6a58a7):** order-fill DARBESİ (CryptoView .tradeExecuted → leverage-ölçekli screenShake min(0.5,0.16+lev/1000)); köprü MANTRA (LFAPlayView dojo ritüeli ~%22 override "Here it is safe. Out there it costs." — MantraVault pollute edilmedi); LFA Omegatsu MVP/PERSONAL BEST (settle'da "◆ NEW PEAK · MVP ◆" bandı, persisted lfaAllTimeBestScore, yalnız gerçek rekorda, brandGold değil tier-accent).

- **Dalga 3 son (build 195 bd9dbab):** Terminal (pazar) commit-weight — Buy/Sell butonu numpadValue/calculateMaxNumpadValue oranıyla görünür ağırlaşır (scaleEffect 1+0.02·ratio + shadow glow); dürüst tartı (friction yok), shared NewActionButton'a dokunulmadı.

**MLBB DENEYİMİ TAM — tüm 6 sütun + tüm haritalanmış fırsatlar landed (build 191-195):** LFA escalation (announce ladder + held breath + MVP/personal-best) → CryptoMarket "it hurts more" (risk-ölçekli hurt + ders satırı + kazanç heat-transfer + order-fill darbesi) → Terminal commit-weight → köprü (dojo mantra + loss ders satırı). 5 build, hepsi cihazda.

**Adversarial denetim + 3 fix (build 196, 09b8835):** MLBB changeset (191-195) 4-boyutlu denetimden geçti (workflow mlbb-changeset-review, 12 ajan; LFA-freeze İHLALİ YOK, compliance temiz). 4 onaylı bulgu (4 red), 3 fix: (1) [MEDIUM] tier banner clash — MASSIVE+ banner ile per-tap pop AYNI tek-slot RealizePopHost'a yazılıp coalesce oluyordu → banner HİÇ render olmuyordu (build 191-195'te announcer görseli fiilen kırıktı!); fix: handleComboTierChange Bool döner, banner frame'inde tap-pop atlanır. (2) [LOW] heat over-count — registerWin fromPnL'e taşınınca superseded spec sayıyordu; fix: registerHeat=isProfit (render-time) + mutasyon-suz projectedBandLabel (SessionHeatTracker). (3) [LOW] hurtShake sabit — likidasyon daima ~%100 wipe → pnlPercent pinned → hep 0.72; fix: pnlUsd (pozisyon boyutu) ekseninde ölçekle (gerçekten değişir). DERS: shippedeğin görsel özelliği bütün-sistem adversarial-review ile doğrula (compile yetmez — banner clash'i compile yakalamazdı).

**ŞİMDİ = KULLANICI GÖRSEL KALİBRASYONU** (en kritik: "the hurt" hurtShake=min(0.72,0.45+min(0.27,|pnlUsd|/4000)) ölçek + LFA tier announcer/banner spam-mı). Kod tarafı tamamlandı+denetlendi. Tune edilebilir: hurtShake /4000 ölçeği, SFX merdiveni eşikleri, banner sıklığı.

Guardrail: LFA mekanik-DONUK (tap-frekans animasyon 2x revert), hurt dürüst-değil-sömürücü, 120Hz tek-atış, brandGold earned-only, compliance. İlgili: [[project_ryu_effect_vision]] [[project_realizepop_unified_feedback]] [[feedback_lfa_tapzone_gesture]] [[feedback_celebration_gold_standard]]
