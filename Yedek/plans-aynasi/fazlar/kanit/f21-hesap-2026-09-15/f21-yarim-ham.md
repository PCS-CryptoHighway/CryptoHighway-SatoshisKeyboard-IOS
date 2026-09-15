# F21 — yarıda kesilen emek + ağırlıklı pay (ham, tmp)

## A · Harcamanın ağırlıklı payı (girdi 1 · çıktı 5 · önbellek yazma 1,25 · okuma 0,1)

| grup | ajan | çıktı token | ağırlık birimi | pay |
|---|---|---|---|---|
| bitti | 93 | 3.88M | 88.91M | 71.5% |
| düştü | 116 | 603.7k | 12.11M | 9.7% |
| başladı-bitmedi | 28 | 1.28M | 23.40M | 18.8% |

| faz × grup | ajan | ağırlık | pay |
|---|---|---|---|
| Hasat · bitti | 6 | 5.83M | 4.7% |
| Kanal · bitti | 39 | 15.91M | 12.8% |
| Kanal · düştü | 31 | 0 | 0.0% |
| Uret · bitti | 39 | 60.23M | 48.4% |
| Uret · düştü | 23 | 11.37M | 9.1% |
| Uret · başladı-bitmedi | 28 | 23.40M | 18.8% |
| Curut · bitti | 9 | 6.94M | 5.6% |
| Curut · düştü | 60 | 739.1k | 0.6% |
| Sentez · düştü | 2 | 0 | 0.0% |

## B · Yarıda kesilen ajanlar ölmeden önce diske ne yazdı?

