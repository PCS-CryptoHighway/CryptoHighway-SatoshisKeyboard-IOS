#!/usr/bin/env python3
"""P11 KARNE NÖBETİ — iOS I-P11b (P11-PLAN §3 · kare 4 tur defteri + karne satırları · S2 bekleme · kart `mumSecimi`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P11 karnesinin her satırı saf sunum katmanında (`SKP11Karnesi.swift` › `SKP11KarneSunum`, P11-SAF:BAS…SON) kurulur.
 Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter sınavının çekirdek kümesiyle swiftc'de probe ile derlenir; girdi Server
 S-P11-2 kalıbının KENDİ karnesidir (`sk_p11_karne_fikstur.json`: `tpSlEki.karne` → `p11Karne` + `p11Cumleleri`, turlar
 kalıbın motoruyla gerçek BTCUSDT vektöründen — boş · 4 kapanan + VOID (süren) · 6 kapanan + 2 VOID (süren) · 10 kapanan
 + VOID (biten, iki mum) · TP'siz · hepsi kârda; açık turun görünür durumu `tpSlGorunurDurum`);
 beklenen pilot P11-T130 `draw()` kare 4 (:657-670) + `fillCard` kuralının BAĞIMSIZ Python kâhini (EN, 6 durum; sözler
 iOS EN kataloğundan, katalog Server'la ayrıca eşlenir) + ELLE yazılmış TR tablosu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — rozet `n / N` · defter TAM `hedef` satır (asla fazlası; sunucudan dev hedef → `azamiSatir`) ·
     kapanan satır # · MUM (`1M`/`15M`) · STOP % (2 hane) · Ü÷R (tam %, vurgu) · TP amber / SL zarar · BRÜT · NET (yön
     rolü) · AÇIK TUR n + 1. satırda (VOID sıra harcamaz — pilot :256 «tur numarasını harcamaz»; `tur.sira` DEĞİL) ·
     `…` · OPEN · geçen süre · STOP «—» (Server alanı yok, KUYRUK) · boş satır «—» · alt satır «n rounds left» çoğulu +
     « VOID: n» · TP HITS `tp / n` · LOST TO FEES · GROSS · FEE · %x etiket + −$ değer · NET · iki mum ortalaması (oynanmayan
     mum «—») · S2 bekleme satırı yalnız sefer sürerken · bozuk alan «—» · dev `i` düşer · `Int` dönüşümlerinde üst sınır.
  K  KABLO — `SKKalipKarnesi` `case "P11"` → `SKP11Karnesi(karne:hedef:seferAcik:bitenTur:acik:ucretOrani:)` · `varMi`
     P11 · `SKKarne.p11Acik` `tur.sira` okumaz · saf blok Foundation dışı tür taşımaz · istemcide aritmetik yok (KARAR 61)
     — gerekçeli istisnalar tek tek sayılır: K5 `kalan = hedef − n` (pilot `N-n`, Server alanı yok) · açık sıra `k + 1` ·
     geçen süre `simdiMs - girisMs` / 1000 · oran → % (`f * 100`) · FEE → bps (`$0 * 10_000`) · kart `mumSecimi` dalı
     `bolge`/`turSuresi`/`yayma`/`sure`dan ÖNCE, «10 × 15M» basılmaz (çarpım/«×» yok, iki mum adı sözün tutucuları),
     tanınmayan aralık «—» (K8) · 375 fikstürü Server çıktısıyla bayt bayt aynı.
  S  SÖZLÜK — dosyaların her `sk.train.*` anahtarı EN ve TR'de ve Server `train` kataloğunda (iOS'ta doğan yok, A4);
     çoğullar (`p11.kalan` · `kart.mumSecimi`) stringsdict'te Server `_one/_other`la birebir.
  R  SUNUCU — `p11Karne` alanları · VOID `sira` harcar (`tur.service` `max + 1`; istemci bu yüzden n + 1 kullanır) ·
     görünür durum `iv` + `ucretOrani`.
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p11_karne_guard.py · Mutasyon: `sk_p11_karne_mutasyon.py`.
"""
from __future__ import annotations

