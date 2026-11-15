#!/usr/bin/env python3
"""P09 KARNE NÖBETİ — iOS I-P09b (P09-PLAN §3 · kare 4 tur karnesi + kare 5 okuma sonuçları + kart `okuma` satırı)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P09 karnesinin her satırı saf sunum katmanında (`SKP09Karnesi.swift` › `SKP09KarneSunum`, P09-SAF:BAS…SON) kurulur.
 Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter sınavının çekirdek kümesiyle swiftc'de probe ile derlenir; girdi Server
 S-P09 kalıbının KENDİ karnesidir (`sk_p09_karne_fikstur.json`: `rejimEki.karne`, okumalar kalıbın akışıyla gerçek
 BTCUSDT 15m vektöründen — boş · süren tek okuma · SERI · VOID · ikinci tur açık · üçüncü tur VOID); beklenen pilot
 `renderF4` / `renderF5` (P09-T012 :581-650) kuralının BAĞIMSIZ Python kâhini (EN, 6 durum) + ELLE yazılmış TR tablosu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — başlık `ROUND r · n/3 CLOSED` / `NO ROUND YET` · okuma tablosu # (süren veri) · READ · BOX
     (1 hane ATR) · RESULT (pilot `stCls`) · RIGHT/WRONG/— · READ · SCORED · READ RIGHT `a / b` · TREND → TREND ·
     RANGE → RANGE (toplam 0 → «—») · ATR AT LOCK · AVG `$x.xx` (veri) · rozet DAILY STREAK / VOID · NO DATA / OPEN /
     «—» + satırı (SERI'de satır yok: seri ödülden) · ALL ROUNDS · kare 5 hazır `AFTER n SCORED READS` / değilse
     `READ RESULTS` + dört «—» + boş cümle satırı (kalan = sunucunun `puanlanan`ı) · bozuk alan «—».
  K  KABLO — `SKKalipKarnesi` `case "P09"` → `SKP09Karnesi` · `varMi` P09 · `SKDersKarti.sureMetni` `okuma` dalı
     `turSuresi`/`yayma`/`sure`dan ÖNCE, `sk.train.kart.okuma` çoğulu okuma sayısıyla («— CANDLES» / «1 × 15M» yok) ·
     saf blok Foundation dışı tür taşımaz · istemcide aritmetik yok (KARAR 61: bölme/çarpma/çıkarma, `reduce`, `filter`,
     `.count`) · ham ✓/✗ glifi yok · rozet uygulama diliyle büyür (`buyukHarf(.dil)`) · orkestra onaylı iki dar dal:
     `SKKarne` rejimde brüt/ücret/net ve CAMPAIGN · NET satırı yok (ödül kalır) · `SKDersOynatici` rejimde `araKarne`
     varken karne sefer sürerken de çizilir, yeni sefer tuşu `p09.yenidenOku`; iki dosyada `.rejim` tam 2 kez ve
     öteki derslerin yolu birebir (SKTurSonucu · sefer satırı · koşul · START A NEW CAMPAIGN dondurulmuş) · d1: SKKarne
     tek `rejim` bayrağı (VIRTUAL $ rozeti yok Z9, gold çipi «Round close»da Z4) · karne sefer sürerken yalnız okuma
     varken (Z1) · SERI satırı gerçek gold + katalog anahtarıyla (Z2) · ızgara satırı tek VoiceOver öğesi (Z5).
  S  SÖZLÜK — dosyanın her `sk.train.*` anahtarı EN ve TR'de · iOS'ta doğan anahtar yok (her biri Server `train`
     kataloğunda, A4) · TR `_one` = `_other` (Blok 166: `kart.okuma`, `p09.cumleSonra`) · KARAR 57: P09 EN'de
     «call/calls» 0, TR'de «çağrı» ve rol olarak «PUANSIZ» 0.
  R  SUNUCU — `rejimTurKarnesi` / `rejimDersKarnesi` okunan alanlar · karne `tur: { yer: ders.tum.tur, ...tur }` ·
     durum kodları · kart kancası `kartOkuma {sayi: MAXO, pencereSaat}`.
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p09_karne_guard.py · Mutasyon: `sk_p09_karne_mutasyon.py`.
"""
from __future__ import annotations

