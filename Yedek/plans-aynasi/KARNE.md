# DÜRÜST KARNE — "784 binin ne kadarı oyunda?"
_Üretildi: 2026-09-04T16:45:33+03:00 · `tools/plan/karne.py` (kaynaktan türetilir; elle sayı yok) · ölçülemeyen kalem [ÖLÇÜLEMEDİ], tahmin yok · bu bir övünme belgesi değil AÇIK defteridir_

**Plan indeksi:** 326 alt-faz — ÖLÇÜLMEDİ 295 · AÇIK 15 · KANITLI·KOD 5 · İNMİŞ 4 · KANITLI 2 · KOD 2 · ÖLÇÜLDÜ 1 · KANITLI·DAMGALANDI 1 · READER-EL/ONAY 1

## T1 · ANAYASA KAPSAMI — 3.691 kuralın kaçı denetlendi, kaçının kapısı var
| bant | kural | denetlenebilir | denetlenen | KAPI-VAR (hüküm) | KAPISIZ·kritik | kapı kaydı (mevcutKapi) |
|---|---:|---:|---:|---:|---:|---:|
| surec | 760 | 330 | 0 | 0 | 0 | 157 |
| teknik | 705 | 617 | 0 | 0 | 0 | 152 |
| doktrin | 569 | 341 | 0 | 0 | 0 | 89 |
| dil | 409 | 291 | 0 | 0 | 0 | 43 |
| ekonomi | 388 | 306 | 203 | 32 | 4 | 123 |
| gorsel | 324 | 218 | 0 | 0 | 0 | 48 |
| compliance | 294 | 248 | 194 | 14 | 14 | 74 |
| guvenlik | 127 | 113 | 71 | 8 | 1 | 49 |
| skill-hukmu | 115 | 44 | 0 | 0 | 0 | 19 |
| **Σ** | **3.691** | **2.508** | **468** | **54** | **19** | **754** |

- **BUGÜN:** 468/3.691 kural denetlendi (%12); hüküm: KAPISIZ 272 · KISMEN 130 · KAPI-VAR 54 · DENETLENEMEZ 9 · KURAL-BAYAT 3; son doğrulama 2026-08-25.
- **OLMASI GEREKEN:** denetlenebilir 2.508 kuralın hepsi denetlenmiş, her biri kapılı (nöbet/test).
- **AÇIK:** hiç denetlenmemiş 3.223 · denetlenip KAPISIZ kritik 19 · iki 'kapı var' tanımı ayrışıyor (hüküm 54 ↔ anayasa kaydı 754) — `kapi-dogrulama.dagilim` alanı okunmadı, bayat.

## T2 · ENVANTER — 966 gövdeli kalemin gerçek hâli
| kova | liste | gövdeye göre | not |
|---|---:|---:|---|
| AÇIK | 471 | **427** gerçek açık | verdict: OPEN 425 · CLOSED 44 · KISMEN 1 · AÇIK 1 |
| READER | 206 | **19** gerçekten Reader'ın elinde | route: BLOCKED-TME 92 · STALE-AKIS 20 · CLOSED-OLCUM 19 · READER-EL 19 · SKILL-KARAR-VERİLDİ 17 · PROGRAM-EKONOMI 9 |
| BLOKLU | 154 | 154 | |
| kapalı | 135 | 135 | |

- **BUGÜN:** gövde 966; 'AÇIK' listesindeki 471 kalemin 427'i açık, 44'ü kapanmış ama listede duruyor; sayaç↔liste: ACIK sayaç 471/liste 471 · READER sayaç 206/liste 206 · BLOKLU sayaç 154/liste 154.
- **OLMASI GEREKEN:** her kalem tek listede, verdict ile liste aynı şeyi söyler; 'READER' yalnız gerçekten Reader'ın elindekiler.
- **AÇIK:** 427 gerçek açık kalem · READER kovasının 187'i aslında BLOKLU/STALE/ÖLÇÜM (yanlış kovada).

## T3 · 75 TALEP — Reader'ın kendi cümlelerinin damgası
| kova | sayı | anlam |
|---|---:|---|
| ✅ kapandı | 21 | kanıtla kapandı |
| YÜRÜYOR (daimî) | 41 | bitmez, ihlali ölçülür |
| ▸ yürüyor (somut) | 3 | iş sürüyor |
| ⏸ askıda | 7 | bekliyor (kuşak/karar) |
| 🔴 açık | 3 | TALEP-05 "standart ekranlarin 120 fps seviyesine yukselebilecek olarak iPhone Ai" · TALEP-27 "değişen bir şey göremiyorum" · TALEP-47 "kasmayacak hale ulaşmam gerekiyor" |
| **Σ** | **75** / 75 | sınıf: DAIMI 44 · SOMUT 31 |