import importlib.util
import json
import os
import plistlib
import re
import subprocess
import sys
import tempfile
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
KARNE11 = TRAIN / "SKP11Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
KART = TRAIN / "SKDersKarti.swift"
FIKSTUR_SWIFT = TRAIN / "SKP11GenislikFiksturu.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
STRINGSDICT = {d: UYG / f"Localization/{d}.lproj/Localizable.stringsdict" for d in ("en", "tr")}
PROBE = BURASI / "sk_p11_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p11_karne_fikstur.json", BURASI / "sk_p11_karne_fikstur.json") if p.is_file())
URETEC = BURASI / "sk_p11_375_fikstur_uret.py"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")
DURUMLAR = {"bos", "ara", "void2", "uzun", "tpYok", "hepsiKarda"}
HEDEF = 10
SURE = "1:02:00"  # probe: şimdi = giriş + 3 720 000 ms

# ── TR elle (sayılar fikstürden elle okundu; sözler Onay 223 TR baytları).
TR_ELLE = {
    "uzun": {
        "rozet": "10 / 10",
        "defter[0]": [["1", "soluk"], ["1DK", "metin"], ["%0,02", "metin"], ["%90", "vurgu"], ["TP", "amber"], ["+$19,28", "veri"], ["-$71,12", "zarar"]],
        "altSatir": "VOID: 1",
        "ucretEtiketi": "ÜCRET · %0,1",
        "ort1m": ["%79 · 8", "vurgu"],
        "ort15m": ["%66 · 2", "vurgu"],
    },
    "void2": {
        "acikSatir": 7,
        "defter[6]": [["7", "soluk"], ["1DK", "metin"], ["—", "soluk"], ["%90", "vurgu"], ["…", "veri"], ["AÇIK", "veri"], [SURE, "soluk"]],
        "altSatir": "4 tur kaldı. Defter günler arasında saklar. VOID: 2",
        "bekleme": "Cümle 10. turdan sonra, senin sayılarınla gelir.\nŞimdiye dek 6 / 10 tur.",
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


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M))


def katalog(kok: Path, dil: str) -> dict[str, str]:
    return json.loads((kok / f"src/content/sk/i18n/{dil}/train.json").read_text(encoding="utf-8"))


# ── Kâhin (pilot P11-T130 `draw()` kare 4 · `fillCard`; KESİN değer, yarım sıfırdan uzağa).
def q(x: float, hane: int) -> Decimal:
    return abs(Decimal(x)).quantize(Decimal(1).scaleb(-hane), rounding=ROUND_HALF_UP)


def sayi_mi(x) -> bool:
    return isinstance(x, (int, float)) and not isinstance(x, bool)


BOS = ["—", "soluk"]


def yuzde(x: float, hane: int) -> str:
    a = q(x, hane)
    return ("-" if x < 0 and a != 0 else "") + (f"{a:.{hane}f}" if hane else f"{a}") + "%"


def para(p1x) -> list:
    if not sayi_mi(p1x):
        return BOS
    usd = Decimal(p1x) / 100
    sent = abs(usd * 100).quantize(Decimal(1), rounding=ROUND_HALF_UP)
    govde = f"{sent / 100:,.2f}"
    if sent == 0:
        return ["$" + govde, "soluk"]
    return [("-" if usd < 0 else "+") + "$" + govde, "zarar" if usd < 0 else "veri"]


