# HARITA.md — her şey nerede (2026-09-15 ölçümü)

> **Tek bakılacak yer burası.** Aşağıdaki her satır sayılarak yazıldı, tahmin
> yok. Bir şey aradığında önce burayı aç.
>
> ⚠ Bu bir **harita**dır, deponun kendisi değil. Sayılar ölçüm günündendir;
> tazelemek için `bash scripts/harita-tazele.sh`.

---

## ① `~/.claude/` — SEN + BEN (proje üstü · her oturumda otomatik açılır)

| ne | kaç | içinde ne var |
|---|---|---|
| `CLAUDE.md` | 36 satır | **anayasa** — kim olduğun, nasıl konuşulacağı, MONEY-IN protokolü |
| `MOTOR-SABLONU.md` | 27 satır | yeni bir projeye aynı motoru kurma reçetesi |
| `plans/` | **140 dosya · 26 MB** | planlar + **hüküm defteri** + fazlar (aşağıda açık) |
| `projects/` | 8514 dosya · 3,8 GB | **hafıza** (134 not) + 3917 konuşma kaydı |
| `skills/` | 40 dosya | yetenekler (pazarlama, otomasyon çekirdeği) |
| `jobs/` | 363 036 dosya · 28 GB | **geçici** iş dosyaları — atılabilir, bilgi taşımaz |

### `plans/` içinde ne var

| dosya | boy | ne |
|---|---|---|
| `defter-hukumleri.jsonl` | **934 hüküm** | her turda verilen hükümler — gerekçesiyle |
| `is-defteri.jsonl` | 10 801 satır | iş günlüğü (niyet → sonuç) |
| `continue-nifty-pnueli.md` | 10 324 satır | **onaylı ana plan** (T14) |
| `canli-rapor-money-in.md` | 3 732 satır | kesinti-güvenli günlük |
| `PLAN.md` | 272 satır | canlı imleç — sıradaki iş |
| `KARNE.md` | 81 satır | açılış karnesi |
| `fazlar/` | 68 dosya | faz belgeleri + `00-INDEKS.md` |
| `piksel/` | 30 dosya · 6,9 MB | görsel referanslar + anayasa eki |
| tasarım ekleri | 3 dosya · 2,3 MB | anlatım · chrome · sinyal |
| envanter yedekleri | 3 dosya · 3,2 MB | authenticity envanteri + tarihli yedekleri |

### `projects/memory/` içinde ne var — 134 not

| tür | kaç | ne |
|---|---|---|
| `user_*` | 7 | sen kimsin, ne istiyorsun (TME vizyonu, antrenman protokolü) |
| `feedback_*` | 63 | **bana verdiğin kurallar ve düzeltmeler** — en kalabalık grup |
| `project_*` | 57 | yürüyen iş + inmiş sistemler (tarihçe) |
| `glossary_*` | 6 | kanonik isimler (RDL, LFA, mühür, navigatörler) |

`MEMORY.md` bunların indeksidir ve her oturumda ilk açılan dosyadır.

---

## ② `~/Documents/CryptoHighwayIOS/` — OYUN (depo · GitHub'da)

| ne | kaç | içinde ne var |
|---|---|---|
| `DURUM.md` | 517 satır | **save point** — nerede kaldık, sıradaki adım |
| `CEVAPLAR.md` | 1428 satır | sorularının cevapları (en yeni üstte) |
| `HUKUM-DEFTERI.md` | 121 satır | iOS hattının hükümleri + YASAKLAR/DOKUNULMAZLAR |
| `THE_NEW_READER.md` | 77 satır | benim anlayış defterim |
| `STRATEGIC_BRIEF.md` | 855 satır | ürün/pazar çerçevesi |
| `HARITA.md` | bu dosya | her şeyin yeri |
| `CryptoHighway/` | 1466 dosya | **oyunun kendisi** (Swift kaynakları) |
| `tools/numbers/` | 3303 dosya | **331 nöbet** + mutasyon sınavları |
| `karne/` | 447 dosya | ölçüm karneleri (perf tabanı, mutasyon sonuçları) |
| `ContentPacks/` | 112 dosya | üretilen içeriğin tek kaynağı (JSON + paket .md) |
| `reports/` | 154 dosya | denetim raporları |
| `Doctrine/` | 25 dosya | mühürlü kararlar + açık bug defteri |
| `AppStoreSubmission/` | 23 dosya | mağaza metinleri, ekran görüntüleri |
| `scripts/` | 10 dosya | teslim/ölçüm betikleri |
| `Arsiv/` | 53 dosya | **yetim defterler** (aşağıda ④) |
| `Yedek/plans-aynasi/` | 140 dosya | ①'deki `plans/`ın **yedeği** — kaynak değil |

