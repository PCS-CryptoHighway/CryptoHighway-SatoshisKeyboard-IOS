#!/usr/bin/env python3
"""P12 KARNE NÖBETİ — iOS I-P12b (P12-PLAN §2 kare 4–5 · §3 uçlar `karne` · kayıp aynası + tur defteri · S2 bekleme)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P12 karnesinin her satırı saf sunum katmanında (`SKP12Karnesi.swift` › `SKP12KarneSunum`, P12-SAF:BAS…SON) kurulur.
 Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter + öğretmen cümlesi kesimiyle (`sk_train_bolge_536i_guard.kesim`)
 swiftc'de probe ile derlenir; girdi Server S-P12-2 kalıbının KENDİ karnesidir (`sk_p12_karne_fikstur.json`:
 `tpSlEki.karne` → `p12Karne` + `p12Cumleleri`, turlar kalıbın motoruyla gerçek BTCUSDT vektöründen; elle turların
 izlemesi motorun `izlemeIsle` / `izlemeVoidEt`i — beş biten defter · izleniyor · izleniyor 1 · izleme VOID · boş ·
 4 kapanan + VOID (süren) · 6 kapanan + 2 VOID (süren); açık turun görünür durumu `tpSlGorunurDurum`).
 Beklenen: pilot P12-T067 `draw()` kare 4 (:597-608) + `fillCard` (:619-631) kuralının BAĞIMSIZ Python kâhini (EN,
 11 durum; sözler iOS EN kataloğundan, katalog Server'la ayrıca eşlenir) + ELLE yazılmış TR tablosu.

═══ GEREKÇELİ FARKLAR (pilot → uygulama; kâhin bunları uygular) ═══════════
  G1 süre biçimi — pilot `mmss` dakikayı iki haneye doldurur («05:00»); uygulamanın tek süre biçimi `SKM3Bicim.gecen`
     («5:00», saatte «1:02:00»; P05 gecikme · P11 açık tur emsali). Aşağı yuvarlama ikisinde de aynı.
  G2 renk rolü — pilot `vurgu` (TP) → Train'in seviye tablosu `amber` (`SKDefterSunum.seviyeRolu`, P11 emsali) ·
     `dn` → `zarar` · tutma süresi ve sayımlar `metin` · oran `vurgu` (plan §2 rol notu) · ücret −$ `zarar` (P06 karne rolü).
  G3 «n rounds» — pilot çoğulsuz («1 rounds»); uygulama Server'ın `p12.turSayisi` çoğulu.
  G4 alt satır — pilot « VOID: n.» noktalı; söz Server'ın `p12.voidSayisi` baytı («VOID: n»).
  G5 oran — pilot `kat` → `CK.kx(toFixed(1))`; uygulama KARAR 62 c çarpan glifi (`SKSayi.carpan`, sonda ASCII `x`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — ayna: rozet `n / N` · HELD WINS / LOSSES (sunucunun ms'i, G1) · çubuk büyük olana oranı ·
     «n rounds» çoğulu · oran (G5, yoksa «—») · CLOSED BY HAND `h / n` · HAND WIN → TP LATER `hwTp / hwBitti` + « · k …»
     + « · v VOID» (paydaya girmez) · HAND LOSS → SL LATER aynı · NET (yön rolü) · FEE etiketi `%x` + −$ değer · n 0 →
     hepsi «—». Defter: TAM `hedef` satır · # · ⇥ (TP amber · SL zarar · HAND «HAND/ELLE» veri) · TUTMA · NET · SONRA
     (`res ≠ HAND` «—» · null «…» · TP · SL · VOID soluk) · AÇIK TUR n + 1 (VOID sıra harcamaz) · `open` · geçen süre ·
     «…» · «—» · boş satır «—» · alt satır sunucunun `kalan`ı (çoğul) + « VOID: n» · S2 bekleme yalnız sefer sürerken ·
     öğretmen cümlesinin katalog çoğulu `train:p12.cumle.izleniyor` (n = 1 tekil, EN «1 is …», n > 1 «3 are …»; TR tek
     biçim) · bozuk alan «—» · dev `i` düşer · üst sınırlar.
  K  KABLO — `SKKalipKarnesi` `case "P12"` → `SKP12Karnesi(karne:hedef:seferAcik:bitenTur:acikVar:acikGirisMs:ucretOrani:)`
     · `varMi` P12 · `SKKarne.p11Acik` P11 + P12, `tur.sira` okumaz · saf blok Foundation dışı tür taşımaz · istemcide
     aritmetik yok (KARAR 61) — gerekçeli istisnalar tek tek sayılır: çubuk `x / enBuyuk` · ms → sn `/ 1000` · geçen süre
     `simdiMs - girisMs` · açık sıra `k + 1` · FEE → bps `* 10_000` · `SKCumleSatiri` çoğul kümesi Server `cogul` ∩ cümle
     anahtarlarıyla aynı · PROGRESS kartı (`SKP12Aynasi`) karneyle AYNI bileşen.
  S  SÖZLÜK — dosyanın her `sk.train.*` anahtarı EN ve TR'de ve Server `train` kataloğunda (iOS'ta doğan yok, A4);
     çoğullar (`p12.turSayisi` · `p12.kalan` · `p12.cumle.izleniyor`) stringsdict'te Server `_one/_other`la birebir.
  R  SUNUCU — `p12Karne` alanları (`puan` YOK, d1 K3) · üst düzey ilerleme `kayipAynasi` = karne alt kümesi (K9) ·
     `p12Cumleleri` izleniyor satırı katalog çoğulu · görünür durum `kapatIstegiMs`.
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p12_karne_guard.py · Mutasyon: `sk_p12_karne_mutasyon.py`.
"""
from __future__ import annotations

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
import sk_defter_sunum_534_guard as DEFTER  # noqa: E402  (aynı `SK_TRAIN_KOK`; çekirdek kümesi)
import sk_train_bolge_536i_guard as B536  # noqa: E402  (kesim: defter + `SKCumleSatiri` + `SKCumleBicimi`)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
KARNE12 = TRAIN / "SKP12Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
STRINGSDICT = {d: UYG / f"Localization/{d}.lproj/Localizable.stringsdict" for d in ("en", "tr")}
PROBE = BURASI / "sk_p12_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p12_karne_fikstur.json", BURASI / "sk_p12_karne_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")
DURUMLAR = {"bos", "ara", "void2", "karisik", "hepsiKazanc", "hepsiKayip", "elleYok", "elleHepsi", "izleniyor", "izleniyor1", "izleniyorVoid"}
HEDEF = 10
SURE = "1:02:00"  # probe: şimdi = giriş + 3 720 000 ms
# Server `ilerleme.service.ts` `AYNA_ALANLARI` (KayipAynasiDtoSemasi, d1 K9) — nöbet Server'dan okuyup bununla eşler (R).
AYNA_ALANLARI = ("n", "w", "l", "hw", "hl", "oran", "h", "hwTp", "hwBitti", "hwIzleniyor", "hwVoid", "hlSl", "hlBitti", "hlIzleniyor",
                 "hlVoid", "netP1x", "ucretP1x")
