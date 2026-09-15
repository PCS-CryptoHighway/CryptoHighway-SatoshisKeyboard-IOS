---
name: plans-dizini-yedeksiz
description: "~/.claude/plans BİR DEPODUR ama uzak sunucusu yok ve 2026-08-27 → 09-15 arası kayıt sessizce düşüyordu (yazar kimliği tanımsız); 931 hüküm tek diskte tek kopyaydı"
metadata:
  node_type: memory
  type: project
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-15T09:49:51.956Z
---

**DÜZELTME (2026-09-15):** Eski hâli *"plans git'te değil"* diyordu — YANLIŞTI.
`~/.claude/plans` bir depodur (22 kayıt). Gerçek üç katmanlı:

1. **Uzak sunucu YOK** — koruma yalnız bu diskte. Time Machine de yok
   (`tmutil destinationinfo` → "No destinations configured").
2. **Kayıt 19 gün sessizce düştü.** Son kayıt 2026-08-27'ydi; 27 dosya hiç
   girmemişti — `defter-hukumleri.jsonl` (**931 hüküm**), `PLAN.md`,
   `is-defteri.jsonl`, `fazlar/` (68 dosya). Sebep: o depoda `user.name`/
   `user.email` tanımlı değildi → her kayıt denemesi *"Author identity unknown"*
   ile düşüyordu. Hata ekrana çıkmıyordu çünkü kimse denemiyordu.
   Çözüldü: depoya YEREL kimlik yazıldı (global'e dokunulmadı), 140 dosya sürümde.
3. Kayıp SESSİZ olur: 2026-09-10'da F26'nın üç kaynağı (2,4 MB) diskten kayboldu,
   3.767 transkriptte silme komutu yoktu, Çöp boştu. Yalnız
   `tools/plan/kaynak_haritasi_kapisi.py` yakaladı.

**Why:** "Yedek var mı" sorusunun cevabı "depo mu" DEĞİLDİR. Bir depo, uzak
sunucusu yoksa disk arızasına karşı hiçbir şey yapmaz; kimliği yoksa yerel
koruma bile sağlamaz. Üç ayrı soru: (a) depo mu · (b) kayıt gerçekten
düşüyor mu · (c) uzakta kopyası var mı.

**How to apply:** `~/.claude/plans`e yazan her tur, kaydın GERÇEKTEN düştüğünü
`rev-list --count` ile doğrular — "hata vermedi" yeterli değildir. Kayıp belge
aranırken önce `KAYNAK-HARITASI.md`nin son çözümü, sonra belgeyi yazan
Write/cp komutu transkriptlerde (`grep -l '<ad>' ~/.claude/projects/*/*.jsonl`
+ `subagents/agent-*.jsonl`); `.output`tan kopyalanmış belgeler ajan
transkriptiyle birebirdir. `/tmp/claude-501/...` KALICI DEĞİLDİR.
**Açık borç:** uzak sunucu Reader'ın elinde (özel depo, ~44 MB).
İlgili: [[project_bilgi_haritasi_bes_adres]] · [[feedback_kapi_kanit_imha]] ·
[[feedback_yokluk_iddiasi]].
