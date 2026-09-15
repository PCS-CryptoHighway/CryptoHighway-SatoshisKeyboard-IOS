---
name: feedback_protected_lfacard_pop
description: "KORUNAN DENEYİM — InstantComboView unseeded remount toplam-pop'u kullanıcı kararıyla kalıcı; hiçbir denetim/ajan bunu \"bug\" diye tekrar kaldıramaz"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-25T19:09:40.831Z
---

**KORUNAN DENEYİM (kullanıcı kararı, 2026-07-25, build 209 a0f1147):** Activity'deki LFACard'ın (`InstantComboView`) **unseeded remount toplam-pop'u** — Activity'e her dönüşte `lastComboValue=0` → ilk WS `rawCombo` güncellemesi birikmiş TOPLAM'ı tek merkez pop olarak basar; 1M+ `.massive` → world-shake; Reader-Keyboard loading geçişiyle doğal "combine". Kullanıcı bu deneyimi SEVİYOR ve açıkça istedi: "bazen birden çok/çift olması dahil, orijinal eskisi gibi olsun."

**Why:** Build 207'de bunu "unseeded dev pop + çift-delta dürüstlük bug'ı" diye kaldırmıştım (spawn no-op + watcher tek-kaynak). Kullanıcı kaybı fark etti; 208'de sunduğum kontrollü/oturum-tekil varyantları (YOUR CHAIN/YOUR VAULT) İSTEMEDİ — deterministik değil, DOĞAL/rastgele halini istiyor. Teknik "doğruluk" ≠ deneyim değeri; bu onun oyunu, tercih net.

**FEEL-TEST SONUCU (build 210→211, 73fdd7a) — 209 hali MÜHÜRLÜ KANON:** Build 210'da "direkt buglanmış" isteği üzerine spawn THROTTLE'SIZ ham kanala çevrildi (her delta ayrı pop, coalesce yok) — kullanıcı cihazda REDDETTİ: "yok olmamış, bir önceki daha iyiydi (209)". Build 211 = 209'un birebir geri dönüşü: `spawn` emit'e delege, **0.28s leading+trailing coalesce deneyimin PARÇASIDIR** — ne kaldırılır (207 hatası) ne de ham'a çevrilir (210 hatası). İki yönde de kalibrasyon denendi ve kullanıcı kararıyla kapandı; bu nokta artık feel-test'le mühürlü.

**How to apply:**
- `DamageBurstEmitter.spawn` CANLI kalır (emit'e delege) — ASLA no-op'a çevirme.
- `TierAnnouncerWatcher` YALNIZ tier announcer/banner'dır — delta-emit'i oraya GERİ TAŞIMA.
- Delta üretimi eski yerlerinde: `LFAPlayView` + `InstantComboView` onChange'leri; ICV'nin seed'siz `lastComboValue=0` başlangıcı KASITLI (remount toplam-pop kaynağı) — "fix"leme.
- Bilinçli kabuller (bug DEĞİL, raporlama): iki yüzey aynı anda mount'ken çift-delta olabilir; remount-pop deterministik değil.
- 208'deki consume-before-show dersi ayrıca geçerli: auto-pop flag'i yalnız GÖSTERİM anında yakılır (guard'a takılınca oturum kilitlenmesin).
- Gelecekte bir denetim/ajan bunu bulgu olarak raporlarsa: bu memory'yi göster, REJECTED-by-design.

İlgili: [[project_mlbb_experience]] [[feedback_celebration_gold_standard]]