AYNA_SATIRLARI = ("rozet", "tutmaKazanc", "tutmaKayip", "kazancSayisi", "kayipSayisi", "cubuk", "oran", "elle", "elleKazancTp",
                  "elleKayipSl", "net", "ucretEtiketi", "ucret")
ILERLEME = TRAIN / "SKTrainIlerleme.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
FIKSTUR_SWIFT = TRAIN / "SKP12GenislikFiksturu.swift"
URETEC = BURASI / "sk_p12_375_fikstur_uret.py"
OLCUM = TRAIN / "SKP12GenislikOlcumu.swift"
COGULLAR = ("sk.train.p12.turSayisi", "sk.train.p12.kalan", "sk.train.p12.cumle.izleniyor")

# ── TR elle (sayılar fikstürden elle okundu; sözler Onay 226 / 232 TR baytları).
TR_ELLE = {
    "karisik": {
        "rozet": "10 / 10",
        "tutmaKazanc": ["29:45", "metin"],
        "kazancSayisi": "4 tur",
        "oran": ["0,3x", "vurgu"],
        "elleKazancTp": ["1 / 1", "metin"],
        "elleKayipSl": ["1 / 3", "metin"],
        "net": ["-$1,88", "zarar"],
        "ucretEtiketi": "ÜCRET · %0,1",
        "ucret": ["-$379,89", "zarar"],
        "defter[6]": [["7", "soluk"], ["ELLE", "veri"], ["5:00", "metin"], ["-$43,40", "zarar"], ["SL", "zarar"]],
        "defter[7]": [["8", "soluk"], ["ELLE", "veri"], ["45:00", "metin"], ["+$49,72", "veri"], ["TP", "amber"]],
    },
    "izleniyorVoid": {
        "elleKazancTp": ["0 / 0 · 1 VOID", "metin"],
        "elleKayipSl": ["0 / 0 · 3 …", "metin"],
        "defter[6][4]": ["…", "soluk"],
        "defter[7][4]": ["VOID", "soluk"],
        "katalog[4]": "3 tanesi hâlâ izleniyor.",
    },
    "izleniyor1": {"katalog[4]": "1 tanesi hâlâ izleniyor."},
    "void2": {
        "acikSatir": 7,
        "defter[6]": [["7", "soluk"], ["açık", "veri"], [SURE, "soluk"], ["…", "soluk"], ["—", "soluk"]],
        "altSatir": "4 tur kaldı. Defter günler arasında saklar. VOID: 2",
        "bekleme": "Cümle 10. turdan sonra, senin sayılarınla gelir.\nŞimdiye dek 6 / 10 tur.",
    },
}
# EN çoğulun iki dalı da gerçek fikstürden (izleniyor1 → tekil, izleniyorVoid → çoğul).
EN_COGUL = {"izleniyor1": "1 is still on watch.", "izleniyorVoid": "3 are still on watch.", "izleniyor": "4 are still on watch."}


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