def kahin(k: dict, acik: dict | None, en: dict[str, str], cogul: dict) -> dict:
    n = k.get("n") if sayi_mi(k.get("n")) else None
    turlar = {int(z["i"]): z for z in k.get("turlar", []) if sayi_mi(z.get("i")) and z["i"] >= 1 and z["i"] == int(z["i"])}
    acik_sira = (int(n) if n is not None else len(turlar)) + 1 if acik else None
    if acik_sira is not None and acik_sira > HEDEF:
        acik_sira = None
    defter = []
    for i in range(1, HEDEF + 1):
        if i in turlar:
            z = turlar[i]
            res = z.get("res")
            defter.append([[str(i), "soluk"],
                           [z["iv"].upper(), "metin"] if isinstance(z.get("iv"), str) else BOS,
                           [yuzde(z["stopYuzde"], 2), "metin"] if sayi_mi(z.get("stopYuzde")) else BOS,
                           [yuzde(z["ucretOrani"] * 100, 0), "vurgu"] if sayi_mi(z.get("ucretOrani")) else BOS,
                           [res, "amber" if res == "TP" else "zarar"] if res in ("TP", "SL") else BOS,
                           para(z.get("brutP1x")), para(z.get("netP1x"))])
        elif i == acik_sira:
            defter.append([[str(i), "soluk"], [acik["iv"].upper(), "metin"], BOS, [yuzde(acik["ucretOrani"] * 100, 0), "vurgu"],
                           ["…", "veri"], [en["sk.train.durum.acik"], "veri"], [SURE, "soluk"]])
        else:
            defter.append([[str(i), "soluk"]] + [BOS] * 6)
    alt = []
    if n is not None and n < HEDEF:
        kal = HEDEF - int(n)
        alt.append(cogul["sk.train.p11.kalan"]["one" if kal == 1 else "other"].replace("%1$@", str(kal)))
    if sayi_mi(k.get("void")) and k["void"] > 0:
        alt.append(en["sk.train.p11.voidSayisi"].replace("%@", str(k["void"])))
    oyn = (n or 0) > 0

    def ort(f, m):
        return [yuzde(f * 100, 0) + " · " + str(m), "vurgu"] if sayi_mi(f) and sayi_mi(m) and m > 0 else BOS
    ucret = BOS
    if oyn and sayi_mi(k.get("ucretP1x")):
        # X198: rol BASILAN −$ değerden (sente sıfır «$0.00» soluk; ham `ucretP1x > 0` değil).
        ucret = para(-k["ucretP1x"])
    return {
        "rozet": f"{n} / {HEDEF}" if n is not None else "—",
        "defter": defter,
        "acikSatir": acik_sira,
        "altSatir": " ".join(alt) if alt else None,
        "tp": [f"{k['tp']} / {n}", "metin"] if oyn and sayi_mi(k.get("tp")) else BOS,
        "kayip": [str(k["kayip"]), "vurgu"] if oyn and sayi_mi(k.get("kayip")) else BOS,
        "brut": para(k.get("brutP1x")) if oyn else BOS,
        "ucretEtiketi": en["sk.train.etiket.ucret"].replace("%@", "0.1%"),
        "ucret": ucret,
        "net": para(k.get("netP1x")) if oyn else BOS,
        "ort1m": ort(k.get("ort1m"), k.get("n1m")),
        "ort15m": ort(k.get("ort15m"), k.get("n15m")),
        "bekleme": (en["sk.train.p01.karakter.bekliyor"].replace("%@", str(HEDEF)) + "\n"
                    + en["sk.train.p01.karakter.sayac"].replace("%1$@", str(int(n or 0))).replace("%2$@", str(HEDEF)))
        if acik is not None and not k.get("cumle") else None,
    }


def yol(o, y: str):
    for p in re.findall(r"[^.\[\]]+|\[\d+\]", y):
        o = o[int(p[1:-1])] if p.startswith("[") else o[p]
    return o


