---
name: project-defter-motor-tavani
description: "Hüküm defteri K4 — `motor:` (indekse bağlanamayan) kalem sayısı iş kalemlerinin %1'ini (bugün 58) aşamaz; yeni motor kalemi AÇMA, olayı bekleyen indeks kalemine bağla"
metadata: 
  node_type: memory
  type: project
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-10T23:50:43.335Z
---

`tools/plan/defter_kapisi.py` K4: `motor:` önekli kalemler ≤ max(5, iş kalemi // 100) = 58 (2026-09-11,
5868 iş kalemi). 59. motor kalemi ("motor:deploy-2026-09-11") kapıyı kırdı; yayın gerçeği
`indeks:22.1` (göç canlıda) + `indeks:1.11` (alet canlıda) altına taşınınca temizlendi. Sözlük 8 durum:
ACIK · YAPILDI · PARK-READER · PARK-PROD · PARK-ARAC · YAPILMAYACAK · YINELENEN · DAIMI.

**Why:** muafiyet (indekse bağlanmayan kalem) sessizce büyürse cırcır anlamsızlaşır — kapının kendi
gerekçesi. **How to apply:** bir yayın/ops/iOS olayı için hüküm yazarken önce o olayı BEKLEYEN indeks
kalemini bul (`grep '"id": "indeks:…"' defter-hukumleri.jsonl`), gerekçeyi ona ekle; mevcut bir
`motor:` kalemi varsa onu güncelle (ör. `motor:ios-push-telefon-borcu-2026-09-09`), yeni motor kimliği
açma. SIRA-PLANI'daki "hüküm motor:…" yazımları buna göre okunur. Bkz. [[project-laser-focus-motoru]].