- **BUGÜN:** 75/75 talep bir kovada (planın '21 · 41 · 10 = 72' formülü 3 somut-yürüyeni düşürüyordu). İndeks TABLO 4 damgası: DAİMÎ 43 · KAPANDI 19 · alt-faz 9 · PARK 2 · BAĞLAMSIZ 1 · KİLİT 1.
- **OLMASI GEREKEN:** json ✅ ile indeks KAPANDI aynı küme; 🔴 üçlüsü (performans ikilisi + 'değişen bir şey göremiyorum') ölçümle kapanır, sözle değil.
- **AÇIK:** 🔴 3 · ⏸ 7 · json✅ ama indekste KAPANDI değil: TALEP-10, TALEP-32.

## T4 · DERİNLİK AÇIĞI — referans oyun ↔ CryptoHighway
| ölçü | referans (228 ekran, json) | CryptoHighway | not |
|---|---:|---:|---|
| adlandırılmış nesne | 3.538 (15.52/ekran) | 83 (prod, 2026-08-19) | bizim sayı 2026-08-19 tarihli; bugün prod'dan [ÖLÇÜLEMEDİ] |
| yüzey | — | 130 canlı / 131 haritada (2026-08-19) | silinen düşüldü; harita 2026-08-19 tarihli |
| nesne / yüzey | 27.22 | 0.64 | farklı tanım (ham tekrarlı ↔ tekil) — yön göstergesi |
| referans mod | kismen-kilitli 91 · ucretsiz 112 · odeme-arkasi 23 · bilinmiyor 2 | — | ücretsiz/kilitli/ödeme-arkası |
| kazanım kanalı | — | 16 üretim kalemi · 32/228 referans ekranı kanallı | 'kanalı olmayan içerik üretilmez' yasası |

- **BUGÜN:** referans ekran başına 15.52 nesne; bizde 83 tekil nesne (2026-08-19); 16 içerik kalemi kanala bağlı, referansın 32/228 ekranına dokunuyor.
- **OLMASI GEREKEN:** her içerik kalemi bir kazanım kanalına ve bir yüzeye bağlı (21.0 çaprazı: 228 × 131); derinlik oranı elle (≈370/83 = 4,5×, `derinlik-olcumu.md` §8) değil json'dan türer.
- **AÇIK:** 21.0 çaprazı 0 hücre bağlı · ≈370 tekil aile sayısı json'dan üretilemiyor (elle) · bizim nesne sayısı 2026-08-19'den beri yeniden ölçülmedi.

## T5 · PARANIN HÂLİ — prod, salt-okur
_Ölçüm: 2026-09-04T13:4xZ (16:4x TRT) · `0-1-para-prod-2026-09-04.json`_
| kalem | bugün | olması gereken |
|---|---:|---|
| hesap | 93 (misafir 62 · kayıtlı 31) | kurulum terimi >0 (lansman) |
| abonelik — hediye | ACTIVE 15 · EXPIRED 1 | hediye ≠ gelir |
| abonelik — ödemeli | EXPIRED 1; aktif 0 | ≥1 canlı, yenilenen |
| MRR (katalog tahmini) | $0.00 | >$0 — ilk gerçek gelir |
| tek seferlik satın alma | canlı 0 ($0.00) · sandbox 4 ($20.96) · canlılığı bilinmeyen 9 | canlı >0 |
| canlı ödeyen tekil kullanıcı | 0 (tüm canlılık: 2) | ≥1 |
| erken kullanıcı ödülü | PREREG 1 · GENERAL 17 / 10.000 | kontenjan dolmadan kohort |
| açık satın alma borcu (incident) | 0 açık / 0 toplam | 0 açık |

- **BUGÜN:** gerçek gelir $0.00 · MRR $0.00 · canlı ödeyen 0. Abonelik hattında sandbox/canlı ayrımı YOK (`UserSubscription.isTest` kolonu yok) — 'ödemeli' satırın gerçek para olduğu kanıtlanamaz.
- **OLMASI GEREKEN:** ilk gerçek gelir (App Store incelemesi → kurulum → ödeyen); abonelikte canlılık kolonu.
- **AÇIK:** kurulum terimi 0 (inceleme 272'de) · ödemeli abonelik EXPIRED · isTest kolonu abonelikte yok.

## SAYISAL CEVAP — "784 binin ne kadarı oyunda?"
- Anayasa: 468/3.691 denetlendi, 54 kapılı hüküm · Envanter: 427 gerçek açık / 966 · Talep: 21/75 kapandı, 3 kırmızı · Para: gelir $0.00, MRR $0.00.
