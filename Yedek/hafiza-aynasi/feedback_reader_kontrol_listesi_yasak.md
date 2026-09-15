---
name: feedback-reader-kontrol-listesi-yasak
description: "Reader'a \"bak, kontrol et\" listesi verilmez — ölçülebilen her şeyi ben ölçerim; Reader'ın kapısı tek kelimedir (\"ilerle\") (2026-09-04, T13)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-09-03T22:11:22.420Z
---

**2026-09-04 — Reader:** *"bunlara neden ben bakicam her sey elinin altinda bunlari
konustuk sen yapabilirsin neden surekli beni tekrara sokuyorsun konustugumuz seyleri
anladigin seyleri hani not aliyordun/"*

Ne olmuştu: cihaza build attıktan sonra Reader'a üç maddelik kontrol listesi verdim
(hat seçicide kaç tahta · LFA'da tap atınca sıra kımıldıyor mu · ödül şeridi görünüyor
mu). Üçü de benim ölçebileceğim şeylerdi: kod okuması (`LBModule` + mühürlü tahta
nöbeti), simülatör kareleri (`sim-probe.sh`), iki-simülatörlü WS kanıtı, cihaz karesi.
TALEP-42 (*"bir daha bana görüntüleri sen vereceksin"*) ve READER_RUNBOOK kuralı
(*"liste vermek iş devretmek değildir"*) memory'de VARDI — uygulanmadı.

**Why:** Reader oyuncu; her "bak" isteği onu tekrara sokar ve *"not almıyor musun"*
sorusunu doğurur. Kanıt yasası *"rapor metin değil görüntüdür"* ve o görüntüyü
ÜRETEN benim. Reader'ın kapısı tek kelimelik bir gate'tir, bir görev listesi değil.

**How to apply:** Reader'a bir şey göndermeden önce üç soru — (1) ölçebilir miyim?
(2) konuşuldu mu (HUKUM/memory/plan)? (3) yeni bilgi mi, tekrar mı? Biri "evet
ölçebilirim / konuşuldu / tekrar" ise **gönderilmez**, ölçülür. Reader'a kalan yalnız:
gerçekten onun elinde olan (Apple hesabı · fiziksel cihazla HİS · "ilerle" kelimesi ·
veto) — ve "ilerle" için ona kanıt sunulur, ödev değil. İlgili:
[[feedback-done-list-reporting]] · [[feedback-nobet-sadakati]] · [[feedback-oyuncu-dili-sorular]].
