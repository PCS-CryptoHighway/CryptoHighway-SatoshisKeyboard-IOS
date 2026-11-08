#!/usr/bin/env python3
"""İKİ PLANLI KARNE NÖBETİ — iOS I-P06b (P06-PLAN §3 · kare 4; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P06 karnesinin her satırı saf sunum katmanında (`SKP06Karnesi.swift` › `SKIkiPlanKarneSunum`,
 IKIPLAN-SAF:BAS…SON, yalnız Foundation) kurulur. Bu nöbet o satırları DAVRANIŞLA kanıtlar: blok, defter
 sınavının çekirdek kümesiyle (`sk_defter_sunum_534_guard`: SKSayi · SKSanalDolar · SKDefterSunum + kesilen
 SKHamJSON) swiftc'de probe ile derlenir, Server biçimli fikstür çözülür, çıktı pilot P06-Y012 kare 4
 kuralından (`karneCiz` :550-603) ELLE yazılmış beklenen tabloyla EN + TR birebir karşılaştırılır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — rozet `BTC · 7 × 1D` (iOS rol kuralı KISA aralık, KARAR 58 d; pilot :569 `ivAd` uzun) · önde/berabere etiketi + plan rolü ·
     fark sunucunun cümle `gap`ı (isaretli; berabere «NEAR TIE $x») · tutar 0 hane + bitiş 2 hane · tablo:
     AVG + FEE 2 hane · adet pilot `SYMS.q` · FINAL VALUE · GROSS/NET P1X (yön rolü, sıfır soluk) · FEE ·
     oran (ders `FEE` → baz puan) eksi · BREAK-EVEN % / $ işaretli · WORST/BEST yön · RANGE · ABOVE LOW ·
     LOW–HIGH (`kaba` 1000 üstü 0 hane, yüzde işaretsiz) · YOUR PICK · eksik alan «—» · plan yoksa bölüm yok.
     `SKSayi.fiyat(_:dil:hane:)` (çağıranın hanesi) ve eski `fiyat` (fiyatBasamagi) vektörleri.
  K  KABLO — `SKKalipKarnesi` `case "P06"` → `SKIkiPlanKarnesi` · `varMi` P06 · `SKKarne` ders `FEE` +
     `sonucCumleleri`ni geçirir · `SKKarne.bicim` `case "plan"` plan etiketine (`SKIkiPlan`) · `case "fiyat"`
     sunucunun `ondalik`ını okur · karne tablosu I-P06a'nın `SKIkiPlanTablosu`su (yeni ızgara yok) · not
     satırı `not[]` + ders şablonu · saf blok Foundation dışı tür taşımaz · dosyada `abs`/`magnitude`/tekli
     eksi yok (fark büyüklüğü sunucunun) · rozet/«Two Roads» satırı yok (§4 S5).
  S  SÖZLÜK — dosyanın her `sk.train.*` anahtarı EN ve TR'de; yeni karne anahtarlarında TR ≠ EN; RANGE TR
     «ARALIK» DEĞİL (KARAR 57: P06'da «ARALIK» = EVERY, `sk.train.yayma.aralik`).
  R  SUNUCU — `zamana-yayma.ts` `PlanSonucu` / `ZamanaYaymaSonucu` okunan alanları · `kalip.kayit.ts`
     `zamanaYaymaEki.karne` (`plan` · `defterFarki` · `cumle` · `not`) · `defterFarki` = NET P1X farkı ve `gap` = onun mutlağı ·
     `plan` değer türü · P06 ortalama `fiyat` ondalik 2.
  V1 VAKUM — kaynaklar okunur, blok bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_ikiplan_karne_p06b_guard.py · Mutasyon: `sk_ikiplan_karne_p06b_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
import sk_defter_sunum_534_guard as DEFTER  # noqa: E402  (aynı `SK_TRAIN_KOK`; çekirdek kümesi + kesim)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
KARNE6 = TRAIN / "SKP06Karnesi.swift"
# Kare 3 ile ortak saf blok (`SKIkiPlanSaf`: adet hanesi · taban sembol; 547 kare 3 d1).
PARCA6 = TRAIN / "SKP06Parcalari.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
PROBE = BURASI / "sk_ikiplan_karne_p06b_probe.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")

YENI = ("ortUcret", "sonDeger", "brut", "net", "basaBasHareketi", "basaBasDolar", "enKotu", "enIyi", "genislik",
        "diptenUzak", "dipTepe", "ondeBitis", "bitis", "berabere", "tutarBitis")


def plan(ort, adet, son, brut, ucret, net, bf, by, kotu, iyi, gen, dip):
    return dict(ort=ort, adet=adet, sonDeger=son, brutP1x=brut, ucretP1x=ucret, netP1x=net, basabas=dict(fark=bf, yuzde=by),
                enKotu=kotu, enIyi=iyi, genislik=gen, diptenUzakYuzde=dip)


def gap(anahtar, p1x):
    return [dict(anahtar=anahtar, degerler=dict(gap=dict(tur="tutar", deger=p1x, ondalik=2)))]


# Server `ZamanaYaymaSonucu` biçimi (sefer karnesi `plan`) — sayılar pilot örnekleri (P06-Y012 :130 önizleme ölçeği).
BTC = dict(plan=dict(kalip="zamana-yayma", plan=dict(sembol="BTCUSDT", tutar=5000, parca=7, aralik="1d", secim="spread"),
                     bitisFiyati=64000.5, dip=62100.4, tepe=66840.9, dipTepeYuzde=7.6336, onde="spread", fark=107.83,
                     planlar=dict(now=plan(64264.2, 0.077803, 4979.43, -2057, 500, -2557, 263.7, 0.41203, -163.95, 120.004, 283.954, 3.4845),
                                  spread=plan(62903.77, 0.0794866, 5087.3, 8730, 504, 8226, -1096.73, -1.71362, -54.92, 200, 254.92, 1.29))),
           defterFarki=dict(farkP1x=10783, onde="spread"), cumle=gap("parcaliOnde", 10783), netP1x=8226, puan=None)
SOL = dict(plan=dict(kalip="zamana-yayma", plan=dict(sembol="SOLUSDT", tutar=1000, parca=4, aralik="1m", secim="now"),
                     bitisFiyati=181.4, dip=180.95, tepe=182.1, dipTepeYuzde=0.63553, onde=None, fark=-0.27,
                     planlar=dict(now=plan(181.2, 5.5188, 1001.1, 110, 100, 10, -0.2, -0.11025, -1.25, 0.004, 1.254, 0.13816),
                                  spread=plan(181.25, 5.51724, 1000.83, 83, 100, -17, -0.15, -0.08269, -0.8, 0.5, 1.3, 0.16578))),
           defterFarki=dict(farkP1x=-27, onde=None), cumle=gap("berabere", 27), netP1x=10, puan=None)
ETH = dict(plan=dict(plan=dict(sembol="ETHUSDT", tutar=10000, parca=14, aralik="4h", secim="spread"), bitisFiyati=3412.0,
                     dip=3300.0, tepe=3420.5, dipTepeYuzde=3.6515, onde="now",
                     planlar=dict(now=plan(3303.3, 3.02728, 10329.08, 32908, 1000, 31908, -108.7, -3.18581, -9.97, 330.0, 339.97, 0.1),
                                  spread=plan(3360.1, 2.976, 10154.45, 15445, 1001, 14444, -51.9, -1.52111, -40.5, 155.0, 195.5, 1.82))),
           defterFarki=dict(farkP1x=-17464, onde="now"), cumle=[dict(anahtar="hepsiOnde", degerler=dict(gap=dict(tur="tutar", deger=17464, ondalik=2))), dict(anahtar="secimin", degerler={})])
# Denetim P06b Z2: GERÇEK vektör (Server `tests/sk/train/vektorler/p06.json` `vektorler[2]`, S3 SOL · $10.000 · 14 × 1m):
# `pilot.ozet` → PlanSonucu alanları (planSonucu eşlemesi), `p1x` → brüt/ücret/net. S-P06 d1 (Server 53f947bd): başlık
# defterden — `defterFarki.farkP1x` = spread.netP1x − now.netP1x = −2839 − (−4278) = 1439, `gap` = |1439| → «+$14.39»,
# NET satırlarıyla aynı cent (d1 öncesi kayan-nokta 1433 «+$14.33»). Pilot kaydı `plan.fark` 14.328… olduğu gibi kalır.
SOL3 = dict(plan=dict(plan=dict(sembol="SOLUSDT", tutar=10000, parca=14, aralik="1m", secim="spread"), bitisFiyati=118.58,
                      dip=118.58, tepe=118.97, dipTepeYuzde=0.328891887333449, onde="spread", fark=14.328055449061143,
                      planlar=dict(now=plan(119.08896999999999, 84.05480373203329, 9967.218626544507, -3278, 1000, -4278,
                                            0.5089699999999908, 0.4292207792207625, -42.78137345549294, 0, 42.78137345549294, 0.4292207792207625),
                                   spread=plan(118.91802320989885, 84.17563401917329, 9981.546681993568, -1845, 994, -2839,
                                               0.33802320989885004, 0.2850592088875503, -28.453318006431797, 0, 28.453318006431797, 0.2850592088875503))),
            defterFarki=dict(farkP1x=1439, onde="spread"), cumle=gap("parcaliOnde", 1439), netP1x=-2839, puan=None)
# d1 kenarı: pilot kaydı önde der (plan.onde spread), defter berabere der (|farkP1x| ≤ eşik) → başlık DEFTERİN.
KENAR = dict(plan=dict(plan=dict(sembol="BTCUSDT", tutar=5000, parca=7, aralik="1d", secim="now"), bitisFiyati=64000.5,
                       dip=62100.4, tepe=66840.9, dipTepeYuzde=7.6336, onde="spread",
                       planlar=dict(now={}, spread={})),
             defterFarki=dict(farkP1x=499, onde=None), cumle=gap("berabere", 499))
EKSIK = dict(plan=dict(plan={}, planlar=dict(now={}, spread={}), onde="now"))

GIRDI = {
    "karne": [
        dict(dil="en", ucretOrani=0.001, karne=BTC),
        dict(dil="tr", ucretOrani=0.001, karne=SOL),
        dict(dil="tr", ucretOrani=0.001, karne=ETH),
        dict(dil="en", ucretOrani=None, karne=EKSIK),
        dict(dil="en", ucretOrani=0.001, karne=dict(netP1x=0, puan=None)),
        dict(dil="tr", ucretOrani=0.001, karne=BTC),
        dict(dil="en", ucretOrani=0.001, karne=SOL3),
        dict(dil="en", ucretOrani=0.001, karne=KENAR),
    ],
    "fiyat": [[181.4, "en", 2], [181.4, "tr", 2], [-5000, "tr", 0], [84400.12, "en", 0], [0.5, "en", 2], [64000.5, "tr", 2]],
}

BEKLENEN = {
    "karne": [
        # 1 · BTC EN, parçalı önde (pilot `kazanan` :569 · `kr-alt` :571 · `kr-tablo` :573-594 · `kr-pick` :595)
        {"rozet": "BTC · 7 × 1D", "ondeEtiketi": "AHEAD AT THE FINISH", "onde": ["SPREAD", "parcali"], "fark": "+$107.83",
         "alt": "on $5,000 · end price $64,000.50",
         "ust": [["AVG + FEE", "$64,264.20", "metin", "$62,903.77", "metin"],
                 ["BTC", "0.077803", "metin", "0.079487", "metin"],
                 ["FINAL VALUE", "$4,979.43", "metin", "$5,087.30", "metin"],
                 ["GROSS P/L", "-$20.57", "zarar", "+$87.30", "veri"],
                 ["FEE · 0.1%", "-$5.00", "metin", "-$5.04", "metin"],
                 ["NET P/L", "-$25.57", "zarar", "+$82.26", "veri"],
                 ["BREAK-EVEN MOVE", "+0.41%", "metin", "-1.71%", "metin"],
                 ["BREAK-EVEN · $", "+$263.70", "metin", "-$1,096.73", "metin"]],
         "alt2": [["WORST MOMENT", "-$163.95", "zarar", "-$54.92", "zarar"],
                  ["BEST MOMENT", "+$120.00", "veri", "+$200.00", "veri"],
                  ["RANGE", "$283.95", "metin", "$254.92", "metin"],
                  ["ABOVE CAMPAIGN LOW", "+3.48%", "metin", "+1.29%", "metin"]],
         "dipTepe": ["CAMPAIGN LOW–HIGH", "$62,100 – $66,841 · 7.63%"], "secim": "SPREAD", "secimAnahtari": "spread"},
        # 2 · SOL TR, berabere (gap 27 P1X) · adet 3 hane · kaba 2 hane · en iyi $0,00 soluk
        {"rozet": "SOL · 4 × 1DK", "ondeEtiketi": "BİTİŞTE", "onde": None, "fark": "NEREDEYSE BERABERE $0,27",
         "alt": "tutar $1.000 · bitiş fiyatı $181,40",
         "ust": [["ORT. + ÜCRET", "$181,20", "metin", "$181,25", "metin"],
                 ["SOL", "5,519", "metin", "5,517", "metin"],
                 ["SON DEĞER", "$1.001,10", "metin", "$1.000,83", "metin"],
                 ["BRÜT K/Z", "+$1,10", "veri", "+$0,83", "veri"],
                 ["ÜCRET · %0,1", "-$1,00", "metin", "-$1,00", "metin"],
                 ["NET K/Z", "+$0,10", "veri", "-$0,17", "zarar"],
                 ["BAŞA BAŞ HAREKETİ", "-%0,11", "metin", "-%0,08", "metin"],
                 ["BAŞA BAŞ · $", "-$0,20", "metin", "-$0,15", "metin"]],
         "alt2": [["EN KÖTÜ AN", "-$1,25", "zarar", "-$0,80", "zarar"],
                  ["EN İYİ AN", "$0,00", "soluk", "+$0,50", "veri"],
                  ["GENİŞLİK", "$1,25", "metin", "$1,30", "metin"],
                  ["DİPTEN UZAK", "+%0,14", "metin", "+%0,17", "metin"]],
         "dipTepe": ["SEFER DİP–TEPE", "$180,95 – $182,10 · %0,64"], "secim": "HEPSİ ŞİMDİ", "secimAnahtari": "now"},
        # 3 · ETH TR, hepsi şimdi önde (rol menekşe) · 14 × 4SA · adet 5 hane · kaba 1000 üstü 0 hane
        {"rozet": "ETH · 14 × 4SA", "ondeEtiketi": "BİTİŞTE ÖNDE", "onde": ["HEPSİ ŞİMDİ", "simdi"], "fark": "+$174,64",
         "alt": "tutar $10.000 · bitiş fiyatı $3.412,00",
         "ust": [["ORT. + ÜCRET", "$3.303,30", "metin", "$3.360,10", "metin"],
                 ["ETH", "3,02728", "metin", "2,97600", "metin"],
                 ["SON DEĞER", "$10.329,08", "metin", "$10.154,45", "metin"],
                 ["BRÜT K/Z", "+$329,08", "veri", "+$154,45", "veri"],
                 ["ÜCRET · %0,1", "-$10,00", "metin", "-$10,01", "metin"],
                 ["NET K/Z", "+$319,08", "veri", "+$144,44", "veri"],
                 ["BAŞA BAŞ HAREKETİ", "-%3,19", "metin", "-%1,52", "metin"],
                 ["BAŞA BAŞ · $", "-$108,70", "metin", "-$51,90", "metin"]],
         "alt2": [["EN KÖTÜ AN", "-$9,97", "zarar", "-$40,50", "zarar"],
                  ["EN İYİ AN", "+$330,00", "veri", "+$155,00", "veri"],
                  ["GENİŞLİK", "$339,97", "metin", "$195,50", "metin"],
                  ["DİPTEN UZAK", "+%0,10", "metin", "+%1,82", "metin"]],
         "dipTepe": ["SEFER DİP–TEPE", "$3.300 – $3.421 · %3,65"], "secim": "PARÇALI", "secimAnahtari": "spread"},
        # 4 · eksik alanlar: her hücre «—» (sayı yok → soluk/metin), fark «—», seçim yok
        {"rozet": " · — × —", "ondeEtiketi": "AHEAD AT THE FINISH", "onde": ["ALL NOW", "simdi"], "fark": "—",
         "alt": "on — · end price —",
         "ust": [["AVG + FEE", "—", "metin", "—", "metin"], ["", "—", "metin", "—", "metin"], ["FINAL VALUE", "—", "metin", "—", "metin"],
                 ["GROSS P/L", "—", "soluk", "—", "soluk"], ["FEE · —", "—", "metin", "—", "metin"], ["NET P/L", "—", "soluk", "—", "soluk"],
                 ["BREAK-EVEN MOVE", "—", "metin", "—", "metin"], ["BREAK-EVEN · $", "—", "metin", "—", "metin"]],
         "alt2": [["WORST MOMENT", "—", "soluk", "—", "soluk"], ["BEST MOMENT", "—", "soluk", "—", "soluk"],
                  ["RANGE", "—", "metin", "—", "metin"], ["ABOVE CAMPAIGN LOW", "—", "metin", "—", "metin"]],
         "dipTepe": ["CAMPAIGN LOW–HIGH", "—"], "secim": "—", "secimAnahtari": None},
        # 5 · plan yok (sefer karnesi henüz kurulmadı) → bölüm çizilmez
        None,
        # 6 · BTC TR (aynı sayılar, TR ayraç + söz)
        {"rozet": "BTC · 7 × 1GÜN", "ondeEtiketi": "BİTİŞTE ÖNDE", "onde": ["PARÇALI", "parcali"], "fark": "+$107,83",
         "alt": "tutar $5.000 · bitiş fiyatı $64.000,50",
         "ust": [["ORT. + ÜCRET", "$64.264,20", "metin", "$62.903,77", "metin"],
                 ["BTC", "0,077803", "metin", "0,079487", "metin"],
                 ["SON DEĞER", "$4.979,43", "metin", "$5.087,30", "metin"],
                 ["BRÜT K/Z", "-$20,57", "zarar", "+$87,30", "veri"],
                 ["ÜCRET · %0,1", "-$5,00", "metin", "-$5,04", "metin"],
                 ["NET K/Z", "-$25,57", "zarar", "+$82,26", "veri"],
                 ["BAŞA BAŞ HAREKETİ", "+%0,41", "metin", "-%1,71", "metin"],
                 ["BAŞA BAŞ · $", "+$263,70", "metin", "-$1.096,73", "metin"]],
         "alt2": [["EN KÖTÜ AN", "-$163,95", "zarar", "-$54,92", "zarar"],
                  ["EN İYİ AN", "+$120,00", "veri", "+$200,00", "veri"],
                  ["GENİŞLİK", "$283,95", "metin", "$254,92", "metin"],
                  ["DİPTEN UZAK", "+%3,48", "metin", "+%1,29", "metin"]],
         "dipTepe": ["SEFER DİP–TEPE", "$62.100 – $66.841 · %7,63"], "secim": "PARÇALI", "secimAnahtari": "spread"},
        # 7 · gerçek vektör S3 (Z2 · d1): başlık defterden — 1439 → «+$14.39» (NET −$42.78 / −$28.39 ile aynı cent)
        {"rozet": "SOL · 14 × 1M", "ondeEtiketi": "AHEAD AT THE FINISH", "onde": ["SPREAD", "parcali"], "fark": "+$14.39",
         "alt": "on $10,000 · end price $118.58",
         "ust": [["AVG + FEE", "$119.09", "metin", "$118.92", "metin"],
                 ["SOL", "84.055", "metin", "84.176", "metin"],
                 ["FINAL VALUE", "$9,967.22", "metin", "$9,981.55", "metin"],
                 ["GROSS P/L", "-$32.78", "zarar", "-$18.45", "zarar"],
                 ["FEE · 0.1%", "-$10.00", "metin", "-$9.94", "metin"],
                 ["NET P/L", "-$42.78", "zarar", "-$28.39", "zarar"],
                 ["BREAK-EVEN MOVE", "+0.43%", "metin", "+0.29%", "metin"],
                 ["BREAK-EVEN · $", "+$0.51", "metin", "+$0.34", "metin"]],
         "alt2": [["WORST MOMENT", "-$42.78", "zarar", "-$28.45", "zarar"],
                  ["BEST MOMENT", "$0.00", "soluk", "$0.00", "soluk"],
                  ["RANGE", "$42.78", "metin", "$28.45", "metin"],
                  ["ABOVE CAMPAIGN LOW", "+0.43%", "metin", "+0.29%", "metin"]],
         "dipTepe": ["CAMPAIGN LOW–HIGH", "$118.58 – $118.97 · 0.33%"], "secim": "SPREAD", "secimAnahtari": "spread"},
        # 8 · d1 kenarı: pilot kaydı `plan.onde` spread, defter berabere → BİTİŞ + «NEAR TIE $4.99» (defter kazanır)
        {"ondeEtiketi": "AT THE FINISH", "onde": None, "fark": "NEAR TIE $4.99", "secim": "ALL NOW", "secimAnahtari": "now"},
    ],
    # `fiyat(_:dil:hane:)`: çağıranın hanesi (ETH/SOL $181,40 · P04 değme 0 hane) — eski 3 hane `$181.400` DEĞİL.
    "fiyat": ["$181.40", "$181,40", "-$5.000", "$84,400", "$0.50", "$64.000,50"],
}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def dizesiz(t: str) -> str:
    return re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', t)


def davranis(yasa: dict[str, list[str]], kaynak: str) -> int:
    m = re.search(r"// IKIPLAN-SAF:BAS\n(.*?)// IKIPLAN-SAF:SON", kaynak, re.S)
    if not m:
        yasa["V1"].append("SKP06Karnesi: IKIPLAN-SAF:BAS…SON bloğu yok")
        return 0
    blok = m.group(1)
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(blok)):
        yasa["K"].append("saf blok Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    ortak = re.search(r"// IKIPLAN-SAF:BAS\n(.*?)// IKIPLAN-SAF:SON", oku(PARCA6, yasa), re.S)
    if not ortak:
        yasa["V1"].append("SKP06Parcalari: IKIPLAN-SAF:BAS…SON (SKIkiPlanSaf) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(ortak.group(1))):
        yasa["K"].append("SKIkiPlanSaf bloğu Foundation dışı tür taşıyor")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p06b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
        (Path(d) / "saf.swift").write_text("import Foundation\n" + blok + "\n" + ortak.group(1), encoding="utf-8")
        (Path(d) / "girdi.json").write_text(json.dumps(GIRDI), encoding="utf-8")
        cikti = Path(d) / "p"
        kaynaklar = [Path(d) / "kesim.swift", DEFTER.SUNUM, *DEFTER.CEKIRDEK, Path(d) / "saf.swift", PROBE]
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), "-o", str(cikti)],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            hata = [l for l in r.stderr.splitlines() if "error:" in l] or [r.stderr[-400:]]
            yasa["D"].append("probe derlenmedi: " + " | ".join(h[-220:] for h in hata[:3]))
            return 0
        k = subprocess.run([str(cikti), str(Path(d) / "girdi.json"), str(STRINGS["en"]), str(STRINGS["tr"])],
                           capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-600:])
            return 0
        gercek = json.loads(k.stdout)
    vaka = 0
    for ad, bek in BEKLENEN.items():
        g = gercek.get(ad)
        if not isinstance(g, list) or len(g) != len(bek):
            yasa["D"].append(f"{ad}: {len(bek)} vaka beklendi, {g!r}"[:400])
            continue
        for i, (b, x) in enumerate(zip(bek, g)):
            vaka += 1
            if isinstance(b, dict) and isinstance(x, dict):
                for alan in b:
                    if b[alan] != x.get(alan):
                        yasa["D"].append(f"{ad}[{i}].{alan}: beklenen {b[alan]!r} · gerçek {x.get(alan)!r}"[:500])
            elif b != x:
                yasa["D"].append(f"{ad}[{i}]: beklenen {b!r} · gerçek {x!r}"[:400])
    return vaka


def cagri(k: str, bas: str) -> str:
    """`bas` ile başlayan ilk çağrının parantez dengeli metni (iç `.map(...)` çağrılarını da kapsar)."""
    i = k.find(bas)
    if i < 0:
        return ""
    d = 0
    for j in range(i + len(bas) - 1, len(k)):
        d += {"(": 1, ")": -1}.get(k[j], 0)
        if d == 0:
            return k[i:j + 1]
    return k[i:]


def tablo_d3(par: str) -> bool:
    """I-P06b d3 · `SKIkiPlanTablosu`: varsayılan (ek boş · tam satır nil) kare 3 ile birebir; çizgi yalnız `ek` doluyken;
    tam satırın etiketi soluk `.etiket`, değeri iki sütunu kaplar."""
    i = par.find("struct SKIkiPlanTablosu: View {")
    g = par[i:par.find("\n}\n", i)] if i >= 0 else ""
    return ("var ek: [Satir] = []" in g and "var tamSatir: TamSatir? = nil" in g
            and re.search(r"if !ek\.isEmpty \{\s*Rectangle\(\)\.fill\(Color\.rdlCizgi\)\.frame\(height: 1\)\s*ForEach\(ek\)", g) is not None
            and re.search(r"if let t = tamSatir \{\s*GridRow \{\s*Text\(verbatim: t\.etiket\)\.rdlYazi\(\.etiket\)\.foregroundStyle\(Color\.rdlSoluk\)", g) is not None
            and ".gridCellColumns(2)" in g)


def kablo(yasa: dict[str, list[str]], k6: str, kk: str, ka: str) -> None:
    k6y, kky, kay = yorumsuz(k6), yorumsuz(kk), yorumsuz(ka)
    k6p = yorumsuz(oku(PARCA6, yasa))
    kosullar = (
        ("SKKalipKarnesi `case \"P06\"` → SKIkiPlanKarnesi", 'case "P06": SKIkiPlanKarnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar)' in kky),
        ("varMi P06", re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P06"[^\]]*\]\.contains\(dersId\) \}', kky) is not None),
        ("SKKarne ders FEE + sonucCumleleri geçirir",
         # I-P11b: P11 defterinin üç bağı (`hedefTur` · `bitenTur` · `p11Acik`) aynı çağrının sonuna eklendi.
         bool(re.search(r'ucretOrani: ders\?\.sabitler\["FEE"\]\?\.deger\.sayi, sablonlar: ders\?\.sonucCumleleri \?\? \[:\]'
                        r'(?:,\s*hedefTur: sefer\.hedefTur, bitenTur: sefer\.bitenTur, p11Acik: p11Acik(?:,\s*p15VoidSebepleri: p15VoidSebepleri(?:,\s*seferId: sefer\.id, p16TurYeri: p16TurYeri,\s*p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri)?)?)?\)', kay))),
        ("bicim `plan` → plan etiketi (SKIkiPlan.ad anahtarları)", re.search(r'planAdi: \{ p in\s*switch p \{\s*case "now": return AppLocale\.t\("sk\.train\.ikiplan\.simdi"\)\s*case "spread": return AppLocale\.t\("sk\.train\.ikiplan\.parcali"\)\s*default: return nil', kay) is not None
            # I-P07b: tanınmayan plan → `SKCumleBicimi` «—» · X63: metin/plan/etiket tek `switch`te
            and ('return tur == "metin" ? m : planAdi(m)' in kay or 'case "plan": return planAdi(m)' in kay)
            and 'case .now: return AppLocale.t("sk.train.ikiplan.simdi"' in yorumsuz(oku(TRAIN / "SKP06Parcalari.swift", {"V1": []}))
            and 'case .spread: return AppLocale.t("sk.train.ikiplan.parcali"' in yorumsuz(oku(TRAIN / "SKP06Parcalari.swift", {"V1": []}))),
        ("bicim `fiyat` sunucunun ondalik'ı", 'case "fiyat": return SKSayi.fiyat(n, dil: dil, hane: h)' in kay),
        # d3 (pilot kare 4 `.kg`): TEK ızgara — üst · çizgi · alt · LOW–HIGH tam satır; tabloda PICK rozeti yok.
        ("karne TEK SKIkiPlanTablosu (üst · ek · tam satır)", k6y.count("SKIkiPlanTablosu(") == 1 and "Grid(" not in k6y
            and "SKIkiPlanTablosu(satirlar: k.ust.map(Self.tabloSatiri), ek: k.alt2.map(Self.tabloSatiri)," in k6y
            and "tamSatir: .init(etiket: k.dipTepeEtiketi, deger: k.dipTepe, renk: .rdlVeri))" in k6y),
        ("başlık ÖNDE defterden (defterFarki · eski karnede plan.onde)",
         'if case .nesne(let df)? = k["defterFarki"] { onde = metin(df["onde"]) } else { onde = metin(s["onde"]) }' in k6y),
        ("adet hanesi kare 3 ile tek kaynak (SKIkiPlanSaf)", "SKIkiPlanSaf.adetHanesi(sembol)" in k6y
            and not re.search(r"static func (?:adetHanesi|tabanSembol)\(", k6y)),
        ("kare 4 tablosunda PICK rozeti yok (pilot :595)", "secim:" not in cagri(k6y, "SKIkiPlanTablosu(")),
        ("not satırı `not[]` + ders şablonu", '(karne["not"]?.dizi ?? []).compactMap(SKCumleSatiri.init).compactMap { $0.metin(sablonlar) }' in k6y),
        ("LOW–HIGH kotasyon satırı değil (etiket rolü tabloda)", "SKKotasyonSatiri" not in k6y),
        ("tablo: çizgi yalnız ek varken · tam satır soluk .etiket + iki sütun", tablo_d3(k6p)),
        ("plan rolleri SKIkiPlan'dan (S3)", "case .simdi: return SKIkiPlan.now.renk" in k6y and "case .parcali: return SKIkiPlan.spread.renk" in k6y),
    )
    for ad, ok in kosullar:
        if not ok:
            yasa["K"].append(f"kablo kopuk: {ad}")
    d = dizesiz(k6y)
    for desen, ad, metin in ((r"\babs\b|\.magnitude\b", "abs/magnitude (fark büyüklüğü sunucunun `gap`ı)", d),
                             (r"(?:[({,:=?]|\breturn)\s*-\s*[A-Za-z_$(]", "tekli eksi (işaret istemcide çevrilmez)", d),
                             # Rozet sözü dize içinde de aranır (dizesiz metin onu siler).
                             (r"\b(?:rozetId|BADGE|ROZET|Two Roads|İki Yol|ikiYol)\b", "rozet satırı (§4 S5: sunucuda yok)", k6y)):
        if re.search(desen, metin):
            yasa["K"].append(f"SKP06Karnesi: {ad}")


def strings(p: Path) -> dict[str, str]:
    t = p.read_text(encoding="utf-8") if p.is_file() else ""
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M))


def sozluk(yasa: dict[str, list[str]], *kaynaklar: str) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    kul = set()
    for k in kaynaklar:
        kul |= set(re.findall(r'"(sk\.train\.[\w.]+)"', k))
    for a in sorted(kul):
        if a not in en or a not in tr:
            yasa["S"].append(f"{a}: {'EN' if a not in en else 'TR'} yok")
    for a in YENI:
        tam = "sk.train.ikiplan." + a
        if tam not in kul:
            yasa["S"].append(f"{tam}: dosyada çağrılmıyor")
        elif tam in en and tam in tr and en[tam] == tr[tam]:
            yasa["S"].append(f"{tam}: TR = EN")
    if tr.get("sk.train.ikiplan.genislik", "").upper().startswith("ARALIK"):
        yasa["S"].append("RANGE TR «ARALIK» — KARAR 57 (P06'da ARALIK = EVERY)")
    return len(kul)


def sunucu(yasa: dict[str, list[str]]) -> None:
    kok = ortak_kok()
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    zy = oku(kok / "src/features/sk-train/kalip/zamana-yayma.ts", yasa)
    kay = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    cum = oku(kok / "src/features/sk-train/sonuc.cumlesi.ts", yasa)

    def arayuz(ad: str) -> str:
        m = re.search(r"export interface " + ad + r" \{(.*?)\n\}", zy, re.S)
        return m.group(1) if m else ""
    ps, zs = arayuz("PlanSonucu"), arayuz("ZamanaYaymaSonucu")
    for a in ("ort", "adet", "sonDeger", "brutP1x", "ucretP1x", "netP1x", "enKotu", "enIyi", "genislik", "diptenUzakYuzde"):
        if not re.search(r"\b" + a + r"\s*:", ps):
            yasa["R"].append(f"PlanSonucu.{a} yok")
    if not re.search(r"basabas:\s*\{\s*fark: number; yuzde: number \}", ps):
        yasa["R"].append("PlanSonucu.basabas {fark, yuzde} yok")
    for a in ("plan", "bitisFiyati", "dip", "tepe", "dipTepeYuzde", "planlar", "onde"):
        if not re.search(r"\b" + a + r"\s*:", zs):
            yasa["R"].append(f"ZamanaYaymaSonucu.{a} yok")
    if "plan: { sembol: r.sym, tutar: r.amount, parca: r.n, aralik: r.iv, secim: r.pick }" not in zy:
        yasa["R"].append("ZamanaYaymaSonucu.plan (sembol · tutar · parca · aralik · secim) yok")
    ek = re.search(r"const zamanaYaymaEki: KalipEki = \{(.*?)\n\};", kay, re.S)
    if not ek or not re.search(r"return \{ plan: plan\.sonuc, netP1x: plan\.netP1x, defterFarki: zamanaYaymaDefterFarki\(sonuc\), "
                               r"cumle: zamanaYaymaCumleleri\(sonuc\), not: zamanaYaymaKarneNotu\(\)", ek.group(1)):
        yasa["R"].append("zamanaYaymaEki.karne {plan · defterFarki · cumle · not} yok")
    # S-P06 d1: başlık farkı ve cümle `gap`ı AYNI defter farkından (NET satırlarıyla aynı cent).
    df = re.search(r"export function zamanaYaymaDefterFarki\([^{]*\{ farkP1x: number; onde: 'now' \| 'spread' \| null \} \{(.*?)\n\}", cum, re.S)
    if not df or "const farkP1x = r.planlar.spread.netP1x - r.planlar.now.netP1x;" not in df.group(1):
        yasa["R"].append("defterFarki {farkP1x · onde} NET P1X farkından değil")
    zc = re.search(r"export function zamanaYaymaCumleleri\(.*?\n\}", cum, re.S)
    if not zc or "const { farkP1x, onde } = zamanaYaymaDefterFarki(r);" not in zc.group(0) \
            or "const gap = d('tutar', Math.abs(farkP1x), 2);" not in zc.group(0):
        yasa["R"].append("cümle `gap` = |defterFarki.farkP1x| (işaretsiz tutar P1X) değil")
    if "const planDegeri = (p: 'now' | 'spread'): CumleDegeri => ({ tur: 'plan', deger: p, ondalik: 0 });" not in cum:
        yasa["R"].append("cümle `plan` değer türü yok")
    if "aS: d('fiyat', B.ort, 2)" not in cum or "aA: d('fiyat', A.ort, 2)" not in cum:
        yasa["R"].append("P06 ortalama `fiyat` ondalik 2 değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    k6, kk, ka = oku(KARNE6, yasa), oku(KALIP_KARNE, yasa), oku(KARNE, yasa)
    vaka = davranis(yasa, k6) if k6 else 0
    kablo(yasa, k6, kk, ka)
    n = sozluk(yasa, k6, kk)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_ikiplan_karne_p06b ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [f"{y}: {m}" for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_ikiplan_karne_p06b:\n  " + "\n  ".join(kirmizi))
        return 1
    print(f"✅ sk_ikiplan_karne_p06b: D swiftc {vaka} vaka EN+TR · K kablo · S {n} anahtar · R Server ZamanaYaymaSonucu + karne + gap/plan/fiyat")
    return 0


if __name__ == "__main__":
    sys.exit(main())