---

## ③ `…/CryptoHighwayServer/…/kusak-0/` — SUNUCU (depo · GitHub'da)

| ne | kaç | içinde ne var |
|---|---|---|
| `DURUM.md` | **14 733 satır** | sunucu hattının save point'i (en büyük defter) |
| `CEVAPLAR.md` | 11 555 satır | sunucu hattının cevapları |
| `READER_RUNBOOK.md` | 2 928 satır | *"sende bekliyor"* denen her kalemin adım adım nasılı |
| `THE_NEW_READER.md` | 1 943 satır | anlayış defteri (sunucu) |
| `HUKUM-DEFTERI.md` | 711 satır | sunucu hattının hükümleri |
| `SIRA-PLANI.md` | 165 satır | sıralı yürütme planı |
| `src/` | 708 dosya | sunucu kodu |
| `prisma/` | 218 dosya | veri şeması + göçler |
| `tests/` | 549 dosya | testler |
| `tools/nobet/` | 93 dosya | sunucu nöbetleri |
| `scripts/` | 141 dosya | operasyon betikleri (deploy, ölçüm) |

---

## ④⑤ ÖLÜ KLASÖRLER — depo DEĞİL, yedeksizdi

| klasör | kaç | son dokunuş | durum |
|---|---|---|---|
| `~/Documents/CryptoHighwayIOS-gorsel/` | 1577 dosya · 74 MB | 2026-08-31 | bilgi kısmı **arşivlendi** |
| `~/Documents/CryptoHighwayRaporlari/` | 46 dosya · 24 MB | 2026-09-11 | bilgi kısmı **arşivlendi** |

İçlerinde canlı defterde olmayan **43 kurucu hüküm başlığı** vardı
(Tur K1…K37 · YASAKLAR · DOKUNULMAZLAR) + altı kanıt karesi.
Şimdi `Arsiv/2026-08-yetim-defterler/` altında ve GitHub'a gidiyor.
Kaynak klasörler **silinmedi** (hüküm 21.137).

---

## Taşıma sorusu — "hepsi aynı klasöre konabilir mi?"

**Tamamı: HAYIR.** Ölçüldü, sebebi sayıyla:

| taşınacak | kaç dosya yolu ADIYLA yazıyor | sonuç |
|---|---|---|
| `~/.claude/plans` | 35 araç + 24 hafıza notu | taşınırsa **59 yerde kırılır** |
| `~/.claude/projects` | Claude Code'un KENDİ deposu | taşınırsa **hafıza ve tüm kayıt gider** |
| iOS ↔ sunucu depoları | 47 + 147 + 76 mutlak yol | iki ayrı depo (1803 ↔ 1671 kayıt), iki ayrı uzak sunucu |

Klasör adı `-Users-ustareader-Documents-...` biçiminde **yoldan türetiliyor** —
yani taşımak yalnız dosyaları değil kimliği de bozar.

**Ama istediğin şey aslında "tek bakılacak yer" ve o GÜVENLE yapılabilir:**

1. ✅ **Bu harita** — hepsi tek sayfada, tıklanacak yerleriyle.
2. ✅ **`Yedek/plans-aynasi/`** — 140 dosya · 934 hüküm artık depoda ve
   GitHub'a gidiyor. *Kaynak hâlâ `~/.claude/plans`*; ayna tek yönlü ve
   `bash scripts/plan-aynala.sh` ile tazelenir. Elle düzenlenmez.
3. ✅ **`Arsiv/2026-08-yetim-defterler/`** — ölü klasörlerin bilgisi içeride.
4. ✅ **`Yedek/hafiza-aynasi/`** — 134 hafıza notu (836 KB) da depoda.
   Konuşma kayıtları (3917 dosya · 3,8 GB) **kasten** kopyalanmadı: onlar
   benim çalışma belleğim, senin okuduğun bilgi değil, ve depoyu şişirirler.

⇒ **Dört delik de kapandı.** Diskin başına bir şey gelse GitHub'da duran şey:
oyunun kodu · sunucunun kodu · 934 hüküm · 134 hafıza notu · tüm planlar ·
43 kurucu hüküm + kanıt kareleri. Kaybolacak tek şey konuşma kayıtları —
ve onların özeti zaten hafızada ve defterlerde.

**Tazeleme tek komut:** `bash scripts/plan-aynala.sh`
