---
name: project-vitrin-waves-2026-07-31
description: "AUTHENTICITY vitrin dalgaları — 4 vitrin landed (2026-07-31), Fable limit kesintisi ve Perşembe devam yolu"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-31T15:03:59.224Z
---

31 Temmuz 2026'da AUTHENTICITY planının dört vitrini LANDED oldu (branch
`feat/simulated-framing-compliance`, tag **`vitrin-4-landed`** = commit
`b922950`, GitHub'a push'lu): Item Dünyası (`5369972` + işlev kapanışı
`9b716b7`), TERMINAL "Katedral Nabzı" (`6c7fb88`, 46 dokunuş), CRYPTOMARKET
"Dövme Ocağı + Hüküm" (`f89e6da`, 40 dokunuş), ACTIVITY "Dojo Avlusu + Günlük
Ritüel" (`b922950`, 28+3 dokunuş). Cihaz build'i **223**. Her biri
3-lens → hakem → 2-refuter workflow'undan geçti; spec'ler `~/.claude/plans/`
altında (`vitrin2-terminal-spec.json`, `vitrin3-cryptomarket-spec.json`,
`vitrin-activity-spec.json`).

Ayrıca landed: SessionManager oturum-koruma fix'i (`cd8cf75`) — `user.reload`
HERHANGİ bir hatada signOut ediyordu, geçici ağ hatası bile oturumu yakıyordu;
artık yalnız terminal auth hatalarında. Yanında DEBUG-only `-fbCustomToken`
launch-arg hook'u (`-uiProbe`'un kardeşi) + backend `scripts/mint-sim-token.sh`
(kullanıcı `!` ile çalıştırır → `.sim-token`) ile sim oturumu restore edilir.

**Kesinti:** Fable 5 aylık limiti 31 Temmuz'da doldu, Perşembeye kadar kapalı.
Giriş Zinciri spec workflow'u (`wf_65b4f23a-b76`) 8 ajandan 2'si bittikten sonra
düştü; tamamlanan keşif çıktıları `~/.claude/plans/giris-zinciri-scout.md`
dosyasına alındı (kayıp yok). Yeni seansta workflow cache'i çalışmaz — script'in
Keşif fazı silinip `scoutText` bu dosyadan beslenmeli.

**Devam çizgisi:** (1) dört vitrinin kullanıcı his+işlev testi — geçmeden vitrin
kapanmaz; (2) sim tıklama kanıtı (`mint-sim-token.sh` → `-fbCustomToken`);
(3) Giriş Zinciri vitrini; (4) LFA çerçeve vitrini (mekanik donuk, en son).

**Why:** Dört vitrin kullanıcı onayı beklerken araya başka model/başka hat
girecek; nerede kalındığı konuşma geçmişine değil bu kayda bağlı olmalı.

**How to apply:** Ara dönemde vitrin dosyalarına dokunma (his-testini geçersiz
kılar; dosya listeleri spec JSON'larında). Bir regresyon şüphesinde
`git diff vitrin-4-landed` attribution'ı tek adımda verir. Build numarası her
cihaz kurulumunda tek artar (iki yerde birden). İlgili: [[project-authenticity-plan]],
[[feedback-protected-lfacard-pop]], [[project-ios-device-build]].