| etiket | durum | ağırlık | yazılan dosya | bugün duruyor | depoda izli | örnek |
|---|---|---|---|---|---|---|
| üret:kazanim-sicili | başladı-bitmedi | 1.91M | 9 | 9 | 9 | SicilDetaySheet.swift, SicilMetin.swift, Sicil.strings, Sicil.strings |
| üret:kayit-salonu | başladı-bitmedi | 1.76M | 4 | 4 | 4 | RecordHall.en.strings.pending, RecordHall.tr.strings.pending, kayit-salonu-icerik.json, RecordHallReading.swift |
| üret:av-defteri | başladı-bitmedi | 1.41M | 11 | 11 | 11 | av-defteri-daraltma.ts, av-defteri-daraltma.test.ts, av_defteri_daraltma_mutasyon.py, av-defteri-content-pack.md |
| üret:hat-ocagi | başladı-bitmedi | 1.38M | 3 | 3 | 3 | hat-ocagi-strings.en.strings, hat-ocagi-strings.tr.strings, hat_ocagi_dizeleri.py |
| üret:paralel-kulvar | düştü | 1.32M | 3 | 3 | 3 | paralel-kulvar.icerik.ts, paralel-kulvar-nobet.test.ts, paralel-kulvar-mutasyon.sh |
| üret:kunye-uc-blok | başladı-bitmedi | 1.29M | 5 | 5 | 5 | kunye-icerik.json, KunyeMetin.swift, KunyeUcBlok.swift, Kunye.strings |
| üret:kanit-kozmetikleri | başladı-bitmedi | 1.27M | 12 | 11 | 11 | .kanit-kozmetik-ref-dump.py, KanitKozmetikleri.swift, KanitMetin.swift, KanitRafiView.swift |
| üret:toplama-hatti | başladı-bitmedi | 1.22M | 4 | 4 | 4 | keep.hatti.ts, keep.katalogu.ts, keep-nobeti.test.ts, keep-mutasyon.sh |
| üret:sefer-hatti | başladı-bitmedi | 1.21M | 5 | 5 | 5 | Sefer.en.strings.pending, Sefer.tr.strings.pending, sefer-icerik.json, SeferCekirdegi.swift |
| üret:kavsak-sinavi | düştü | 1.20M | 3 | 3 | 3 | esik-olcegi.ts, kavsak-esik-olcegi-nobet.test.ts, kavsak_esik_mutasyon.sh |
| üret:envanter-haritasi | başladı-bitmedi | 1.19M | 6 | 6 | 6 | HaritaMetin.swift, Harita.strings, Harita.strings, EnvanterHaritasi.swift |
| üret:durus-hafizasi | başladı-bitmedi | 1.18M | 3 | 3 | 3 | duzen-defteri-nobet.test.ts, duzen-defteri-mutasyon.sh, duzen-defteri-capa-sayimi.py |
| üret:sifirlanmayan-defter | düştü | 1.14M | 6 | 6 | 6 | defter.controller.ts, defter.katalogu.ts, defter.route.ts, defter.service.ts |
| üret:vitrine-seyirci | başladı-bitmedi | 1.13M | 9 | 9 | 9 | FriendsDetailItem.swift, LeaderBoardListView.swift, WitnessSheet.swift, Localizable.strings |
| üret:hazirlik-odasi | düştü | 1.10M | 4 | 4 | 3 | AnteroomShortlist.swift, LFAItemEquipSection.swift, icerik_v2_donusum.py, anteroom_icerik_guard.py |
| üret:set-merdiveni | başladı-bitmedi | 1.10M | 5 | 2 | 2 | set_merdiveni_guard.py, set_merdiveni_mutasyon.py, nobet_dongusu.sh, yama1.py |
| üret:kullanim-yaldizi | başladı-bitmedi | 1.07M | 8 | 8 | 8 | identity-mastery.service.ts, kullanim-yaldizi-tick-nobeti.test.ts, ItemIcon.swift, WornMetin.swift |
| üret:gun-defteri | düştü | 933.2k | 2 | 2 | 2 | gun-defteri.icerik.ts, gun-defteri-nobet.test.ts |
| üret:gorunum-slotu | düştü | 930.1k | 9 | 4 | 4 | gorunum_slotu_fikstur_guard.py, gorunum_slotu_fikstur_mutasyon.py, gorunum_slotu_probe.swift, gorunum_slotu_probe_stub.swift |
| üret:kanit-kozmetikleri | düştü | 861.9k | 3 | 3 | 3 | kanit-raflari.katalog.ts, dovme-izi-refine-nobeti.test.ts, dovme_izi_mutasyon.py |
| üret:beyan-edilen-ceza | düştü | 826.6k | 2 | 2 | 2 | agirlik-kapisi.icerik.ts, agirlik-kapisi-nobet.test.ts |
| üret:paralel-kulvar | başladı-bitmedi | 800.6k | 0 | 0 | 0 |  |
| üret:durus-yemini | başladı-bitmedi | 751.7k | 7 | 7 | 7 | ciplak-zincir.yuzey.ts, ciplak-zincir-yuzey-nobet.test.ts, ciplak-zincir-mutasyon.sh, BareChain.en.strings.pending |
| üret:deneme-ve-dusus-defteri | düştü | 698.9k | 4 | 4 | 4 | Reckoning.en.strings.pending, Reckoning.tr.strings.pending, dusus-defteri-icerik.json, ReckoningCore.swift |
| üret:kilit-anahtar-agi | başladı-bitmedi | 677.9k | 0 | 0 | 0 |  |
| üret:sifirlanmayan-defter | başladı-bitmedi | 653.9k | 0 | 0 | 0 |  |
| üret:kazanim-dolabi | düştü | 647.1k | 0 | 0 | 0 |  |
| üret:kilit-anahtar-agi | düştü | 641.3k | 0 | 0 | 0 |  |
| üret:sabit-tabela-tezgahi | başladı-bitmedi | 548.5k | 1 | 1 | 1 | asili_tabela_mutasyon.py |
| üret:durus-hafizasi | düştü | 536.0k | 1 | 1 | 1 | duzen-defteri.icerik.ts |
| üret:koken-muhru | düştü | 528.9k | 5 | 5 | 5 | InventoryPageItem.swift, KokenMuhru.swift, Inventory.swift, koken_muhru_guard.py |
| üret:beyan-edilen-ceza | başladı-bitmedi | 516.2k | 0 | 0 | 0 |  |
| üret:kavsak-sinavi | başladı-bitmedi | 499.8k | 1 | 0 | 0 | kavsak-sinavi-derinlik.py |
| üret:gun-defteri | başladı-bitmedi | 445.0k | 0 | 0 | 0 |  |
| üret:deneme-ve-dusus-defteri | başladı-bitmedi | 354.1k | 0 | 0 | 0 |  |
| üret:kazanim-dolabi | başladı-bitmedi | 331.5k | 0 | 0 | 0 |  |
| üret:gun-defteri | başladı-bitmedi | 327.1k | 0 | 0 | 0 |  |
| çürüt:toplama-hatti·para-etigi-ve-kanal | düştü | 312.8k | 0 | 0 | 0 |  |
| çürüt:toplama-hatti·ip-ve-ozgunluk | düştü | 285.0k | 0 | 0 | 0 |  |
| üret:deneme-ve-dusus-defteri | başladı-bitmedi | 275.8k | 0 | 0 | 0 |  |
| çürüt:toplama-hatti·performans-ve-rdl | düştü | 141.3k | 0 | 0 | 0 |  |
| üret:kavsak-sinavi | başladı-bitmedi | 99.6k | 0 | 0 | 0 |  |