# ── Kâhin (pilot P12-T067 `draw()` kare 4 · `fillCard` + G1–G5).
def sayi_mi(x) -> bool:
    return isinstance(x, (int, float)) and not isinstance(x, bool)


BOS = ["—", "soluk"]


def mmss(ms: float) -> str:
    """Pilot `mmss` (aşağı) + G1: dakika başında sıfır yok (saat yoksa)."""
    s = max(0, int(ms // 1000))
    h, m = s // 3600, s % 3600 // 60
    return f"{h}:{m:02d}:{s % 60:02d}" if h else f"{m}:{s % 60:02d}"


def para(p1x) -> list:
    if not sayi_mi(p1x):
        return BOS
    usd = Decimal(p1x) / 100
    sent = abs(usd * 100).quantize(Decimal(1), rounding=ROUND_HALF_UP)
    govde = f"{sent / 100:,.2f}"
    if sent == 0:
        return ["$" + govde, "soluk"]
    return [("-" if usd < 0 else "+") + "$" + govde, "zarar" if usd < 0 else "veri"]


def kat(r) -> list:
    if not sayi_mi(r):
        return BOS
    return [f"{Decimal(r).quantize(Decimal('0.1'), rounding=ROUND_HALF_UP)}x", "vurgu"]


SEVIYE = {"TP": "amber", "SL": "zarar"}


def kahin(k: dict, acik: bool, en: dict[str, str], cogul: dict) -> dict:
    n = k.get("n") if sayi_mi(k.get("n")) else None
    oyn = (n or 0) > 0
    turlar = {int(z["i"]): z for z in k.get("turlar", []) if sayi_mi(z.get("i")) and 1 <= z["i"] <= 100 and z["i"] == int(z["i"])}
    acik_sira = (int(n) if n is not None else len(turlar)) + 1 if acik else None
    if acik_sira is not None and acik_sira > HEDEF:
        acik_sira = None

    def tur_sayisi(x) -> str:
        return cogul["sk.train.p12.turSayisi"]["one" if x == 1 else "other"].replace("%1$@", str(int(x))) if sayi_mi(x) else "—"

    defter = []
    for i in range(1, HEDEF + 1):
        if i in turlar:
            z = turlar[i]
            res = z.get("res")
            way = [en["sk.train.p12.elle"], "veri"] if res == "HAND" else ([res, SEVIYE[res]] if res in SEVIYE else BOS)
            if res != "HAND":
                sonra = BOS
            elif z.get("sonra") is None:
                sonra = ["…", "soluk"]
            elif z["sonra"] == "VOID":
                sonra = [en["sk.train.p12.void"], "soluk"]
            else:
                sonra = [z["sonra"], SEVIYE[z["sonra"]]] if z["sonra"] in SEVIYE else BOS
            defter.append([[str(i), "soluk"], way, [mmss(z["sureS"] * 1000), "metin"] if sayi_mi(z.get("sureS")) else BOS,
                           para(z.get("netP1x")), sonra])
        elif i == acik_sira:
            defter.append([[str(i), "soluk"], [en["sk.train.p12.defter.acik"], "veri"], [SURE, "soluk"], ["…", "soluk"], BOS])
        else:
            defter.append([[str(i), "soluk"]] + [BOS] * 4)
    alt = []
    kal = k.get("kalan")
    if sayi_mi(kal) and kal > 0:
        alt.append(cogul["sk.train.p12.kalan"]["one" if kal == 1 else "other"].replace("%1$@", str(int(kal))))
    if sayi_mi(k.get("void")) and k["void"] > 0:
        alt.append(en["sk.train.p12.voidSayisi"].replace("%@", str(k["void"])))

    def ek(w, v) -> str:
        return (f" · {w} …" if w else "") + (f" · {v} {en['sk.train.p12.void']}" if v else "")

    def taraf(nn, isabet, bitti, w, v) -> list:
        return [f"{k[isabet]} / {k[bitti]}" + ek(k.get(w), k.get(v)), "metin"] if oyn and k.get(nn) else BOS

    hw = k.get("hw") if oyn and sayi_mi(k.get("hw")) else None
    hl = k.get("hl") if oyn and sayi_mi(k.get("hl")) else None
    mx = max(hw or 0, hl or 0)
    ucret = BOS
    if oyn and sayi_mi(k.get("ucretP1x")):
        # X198: rol BASILAN −$ değerden (sente sıfır «$0.00» soluk; ham `ucretP1x > 0` değil).
        ucret = para(-k["ucretP1x"])
    return {
        "rozet": f"{n} / {HEDEF}" if n is not None else "—",
        "tutmaKazanc": [mmss(hw), "metin"] if hw is not None else BOS,
        "tutmaKayip": [mmss(hl), "metin"] if hl is not None else BOS,
        "kazancSayisi": tur_sayisi(k.get("w")) if oyn else "—",
        "kayipSayisi": tur_sayisi(k.get("l")) if oyn else "—",
        "cubuk": [round(hw / mx, 3) if mx and hw else 0, round(hl / mx, 3) if mx and hl else 0],
        "oran": kat(k.get("oran")) if oyn else BOS,
        "elle": [f"{k['h']} / {n}", "metin"] if oyn and sayi_mi(k.get("h")) else BOS,
        "elleKazancTp": taraf("hwN", "hwTp", "hwBitti", "hwIzleniyor", "hwVoid"),
        "elleKayipSl": taraf("hlN", "hlSl", "hlBitti", "hlIzleniyor", "hlVoid"),
        "net": para(k.get("netP1x")) if oyn else BOS,
        "ucretEtiketi": en["sk.train.p12.ucretYuzde"].replace("%@", "0.1%"),
        "ucret": ucret,
        "defter": defter,
        "acikSatir": acik_sira,
        "altSatir": " ".join(alt) if alt else None,
        "bekleme": (en["sk.train.p01.karakter.bekliyor"].replace("%@", str(HEDEF)) + "\n"
                    + en["sk.train.p01.karakter.sayac"].replace("%1$@", str(int(n or 0))).replace("%2$@", str(HEDEF)))
        if acik and not k.get("cumle") else None,
    }


def yol(o, y: str):
    for p in re.findall(r"[^.\[\]]+|\[\d+\]", y):
        o = o[int(p[1:-1])] if p.startswith("[") else o[p]
    return o


def davranis(yasa: dict[str, list[str]], k12: str, en: dict[str, str], cogul: dict) -> int:
    saf = blok(k12, "P12-SAF")
    if saf is None:
        yasa["V1"].append("P12-SAF (SKP12Karnesi) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P12-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {y: [] for y in B536.YASALAR}
    kesim = B536.kesim(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"] or ["kesim kurulamadı"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p12b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
        (Path(d) / "saf.swift").write_text("import Foundation\n" + saf, encoding="utf-8")
        cikti = Path(d) / "p"
        rol = [] if B536.ROL_SUNUM in DEFTER.CEKIRDEK else [B536.ROL_SUNUM]
        kaynaklar = [Path(d) / "kesim.swift", DEFTER.SUNUM, *DEFTER.CEKIRDEK, *rol, B536.BOLGE_SUNUM, B536.EK, Path(d) / "saf.swift", PROBE]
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
        k = subprocess.run([str(cikti), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"]), str(STRINGSDICT["en"]), str(STRINGSDICT["tr"]), ",".join(AYNA_ALANLARI)],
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
    esit("fikstür oranlı · oransız (hepsi kazanç / hepsi kayıp) · elle yok · elle hepsi defteri taşır",
         [True, True, True, True], [any(k.get("oran") is not None for k in kk.values()), any(k["n"] and k.get("oran") is None for k in kk.values()),
                                    any(k["n"] and k["h"] == 0 for k in kk.values()), any(k["n"] and k["h"] == k["n"] for k in kk.values())])
    esit("fikstür izleme durumlarını taşır (çözülen TP · SL · izleniyor 1 · izleniyor > 1 · VOID)", [True] * 5,
         [any(k["hwTp"] for k in kk.values()), any(k["hlSl"] for k in kk.values()), any(k["izleniyor"] == 1 for k in kk.values()),
          any(k["izleniyor"] > 1 for k in kk.values()), any(k["hwVoid"] + k["hlVoid"] for k in kk.values())])
    for x in durumlar:
        ad = x["ad"]
        b = kahin(x["karne"], x["durum"] == "ACIK", en, cogul["en"])
        gx = next((y for y in g["en"] if y["ad"] == ad), None)
        if gx is None:
            yasa["D"].append(f"{ad}: probe cevabı yok")
            continue
        for alan, v in b.items():
            esit(f"EN {ad} {alan}", v, gx[alan])
        esit(f"EN {ad} defter tam {HEDEF} satır", HEDEF, len(gx["defter"]))
        # PROGRESS kartı (§4 S4 · d1 K9): Server alt kümesi (hwN/hlN yok) tam karneyle AYNI ayna satırlarını verir.
        for alan in AYNA_SATIRLARI:
            esit(f"EN {ad} PROGRESS {alan} = karne", gx[alan], gx["progress"][alan])
        # Öğretmen cümlesinin katalog satırları: yalnız izleniyor varken bir satır, EN çoğul dalı gerçek sayıdan.
        esit(f"EN {ad} katalog cümlesi (train:p12.cumle.izleniyor)", [EN_COGUL[ad]] if ad in EN_COGUL else [], gx["katalog"])
    for ad, alanlar in TR_ELLE.items():
        gx = next((y for y in g["tr"] if y["ad"] == ad), None)
        for y, v in alanlar.items():
            yy = y.replace("katalog[4]", "katalog[0]")
            try:
                esit(f"TR {ad} {y}", v, yol(gx, yy))
            except (KeyError, IndexError, TypeError):
                yasa["D"].append(f"TR {ad} {y}: probe cevabında yok")
    bz = g["bozuk"]
    esit("bozuk: n metin → rozet «—», açık tur gelen kapanış sayısının bir sonrası (2 geçerli satır → 3.)", ["—", 3], [bz["rozet"], bz["acikSatir"]])
    esit("bozuk: tanınmayan res «—» · süre metin «—» · NET yok «—» · SONRA «—»", [["1", "soluk"], BOS, BOS, BOS, BOS], bz["defter"][0])
    esit("bozuk: HAND + tanınmayan `sonra` «—» (uydurma seviye yok) · NET 0 «$0.00» soluk",
         [["2", "soluk"], ["HAND", "veri"], ["1:01", "metin"], ["$0.00", "soluk"], BOS], bz["defter"][1])
    esit("bozuk: dev `i` (1e12) ve kesirli `i` düşer, defter hedefi aşmaz", HEDEF, len(bz["defter"]))
    esit("bozuk: n yok → ayna «—», çubuk boş, FEE etiketi oran yoksa «—»", [BOS, BOS, [0, 0], "FEE · —"],
         [bz["elle"], bz["net"], bz["cubuk"], bz["ucretEtiketi"]])
    esit("hedefsiz: yalnız gelen satırlar + açık tur (n + 1); rozet hedefsiz «n»", [3, 3, "2"],
         [len(g["hedefsiz"]["defter"]), g["hedefsiz"]["acikSatir"], g["hedefsiz"]["rozet"]])
    esit("dev hedef `azamiSatir` (100) ile sınırlı", 100, g["devHedef"])
    esit("X198 kesirli ücret/net «$0.00» soluk · bir sent zarar", [["$0.00", "soluk"], ["$0.00", "soluk"], ["-$0.01", "zarar"]], g["kesirli"])
    esit("giriş anı yoksa açık satırın süresi «—» (uydurma süre yok)",
         [["1", "soluk"], ["open", "veri"], BOS, ["…", "soluk"], BOS], g["girissizAcik"])
    esit("acikSirasi: n + 1 · n yoksa kapanan + 1 · hedef doluysa yok · son satır · dev n yok", [5, 4, None, 10, 1], g["sira"])
    esit("gecenSaniye: dev aralık üst sınırda (tuzak yok) · negatif 0 · aşağı yuvarlar", [1_000_000_000, 0, 12], g["sure"])
    esit("tutma süresi: dev ms üst sınırda · negatif 0 · aşağı yuvarlar", ["277777:46:40", "0:00", "0:59"], g["tutmaUc"])
    return vaka


def kablo(yasa: dict[str, list[str]], k12: str, kok: Path | None) -> None:
    kk = yorumsuz(oku(KALIP_KARNE, yasa))
    ka = yorumsuz(oku(KARNE, yasa))
    if not re.search(r'case "P12":\s*SKP12Karnesi\(karne: karne, hedef: hedefTur, seferAcik: seferAcik, bitenTur: bitenTur,\s*'
                     r'acikVar: p11Acik != nil, acikGirisMs: p11Acik\?\.girisMs, ucretOrani: ucretOrani\)', kk):
        yasa["K"].append('SKKalipKarnesi `case "P12"` → SKP12Karnesi(karne:hedef:seferAcik:bitenTur:acikVar:acikGirisMs:ucretOrani:) yok')
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P12"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P12 taşımıyor (karne bölümü çizilmez)")
    pa = re.search(r"private var p11Acik: SKP11KarneSunum\.AcikTur\? \{(.*?)\n    \}", ka, re.S)
    pas = pa.group(1) if pa else ""
    if not pas or '["P11", "P12"].contains(' not in pas or "t.sira" in pas or "sira:" in pas:
        yasa["K"].append("SKKarne.p11Acik P12'yi taşımıyor ya da `tur.sira` okuyor (VOID sıra harcar: açık tur n + 1'e konur)")
    saf = dizesiz(yorumsuz(blok(k12, "P12-SAF") or ""))
    if re.search(r"\.sira\b|\bsira ==|a\.sira", saf):
        yasa["K"].append("saf blok açık turun yerini `sira`dan alıyor (n + 1 değil)")
    if "let satirSayisi = hedef.map { min(max($0, 0), azamiSatir) }" not in saf:
        yasa["K"].append("defter satır sayısı hedefle (ve `azamiSatir`la) sınırlı değil")
    # Gerekçeli aritmetik istisnaları — her biri TEK yerde; başka işlem yok (KARAR 61).
    istisna = {"min(x / enBuyuk, 1)": "çubuk (gösterim istisnası)", "max(ms, 0) / 1000": "tutma ms → sn",
               "(simdiMs - girisMs) / 1000": "geçen süre", "let sira = k + 1": "açık sıra n + 1", "$0 * 10_000": "FEE → bps"}
    kalan = saf
    for e, ad in istisna.items():
        if saf.count(e) != 1:
            yasa["K"].append(f"istisna `{e}` ({ad}) tek yerde değil ({saf.count(e)} kez)")
        kalan = kalan.replace(e, "x")
    # Biçim birleştirmeleri (dize + dize, dizi + dizi) aritmetik değildir: `+ " / " +` · `+= " · "` · `] + Array(`.
    kalan = re.sub(r'\+\s*""\s*\+|\+=\s*""\s*\+|\+\s*""|\]\s*\+\s*Array\(repeating: bos, count: 4\)', "x", kalan)
    if re.search(r"[\w)\]]\s*[/*]\s*[\w(]|[\w)\]]\s+[-+]\s+[\w(]|\.reduce\(|\.filter\(|\+=|-=", kalan):
        yasa["K"].append("saf blokta istisna dışı aritmetik/sayma var (KARAR 61: sayılar karneden, istemci yalnız biçimler)")
    # Ayna = PROGRESS kartının bileşeni (§4 S4): görünüm aynayı saf katmandan alır, kendi kartını kurmaz.
    if "SKP12Aynasi(ayna: SKP12KarneSunum.ayna(karne, hedef: hedef, ucretOrani: ucretOrani, soz: .uygulama))" not in k12:
        yasa["K"].append("SKP12Karnesi aynayı `SKP12Aynasi(ayna: SKP12KarneSunum.ayna(...))` ile çizmiyor (tek bileşen)")
    # PROGRESS kartı (§4 S4): `SKTrainIlerleme` aynayı AYNI bileşenle (`SKP12Aynasi` ← `SKP12KarneSunum.ayna`) üst düzey
    # `kayipAynasi`ndan çizer; DTO → sözlük alan alan (Server ayna alanlarının hepsi, adı aynı); FEE · N dersin sabitlerinden.
    il = yorumsuz(oku(ILERLEME, yasa))
    if not re.search(r"if let a = v\.ilerleme\.kayipAynasi \{.*?SKP12Aynasi\(ayna: SKP12KarneSunum\.ayna\(a\.karne, hedef: v\.p12Hedef, "
                     r"ucretOrani: v\.p12Ucret, soz: \.uygulama\)\)", il, re.S):
        yasa["K"].append("SKTrainIlerleme PROGRESS ayna kartı `kayipAynasi` → SKP12Aynasi(SKP12KarneSunum.ayna(a.karne…)) değil (tek bileşen)")
    if 'p12Ucret: p12?.sabitler["FEE"]?.deger.sayi' not in il or 'p12?.sabitler["N"]' not in il:
        yasa["K"].append("PROGRESS ayna kartının FEE · N'si dersin sabitlerinden değil")
    mo = yorumsuz(oku(MODELLER, yasa))
    km2 = re.search(r"extension SKTrainKayipAynasiDTO \{(.*?)\n\}", mo, re.S)
    eslenen = set(re.findall(r'\("([A-Za-z0-9]+)", \1\)', km2.group(1))) if km2 else set()
    if eslenen != set(AYNA_ALANLARI):
        yasa["K"].append(f"SKTrainKayipAynasiDTO.karne Server ayna alanlarını birebir taşımıyor (eksik {sorted(set(AYNA_ALANLARI) - eslenen)} · fazla {sorted(eslenen - set(AYNA_ALANLARI))})")
    if km2 and re.search(r"[\w)\]]\s*[-+*/]\s*[\w(]", dizesiz(km2.group(1)).replace("Double(v)", "x")):
        yasa["K"].append("SKTrainKayipAynasiDTO.karne aritmetik yapıyor (yalnız alan taşır)")
    # 375 fikstürü = Server çıktısı (üreteç bayt bayt) · ölçüm kökü `-sk_p12_375` oturumsuz.
    try:
        import importlib.util
        spec = importlib.util.spec_from_file_location("p12_375_uretec", URETEC)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        mod.KARNE = FIKSTUR
        beklenen = mod.swift()
    except Exception as e:  # noqa: BLE001
        yasa["V1"].append(f"375 fikstür üreteci koşmadı: {e}")
        beklenen = None
    if beklenen is not None and oku(FIKSTUR_SWIFT, yasa) != beklenen:
        yasa["K"].append("SKP12GenislikFiksturu Server çıktısından (`sk_p12_karne_fikstur.json`) üretilmiş hâliyle aynı değil (elle düzenleme)")
    # Ders kartı «MIRROR IN · TRAIN › PROGRESS» (S-P12-3): satır Server'ın `aynaYeri`'nden (ders kimliğinden DEĞİL), yalnız
    # `'ilerleme'` iken; iki söz Server kataloğundan; kart gövdesi satırı tek fonksiyondan çizer; fikstürün kartı Server'ın.
    dk = yorumsuz(oku(TRAIN / "SKDersKarti.swift", yasa))
    fn = re.search(r"static func aynaYeriSatiri\(_ kart: SKTrainDersKartiDTO\) -> \(etiket: String, deger: String\)\? \{(.*?)\n    \}", dk, re.S)
    fs = fn.group(1) if fn else ""
    if 'guard kart.aynaYeri == "ilerleme" else { return nil }' not in fs or '"sk.train.kart.aynaYeri"' not in fs \
            or '"sk.train.kart.aynaYeri.deger"' not in fs or re.search(r"kart\.id|\"P12\"", fs):
        yasa["K"].append("SKDersKarti.aynaYeriSatiri `aynaYeri == \"ilerleme\"` + iki katalog sözüyle değil (ya da ders kimliğine bakıyor)")
    if "if let a = Self.aynaYeriSatiri(kart) {\n                SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlMetin)" not in dk:
        yasa["K"].append("ders kartı gövdesi «MIRROR IN» satırını `aynaYeriSatiri`ndan çizmiyor")
    fk = json.loads(FIKSTUR.read_text(encoding="utf-8")).get("kart", {})
    if [fk.get("en", {}).get("aynaYeri"), fk.get("tr", {}).get("aynaYeri")] != ["ilerleme", "ilerleme"]:
        yasa["K"].append("fikstürün P12 kartı (Server `dersKarti`) `aynaYeri: 'ilerleme'` taşımıyor")
    if 'p.append(P(ad: "dersKarti", kap: .oynatici, gorunum: AnyView(SKDersKarti(kart: kart) {})))' not in oku(OLCUM, yasa):
        yasa["K"].append("375 ölçümü ders kartını (gerçek bileşen) ölçmüyor")
    ac = yorumsuz(oku(UYG / "Coordinators/AppCoordinator.swift", yasa))
    if "if SKP12GenislikOlcumu.acik {" not in ac or "UIHostingController(rootView: SKP12GenislikOlcumu())" not in ac:
        yasa["K"].append("375 ölçüm kökü `-sk_p12_375` AppCoordinator'da oturumsuz değil")
    # Öğretmen cümlesinin katalog çoğulu: iOS kümesi = Server `cogul` ∩ `p12Cumleleri`nin `train:` satırları.
    km = re.search(r"static let cogulKatalog: Set<String> = \[([^\]]*)\]", ka)
    ios = set(re.findall(r'"([^"]+)"', km.group(1))) if km else set()
    if "if cogulKatalog.contains(anahtar) { return AppLocale.cogul(tablo: nil, anahtar, args) }" not in ka \
            or "return katalog(k, d.map { Self.bicim($0, dil: dil) } + [Int(n)])" not in ka:
        yasa["K"].append("SKCumleSatiri katalog çoğulu bağlı değil (`metin` p1'i eklemiyor ya da `katalogdan` AppLocale.cogul'a gitmiyor)")
    if kok is None:
        return
    man = json.loads(oku(kok / "src/content/sk/index.json", yasa) or "{}").get("i18n", {}).get("cogul", {})
    sc = oku(kok / "src/features/sk-train/sonuc.cumlesi.ts", yasa)
    cumle = set(re.findall(r"satir\('(train:[A-Za-z0-9.]+)'", sc))
    srv = {"sk.train." + a[len("train:"):] for a in cumle if a in man}
    if not srv:
        yasa["V1"].append("Server cümle katalog çoğulu bulunamadı (sonuc.cumlesi.ts × index.json cogul)")
    elif ios != srv:
        yasa["K"].append(f"SKCumleSatiri.cogulKatalog {sorted(ios)} ≠ Server cümle çoğulları {sorted(srv)}")
    if any(v != "p1" for a, v in man.items() if a in cumle):
        yasa["K"].append("Server cümle çoğulunun sayısı p1 değil (iOS p1'in ham değerini geçirir)")


def sozluk(yasa: dict[str, list[str]], k12: str, kok: Path | None) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    anahtarlar = set(re.findall(r'"(sk\.train\.[A-Za-z0-9.]+)"', k12)) | {"sk.train.kart.aynaYeri", "sk.train.kart.aynaYeri.deger"}
    if set(re.findall(r'\bsoz\.cogul\(\s*"(sk\.train\.[A-Za-z0-9.]+)"', k12)) != {"sk.train.p12.turSayisi", "sk.train.p12.kalan"}:
        yasa["S"].append("karnenin çoğul okunan anahtar kümesi [p12.turSayisi, p12.kalan] değil")
    for a in sorted(anahtarlar - set(COGULLAR)):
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
        for a in sorted(anahtarlar - set(COGULLAR)):
            s = a[len("sk.train."):]
            if s not in c:
                yasa["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan anahtar, A4)")
            elif re.sub(r"\{\{p(\d)\}\}", lambda m: "%@" if c[s].count("{{") == 1 else f"%{m.group(1)}$@", c[s]) != loc.get(a):
                yasa["S"].append(f"{a} {d} aynası Server kataloğundan farklı")
        for a in COGULLAR:
            n = sd[d].get(a, {}).get("n", {})
            for b in ("one", "other"):
                v = re.sub(r"\{\{p(\d)\}\}", r"%\1$@", c.get(f"{a[len('sk.train.'):]}_{b}", ""))
                if not n.get(b) or v != n.get(b):
                    yasa["S"].append(f"{a} {d} {b} stringsdict aynası Server `_{b}`dan farklı ya da yok")
    return len(anahtarlar | set(COGULLAR))


def sunucu(yasa: dict[str, list[str]], kok: Path | None) -> None:
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    tp = oku(kok / "src/features/sk-train/kalip/tp-sl-tur.ts", yasa)
    il = oku(kok / "src/features/sk-train/ilerleme.service.ts", yasa)
    kr = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    if not (tp and il and kr):
        return
    m = re.search(r"export function p12Karne\(.*?\n\}", tp, re.S)
    pk = m.group(0) if m else ""
    for a in ("n, w: W.length, l: L.length, hw, hl, oran:", "h: H.length, hwN: HW.length, hlN: HL.length,", "hwTp:", "hwBitti:",
              "hwIzleniyor:", "hwVoid:", "hlSl:", "hlBitti:", "hlIzleniyor:", "hlVoid:", "izleniyor:", "ucretP1x:", "netP1x:", "void:",
              "kalan: Math.max(0, sayiSabiti(s, 'N') - n),",
              "turlar: satirlar.map((y, i) => ({ i: i + 1, res: y.x.res, sureS: sayi(y.x.sureS), netP1x: y.x.pnl, sonra: sonra(y), sonraMs:"):
        if a not in pk:
            yasa["R"].append(f"p12Karne `{a}` yok")
    if "t.durum === 'KAPANDI'" not in pk:
        yasa["R"].append("p12Karne turlar[] yalnız KAPANDI değil (n + 1 kuralı buna dayanır)")
    if "puan" in pk:
        yasa["R"].append("p12Karne `puan` taşıyor (d1 K3: P12 puansız)")
    am = re.search(r"const AYNA_ALANLARI = \[([^\]]*)\] as const", il)
    if not am or tuple(re.findall(r"'([A-Za-z0-9]+)'", am.group(1))) != AYNA_ALANLARI:
        yasa["R"].append("Server `AYNA_ALANLARI` nöbetin listesiyle aynı değil (PROGRESS alt kümesi kayar)")
    if "hwN" in (am.group(1) if am else ""):
        yasa["R"].append("Server ayna alt kümesi artık `hwN` taşıyor — PROGRESS «biri > 0» kuralı gereksiz, kaldır")
    if "kayipAynasi: kayipAynasi(seferler)," not in il or "dersId === 'P12' && s.durum === 'BITTI'" not in il:
        yasa["R"].append("ilerleme `kayipAynasi` son biten P12 seferinin karnesinden değil (K9)")
    if "if (s.izleniyor) out.push(satir('train:p12.cumle.izleniyor', { p1: sayi(s.izleniyor) }));" not in oku(kok / "src/features/sk-train/sonuc.cumlesi.ts", yasa):
        yasa["R"].append("p12Cumleleri izleniyor satırı `train:p12.cumle.izleniyor {p1}` katalog çoğulu değil")
    if not re.search(r"kartAynaYeri", kr) or "aynaYeri: z.enum(['ilerleme']).nullable().optional()," not in oku(kok / "src/features/sk-train/train.schema.ts", yasa):
        yasa["R"].append("Server kart `aynaYeri` (`'ilerleme'` | null, opsiyonel) sözleşmesi bulunamadı")
    if "kapatIstegiMs" not in tp:
        yasa["R"].append("tpSlGorunurDurum `kapatIstegiMs` taşımıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    kok = ortak_kok()
    k12 = oku(KARNE12, yasa)
    en = strings(STRINGS["en"]) if STRINGS["en"].is_file() else {}
    cogul = {}
    for d in ("en", "tr"):
        with open(STRINGSDICT[d], "rb") as fh:
            sd = plistlib.load(fh)
        cogul[d] = {a: sd.get(a, {}).get("n", {}) for a in COGULLAR}
    vaka = davranis(yasa, k12, en, cogul) if (k12 and en) else 0
    if k12:
        kablo(yasa, k12, kok)
    n = sozluk(yasa, k12, kok)
    sunucu(yasa, kok)
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — sk_p12_karne:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p12_karne:")
        for y, m in kirmizi[:40]:
            print(f"  {y}: {m}")
        return 1
    print(f"✅ sk_p12_karne: D swiftc {vaka} vaka (pilot kâhini EN {len(DURUMLAR)} durum · TR elle {sum(map(len, TR_ELLE.values()))} · "
          f"katalog çoğulu n = 1 / > 1 · bozuk alan · n + 1 · üst sınır) · K kablo + istisnalar + tek bileşen + çoğul kümesi · "
          f"S {n} anahtar · R Server S-P12-2 · PROGRESS alt kümesi = karne · 375 fikstürü · kart «MIRROR IN» satırı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
