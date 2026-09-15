---
name: feedback-done-list-reporting
description: "Her turda plan raporunun YANINA detaylı yapılanlar listesi — dokunulan her dosya/yer tek tek, feedback formatında"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-09T15:33:36.235Z
---

The Reader'ın direktifi (2026-08-09): "plandan sonra bir de yapılanlar listesi istiyorum. Tek tek not al — yaptığın her şeyi, dokunduğun her yeri not al. Bana feedback vereceksin. Detaylı."

**Why:** Özet rapor ("3 commit landed") dokunulan yüzeyleri gizliyor; The Reader neyin değiştiğini dosya/yer düzeyinde görmek istiyor — hem denetim hem güven için.

**EK (2026-08-09, kesinti-güvenlik):** "elektrik/internet kesiliyor, Fable limiti doluyor — işler buga girmesin": çalışma SIRASINDA canlı günlük tutulur — `~/.claude/plans/canli-rapor-money-in.md` (adım öncesi NİYET, sonrası SONUÇ satırı); sık commit + iOS dalı origin'e push (yedek; merge kararı The Reader'da); yarım kalınacaksa günlüğe "YARIM:" satırı yazılır.

**EK (2026-08-10, GÖRSEL ÜRETİMİ BENDE):** The Reader'ın direktifi — "bir daha bana görüntüleri sen vereceksin". ASC/submission/paylaşım için gereken her görsel (IAP review screenshot, mağaza ekran görüntüleri, ölçü-uyumlu varyantlar) ASİSTAN tarafından üretilir ve SendUserFile ile teslim edilir: simülatör screenshot (uiProbe rotaları + Firebase custom token) → `sips -Z <yükseklik>` + `sips -p H W --padColor 031822` ile Apple ölçüsüne pad (IAP review: 1242x2208 ya da min 640x920). Kullanıcıdan ekran görüntüsü İSTENMEZ.

**How to apply:**
- Tur boyunca dokunulan HER dosya + ne yapıldığı not edilir (commit'e girmeyen dokunuşlar dahil: sunucu komutları, memory güncellemeleri, öldürülen süreçler, silinen dosyalar).
- Tur sonunda iki katman: (1) plan-ilerleme raporu (mevcut alışkanlık), (2) **YAPILANLAR LİSTESİ** — dosya-dosya/dokunuş-dokunuş, commit hash'leriyle, "neden"iyle.
- Sunucu tarafı işler de listeye girer (deploy, pkill, env, temizlik) — görünmez iş bırakılmaz.

İlişkili: [[feedback-ilerle-rule]], [[feedback-solve-dont-diagnose]]