def davranis(yasa: dict[str, list[str]], k11: str, en: dict[str, str], cogul: dict) -> int:
    saf = blok(k11, "P11-SAF")
    if saf is None:
        yasa["V1"].append("P11-SAF (SKP11Karnesi) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P11-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p11b-") as d:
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
            yasa["D"].append(f"{ad}: beklenen {json.dumps(beklenen, ensure_ascii=False)[:260]} · gerçek {json.dumps(gercek, ensure_ascii=False)[:260]}")

    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    durumlar = f["durumlar"]
    esit("fikstür durum kümesi", DURUMLAR, {x["ad"] for x in durumlar})
    kk = {x["ad"]: x["karne"] for x in durumlar}
    esit("fikstür VOID'li süren seferi taşır (n + 1 ≠ sira)", True, any(x["durum"] == "ACIK" and x["karne"]["void"] > 0 for x in durumlar))
    esit("fikstür iki mumu ve tek mumu taşır", {True, False}, {k["n1m"] > 0 and k["n15m"] > 0 for k in kk.values() if k["n"]})
    esit("fikstür eksiye dönen TP'yi ve TP'siz defteri taşır", [True, True], [any(k["kayip"] > 0 for k in kk.values()), any(k["n"] and k["tp"] == 0 for k in kk.values())])
    acik = f["acikGorunur"]
    for x in durumlar:
        ad = x["ad"]
        b = kahin(x["karne"], acik if x["durum"] == "ACIK" else None, en, cogul["en"])
        gx = next((y for y in g["en"] if y["ad"] == ad), None)
        if gx is None:
            yasa["D"].append(f"{ad}: probe cevabı yok")
            continue
        for alan, v in b.items():
            esit(f"EN {ad} {alan}", v, gx[alan])
        esit(f"EN {ad} defter tam {HEDEF} satır", HEDEF, len(gx["defter"]))
    for ad, alanlar in TR_ELLE.items():
        gx = next((y for y in g["tr"] if y["ad"] == ad), None)
        for y, v in alanlar.items():
            try:
                esit(f"TR {ad} {y}", v, yol(gx, y))
            except (KeyError, IndexError, TypeError):
                yasa["D"].append(f"TR {ad} {y}: probe cevabında yok")
    bz = g["bozuk"]
    esit("bozuk: n metin → rozet «—», açık tur gelen kapanış sayısının bir sonrası (1 geçerli satır → 2.)", ["—", 2], [bz["rozet"], bz["acikSatir"]])
    esit("bozuk: tanınmayan mum olduğu gibi · tanınmayan res «—» · STOP metin «—» · Ü÷R yok «—»",
         [["1", "soluk"], ["7x", "metin"], BOS, BOS, BOS, BOS, BOS], bz["defter"][0])
    esit("bozuk: dev `i` (1e12) ve kesirli `i` düşer, defter hedefi aşmaz", HEDEF, len(bz["defter"]))
    esit("bozuk: n yok → karne satırları «—», FEE etiketi oran yoksa «—»", [BOS, BOS, "FEE · —"], [bz["tp"], bz["net"], bz["ucretEtiketi"]])
    esit("hedefsiz: yalnız gelen satırlar + açık tur (n + 1)", [3, 3], [len(g["hedefsiz"]["defter"]), g["hedefsiz"]["acikSatir"]])
    esit("dev hedef `azamiSatir` (100) ile sınırlı", 100, g["devHedef"])
    esit("X198 kesirli ücret/brüt/net «$0.00» soluk · bir sent zarar",
         [["$0.00", "soluk"], ["$0.00", "soluk"], ["$0.00", "soluk"], ["-$0.01", "zarar"]], g["kesirli"])
    esit("acikSirasi: n + 1 · n yoksa kapanan + 1 · hedef doluysa yok · son satır · dev n yok", [5, 4, None, 10, 1], g["sira"])
    esit("gecenSaniye: dev aralık üst sınırda (tuzak yok) · negatif 0 · aşağı yuvarlar", [1_000_000_000, 0, 12], g["sure"])
    return vaka