import json
from decimal import ROUND_HALF_UP, Decimal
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
KARNE9 = TRAIN / "SKP09Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KART = TRAIN / "SKDersKarti.swift"
KARNE = TRAIN / "SKKarne.swift"
OYNATICI = TRAIN / "SKDersOynatici.swift"
PROBE = BURASI / "sk_p09_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p09_karne_fikstur.json", BURASI / "sk_p09_karne_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
STRINGSDICT = {d: UYG / f"Localization/{d}.lproj/Localizable.stringsdict" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")
# Z2 (d1): Server kataloğunda doğması beklenen anahtar — satır gerçek gold + anahtar birlikteyken çizilir. Server'da
# yokken iOS'ta da yok (uydurma söz yok); Server'da doğunca EN+TR aynası zorunlu (normal S kuralı).
# 2026-11-02 · Server e59fa696 aynası üçünü taşıdı → küme boş (kural yerinde).
BEKLEYEN: set[str] = set()
DURUMLAR = {"bos", "tek-sure", "seri", "void", "ikinci-acik", "ucuncu-void"}


# ── Pilot kâhini (EN): `renderF4` (:581-607) · `renderF5` (:627-650) · `stTxt`/`stCls` (:277-278) — Swift'ten BAĞIMSIZ.
def n0(x) -> str:
    return f"{int(x):,}"


def b1(x) -> str:
    """K12 Z6: 1 hane, KESİN değer üzerinde yarım sıfırdan uzağa (`SKSayi.kesin` kuralı) — `.1f` yarımı çifte yuvarlar."""
    return str(Decimal(x).quantize(Decimal("0.1"), rounding=ROUND_HALF_UP))


def kahin(k: dict) -> dict:
    t, d = k["tur"], k["ders"]
    real = t["okunan"] > 0

    def nd(x):
        return n0(x) if real and x is not None else "—"

    def fr(a, b):
        return f"{n0(a)} / {n0(b)}" if real and b else "—"

    # P09 kapanış AÇIK-2: sonucun ADI st'den, rengi yalnız doğruluktan (kare 3 kuralı).
    st = {"run": "IN WINDOW", "trend": "TREND", "range": "RANGE", "mixed": "UNDECIDED", "void": "VOID · NO DATA"}

    def rol(z):
        return "kazanc" if z["dogru"] is True else "zarar" if z["dogru"] is False else ("veri" if z["st"] == "run" else "soluk")
    oku = []
    for z in t["okumalar"]:
        isaret = ["RIGHT", "kazanc"] if z["dogru"] is True else ["WRONG", "zarar"] if z["dogru"] is False else ["—", "soluk"]
        oku.append([[f"#{z['n']}", "veri" if z["st"] == "run" else "soluk"], ["TREND" if z["rejim"] == "TREND" else "RANGE", "soluk"],
                    [b1(z["yukseklikAtr"]), "metin"], [st[z["st"]], rol(z)], isaret])
    rozet, ac = {"SERI": (["Daily Streak", "kazanc"], None),
                 "VOID": (["VOID · NO DATA", "vurgu"], "A read had a missing candle record. This round gives no streak."),
                 "ACIK": (["OPEN", "soluk"], "Closes when all 3 reads have a result.")}[t["rozet"]] if real else \
        (["—", "soluk"], "Closes when all 3 reads have a result.")
    tum = d["tum"]
    tur = {
        "baslik": f"ROUND {t['yer']} · {t['kapanan']}/{t['boyu']} CLOSED" if real else "NO ROUND YET",
        "okumalar": oku,
        "sayilar": [["READ", nd(t["okunan"]), "metin"], ["SCORED", nd(t["puanlanan"]), "metin"],
                    ["READ RIGHT", fr(t["dogru"], t["puanlanan"]), "kazanc" if t["dogru"] else "metin"],
                    ["TREND → TREND", fr(t["isabet"]["trend"]["dogru"], t["isabet"]["trend"]["toplam"]), "metin"],
                    ["RANGE → RANGE", fr(t["isabet"]["yatay"]["dogru"], t["isabet"]["yatay"]["toplam"]), "metin"],
                    ["ATR AT LOCK · AVG", f"${t['atrOrt']:,.2f}" if real and t["atrOrt"] is not None else "—", "veri"]],
        "rozet": rozet, "aciklama": ac,
        "tumTurlar": f"{n0(tum['okunan'])} read · {n0(tum['puanlanan'])} scored · {n0(tum['dogru'])} right" if tum["okunan"] else "—",
    }
    h = d["hazir"]
    p = d["puanlanan"]
    ders = {
        "baslik": (f"AFTER {n0(p)} SCORED READ" + ("" if p == 1 else "S")) if h else "READ RESULTS",
        "dogru": [f"{n0(d['dogru'])} / {n0(p)}", "kazanc" if d["dogru"] else "metin"] if h else ["—", "soluk"],
        "sayilar": [["ENDED IN THE BOX", n0(d["bitis"]["yatay"]) if h else "—", "metin"],
                    ["LEFT THE BOX", n0(d["bitis"]["trend"]) if h else "—", "metin"],
                    ["UNDECIDED", n0(d["bitis"]["kararsiz"]) if h else "—", "metin"],
                    ["ATR AT LOCK · AVG", f"${d['atrOrt']:,.2f}" if h else "—", "veri"]],
        "bos": None if h else f"The sentence comes after 3 scored reads, from your own reads. Scored so far: {n0(p)}.",
    }
    return {"tur": tur, "ders": ders}


# ── TR elle (durum `seri` · `ikinci-acik`; sayılar fikstürden elle okundu, virgül ondalık).
TR_ELLE = {
    "seri": {
        "tur": {"baslik": "TUR 1 · 3/3 KAPANDI",
                "okumalar": [[["#1", "soluk"], ["YATAY", "soluk"], ["3,9", "metin"], ["YATAY", "kazanc"], ["DOĞRU", "kazanc"]],
                             [["#2", "soluk"], ["TREND", "soluk"], ["3,6", "metin"], ["TREND", "kazanc"], ["DOĞRU", "kazanc"]],
                             [["#3", "soluk"], ["TREND", "soluk"], ["3,9", "metin"], ["YATAY", "zarar"], ["YANLIŞ", "zarar"]]],
                "sayilar": [["OKUNAN", "3", "metin"], ["PUANLANAN", "3", "metin"], ["DOĞRU OKUMA", "2 / 3", "kazanc"],
                            ["TREND → TREND", "1 / 2", "metin"], ["YATAY → YATAY", "1 / 1", "metin"], ["KİLİTTE ATR · ORT.", "$207,40", "veri"]],
                "rozet": ["DAILY STREAK", "kazanc"], "aciklama": None, "tumTurlar": "3 okundu · 3 puanlandı · 2 doğru"},
        "ders": {"baslik": "3 PUANLANMIŞ OKUMADAN SONRA", "dogru": ["2 / 3", "kazanc"],
                 "sayilar": [["KUTUDA BİTEN", "2", "metin"], ["KUTUDAN ÇIKAN", "1", "metin"], ["KARARSIZ", "0", "metin"],
                             ["KİLİTTE ATR · ORT.", "$207,40", "veri"]], "bos": None},
    },
    "ikinci-acik": {
        "tur": {"baslik": "TUR 2 · 2/3 KAPANDI",
                "okumalar": [[["#1", "soluk"], ["YATAY", "soluk"], ["4,0", "metin"], ["TREND", "zarar"], ["YANLIŞ", "zarar"]],
                             [["#2", "soluk"], ["TREND", "soluk"], ["3,5", "metin"], ["KARARSIZ", "soluk"], ["—", "soluk"]],
                             [["#3", "veri"], ["TREND", "soluk"], ["3,7", "metin"], ["PENCEREDE", "veri"], ["—", "soluk"]]],
                "sayilar": [["OKUNAN", "3", "metin"], ["PUANLANAN", "1", "metin"], ["DOĞRU OKUMA", "0 / 1", "metin"],
                            ["TREND → TREND", "—", "metin"], ["YATAY → YATAY", "0 / 1", "metin"], ["KİLİTTE ATR · ORT.", "$112,08", "veri"]],
                "rozet": ["AÇIK", "soluk"], "aciklama": "3 okumanın da sonucu gelince kapanır.", "tumTurlar": "6 okundu · 4 puanlandı · 2 doğru"},
        "ders": {"baslik": "4 PUANLANMIŞ OKUMADAN SONRA", "dogru": ["2 / 4", "kazanc"],
                 "sayilar": [["KUTUDA BİTEN", "2", "metin"], ["KUTUDAN ÇIKAN", "2", "metin"], ["KARARSIZ", "1", "metin"],
                             ["KİLİTTE ATR · ORT.", "$185,24", "veri"]], "bos": None},
    },
    "void": {
        "tur": {"baslik": "TUR 1 · 3/3 KAPANDI", "rozet": ["VOID · VERİ YOK", "vurgu"],
                "aciklama": "Bir okumanın mum kaydı eksikti. Bu tur Daily Streak vermez.", "tumTurlar": "3 okundu · 2 puanlandı · 2 doğru"},   # Onay 212 baytı (Server f11aacf5 `p09.seriYok`; ayna 4xx-satiri-3)
        "ders": {"baslik": "OKUMA SONUÇLARI", "dogru": ["—", "soluk"],
                 "bos": "Cümle 3 puanlanmış okumadan sonra, senin okumalarınla gelir. Şimdiye dek puanlanan: 2."},
    },
}
BOZUK = {"baslik": "NO ROUND YET", "okuma": [[["#1", "soluk"], ["—", "soluk"], ["—", "metin"], ["—", "soluk"], ["—", "soluk"]]],
         "sayilar": [["READ", "1", "metin"], ["SCORED", "—", "metin"], ["READ RIGHT", "—", "metin"], ["TREND → TREND", "—", "metin"],
                     ["RANGE → RANGE", "—", "metin"], ["ATR AT LOCK · AVG", "—", "veri"]],
         "rozet": ["—", "soluk"], "tumTurlar": "—", "dersBaslik": "READ RESULTS", "dogru": ["—", "soluk"],
         "dersSayilar": [["ENDED IN THE BOX", "—", "metin"], ["LEFT THE BOX", "—", "metin"], ["UNDECIDED", "—", "metin"],
                         ["ATR AT LOCK · AVG", "—", "veri"]]}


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


def blok(k: str, ad: str) -> str | None:
    m = re.search(r"// " + ad + r":BAS\n(.*?)// " + ad + r":SON", k, re.S)
    return m.group(1) if m else None


def davranis(yasa: dict[str, list[str]], k9: str) -> int:
    saf = blok(k9, "P09-SAF")
    if saf is None:
        yasa["V1"].append("P09-SAF (SKP09Karnesi) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P09-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p09b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
        (Path(d) / "saf.swift").write_text("import Foundation\n" + saf, encoding="utf-8")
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
        def kos(fikstur: Path):
            k = subprocess.run([str(cikti), str(fikstur), str(STRINGS["en"]), str(STRINGS["tr"]), str(STRINGSDICT["en"]), str(STRINGSDICT["tr"])],
                               capture_output=True, text=True, timeout=60)
            if k.returncode != 0:
                yasa["D"].append("probe çöktü: " + k.stderr[-600:])
                return None
            return json.loads(k.stdout)
        g = kos(FIKSTUR)
        # K12 Z6: fikstürde tam yarım yok — aynı fikstürün kopyasında kutu yükseklikleri kesin yarım (3.25 · 3.75 ·
        # 0.25 · 1.75) olur; kâhin (kesin değer, yarım yukarı) ile Swift aynı hücreyi basmalı.
        yarim_f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
        YARIM = (3.25, 3.75, 0.25, 1.75)
        i = 0
        for v in yarim_f["durumlar"]:
            for z in v["karne"]["tur"]["okumalar"]:
                z["yukseklikAtr"] = YARIM[i % len(YARIM)]
                i += 1
        (Path(d) / "yarim.json").write_text(json.dumps(yarim_f), encoding="utf-8")
        gy = kos(Path(d) / "yarim.json")
        if g is None or gy is None:
            return 0
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    vaka = 0

    def esit(ad: str, bek, ger) -> None:
        nonlocal vaka
        vaka += 1
        if bek != ger:
            yasa["D"].append(f"{ad}: beklenen {bek!r} · gerçek {ger!r}"[:500])

    durumlar = f["durumlar"]
    esit("fikstür durum kümesi", DURUMLAR, {x["ad"] for x in durumlar})
    rozetler = {x["karne"]["tur"]["rozet"] for x in durumlar if x["karne"]["tur"]["okunan"]}
    esit("fikstür üç rozeti de taşır", {"SERI", "VOID", "ACIK"}, rozetler)
    esit("fikstür beş okuma durumunu da taşır", {"run", "trend", "range", "mixed", "void"},
         {z["st"] for x in durumlar for z in x["karne"]["tur"]["okumalar"]})
    esit("fikstür hazır ve hazır olmayan dersi taşır", {True, False}, {x["karne"]["ders"]["hazir"] for x in durumlar})
    ad = {x["ad"]: i for i, x in enumerate(g["en"])}
    for v in durumlar:
        x = g["en"][ad[v["ad"]]]
        b = kahin(v["karne"])
        for bolum in ("tur", "ders"):
            for alan, bek in b[bolum].items():
                esit(f"{v['ad']} EN {bolum}.{alan}", bek, x[bolum][alan])
    trad = {x["ad"]: x for x in g["tr"]}
    for v, bek in TR_ELLE.items():
        for bolum in ("tur", "ders"):
            for alan, deger in bek[bolum].items():
                esit(f"{v} TR {bolum}.{alan}", deger, trad[v][bolum][alan])
    ady = {x["ad"]: x for x in gy["en"]}
    for v in yarim_f["durumlar"]:
        esit(f"{v['ad']} EN tam yarım kutu yüksekliği (Z6)", [r[2] for r in kahin(v["karne"])["tur"].get("okumalar", [])],
             [r[2] for r in ady[v["ad"]]["tur"].get("okumalar", [])])
    esit("tam yarım fikstürü 3.3 · 3.8 · 0.3 · 1.8 hücrelerini taşır", {"3.3", "3.8", "0.3", "1.8"},
         {r[2][0] for v in yarim_f["durumlar"] for r in kahin(v["karne"])["tur"].get("okumalar", [])})
    for alan, bek in BOZUK.items():
        esit(f"bozuk alan {alan}", bek, g["bozuk"][alan])
    # Z2: SERI satırı yalnız gerçek gold + katalog anahtarı birlikteyken; bugün Train ödül satırları null.
    esit("SERI satırı (gold + katalog / gold yok / anahtar yok / VOID)",
         {"goldVeKatalog": "Gold · counts", "goldYok": "nil", "katalogYok": "nil",
          "voidGoldla": "A read had a missing candle record. This round gives no streak."}, g["seri"])
    # I-P09c: süresi dolan tur (EXPIRE §2.5) — anahtar yokken «—» + satır yok; varken söz + «n okuma» satırı;
    # tanınmayan rozet (okuma varken) «—» + satır yok («3 okumanın sonucu gelince kapanır» yalanı basılmaz).
    # Katalog (ayna, Onay 212): EN «EXPIRED» · TR «SÜRESİ DOLDU»; satır sunucunun `sureSatiri`ndan (p1 okunan, p2 gün),
    # `sureSatiri` yoksa satır yok. Beklenen metinler elle (EN + TR).
    esit("SURESI_DOLDU rozeti ve satırı (anahtar yok / katalog EN·TR / tanınmayan rozet)",
         {"anahtarYok": [["—", "soluk"], "nil"],
          "katalog": {"en": [["EXPIRED", "soluk"], "Round closed with 2/3 reads: no new read for 14 days. No streak.", "nil"],
                      "tr": [["SÜRESİ DOLDU", "soluk"], "Tur 2/3 okumayla kapandı: 14 gündür yeni okuma yok. Daily Streak vermez.", "nil"]},
          "tanınmayan": [["—", "soluk"], "nil"]}, g["suresi"])
    # Z1: sefer sürerken karne yalnız okuma varken (pilot kilit ekranının altında boş karne yok).
    esit("okumaVar (boş → yok, okunan > 0 → var, karne yok → yok)",
         {"bos": False, "tek-sure": True, "seri": True, "void": True, "ikinci-acik": True, "ucuncu-void": True, "nil": False},
         {**{x["ad"]: x["okumaVar"] for x in g["en"]}, "nil": g["okumaVarNil"]})
    return vaka


def iki_dal(yasa: dict[str, list[str]], karne: str, oyn: str) -> None:
    ka, oy = yorumsuz(karne), yorumsuz(oyn)
    # P09 kapanış AÇIK-1: parasız kalıpta (rejim) defter kartı yok — `paraliMi` kapsamlı, rejim false.
    mk = yorumsuz(oku(TRAIN / "SKTrainModelleri.swift", yasa))
    # I-P16b: P16 `itki` parasız ama defterli (plan P16 §3) — yalnız `.itki` kuyruğu kabul, rejim hâlâ dışarıda.
    if not re.search(r"if ders\.kart\.kalip\.paraliMi(?: \|\| ders\.kart\.kalip == \.itki(?: \|\| ders\.kart\.kalip == \.kabulRet)?)? \{\s*SKDefter\(turlar: sefer\.turlar,", oy) \
            or "case .rejim, .bilinmeyen: return false" not in mk:
        yasa["K"].append("AÇIK-1: P09 rejimde defter kartı çiziliyor (plan §2 «SKDefter çizilmez», uydurma $0.00)")
    # AÇIK-2: karne sonuç rengi = kare 3 eşlemesi (doğru → kazanç · yanlış → zarar · süren veri · öteki soluk).
    k9 = yorumsuz(oku(KARNE9, yasa))
    p9 = yorumsuz(oku(TRAIN / "SKP09Parcalari.swift", yasa))
    kare3 = re.search(r"case true\?: return \.rdlKazanc\s*case false\?: return \.rdlZarar\s*case nil: return SKP09Saf\.suruyor\(okuma\) \? \.rdlVeri : \.rdlSoluk", p9)
    karne_kural = re.search(r'case \.mantik\(true\)\?: return \.kazanc\s*case \.mantik\(false\)\?: return \.zarar\s*default: return st == "run" \? \.veri : \.soluk', k9)
    if not kare3 or not karne_kural or "return Hucre(metin: metin, rol: sonucRolu(st, dogru))" not in k9:
        yasa["K"].append("AÇIK-2: karne sonuç rengi kare 3 ile aynı eşleme değil (renk = doğruluk)")
    # SKKarne: tek bayrak, dört kullanım yeri; öteki derslerin satırları bayrağın `!rejim` dalında birebir.
    # I-P10b: P10 `ikili` de parasız — aynı bayrak (`sk_p10_karne_guard` K); `.rejim` yine tek yerde.
    if ka.count(".rejim") != 1 or not any(b in ka for b in ("private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki || ders?.kart.kalip == .akis }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki || ders?.kart.kalip == .akis || ders?.kart.kalip == .kabulRet }")):  # I-P16b: P16 itki de parasız
        yasa["K"].append(f"SKKarne: `rejim` bayrağı tek yerde değil (`.rejim` {ka.count('.rejim')} kez)")
    if ka.count("!rejim") != 3 or ka.count("rejim ? nil :") != 1:
        yasa["K"].append(f"SKKarne: bayrak kullanımı `!rejim` {ka.count('!rejim')} (3) · `rejim ? nil :` {ka.count('rejim ? nil :')} (1) değil")
    if 'rozet: rejim ? nil : SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)) {' not in ka:
        yasa["K"].append("SKKarne: rejimde VIRTUAL $ rozeti çiziliyor (d1 Z9) ya da öteki derslerin rozeti değişti")
    if not re.search(r"if !rejim \{\s*SKTurSonucu\(tur: tur, net: net, ucretOrani: ders\?\.sabitler\[\"FEE\"\]\?\.deger\.sayi\)\s*Rectangle\(\)\.fill\(Color\.rdlCizgi\)\.frame\(height: 1\)\s*\}", ka):
        yasa["K"].append("SKKarne: rejimde brüt/ücret/net gizlenmiyor ya da öteki derslerin SKTurSonucu yolu değişti")
    if not re.search(r"odulGold: sefer\.odul\?\.gold,\s*seferAcik: sefer\.durum == \.acik,\s*ucretOrani: ders\?\.sabitler\[\"FEE\"\]\?\.deger\.sayi, sablonlar: ders\?\.sonucCumleleri \?\? \[:\](?:,\s*hedefTur: sefer\.hedefTur, bitenTur: sefer\.bitenTur, p11Acik: p11Acik(?:,\s*p15VoidSebepleri: p15VoidSebepleri(?:,\s*seferId: sefer\.id, p16TurYeri: p16TurYeri,\s*p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri)?)?)?\)\s*(?:\.p17Baglami\([^)]*\)\s*)?.*?if !rejim \{\s*Rectangle\(\)\.fill\(Color\.rdlCizgi\)\.frame\(height: 1\)\s*\}", ka):
        yasa["K"].append("SKKarne: kalıp karnesine gold geçmiyor ya da öteki derslerin karne çizgisi değişti")
    sb = ka[ka.find("private var seferBolumu"):ka.find("private var seferEtiketi")]
    if not re.search(r"if !rejim \{\s*SKKarneSatiri\(etiket: seferEtiketi, deger: seferDegeri\.0, renk: seferDegeri\.1, buyuk: true\)\s*"
                     r"if let puan = gecerliKarne\?\[\"puan\"\]\?\.sayi, puan\.isFinite \{.*?if let gold = sefer\.odul\?\.gold \{\s*HStack \{\s*"
                     r"Spacer\(minLength: 0\)\s*SKParaCipi\(deger: \"\+\\\(gold\)\", birim: \.gold\)\s*\}\s*\}\s*\}", sb, re.S):
        yasa["K"].append("SKKarne: sefer bölümü (CAMPAIGN · NET · puan · gold) öteki derslerde birebir değil ya da rejimde çiziliyor")
    # I-P10b: koşula P10 ikili dalı eklendi (`sk_p10_karne_guard` K); P09 ve öteki derslerin koşulu birebir.
    if not re.search(r"if sefer\.durum != \.acik \|\| durum\.sonKapananTur != nil \|\| \(ders\.kart\.kalip == \.rejim && SKP09KarneSunum\.okumaVar\(sefer\.araKarne\)\)\s*"
                     r"\|\| \(ders\.kart\.kalip == \.ikili && SKP10KarneSunum\.tahminVar\(sefer\.araKarne\)\) \{\s*SKKarne\(sefer: sefer, tur: durum\.sonKapananTur, ders: ders\)", oy):
        yasa["K"].append("SKDersOynatici: rejimde sefer sürerken karne okuma varken çizilmiyor (d1 Z1) ya da öteki derslerin koşulu değişti")
    # I-P09c d2: tanınmayan kalıp önce «güncelle» sözünü alır; rejim/öteki dersler dalı birebir.
    if not re.search(r'SKPiyasaBirincilTus\(metin: !ders\.kart\.kalip\.oynanirMi \? SKTrainDurumSozu\.guncelle\s*: ders\.kart\.kalip == \.rejim\s*\? AppLocale\.t\("sk\.train\.p09\.yenidenOku", value: "READ THE MARKET AGAIN"\)\s*'
                     r': ders\.kart\.kalip == \.ikili\s*\? AppLocale\.t\("sk\.train\.p10\.sonrakiTur", value: "NEXT ROUND"\)\s*(?:: ders\.kart\.kalip == \.kabulRet\s*\? AppLocale\.t\("sk\.train\.p17\.sonraki", value: "READ THE NEXT LEVEL"\)\s*)?'
                     r': AppLocale\.t\("sk\.train\.eylem\.yeniSefer", value: "START A NEW CAMPAIGN"\),', oy):
        yasa["K"].append("SKDersOynatici: yeni sefer tuşu rejimde `p09.yenidenOku` değil ya da öteki derslerde START A NEW CAMPAIGN değil")
    if oy.count(".rejim") != 2:
        yasa["K"].append(f"SKDersOynatici: `.rejim` {oy.count('.rejim')} kez (onaylı iki dal = 2)")


def kablo(yasa: dict[str, list[str]], k9: str, kk: str, kart: str) -> None:
    kkk, k9k, kak = yorumsuz(kk), yorumsuz(k9), yorumsuz(kart)
    if not re.search(r'case "P09":\s*SKP09Karnesi\(karne: karne, gold: odulGold\)', kkk):
        yasa["K"].append('SKKalipKarnesi `case "P09"` → SKP09Karnesi(karne:gold:) yok')
    gor = k9k[k9k.find("struct SKP09Karnesi"):]
    if 'if t.rozet.rol == .kazanc, let gold {\n                        SKParaCipi(deger: "+\\(gold)", birim: .gold)' not in gor:
        yasa["K"].append("gold çipi «Round close» bölümünde değil (d1 Z4, pilot :601-602 sırası)")
    if ".accessibilityElement(children: .combine)" not in gor or ".accessibilityHidden(h.metin.isEmpty)" not in gor:
        yasa["K"].append("okuma ızgarası satırı tek VoiceOver öğesi değil ya da boş başlık hücresi okunuyor (d1 Z5)")
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P09"[^\]]*\]\.contains\(dersId\) \}', kkk):
        yasa["K"].append("SKKalipKarnesi.varMi P09 taşımıyor (karne bölümü çizilmez)")
    sm = re.search(r"static func sureMetni\(_ kart: SKTrainDersKartiDTO\) -> String\? \{(.*?)\n    \}\n", kak, re.S)
    sg = sm.group(1) if sm else ""
    ok = sg.find("if let o = kart.okuma {")
    sonra = [sg.find(x) for x in ("if let t = kart.turSuresi", "if let y = kart.yayma", "guard let sure = kart.sure")]
    if ok < 0 or any(s < 0 or s < ok for s in sonra) or sg.find("if let b = kart.bitis") > ok:
        yasa["K"].append("SKDersKarti.sureMetni `okuma` dalı yok ya da `turSuresi`/`yayma`/`sure`dan sonra («— CANDLES» / «1 × 15M» riski)")
    okb = sg[ok:sg.find("}", ok)] if ok >= 0 else ""
    if not re.search(r'AppLocale\.plural\("sk\.train\.kart\.okuma", SKSayi\.sayi\(Double\(o\.sayi\), hane: 0, dil: AppLocale\.paraDili\),\s*'
                     r'SKSayi\.sayi\(Double\(o\.pencereSaat\), hane: 0, dil: AppLocale\.paraDili\), o\.sayi\)', okb):
        yasa["K"].append("kart satırı `sk.train.kart.okuma` çoğulu (p1 okuma · p2 pencere saati · n okuma sayısı) değil")
    if re.search(r"CANDLES|×", dizesiz(okb)) or "kart.sure" in okb:
        yasa["K"].append("kart `okuma` dalı mum/tur sözü basıyor")
    saf = dizesiz(yorumsuz(blok(k9, "P09-SAF") or ""))
    if re.search(r"[\w)\]]\s*[/*]\s*[\w(]|[\w)\]]\s+-\s+[\w(]|\.reduce\(|\.filter\(|\.count\b|\+=", saf):
        yasa["K"].append("saf blokta aritmetik/sayma var (KARAR 61: sayılar karneden, istemci yalnız biçimler)")
    if re.search(r"[✓✗✔✕]", k9k):
        yasa["K"].append("ham ✓/✗ glifi (RDL: sonuç sözcükle, `sk.train.p09.dogru/yanlis`)")
    if "cogul: { AppLocale.plural($0, $1, $2) })" not in k9k:
        yasa["K"].append("uygulama sözlüğünün çoğulu `AppLocale.plural`a bağlı değil (ayna_178 C2 istisnasının şartı)")
    if "SKRozet(metin: t.rozet.metin.buyukHarf(.dil)" not in k9k:
        yasa["K"].append("tur rozeti uygulama diliyle büyümüyor (EN «Daily Streak» rozet rolünde küçük harf)")


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M))