Token harcamadan düşen (limit başlangıçta): **102** ajan.

## C · Biten üretimlerin bildirdiği dosyalar bugün duruyor mu?

| etiket | bildirilen | bugün duruyor | eksik örnek |
|---|---|---|---|
| üret:av-defteri | 5 | 5 |  |
| üret:durus-yemini | 5 | 2 | icerik.orig.ts, nobet.orig.ts, mutasyon.py |
| üret:envanter-haritasi | 9 | 6 | kanal-haritasi.ts.M0, envanter-haritasi.kurulum.ts.M0, kanal-haritasi.ts.FINAL |
| üret:envanter-haritasi | 20 | 20 |  |
| üret:envanter-haritasi | 9 | 9 |  |
| üret:gorunum-slotu | 13 | 13 |  |
| üret:gorunum-slotu | 19 | 19 |  |
| üret:hat-ocagi | 4 | 4 |  |
| üret:hat-ocagi | 15 | 15 |  |
| üret:hazirlik-odasi | 9 | 9 |  |
| üret:hazirlik-odasi | 9 | 9 |  |
| üret:kanit-kozmetikleri | 5 | 5 |  |
| üret:kanit-kozmetikleri | 19 | 19 |  |
| üret:kavsak-haritasi | 6 | 3 | kavsak.katalog.ts.M0, mutasyon-adlari.log, sonuc-20260910-003145.log |
| üret:kavsak-haritasi | 12 | 12 |  |
| üret:kayit-salonu | 5 | 5 |  |
| üret:kayit-salonu | 12 | 12 |  |
| üret:kazanim-muhru | 11 | 0 | kanal defteri, kuralı kazanim.ts'ten ithal eder), 9 yeşil), UnvanMuhru.swift (YENİ — iki dil tek yerde + UnvanMuhruKapsulu) |
| üret:kazanim-muhru | 7 | 0 | TR, veri tablosu, eğri, hareket, UX, nöbet, mutasyon karnesi, kalan, çakışma raporu), unvan_muhru_mutasyon.py (YENİ — tahta yarısı mutasyon koşucusu; geçici kopya, swiftc -parse, doğru-yasa denetimi; nöbet keşif desenini bilerek taşımaz),  git'te izleniyor) |
| üret:kazanim-sicili | 13 | 13 |  |
| üret:kazanim-sicili | 12 | 12 |  |
| üret:koken-sicili | 5 | 0 | KokenKapisi.swift (YENİ — içerik + kapı haritası + hücre), ItemStageView.swift (DEĞİŞTİ — tek blok: bandda köken satırı + router EnvironmentObject + #Preview), koken_kapisi_guard.py (YENİ NÖBET — 8 yasa, nobetler.sh otomatik keşfeder) |
| üret:koken-sicili | 5 | 5 |  |
| üret:kul-rafi | 6 | 6 |  |
| üret:kul-rafi | 15 | 14 | kul-rafi-mutasyon-karnesi-dogrulama.txt |
| üret:kul-rafi | 12 | 12 |  |
| üret:kullanim-yaldizi | 3 | 3 |  |
| üret:kunye-uc-blok | 7 | 7 |  |
| üret:kunye-uc-blok | 11 | 11 |  |
| üret:sabit-tabela-tezgahi | 5 | 2 | icerik.ts.orijinal, nobet.test.ts.orijinal, mutasyon.py |
| üret:sefer-hatti | 7 | 7 |  |
| üret:sefer-hatti | 20 | 20 |  |
| üret:set-merdiveni | 11 | 11 |  |
| üret:set-merdiveni | 11 | 11 |  |
| üret:set-merdiveni | 8 | 8 |  |
| üret:toplama-hatti | 8 | 3 | sonuc.jsonl, kos.py, keep.katalogu.ts |
| üret:toplama-hatti | 15 | 15 |  |
| üret:vitrine-seyirci | 11 | 11 |  |
| üret:vitrine-seyirci | 19 | 19 |  |

