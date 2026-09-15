---
name: project-laser-focus-motoru
description: "Sıradaki işi ARTIK BEN SEÇMİYORUM — sirada.py seçiyor; her tur bu üç komutla başlar ve hüküm jsonl'e yazılır"
metadata: 
  node_type: memory
  type: project
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-07T09:39:08.142Z
---

**Sıradaki işi seçmek benim işim DEĞİL** (2026-09-07, Reader: *"duruyorsun
sürekli kafana göre"*). Her tur bu sırayla:

```
python3 tools/plan/sirada.py --demet 5 --neden      # sıradaki iş(ler) + gerekçe
   … RİTİM: ölç → kod → nöbet → ≥2 mutasyon → kapı → build …
   … her kalem için ~/.claude/plans/defter-hukumleri.jsonl'e BİR SATIR:
     {"id":…, "durum":…, "gerekce":…(zorunlu), "kanit":…, "tarih":…}
python3 tools/plan/defter_kur.py --yaz              # defteri yeniden üret
python3 tools/plan/defter_kapisi.py                 # cırcırlar düşmesin
```
(Komutlar sunucu worktree'sinden koşar: `.claude/worktrees/kusak-0`.)

**Why:** üç şikâyetin de mekanik kökü ölçüldü — (1) *"kaybolmadan"* kanıtlanamazdı:
külliyat 10.596 kayıt, çalıştığım liste 375 satır, arada defter yoktu; (2)
*"kafana göre"* **teknik olarak doğruydu**: `00-INDEKS.md`de ağırlık sütunu YOK,
anayasanın merdiveni hiçbir yerde makine-okunur değildi, seçimi gerçekten ben
yapıyordum; (3) seçimimin sonucu: **27 fazın 0'ı %100**, biten 88 kalemin 57'si
yalnız İKİ fazdan (F20+F25), **17 faz tam sıfır** — hepsi oyuncunun gördüğü
fazlar (F26 tasarım 46 · F04 merdiven 19 · F24 görsel 11).

**How to apply:**
- **`defter-hukumleri.jsonl` OLMADAN motor hafızasızdır** — `defter_kur.py`
  defteri her koşuda kaynaklardan YENİDEN üretir; hüküm yazılmazsa aynı kalem
  sonsuza dek yeniden seçilir. `gerekce` boşsa kapı K2 kırmızı yakar.
- **Kaynak dosyalara YAZMA.** `piksel-plani-2026-08-19.json` *tarihli bir
  ölçümdür*; üzerine yazmak bayatlığı görünmez kılar. Kaynak TARİHTİR, hüküm
  BUGÜNDÜR — ayrı dosyada dururlar.
- **AÇLIK KURALI:** `bitti=0` faz varken demetin ≥1 kalemi oradan gelir. Bu
  kural devre dışı kalırsa aynı kuyuyu kazmaya geri dönerim.
- **PARK ET, GEÇME değil GEÇ** (T20): onay gereken kalem `PARK-PROD`/
  `PARK-READER`/`PARK-ARAC`a düşer, motor DURMAZ. Park kuyruğu rapor sonunda.
- **BAYAT ÖNCE:** `bayat_avi.py` — 165 açık PK'nın **%34'ü zaten inmiş**
  (56 bayat-şüphesi · 15 gerçekten açık · 94 ölçülemedi). Kalemi açmadan önce
  koş; "adı geçen nöbet diskte var" bir TARAMADIR, hüküm değil — elle doğrula
  ([[feedback_arac_kapsami]]).
- `~/.claude/plans/` **git'te değildir** → defter ve hükümler makineye özeldir.

Bkz. [[feedback_dolu_alan_dogru_deger_degil]] (motoru kurarken beni iki kez
yakaladı: `mevcutKapi` 2937'si "YOK" yazan bir METİNDİ; `sinif`ten ağırlık
türetmek %41'lik bir tahmini kesinlik kılığına sokmaktı) ·
[[project_plan_guven_kapisi]] · [[feedback_ilerle_rule]]
