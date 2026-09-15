---
name: feedback-celebration-gold-standard
description: "Minimalist görsel şölen kalite çıtası = PnLCelebrationOverlay DNA; her anlamlı olay bu dilde kutlanmalı, tüm oyun bu çıtaya çekilir"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T09:17:25.429Z
---

Kullanıcının "minimalist görsel şölen" tanımının KANONİK örneği: **pozisyon kapatınca ekran ortasında çıkan kâr/zarar reveal'i** (`Components/Animations/PnLCelebrationOverlay.swift`). Kullanıcı bunu "beğendiğim kalite" olarak işaret etti: "her yer o görsel deneyimde olsun."

**Why:** Bu overlay'in DNA'sı kullanıcının aradığı her şeyi taşıyor — (1) MERKEZİ + NON-BLOCKING (ekran ortası, allowsHitTesting(false), akışı kilitlemez, ~1.2-1.8s kendini kapatır); (2) ŞİDDET-ÖLÇEKLİ (PnLIntensity subtle<5%/medium/strong/massive200%+ → font 28-46, glow 4-22, flash 0.08-0.35, haptik light→heavy, ses win→rare — küçük olay fısıltı, büyük olay tam şölen); (3) tek accent renk softLight flash + merkezi mono rakam + spring yükseliş + fade, SÜS/geri-sayım/çerçeve YOK; (4) bağlam-farkında (closeReason: LIQUIDATED/TAKE PROFIT/STOP LOSS/sade); (5) ses+haptik katmanlı (SFXManager + AmbienceManager.duck).

**How to apply:** Oyunda ANLAMLI her olay (ödül, kazanım, ilerleme kilometre taşı, kimlik değişimi, satın alma tamamlanışı, başarı açılışı, streak, seviye/tier atlama) bu kalitede merkezi-minimalist-şiddetölçekli reveal HAK EDER — blocking alert / sığ toast / sessizlik değil. Yeni şölenlere: CelebrationExclusion gate (9 kapı) + .onDisappear cleanup + repeatForever YOK + [[feedback_agent_dna_ryu]] (mümkünse kuşanılan doktrinin worn.accent/worn.sting'inde konuşsun). İKİNCİ KÖK DERS (kullanıcı 2026-07-20): görsel işlemede kapsam = TÜM oyun (299 view, ~40 ekran bölgesi), dar "ana akış" listesi DEĞİL — kullanıcı "oyunun her yeri var, neden hepsini işlemiyorsun?" dedi. Ajanlara bölge-bölge TÜM yüzeyleri ver (CryptoMarket + mini-oyun hariç); hiçbir ekranı atlama (ayarlar/cüzdan/geçmiş/bildirim/onboarding dahil). Bkz [[glossary_rdl]], [[feedback_performance_budget]].