def kablo(yasa: dict[str, list[str]], k11: str) -> None:
    kk = yorumsuz(oku(KALIP_KARNE, yasa))
    ka = yorumsuz(oku(KARNE, yasa))
    if not re.search(r'case "P11":\s*SKP11Karnesi\(karne: karne, hedef: hedefTur, seferAcik: seferAcik, bitenTur: bitenTur,\s*acik: p11Acik,\s*ucretOrani: ucretOrani\)', kk):
        yasa["K"].append('SKKalipKarnesi `case "P11"` → SKP11Karnesi(karne:hedef:seferAcik:bitenTur:acik:ucretOrani:) yok')
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P11"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P11 taşımıyor (karne bölümü çizilmez)")
    if not re.search(r"hedefTur: sefer\.hedefTur, bitenTur: sefer\.bitenTur, p11Acik: p11Acik(?:,\s*p15VoidSebepleri: p15VoidSebepleri(?:,\s*seferId: sefer\.id, p16TurYeri: p16TurYeri,\s*p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri)?)?\)", ka):
        yasa["K"].append("SKKarne kalıp karnesine hedefTur · bitenTur · p11Acik geçirmiyor")
    pa = re.search(r"private var p11Acik: SKP11KarneSunum\.AcikTur\? \{(.*?)\n    \}", ka, re.S)
    pas = pa.group(1) if pa else ""
    if not pas or "t.sira" in pas or "sira:" in pas:
        yasa["K"].append("SKKarne.p11Acik yok ya da `tur.sira` okuyor (VOID sıra harcar: açık tur n + 1'e konur)")
    saf = dizesiz(yorumsuz(blok(k11, "P11-SAF") or ""))
    if re.search(r"\.sira\b|\bsira ==|a\.sira", saf):
        yasa["K"].append("saf blok açık turun yerini `sira`dan alıyor (n + 1 değil)")
    if "let satirSayisi = hedef.map { min(max($0, 0), azamiSatir) }" not in saf:
        yasa["K"].append("defter satır sayısı hedefle (ve `azamiSatir`la) sınırlı değil (VOID sonrası 12 satır riski)")
    # Gerekçeli aritmetik istisnaları — her biri TEK yerde; başka işlem yok (KARAR 61).
    istisna = {"Double(hedef) - n": "K5 kalan", "let sira = k + 1": "açık sıra n + 1", "(simdiMs - girisMs) / 1000": "geçen süre",
               "f * 100": "oran → %", "$0 * 10_000": "FEE → bps"}
    kalan = saf
    for e, ad in istisna.items():
        if saf.count(e) != 1:
            yasa["K"].append(f"istisna `{e}` ({ad}) tek yerde değil ({saf.count(e)} kez)")
        kalan = kalan.replace(e, "x")
    # Dizi birleştirme (boş satırın 6 «—» hücresi) aritmetik değildir.
    kalan = kalan.replace("] + Array(repeating: bos, count: 6)", "]")
    if "HESAP İSTİSNASI" not in k11 or "K5" not in k11:
        yasa["K"].append("K5 `kalan = hedef − n` istisnasının gerekçesi kaynakta yazılı değil")
    if re.search(r"[\w)\]]\s*[/*]\s*[\w(]|[\w)\]]\s+[-+]\s+[\w(]|\.reduce\(|\.filter\(|\+=|-=", kalan):
        yasa["K"].append("saf blokta istisna dışı aritmetik/sayma var (KARAR 61: sayılar karneden, istemci yalnız biçimler)")
    # Kart satırı (§4 S5): `mumSecimi` dalı mum/tur dallarından ÖNCE; «10 × 15M» basılmaz; tanınmayan aralık «—» (K8).
    kak = yorumsuz(oku(KART, yasa))
    sm = re.search(r"static func sureMetni\(_ kart: SKTrainDersKartiDTO\) -> String\? \{(.*?)\n    \}\n", kak, re.S)
    sg = sm.group(1) if sm else ""
    ms = sg.find("if let m = kart.mumSecimi")
    sonra = [sg.find(x) for x in ("if let b = kart.bolge", "if let t = kart.turSuresi", "if let y = kart.yayma", "guard let sure = kart.sure")]
    if ms < 0 or any(x < 0 or x < ms for x in sonra):
        yasa["K"].append("SKDersKarti.sureMetni `mumSecimi` dalı yok ya da mum/tur dallarından sonra («10 × 15M» riski)")
    mb = sg[ms:sg.find("}", ms)] if ms >= 0 else ""
    if not re.search(r'AppLocale\.plural\("sk\.train\.kart\.mumSecimi", SKSayi\.sayi\(Double\(m\.tur\), hane: 0, dil: dil\),\s*mumEtiketi\(m\.araliklar\.first\), mumEtiketi\(m\.araliklar\.dropFirst\(\)\.first\), m\.tur\)', mb):
        yasa["K"].append("kart `mumSecimi` satırı `kart.mumSecimi` çoğulu (tur · iki mum adı · n = tur) değil")
    if re.search(r"×|\bx\b|CANDLES|kart\.sure|\*", dizesiz(mb)) or "×" in mb:
        yasa["K"].append("kart `mumSecimi` dalı «N × MUM» / mum sayısı basıyor")
    me = re.search(r"static func mumEtiketi\(_ aralik: String\?\) -> String \{(.*?)\n    \}", kak, re.S)
    mes = me.group(1) if me else ""
    if not ('case "1m": return AppLocale.t("sk.train.p11.mum.1m"' in mes and 'case "15m": return AppLocale.t("sk.train.p11.mum.15m"' in mes
            and re.search(r'default: return "—"', mes)) or mes.count("case ") != 2:
        yasa["K"].append("K8: `mumEtiketi` yalnız 1m/15m'i katalogdan basmıyor ya da tanınmayan aralık «—» değil")
    # 375 fikstürü = Server çıktısı (üreteç bayt bayt).
    try:
        spec = importlib.util.spec_from_file_location("p11_375_uretec", URETEC)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        mod.KARNE = FIKSTUR
        beklenen = mod.swift()
    except Exception as e:  # noqa: BLE001
        yasa["V1"].append(f"375 fikstür üreteci koşmadı: {e}")
        return
    if oku(FIKSTUR_SWIFT, yasa) != beklenen:
        yasa["K"].append("SKP11GenislikFiksturu Server çıktısından (`sk_p11_karne_fikstur.json`) üretilmiş hâliyle aynı değil (elle düzenleme / TASLAK)")
    if "TASLAK" in beklenen:
        yasa["K"].append("375 fikstürü hâlâ TASLAK")