def cogul(p: Path) -> dict[str, dict[str, str]]:
    import plistlib
    with open(p, "rb") as f:
        d = plistlib.load(f)
    return {k: v.get("n", {}) for k, v in d.items() if isinstance(v, dict)}


def katalog(kok: Path, dil: str) -> dict[str, str]:
    d = json.loads((kok / f"src/content/sk/i18n/{dil}/train.json").read_text(encoding="utf-8"))
    out: dict[str, str] = {}

    def yuru(o, on):
        for a, b in o.items():
            if isinstance(b, dict):
                yuru(b, on + a + ".")
            else:
                out[on + a] = b
    yuru(d, "")
    return out


def sozluk(yasa: dict[str, list[str]], k9: str, kart: str) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    enc, trc = cogul(STRINGSDICT["en"]), cogul(STRINGSDICT["tr"])
    anahtarlar = set(re.findall(r'"(sk\.train\.[A-Za-z0-9.]+)"', k9)) | {"sk.train.kart.okuma"}
    kok = ortak_kok()
    ke, kt = (katalog(kok, "en"), katalog(kok, "tr")) if kok else ({}, {})
    bekleyen = {a for a in BEKLEYEN if a[len("sk.train."):] not in ke and a[len("sk.train."):] not in kt}
    for a in sorted(bekleyen):
        if a in en or a in tr:
            yasa["S"].append(f"{a} Server kataloğunda yokken iOS'ta var (iOS'ta doğan söz, A4)")
    for a in sorted(anahtarlar - bekleyen):
        if (a not in en or a not in tr) and (a not in enc or a not in trc):
            yasa["S"].append(f"{a} EN/TR'de yok")
    for a in ("sk.train.kart.okuma", "sk.train.p09.cumleSonra"):
        e, t = enc.get(a, {}), trc.get(a, {})
        if not e or not t or e.get("one") == e.get("other") or t.get("one") != t.get("other"):
            yasa["S"].append(f"{a} stringsdict: EN one = other ya da TR one ≠ other (Blok 166)")
    if "READS" not in enc.get("sk.train.kart.okuma", {}).get("other", "") or "OKUMA" not in trc.get("sk.train.kart.okuma", {}).get("other", ""):
        yasa["S"].append("kart.okuma EN «READS» / TR «OKUMA» değil (KARAR 57)")
    for a, v in en.items():
        if a.startswith("sk.train.p09.") and re.search(r"\bcalls?\b|\bcalled\b", v, re.I):
            yasa["S"].append(f"{a} EN «call» (KARAR 57: READ)")
    for a, v in tr.items():
        if a.startswith("sk.train.p09.") and re.search(r"çağrı|PUANSIZ", v, re.I):
            yasa["S"].append(f"{a} TR «çağrı/PUANSIZ» (KARAR 57: OKUMA · KARARSIZ)")
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return len(anahtarlar)
    for a in sorted(anahtarlar - bekleyen):
        s = a[len("sk.train."):]
        if not any(x in ke and x in kt for x in (s, s + "_one")):
            yasa["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan anahtar, A4)")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]]) -> None:
    kok = ortak_kok()
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    rj = oku(kok / "src/features/sk-train/kalip/rejim.ts", yasa)
    kay = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    if not (rj and kay):
        return
    tk = re.search(r"export interface RejimTurKarnesi \{.*?\n\}", rj, re.S)
    tks = tk.group(0) if tk else ""
    for a in ("kapanan: number", "boyu: number", "n: number; rejim: RejimKarari; st: RejimDurumu; ust: number; alt: number; yukseklikAtr: number; dogru: boolean | null",
              "okunan: number", "puanlanan: number", "dogru: number",
              "isabet: { trend: { dogru: number; toplam: number }; yatay: { dogru: number; toplam: number } }", "atrOrt: number | null",
              "rozet: 'SERI' | 'VOID' | 'ACIK'"):
        if a not in tks:
            yasa["R"].append(f"RejimTurKarnesi `{a}` yok")
    dk = re.search(r"export interface RejimDersKarnesi \{.*?\n\}", rj, re.S)
    dks = dk.group(0) if dk else ""
    for a in ("hazir: boolean", "okunan: number", "puanlanan: number", "dogru: number", "bitis: { yatay: number; trend: number; kararsiz: number }",
              "atrOrt: number | null", "tum: { tur: number; okunan: number; puanlanan: number; dogru: number }"):
        if a not in dks:
            yasa["R"].append(f"RejimDersKarnesi `{a}` yok")
    if "bitis: { yatay: t.filter((z) => z.st === 'range').length, trend: t.filter((z) => z.st === 'trend').length, kararsiz: zs.filter((z) => z.st === 'mixed').length }" not in rj:
        yasa["R"].append("ders `bitis` KUTUDA BİTEN = range · KUTUDAN ÇIKAN = trend · KARARSIZ = mixed değil")
    sema = oku(kok / "src/features/sk-train/train.schema.ts", yasa)
    if "export const REJIM_DURUMLARI = ['run', 'range', 'trend', 'mixed', 'void'] as const;" not in sema:
        yasa["R"].append("REJIM_DURUMLARI (train.schema.ts) run · range · trend · mixed · void değil")
    # İki Server biçimi kabul (iOS S-P09-4'ten önce iner): eski `tur: { yer, ...tur }` ya da S-P09-4'ün süre dallı biçimi.
    eski = "tur: { yer: ders.tum.tur, ...tur },"
    yeni = ("? { yer: ders.tum.tur, ...tur, rozet: 'SURESI_DOLDU', sureSatiri: { anahtar: 'train:p09.sure.kapandi', degerler: { p1: sayi(tur.okunan), p2: sayi(GUN_SAY(sure.IDLE_CLOSE_MS)) } } }"
            "\n        : { yer: ders.tum.tur, ...tur },")
    if (eski not in kay and yeni not in kay) or "ders: { ...ders, cumle: ders.cumle ? rejimCumleleri(ders.cumle) : null }," not in kay:
        yasa["R"].append("rejim karnesi `tur {yer, …}` (ya da S-P09-4 `rozet SURESI_DOLDU + sureSatiri {p1 okunan, p2 gün}`) · `ders {…, cumle}` biçiminde değil")
    if "kartOkuma: (s) => ({ sayi: tamsayi(s, 'MAXO'), pencereSaat:" not in kay:
        yasa["R"].append("kart kancası `kartOkuma {sayi: MAXO, pencereSaat}` değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    k9, kk, kart, karne, oyn = (oku(p, yasa) for p in (KARNE9, KALIP_KARNE, KART, KARNE, OYNATICI))
    vaka = davranis(yasa, k9) if k9 else 0
    kablo(yasa, k9, kk, kart)
    iki_dal(yasa, karne, oyn)
    n = sozluk(yasa, k9, kart)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_p09_karne ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [f"{y}: {m}" for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p09_karne:\n  " + "\n  ".join(kirmizi[:40]) + (f"\n  … +{len(kirmizi) - 40}" if len(kirmizi) > 40 else ""))
        return 1
    print(f"✅ sk_p09_karne: D swiftc {vaka} vaka (pilot kâhini EN 6 durum · TR elle 3 · bozuk alan) · K kablo + kart satırı + iki onaylı dal · S {n} anahtar · R Server S-P09")
    return 0


if __name__ == "__main__":
    sys.exit(main())
