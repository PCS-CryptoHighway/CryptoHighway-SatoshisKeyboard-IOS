#!/usr/bin/env python3
"""P10 KARNE NÖBETİ — iOS I-P10b (P10-PLAN §3 · kare 4 tablo + defter + kare 5 tur karnesi + NEXT ROUND)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P10 karnesinin her satırı saf sunum katmanında (`SKP10Karnesi.swift` › `SKP10KarneSunum`, P10-SAF:BAS…SON) kurulur.
 Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter sınavının çekirdek kümesiyle swiftc'de probe ile derlenir; girdi Server
 S-P10-2 kalıbının KENDİ karnesidir (`sk_p10_karne_fikstur.json`: `ikiliEki.karne`, tahminler kalıbın akışıyla gerçek
 Binance 1d vektöründen — boş · süren (bekleyen tahminli) · VOID · kazanılan · berabere · TERS tahminli · süresi dolan ·
 isabetsiz biten · 8 tahminli uzun defter);
 beklenen pilot `renderK4` / `renderK5` (P10-Y014 :599-640) kuralının BAĞIMSIZ Python kâhini (EN, 9 durum; sözler Server
 kataloğundan) + ELLE yazılmış TR tablosu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — tablo PAIR · 15 · 30 · 90 · 120 · AVG (pilot `rS`, ORT veri; en yeni 6 satır üstte; boşsa satır) ·
     defter saat · çift · `tahmin → ölçüm` · HIT kazanç / MISS zarar / VOID soluk / bekleyen «—» (en yeni 6) + VOID
     dipnotu · rozet `ölçülen/boyu` · HIT RATE (pilot `pc0`) · AVERAGE GAP · VOID · kare 5 SCORED · YOUR HITS (isabet 0
     iken kazanç rengi yok) · LAZY HITS · AVERAGE GAP · 15 DAYS VS AVERAGE · ROUND WON YES kazanç / NO zarar (yalnız tur
     bitince; eşitlik NO) · bitmeden boş hâl (n = sunucunun `boyu`) · SÜRESİ DOLDU rozeti + sebep satırı · bozuk alan «—».
  K  KABLO — `SKKalipKarnesi` `case "P10"` → `SKP10Karnesi(karne:gold:)` · `varMi` P10 · `SKKarne` parasız bayrağı
     `ikili`yi taşır (brüt/ücret/net · CAMPAIGN · NET · VIRTUAL $ yok) · `SKDersOynatici` sefer sürerken karne yalnız
     tahmin varken (`tahminVar`) · biten seferde tuş `p10.sonrakiTur` (KARAR 147) · `.ikili` oynatıcıda tam 3 (+K14 rozet), SKKarne'de
     tam 1 · saf blok Foundation dışı tür taşımaz · istemcide aritmetik yok (KARAR 61; tek istisna oranın % birimine
     çevrilmesi `o * 100` ve kilit anının `ms / 1_000`) · ödül KARAR 148: gold çipi `kazandi`ye bağlı değil · `SKDefter` yok (`paraliMi` false) ·
     rozetler uygulama diliyle büyür · ızgara/defter satırı tek VoiceOver öğesi · tablo ortak `SKDefterIzgarasi` (#445 / #446 AX1: pilot NOT-6 sabit 44 pt sütun kalktı, sayılar doğal eninde) ·
     `SKDersKarti.sureMetni` `tahmin` dalı mum/tur dallarından ÖNCE, `sk.train.kart.tahmin` çoğulu («— CANDLES» yok).
     Z1: «Your guesses» karnede yalnız biten seferde (sürerken oyun yüzeyinin). Sözlükte kart.tahmin EN one/other ayrı, TR one = other (Blok 166), ikisi de Server kataloğuyla birebir.
  S  SÖZLÜK — dosyanın her `sk.train.*` anahtarı EN ve TR'de ve Server `train` kataloğunda (iOS'ta doğan yok, A4).
  R  SUNUCU — `IkiliTurKarnesi` / `IkiliTabloSatiri` alanları · `ikiliEki.karne` `tur {…, tahminler}` · `ders {tablo,
     tahminSayisi, isabetOrani, ortFark, void, cumle}` · `kazandi: isabet > tembel` · süre dalı `train:p10.sure.kapandi`.
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p10_karne_guard.py · Mutasyon: `sk_p10_karne_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from decimal import ROUND_HALF_UP, Decimal
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
import sk_defter_sunum_534_guard as DEFTER  # noqa: E402  (aynı `SK_TRAIN_KOK`; çekirdek kümesi + kesim)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
KARNE10 = TRAIN / "SKP10Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
OYNATICI = TRAIN / "SKDersOynatici.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
KART = TRAIN / "SKDersKarti.swift"
STRINGSDICT = {d: UYG / f"Localization/{d}.lproj/Localizable.stringsdict" for d in ("en", "tr")}
PROBE = BURASI / "sk_p10_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p10_karne_fikstur.json", BURASI / "sk_p10_karne_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")
DURUMLAR = {"bos", "ara", "void", "kazanan", "berabere", "ters", "sure", "sifir", "uzun"}
SUTUNLAR = ("r15", "r30", "r90", "r120", "ort")

# ── TR elle (sayılar fikstürden elle okundu, virgül ondalık; sözler Onay 220 TR baytları).
TR_ELLE = {
    # K23 (Server 19d401cd · Onay 222): boş defterin alt satırı başlığı («HENÜZ TAHMİN YOK») tekrarlamaz.
    "bos": {
        "kare4.defterBos": "Henüz bir tahmin kilitlemedin.",
    },
    "kazanan": {
        "kare4.turRozeti": "5/5",
        "kare4.tablo[0]": ["BTC · SOL", [["+0,92", "metin"], ["+0,92", "metin"], ["+0,95", "metin"], ["+0,97", "metin"], ["+0,94", "veri"]]],
        "kare4.isabetOrani": ["5/5 · %100", "metin"],
        "kare4.ortFark": ["0,21", "metin"],
        "kare5.ortFark": ["0,21", "metin"],
        "kare5.kisaUzaklik": ["0,20", "metin"],
        "kare5.kazandi": ["EVET · tembel seçimi geçtin", "kazanc"],
    },
    "berabere": {
        "kare4.isabetOrani": ["8/10 · %80", "metin"],
        "kare5.isabet": ["3", "kazanc"],
        "kare5.tembel": ["3", "vurgu"],
        "kare5.kazandi": ["HAYIR · tembel seçimin üstünde değil", "zarar"],
    },
    "ters": {
        "kare4.isabetOrani": ["11/15 · %73", "metin"],
        "kare4.defter[4]": ["09:07", "BTC · JUP", ["-0,70 → +0,87", "metin"], ["ISKA", "zarar"], False],
    },
    "ara": {
        "kare4.defter[0]": ["11:21", "SOL · JUP", ["+0,50 → —", "metin"], ["—", "soluk"], False],
        "kare5.satir": "Henüz biten tur yok. Ödül 5 ölçülen tahminden sonra gelir.",
    },
    "void": {
        "kare4.defter[0]": ["12:28", "BTC · JUP", ["—", "soluk"], ["VOID · VERİ YOK", "soluk"], True],
        "kare4.voidNotu": "VOID: bir coin için günlük mum serisi gelmedi, ölçüm yapılmadı. Puan yok.",
    },
    "sure": {
        "kare5.rozet": ["SÜRESİ DOLDU", "soluk"],
        "kare5.satir": "Tur 2/5 ölçülen tahminle kapandı: 14 gündür yeni tahmin yok. Daily Streak vermez.",
    },
}


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def dizesiz(t: str) -> str:
    return re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', t)


def blok(k: str, ad: str) -> str | None:
    m = re.search(r"// " + ad + r":BAS\n(.*?)// " + ad + r":SON", k, re.S)
    return m.group(1) if m else None


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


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


# ── Kâhin (pilot P10-Y014 `rS` · `dec` · `pc0` · `hhmm` · `renderK4` · `renderK5`; KESİN değer, yarım sıfırdan uzağa).
def q(x: float, hane: int) -> Decimal:
    return abs(Decimal(x)).quantize(Decimal(1).scaleb(-hane), rounding=ROUND_HALF_UP)


def rS(x) -> str:
    if not isinstance(x, (int, float)) or isinstance(x, bool):
        return "—"
    a = q(x, 2)
    return ("" if a == 0 else "+" if x > 0 else "-") + f"{a:.2f}"


def dec(x) -> str:
    if not isinstance(x, (int, float)) or isinstance(x, bool):
        return "—"
    a = q(x, 2)
    return ("-" if x < 0 and a != 0 else "") + f"{a:.2f}"


def sayi_mi(x) -> bool:
    return isinstance(x, (int, float)) and not isinstance(x, bool)


def kahin(k: dict, en: dict[str, str]) -> dict:
    t, d = k.get("tur", {}), k.get("ders", {})
    satir = [[f"{z['a']} · {z['b']}", [[rS(z.get(s)), "veri" if s == "ort" else "metin"] if sayi_mi(z.get(s)) else ["—", "soluk"] for s in SUTUNLAR]] for z in d.get("tablo", [])]
    tablo = list(reversed(satir[-6:]))
    xs = sorted(t.get("tahminler", []), key=lambda x: (-x["kilitMs"], -x["n"]))[:6]
    defter = []
    for x in xs:
        saat = datetime.fromtimestamp(x["kilitMs"] / 1000, timezone.utc).strftime("%H:%M")
        cift = f"{x['a']} · {x['b']}"
        if x["st"] == "void":
            defter.append([saat, cift, ["—", "soluk"], [en["p10.void"], "soluk"], True])
            continue
        olcum = x.get("olcum") or {}
        isb = x.get("isabet")
        sonuc = [en["p10.isabet"], "kazanc"] if isb is True else [en["p10.iska"], "zarar"] if isb is False else ["—", "soluk"]
        defter.append([saat, cift, [rS(x.get("tahmin")) + " → " + rS(olcum.get("ort")), "metin"], sonuc, False])
    oran = d.get("isabetOrani")
    of = d.get("ortFark")
    yuzde = None if oran is None else f"{Decimal(oran * 100).quantize(Decimal(1), rounding=ROUND_HALF_UP)}%"
    # K10: HIT RATE = sunucunun `isabet/tahminSayisi` sayıları · yüzde (biri yoksa yalnız yüzde).
    if yuzde is not None and sayi_mi(d.get("isabet")) and sayi_mi(d.get("tahminSayisi")):
        yuzde = f"{d['isabet']}/{d['tahminSayisi']} · {yuzde}"
    kare4 = {
        "tablo": tablo, "tabloBos": None if tablo else en["p10.tablo.bos"],
        "turRozeti": f"{t['olculen']}/{t['boyu']}",
        "defter": defter, "defterBos": None if defter else en["p10.defter.bos"],
        "voidNotu": en["p10.voidAciklama"] if any(r[4] for r in defter) else None,
        "isabetOrani": ["—", "soluk"] if yuzde is None else [yuzde, "metin"],
        "ortFark": ["—", "soluk"] if of is None else [dec(of), "metin"],
        "void": [str(d["void"]), "soluk"],
    }
    bitti = t["boyu"] > 0 and t["olculen"] >= t["boyu"]
    sure = t.get("rozet") == "SURESI_DOLDU"
    bos = ["—", "soluk"]
    if sure:
        sa = t["sureSatiri"]["degerler"]
        satir5 = en["p10.sure.kapandi"].replace("{{p1}}", str(sa["p1"]["deger"])).replace("{{p2}}", str(sa["p2"]["deger"]))
    elif bitti:
        satir5 = None
    else:
        satir5 = en["p10.karne.bos_one" if t["boyu"] == 1 else "p10.karne.bos_other"].replace("{{p1}}", str(t["boyu"]))
    kare5 = {
        "bitti": bitti,
        "puanlanan": [str(t["olculen"]), "metin"] if bitti else bos,
        "isabet": [str(t["isabet"]), "kazanc" if t["isabet"] > 0 else "metin"] if bitti else bos,
        "tembel": [str(t["tembel"]), "vurgu"] if bitti else bos,
        "ortFark": [dec(t["ortFark"]), "metin"] if bitti and sayi_mi(t.get("ortFark")) else bos,
        "kisaUzaklik": [dec(t["kisaUzaklik"]), "metin"] if bitti and sayi_mi(t.get("kisaUzaklik")) else bos,
        "kazandi": ([en["p10.karne.evet"], "kazanc"] if t["kazandi"] else [en["p10.karne.hayir"], "zarar"]) if bitti else None,
        "rozet": [en["durum.suresiDoldu"], "soluk"] if sure else None,
        "satir": satir5,
    }
    return {"kare4": kare4, "kare5": kare5, "tahminVar": bool(t.get("tahminler"))}


def yol(o, y: str):
    for p in re.findall(r"[^.\[\]]+|\[\d+\]", y):
        o = o[int(p[1:-1])] if p.startswith("[") else o[p]
    return o


def davranis(yasa: dict[str, list[str]], k10: str, en_kat: dict[str, str]) -> int:
    saf = blok(k10, "P10-SAF")
    if saf is None:
        yasa["V1"].append("P10-SAF (SKP10Karnesi) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P10-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p10b-") as d:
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
        k = subprocess.run([str(cikti), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"]), str(STRINGSDICT["en"]), str(STRINGSDICT["tr"])],
                           capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-600:])
            return 0
        g = json.loads(k.stdout)
    vaka = 0

    def esit(ad: str, beklenen, gercek) -> None:
        nonlocal vaka
        vaka += 1
        if beklenen != gercek:
            yasa["D"].append(f"{ad}: beklenen {json.dumps(beklenen, ensure_ascii=False)[:240]} · gerçek {json.dumps(gercek, ensure_ascii=False)[:240]}")

    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    durumlar = f["durumlar"]
    esit("fikstür durum kümesi", DURUMLAR, {x["ad"] for x in durumlar})
    turlar = [x["karne"]["tur"] for x in durumlar]
    esit("fikstür kazanılan ve kazanılmayan biten turu taşır", {True, False},
         {t["kazandi"] for t in turlar if t["olculen"] >= t["boyu"]})
    esit("fikstür eşitliği taşır (isabet = tembel, biten tur)", True, any(t["isabet"] == t["tembel"] and t["olculen"] >= t["boyu"] for t in turlar))
    sts = {x["st"] for t in turlar for x in t["tahminler"]}
    esit("fikstür üç tahmin durumunu taşır", {"bekliyor", "olculdu", "void"}, sts)
    esit("fikstür TERS tahmin bölgesini taşır", True, any(x.get("tahminBolge") == "TERS" for t in turlar for x in t["tahminler"]))
    esit("fikstür isabetsiz biten turu taşır (YOUR HITS 0 kazanç rengi almaz)", True, any(t["isabet"] == 0 and t["olculen"] >= t["boyu"] for t in turlar))
    esit("fikstür 6'dan uzun defteri taşır (en yeni 6)", True, any(len(t["tahminler"]) > 6 for t in turlar))
    esit("fikstür 6'dan uzun tabloyu taşır (en yeni 6)", True, any(len(x["karne"]["ders"]["tablo"]) > 6 for x in durumlar))
    for x in durumlar:
        ad = x["ad"]
        b = kahin(x["karne"], en_kat)
        gx = next((y for y in g["en"] if y["ad"] == ad), None)
        if gx is None:
            yasa["D"].append(f"{ad}: probe cevabı yok")
            continue
        for bol in ("kare4", "kare5"):
            for alan, v in b[bol].items():
                esit(f"EN {ad} {bol}.{alan}", v, gx[bol][alan])
        esit(f"EN {ad} tahminVar", b["tahminVar"], gx["tahminVar"])
    for ad, alanlar in TR_ELLE.items():
        gx = next((y for y in g["tr"] if y["ad"] == ad), None)
        for y, v in alanlar.items():
            try:
                esit(f"TR {ad} {y}", v, yol(gx, y))
            except (KeyError, IndexError, TypeError):
                yasa["D"].append(f"TR {ad} {y}: probe cevabında yok")
    bz = g["bozuk"]
    esit("bozuk: tablonun bozuk satırı düşer, sayı olmayan r «—»", [["BTC · ETH", [["—", "soluk"], ["—", "soluk"], ["—", "soluk"], ["—", "soluk"], ["—", "soluk"]]]], bz["kare4"]["tablo"])
    esit("bozuk: tahmin sayısı metin → «—», isabet bozuk → «—»", [["00:00", "BTC · ETH", ["— → —", "metin"], ["—", "soluk"], False]], bz["kare4"]["defter"])
    esit("bozuk: ölçülen metin → rozet «—» · oran metin → «—» · void yok → «—»",
         ["—", ["—", "soluk"], ["—", "soluk"]], [bz["kare4"]["turRozeti"], bz["kare4"]["isabetOrani"], bz["kare4"]["void"]])
    ek, pz = g["eksik"], g["paydasiz"]
    esit("K10 eksik: biten turda AVERAGE GAP · 15 DAYS yoksa «—» soluk", [["—", "soluk"], ["—", "soluk"]], [ek["kare5"]["ortFark"], ek["kare5"]["kisaUzaklik"]])
    esit("K10 eksik: isabet sayısı metin → yalnız yüzde (sayı türetilmez)", ["50%", "metin"], ek["kare4"]["isabetOrani"])
    esit("K10 paydasız: tahminSayisi yok → yalnız yüzde", ["25%", "metin"], pz["kare4"]["isabetOrani"])
    esit("K10 paydasız: ortFark yok → «—» soluk", ["—", "soluk"], pz["kare4"]["ortFark"])
    esit("fikstür her derste isabet sayısını taşır (Server cb093f5e `ders.isabet`)", True,
         all(sayi_mi(x["karne"]["ders"].get("isabet")) for x in durumlar))
    esit("bozuk: bitmedi, tanınmayan rozet satırsız değil boş hâl", [False, None], [bz["kare5"]["bitti"], bz["kare5"]["rozet"]])
    esit("süre satırı: tam · katalog yok · başka anahtar · sayı yok", {"tam": "Closed 2 · 14", "katalogYok": None, "anahtarBaska": None, "sayiYok": None}, g["sure"])
    esit("tahminVar(nil)", False, g["tahminVarNil"])
    # K24: bugün olmayan kilit gün + saatle (EN «Nov 5 17:07» · TR «5 Kas 17:07»); bugünkü yalnız saat; gün cihaz diliminde.
    esit("K24 saat: bugün · dün EN/TR · yarın TR · İstanbul aynı gün",
         {"bugun": "17:07", "dunEn": "Nov 5 17:07", "dunTr": "5 Kas 17:07", "yarinTr": "6 Kas 17:07", "dilimIst": "20:07"}, g["saat"])
    kz = next(x for x in durumlar if x["ad"] == "kazanan")["karne"]["tur"]["tahminler"]
    xs = sorted(kz, key=lambda x: (-x["kilitMs"], -x["n"]))[:6]
    ay = {"en": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
          "tr": ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]}
    for d in ("en", "tr"):
        bek = []
        for x in xs:
            t = datetime.fromtimestamp(x["kilitMs"] / 1000, timezone.utc)
            gun = f"{ay[d][t.month - 1]} {t.day}" if d == "en" else f"{t.day} {ay[d][t.month - 1]}"
            bek.append(f"{gun} {t:%H:%M}")
        esit(f"K24 {d} defter ertesi gün okununca her satır gün + saat", bek, g[f"ertesiGun_{d}"])
    # K18 (Server `p10.karne.bos_one/_other`, Onay 221): boş hâl satırı sayıyla çoğullanır; TR'de sayıdan sonra çoğul yok.
    esit("K18 EN karne.bos one (boyu 1) · other (boyu 5)", [en_kat["p10.karne.bos_one"].replace("{{p1}}", "1"),
         en_kat["p10.karne.bos_other"].replace("{{p1}}", "5")], g["bos_en"])
    esit("K18 TR karne.bos one = other (Blok 166)", ["Henüz biten tur yok. Ödül 1 ölçülen tahminden sonra gelir.",
         "Henüz biten tur yok. Ödül 5 ölçülen tahminden sonra gelir."], g["bos_tr"])
    esit("K18 karne.bos sözlüğün çoğul yolundan (anahtar · sayı metni · n)", "sk.train.p10.karne.bos|5|5", bz["kare5"]["satir"])
    # Z1 (orkestra 11-05): sefer sürerken karne defteri yok (defter oyun yüzeyinin), biten seferde var.
    esit("Z1 defter: sefer sürerken yok · bitince var", {"acik": False, "bitti": True}, g["defterGorunur"])
    esit("biçim EN (rS)", [rS(v) for v in (0.004, -0.004, 0.005, -0.005, 0.125, -0.125, 1, -1, 0.995)], g["bicim"]["en"])
    esit("biçim TR (rS)", [rS(v).replace(".", ",") for v in (0.004, -0.004, 0.005, -0.005, 0.125, -0.125, 1, -1, 0.995)], g["bicim"]["tr"])
    esit("biçim TR (dec)", [dec(v).replace(".", ",") for v in (0.004, -0.004, 0.005, -0.005, 0.125, -0.125, 1, -1, 0.995)], g["bicim"]["ondalikTr"])
    esit("sıfıra yuvarlanan işaretsiz (0.004 → 0.00)", "0.00", g["bicim"]["en"][0])
    return vaka


def kablo(yasa: dict[str, list[str]], k10: str) -> None:
    kk = yorumsuz(oku(KALIP_KARNE, yasa))
    ka = yorumsuz(oku(KARNE, yasa))
    oy = yorumsuz(oku(OYNATICI, yasa))
    mk = yorumsuz(oku(MODELLER, yasa))
    k10k = yorumsuz(k10)
    if not re.search(r'case "P10":\s*SKP10Karnesi\(karne: karne, gold: odulGold, seferAcik: seferAcik\)', kk):
        yasa["K"].append('SKKalipKarnesi `case "P10"` → SKP10Karnesi(karne:gold:seferAcik:) yok')
    # Z1: tek «Your guesses» — sefer sürerken oyun yüzeyinde (SKKalipIkili), karnede yalnız biten seferde.
    if not re.search(r"odulGold: sefer\.odul\?\.gold,\s*seferAcik: sefer\.durum == \.acik,\s*ucretOrani:", ka):
        yasa["K"].append("Z1: SKKarne kalıp karnesine sefer durumunu (`seferAcik: sefer.durum == .acik`) geçirmiyor")
    gv = yorumsuz(k10)
    db = gv.find("if SKP10KarneSunum.defterGorunur(seferAcik: seferAcik) {")
    bas = gv.find('AppLocale.t("sk.train.p10.defter.baslik"')
    if db < 0 or bas < db or gv.count('"sk.train.p10.defter.baslik"') != 1 or gv.find("satirlar: k.defter.map { s in") < db:
        yasa["K"].append("Z1: karne defteri (başlık + satırlar) `defterGorunur` kapısının içinde değil — sefer sürerken çift «Your guesses»")
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P10"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P10 taşımıyor (karne bölümü çizilmez)")
    if not any(b in ka for b in ("private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki || ders?.kart.kalip == .akis }", "private var rejim: Bool { ders?.kart.kalip == .rejim || ders?.kart.kalip == .ikili || ders?.kart.kalip == .itki || ders?.kart.kalip == .akis || ders?.kart.kalip == .kabulRet }")) or ka.count(".ikili") != 1:  # I-P16b: P16 itki de parasız
        yasa["K"].append(f"SKKarne: parasız bayrak `ikili`yi taşımıyor (`.ikili` {ka.count('.ikili')} kez; P10 brüt/ücret/net $0.00 riski)")
    if not re.search(r"\|\| \(ders\.kart\.kalip == \.ikili && SKP10KarneSunum\.tahminVar\(sefer\.araKarne\)\) \{\s*SKKarne\(", oy):
        yasa["K"].append("SKDersOynatici: P10 sefer sürerken karne tahmin varken çizilmiyor")
    if not re.search(r': ders\.kart\.kalip == \.ikili\s*\? AppLocale\.t\("sk\.train\.p10\.sonrakiTur", value: "NEXT ROUND"\)', oy):
        yasa["K"].append("SKDersOynatici: P10 biten seferde tuş `p10.sonrakiTur` (NEXT ROUND, KARAR 147) değil")
    # P10 KUYRUK K14 (orkestra 11-06): üçüncü onaylı dal = canlı rozetin coini (`canliSembol`, `tur.kalip == .ikili`).
    if oy.count(".ikili") != 3:
        yasa["K"].append(f"SKDersOynatici: `.ikili` {oy.count('.ikili')} kez (onaylı üç dal = 3: karne · tuş · K14 rozet)")
    if "case .ikili: return false" not in mk or not re.search(r"if ders\.kart\.kalip\.paraliMi(?: \|\| ders\.kart\.kalip == \.itki(?: \|\| ders\.kart\.kalip == \.kabulRet)?)? \{\s*SKDefter\(", oy):
        yasa["K"].append("P10 `paraliMi` false değil ya da defter kartı kapısı yok (plan: SKDefter/para satırı yok)")
    # Kart satırı (§4 S5): `tahmin` dalı `okuma`/`bolge`/`turSuresi`/`yayma`/`sure`dan ÖNCE değilse «— CANDLES» / «1 × 1D».
    kak = yorumsuz(oku(KART, yasa))
    sm = re.search(r"static func sureMetni\(_ kart: SKTrainDersKartiDTO\) -> String\? \{(.*?)\n    \}\n", kak, re.S)
    sg = sm.group(1) if sm else ""
    ta = sg.find("if let t = kart.tahmin {")
    sonra = [sg.find(x) for x in ("if let b = kart.bolge", "if let t = kart.turSuresi", "if let y = kart.yayma", "guard let sure = kart.sure")]
    if ta < 0 or any(x < 0 or x < ta for x in sonra):
        yasa["K"].append("SKDersKarti.sureMetni `tahmin` dalı yok ya da mum/tur dallarından sonra («— CANDLES» / «1 × 1D» riski)")
    tb = sg[ta:sg.find("}", ta)] if ta >= 0 else ""
    if not re.search(r'return AppLocale\.plural\("sk\.train\.kart\.tahmin", SKSayi\.sayi\(Double\(t\.sayi\), hane: 0, dil: AppLocale\.paraDili\), t\.sayi\)', tb):
        yasa["K"].append("kart satırı `sk.train.kart.tahmin` çoğulu (p1 = sunucunun `sayi`sı, n = `sayi`) değil")
    if re.search(r"CANDLES|×", dizesiz(tb)) or "kart.sure" in tb:
        yasa["K"].append("kart `tahmin` dalı mum/tur sözü basıyor")
    if not re.search(r"struct SKTrainTahminDTO: Decodable, Equatable \{\s*let sayi: Int\s*\}", mk) or "let tahmin: SKTrainTahminDTO?" not in mk:
        yasa["K"].append("kart `tahmin` DTO'su (I-P10a-1) yok")
    saf = dizesiz(yorumsuz(blok(k10, "P10-SAF") or ""))
    istisna = saf.count("o * 100")
    if istisna != 1:
        yasa["K"].append(f"oranın % birimine çevrimi tek yerde değil (`o * 100` {istisna} kez)")
    if saf.count("ms / 1_000") != 1:
        yasa["K"].append(f"kilit anının ms → sn çevrimi tek yerde değil (`ms / 1_000` {saf.count('ms / 1_000')} kez)")
    # İki birim çevrimi dışında (oran → %, ms → sn) işlem yok.
    if re.search(r"[\w)\]]\s*[/*]\s*[\w(]|[\w)\]]\s+-\s+[\w(]|\.reduce\(|\.filter\(|\.count\b|\+=", saf.replace("o * 100", "o").replace("ms / 1_000", "ms")):
        yasa["K"].append("saf blokta aritmetik/sayma var (KARAR 61: sayılar karneden, istemci yalnız biçimler)")
    gor = k10k[k10k.find("struct SKP10Karnesi"):]
    # KARAR 148: ödül kazanılan ve kaybedilen turda aynı — gold çipi `kazandi`ye bağlanmaz.
    if not re.search(r'if let gold \{\s*HStack \{\s*Spacer\(minLength: 0\)\s*SKParaCipi\(deger: "\+\\\(gold\)", birim: \.gold\)', gor) \
            or re.search(r"kazandi[^\n]*gold|gold[^\n]*kazandi", gor):
        yasa["K"].append("ödül çipi `kazandi`ye bağlı ya da yok (KARAR 148: kazanılan ve kaybedilen turda aynı)")
    # Tablo satırının tek VoiceOver öğesi ortak ızgarada (`SKDefterIzgarasi` GridRow `.combine`, x443 R10); burada defter /
    # büyük değer satırları.
    kot = yorumsuz(oku(UYG / "SK/Bilesen/SKKotasyonSatiri.swift", yasa))
    izg = kot[kot.find("struct SKDefterIzgarasi"):kot.find("// SK-DEFTER-IZGARASI:SON")]
    # #451: büyük değer sütunlarının tek VoiceOver öğesi ortak `SKBuyukUclu`da.
    ucb = kot[kot.find("struct SKBuyukUclu"):kot.find("// SK-BUYUK-UCLU:SON")]
    if gor.count(".accessibilityElement(children: .combine)") < 1 or izg.count(".accessibilityElement(children: .combine)") < 2 \
            or ucb.count(".accessibilityElement(children: .combine)") < 2 or "SKBuyukUclu(kolonlar:" not in gor:
        yasa["K"].append("tablo/defter/büyük değer satırı tek VoiceOver öğesi değil")
    # #445 / #446 (TF 2017 AX1, denetci-3 RET): pilot NOT-6'nın sabit 44 pt sütunu AX1'de 0,76'ya küçülüp kesiyordu →
    # tablo ortak `SKDefterIzgarasi` (sayılar doğal eninde, sağa dayalı; x443 R11). Sabit 44 pt geri gelmez.
    if 'SKDefterIzgarasi(basliklar: [AppLocale.t("sk.train.p10.tablo.cift"' not in gor or "normalizeWidth(44)" in gor:
        yasa["K"].append("tablo ortak `SKDefterIzgarasi` değil ya da sabit 44 pt sütun duruyor (#446 AX1)")
    if gor.count("buyukHarf(.dil)") < 2:
        yasa["K"].append("rozet uygulama diliyle büyümüyor")
    # K24: karne defterinin «bugün»ü uygulama saatinden (SKTrainZaman), cihaz saat diliminde.
    if "SKP10KarneSunum.kare4(karne, soz: .uygulama, tz: .current, simdi: SKTrainZaman.simdi(Date()))" not in k10k:
        yasa["K"].append("karne defterinin «bugün»ü uygulama saatinden (SKTrainZaman.simdi) ve cihaz diliminden değil (K24)")
    # K18: uygulama sözlüğünün çoğulu `AppLocale.plural`a bağlı (ayna_178 C2 saf katman istisnasının şartı).
    if "cogul: { AppLocale.plural($0, $1, $2) })" not in k10k:
        yasa["K"].append("uygulama sözlüğünün çoğulu `AppLocale.plural`a bağlı değil (ayna_178 C2 istisnasının şartı)")
    if re.search(r"[✓✗✔✕]", k10k):
        yasa["K"].append("ham ✓/✗ glifi (RDL: sonuç sözcükle)")
    if re.search(r'(metin|verbatim): "(VOID|HIT|MISS|YES|NO)', k10k):
        yasa["K"].append("gömülü sonuç sözü (katalog anahtarı yerine)")


COGUL: set[str] = set()


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M))


def sozluk(yasa: dict[str, list[str]], k10: str, kok: Path | None) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    oyn = oku(OYNATICI, yasa)
    anahtarlar = set(re.findall(r'"(sk\.train\.[A-Za-z0-9.]+)"', k10)) | {"sk.train.p10.sonrakiTur"}
    global COGUL
    COGUL = set(re.findall(r'\bsoz\.cogul\(\s*"(sk\.train\.[A-Za-z0-9.]+)"', k10))
    if COGUL != {"sk.train.p10.karne.bos"}:
        yasa["S"].append(f"çoğul okunan anahtar kümesi {sorted(COGUL)} ≠ [sk.train.p10.karne.bos] (K18)")
    if "sk.train.p10.sonrakiTur" not in oyn:
        yasa["S"].append("sk.train.p10.sonrakiTur oynatıcıda yok")
    for a in sorted(anahtarlar):
        if a not in en or a not in tr:
            yasa["S"].append(f"{a} EN/TR'de yok")
    # K23 (Onay 222): TR boş defter alt satırı başlığı tekrarlamaz; bayt Server'ın (aşağıda katalog eşitliği de bakar).
    if tr.get("sk.train.p10.defter.bos") != "Henüz bir tahmin kilitlemedin.":
        yasa["S"].append("TR sk.train.p10.defter.bos Onay 222 baytı değil («Henüz bir tahmin kilitlemedin.», K23)")
    if tr.get("sk.train.p10.defter.bos", "").rstrip(".").casefold() == tr.get("sk.train.p10.tahminYok", "").casefold():
        yasa["S"].append("TR boş defter alt satırı başlığı («HENÜZ TAHMİN YOK») tekrarlıyor (K23)")
    import plistlib
    cg = {}
    for d in ("en", "tr"):
        with open(STRINGSDICT[d], "rb") as f:
            cg[d] = plistlib.load(f).get("sk.train.kart.tahmin", {}).get("n", {})
    if "GUESS" not in cg["en"].get("one", "") or "GUESSES" not in cg["en"].get("other", "") or cg["en"].get("one") == cg["en"].get("other"):
        yasa["S"].append("kart.tahmin EN one «GUESS» / other «GUESSES» değil")
    if not cg["tr"].get("one") or cg["tr"].get("one") != cg["tr"].get("other") or "TAHMİN" not in cg["tr"]["one"]:
        yasa["S"].append("kart.tahmin TR one ≠ other ya da «TAHMİN» değil (Blok 166: sayıdan sonra çoğul yok)")
    if kok is not None:
        for d, c in (("en", katalog(kok, "en")), ("tr", katalog(kok, "tr"))):
            for b in ("one", "other"):
                if c.get(f"kart.tahmin_{b}", "").replace("{{p1}}", "%1$@") != cg[d].get(b):
                    yasa["S"].append(f"kart.tahmin {d} {b} aynası Server kataloğundan farklı")
            # K18: SKP10Karnesi'nin çoğul anahtarları stringsdict'te ve Server `_one/_other`la birebir.
            with open(STRINGSDICT[d], "rb") as f:
                sd = plistlib.load(f)
            for a in sorted(COGUL):
                n = sd.get(a, {}).get("n", {})
                for b in ("one", "other"):
                    if not n.get(b) or c.get(f"{a[len('sk.train.'):]}_{b}", "").replace("{{p1}}", "%1$@") != n.get(b):
                        yasa["S"].append(f"{a} {d} {b} stringsdict aynası Server `_{b}`dan farklı ya da yok")
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return len(anahtarlar)
    ke, kt = katalog(kok, "en"), katalog(kok, "tr")
    for a in sorted(anahtarlar):
        s = a[len("sk.train."):]
        if a in COGUL:
            continue
        if s not in ke or s not in kt:
            yasa["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan anahtar, A4)")
        elif "{{" not in ke[s] and (en.get(a) != ke[s] or tr.get(a) != kt[s]):
            yasa["S"].append(f"{a} aynası Server kataloğundan farklı")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]], kok: Path | None) -> None:
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    ik = oku(kok / "src/features/sk-train/kalip/ikili.ts", yasa)
    kay = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    if not (ik and kay):
        return
    tk = re.search(r"export interface IkiliTurKarnesi \{.*?\n\}", ik, re.S)
    tks = tk.group(0) if tk else ""
    for a in ("olculen: number", "boyu: number", "isabet: number", "tembel: number", "kazandi: boolean",
              "ortFark: number | null", "kisaUzaklik: number | null", "void: number"):
        if a not in tks:
            yasa["R"].append(f"IkiliTurKarnesi `{a}` yok")
    ts = re.search(r"export interface IkiliTabloSatiri \{.*?\n\}", ik, re.S)
    tss = ts.group(0) if ts else ""
    for a in ("a: string", "b: string", *(f"{s}: number" for s in SUTUNLAR), "pencereMs: number"):
        if a not in tss:
            yasa["R"].append(f"IkiliTabloSatiri `{a}` yok")
    if "kazandi: isabet > tembel," not in ik:
        yasa["R"].append("`kazandi` = isabet > tembel değil (eşitlik kazanmaz, D5-5)")
    if "son.delete(`${x.a}·${x.b}`) // satır sırası = son ölçümün sırası" not in ik:
        yasa["R"].append("tablo satır sırası son ölçüm sırası değil (istemci en yeni 6'yı sondan alır)")
    m = re.search(r"const ikiliEki: KalipEki = \{.*?\n\};", kay, re.S)
    ek = m.group(0) if m else ""
    for a in ("const turBolumu = { ...tur, tahminler: ikiliGorunurDurum(sb, { durumVerisi: { tahminler: turX } }).tahminler };",
              "rozet: 'SURESI_DOLDU', sureSatiri: { anahtar: 'train:p10.sure.kapandi', degerler: { p1: sayi(tur.olculen), p2: sayi(GUN_SAY(sure.IDLE_CLOSE_MS)) } }",
              "tablo: ikiliTablosu(tumu),", "tahminSayisi: olc.length,",
              "const isabet = olc.filter((x) => tahminSonucu(sb, x).isabet).length;",
              "        isabet,\n        isabetOrani: olc.length ? isabet / olc.length : null,",
              "void: tumu.filter((x) => x.st === 'void').length,",
              "cumle: kapandi ? ikiliCumleleri(", "dersTurlariGerekir: true,"):
        if a not in ek:
            yasa["R"].append(f"ikiliEki.karne `{a[:70]}` yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    kok = ortak_kok()
    k10 = oku(KARNE10, yasa)
    en_kat = katalog(kok, "en") if kok else {}
    vaka = davranis(yasa, k10, en_kat) if (k10 and en_kat) else 0
    if not en_kat:
        yasa["V1"].append("Server kataloğu okunamadı (kâhinin EN sözleri)")
    if k10:
        kablo(yasa, k10)
    n = sozluk(yasa, k10, kok)
    sunucu(yasa, kok)
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — sk_p10_karne:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p10_karne:")
        for y, m in kirmizi[:40]:
            print(f"  {y}: {m}")
        return 1
    print(f"✅ sk_p10_karne: D swiftc {vaka} vaka (pilot kâhini EN 9 durum · TR elle {sum(map(len, TR_ELLE.values()))} · bozuk alan · biçim) · "
          f"K kablo + parasız bayrak + NEXT ROUND + kart `tahmin` satırı · S {n} anahtar · R Server S-P10-2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