def sozluk(yasa: dict[str, list[str]], k11: str, kok: Path | None) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    kart = oku(KART, yasa)
    anahtarlar = set(re.findall(r'"(sk\.train\.[A-Za-z0-9.]+)"', k11)) | {"sk.train.p11.mum.1m", "sk.train.p11.mum.15m"}
    cogullar = {"sk.train.p11.kalan", "sk.train.kart.mumSecimi"}
    if set(re.findall(r'\bsoz\.cogul\(\s*"(sk\.train\.[A-Za-z0-9.]+)"', k11)) != {"sk.train.p11.kalan"}:
        yasa["S"].append("karnenin çoğul okunan anahtar kümesi [sk.train.p11.kalan] değil")
    if '"sk.train.kart.mumSecimi"' not in kart:
        yasa["S"].append("kart `sk.train.kart.mumSecimi` okunmuyor")
    for a in sorted(anahtarlar - cogullar):
        if a not in en or a not in tr:
            yasa["S"].append(f"{a} EN/TR'de yok")
    sd = {}
    for d in ("en", "tr"):
        with open(STRINGSDICT[d], "rb") as fh:
            sd[d] = plistlib.load(fh)
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return len(anahtarlar)
    for d in ("en", "tr"):
        c = katalog(kok, d)
        loc = en if d == "en" else tr
        for a in sorted(anahtarlar - cogullar):
            s = a[len("sk.train."):]
            if s not in c:
                yasa["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan anahtar, A4)")
            elif re.sub(r"\{\{p(\d)\}\}", lambda m: "%@" if c[s].count("{{") == 1 else f"%{m.group(1)}$@", c[s]) != loc.get(a):
                yasa["S"].append(f"{a} {d} aynası Server kataloğundan farklı")
        for a in sorted(cogullar):
            n = sd[d].get(a, {}).get("n", {})
            for b in ("one", "other"):
                v = re.sub(r"\{\{p(\d)\}\}", r"%\1$@", c.get(f"{a[len('sk.train.'):]}_{b}", ""))
                if not n.get(b) or v != n.get(b):
                    yasa["S"].append(f"{a} {d} {b} stringsdict aynası Server `_{b}`dan farklı ya da yok")
        mk = c.get("kart.mumSecimi_other", "")
        if "×" in mk or not all(f"{{{{p{i}}}}}" in mk for i in (1, 2, 3)):
            yasa["S"].append(f"kart.mumSecimi {d} sözü iki mum adını tutucuyla taşımıyor ya da «×» basıyor")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]], kok: Path | None) -> None:
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    tp = oku(kok / "src/features/sk-train/kalip/tp-sl-tur.ts", yasa)
    ts = oku(kok / "src/features/sk-train/tur.service.ts", yasa)
    if not (tp and ts):
        return
    m = re.search(r"export function p11Karne\(.*?\n\}", tp, re.S)
    pk = m.group(0) if m else ""
    for a in ("n, tp:", "kayip:", "brutP1x:", "ucretP1x:", "netP1x:", "ort1m:", "n1m:", "ort15m:", "n15m:", "void:",
              "turlar: r.map((x, i) => ({ i: i + 1, iv: x.iv, stopYuzde:", "ucretOrani: pay(x), res: x.res, brutP1x:", "netP1x: x.pnl, sureS:"):
        if a not in pk:
            yasa["R"].append(f"p11Karne `{a}` yok")
    if "t.durum === 'KAPANDI'" not in pk:
        yasa["R"].append("p11Karne turlar[] yalnız KAPANDI değil (n + 1 kuralı buna dayanır)")
    if "const sira = (son._max.sira ?? 0) + 1;" not in ts or "_max: { sira: true }" not in ts:
        yasa["R"].append("tur.service `sira = max + 1` kuralı bulunamadı (VOID sıra harcar varsayımı ölçülemedi)")
    if "iv: karar?.ders === 'P11' ? karar.iv : null," not in tp or "ucretOrani: karar?.ders === 'P11' && d.faz === 'pozisyon'" not in tp:
        yasa["R"].append("tpSlGorunurDurum P11 `iv` · `ucretOrani` taşımıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    kok = ortak_kok()
    k11 = oku(KARNE11, yasa)
    en = strings(STRINGS["en"]) if STRINGS["en"].is_file() else {}
    cogul = {}
    for d in ("en", "tr"):
        with open(STRINGSDICT[d], "rb") as fh:
            sd = plistlib.load(fh)
        cogul[d] = {a: sd.get(a, {}).get("n", {}) for a in ("sk.train.p11.kalan",)}
    vaka = davranis(yasa, k11, en, cogul) if (k11 and en) else 0
    if k11:
        kablo(yasa, k11)
    n = sozluk(yasa, k11, kok)
    sunucu(yasa, kok)
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — sk_p11_karne:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p11_karne:")
        for y, m in kirmizi[:40]:
            print(f"  {y}: {m}")
        return 1
    print(f"✅ sk_p11_karne: D swiftc {vaka} vaka (pilot kâhini EN 6 durum · TR elle {sum(map(len, TR_ELLE.values()))} · bozuk alan · n + 1 · üst sınır) · "
          f"K kablo + istisnalar + kart `mumSecimi` + 375 fikstürü · S {n} anahtar · R Server S-P11-2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
