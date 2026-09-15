---
name: project-plan-guven-kapisi
description: "Plan güveni bir script damgasıdır (2026-09-03) — PLAN.md ≤300 satır, 00-INDEKS.md tek gerçek kaynak, ARSIV'den iş çekilmez; damga elle yazılmaz"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-09-02T23:31:04.114Z
---

**2026-09-03 — Reader: *"I cant trust this plan, WHY?"*** Ölçüldü: 640 KB'lık ana plan
bir GÜNLÜKTÜ (alt-faz sayısı aynı dosyada 5 farklı: 210/272/275/277/281; 6 "AKTİF DALGA"
başlığı; vaat 309 dosya diskte 0; 31 Ağu'nun 11 iOS commit'inden haberi yok). Reçete
G1-G5 onaylandı ve indi:

- `~/.claude/plans/PLAN.md` — canlı plan, **≤300 satır**, tepesinde `DAMGA:` + `ÖLÇÜM: <ISO>`.
- `~/.claude/plans/fazlar/00-INDEKS.md` — **tek gerçek kaynak**: TABLO 1 (308 alt-faz · durum · kanıt · KAYNAK),
  TABLO 2 (alt-faz→PK, script üretir), TABLO 3 (165 açık PK→alt-faz), TABLO 4 (75 talep→alt-faz).
- `tools/plan/indeks_kapisi.py` (sunucu deposu) — 5 kapı: KAYNAK diske çözülür · PK 165/165 ·
  TALEP 75/75 · `İNMİŞ` ⇒ kanıt DOSYASI (png/prod çıktısı; `commit:` tek başına YETMEZ) ·
  BAYATLIK (48 s + beş hatta ölçümden sonra commit ⇒ 🔴). 4 mutasyon kırdı, kontrol 5/5.
- `ARSIV-continue-nifty-pnueli.md` — tarihçe; `continue-nifty-pnueli.md` artık işaretçi stub.

**Why:** Güven yazarın sözünden değil koşulmuş kontrolden doğar; beş kez "eksiksiz" dedim,
beşinde yanlış çıktı — mekanizma olmadan altıncısı da yanlış olurdu.

**How to apply:** "ilerle"/"MONEY-IN" gelince `PLAN.md`nin `⟶ İLERLE` satırı; her turun sonunda
indeks satırı (durum + kanıt) → `indeks_kapisi.py` → `--damga` PLAN.md'ye KOPYALANIR, `ÖLÇÜM:`
güncellenir. Damga 🔴 ise plan onaya sunulmaz; kırmızı satır yeşile boyanmaz. 🟢 "DENETLENEBİLİR"
demektir, "bitti" değil — `ÖLÇÜLMEDİ N/308` damganın içinde durur. Yeni PK/talep 281'e
sığmazsa alt-faz KAYNAK'ıyla doğar (ölçüm eksiltmez, büyütür). İlgili: [[feedback-vakum-basari]]
(0/0 kapı vakumdur, ⚠ basılır) · [[feedback-hatirlamak-mekanizma-degil]] · [[feedback-satir-referansi-curur]].
