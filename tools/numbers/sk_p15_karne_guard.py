#!/usr/bin/env python3
"""P15 KARNE NÖBETİ — iOS I-P15b (P15-PLAN §3 · kare 4 akış + seçim tabloları · kare 5 üçlü + tur karnesi · bekleme)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P15 karnesinin her satırı saf sunum katmanında (`SKP15Karnesi.swift` › `SKP15KarneSunum`, P15-SAF:BAS…SON) kurulur.
 Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter sınavının çekirdek kümesi + P15 model kesimiyle swiftc'de probe ile
 derlenir; girdi Server S-P15-2 kalıbının KENDİ karnesidir (`sk_p15_karne_fikstur.json`: `sikismaEki.karne` →
 `sikismaKarnesi` + `p15Cumleleri`, turlar kalıbın `ac`/`kararVer`/`ilerlet` geçişleriyle gerçek Binance 15m kaydından —
 boş · süren (GİT on · TERS off · GEÇ part · seçimsiz · VOID nodata) · kopuş (VOID offline, Server `voidEt` şekli) ·
 biten (6 kırılım + iki VOID sebebi, cümleli) · yalnız seçimsiz); beklenen pilot P15-T099 `renderK4` (:795-832) + `renderK5` (:847-875) kuralının BAĞIMSIZ Python kâhini
 (EN, 4 durum; sözler iOS EN kataloğundan, katalog Server'la ayrıca eşlenir) + ELLE yazılmış TR tablosu.
 Renkler iOS rol tablosundan (dersler arası rol kuralı): ücret zarar · net yön (artı `veri`, P11 emsali) · TUT/TUTTU `veri` (P03 üçlüsü) · akış on veri / off soluk / part metin
 (539 R: `.vurgu` açık tur rozetinin) — pilotun `d-fee`/`d-net` düz rengi bu yüzden alınmaz.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — akış tablosu (sayım 0 → «—», N metin · TUT kazanç · DÖN zarar) · seçim tablosu (N 0 → «—»,
     işlemsiz NET «—») · FEE `-$x` (dolum yoksa «—») · BRÜT → NET (işlem yoksa «—») · VOID `n · fee -$x` · dipnotlar
     (VOID dipnotu SEBEBE göre — pilot :828-830: offline/closed dışı → nodata, offline → kopuş; sebep bilinmiyorsa yok ·
     gri satır) · kare 5 tur bitene dek HEPSİ «—» (X29, pilot `real`: sefer sürerken ve cümle yokken; kırılım yokken de), varsa `n` · `on.n` · `tuttu` · «h/n»
     (0/0 dahil) · FEE `-$x` / `$0.00` · VOID sayısı · bekleme yalnız süren seferde ve cümlesizken, «sayılan» = Server
     `sayilan` (X27; alan 97'ye çevrilince 97 okunur) · alansız eski karne → yedek GİT + TERS + GEÇ · bozuk karne → her değer «—».
  K  KABLO — `SKKalipKarnesi` `case "P15"` → `SKP15Karnesi(karne:seferAcik:ucretOrani:)` · `varMi` P15 · defter
     `tur()` `.sikisma` → `p15Satirlari` · saf blok Foundation dışı tür taşımaz · istemcide aritmetik yok (KARAR 61) —
     gerekçeli istisnalar tek tek sayılır: ESKİ KARNE YEDEĞİ (`$0.sayilan ?? (GİT + TERS + GEÇ)`, yalnız X27 öncesi
     saklı karnede alan yokken) · oran → % (`$0 * 100`). Model `sayilan`ı isteğe bağlı çözer (`decodeIfPresent`).
  S  SÖZLÜK — dosyanın her `sk.train.*` anahtarı EN ve TR'de ve Server `train` kataloğunda, ayna birebir (A4).
  R  SUNUCU — `sikismaKarnesi` alanları (X27 `sayilan` = biten `sayilir`, şemada zorunlu int) · bitenler `tuttu` boolean (YOK dahil) · `cumle` yalnız sefer bitince ve
     sayılanlardan (`sonuc.sayilir`, `sayilir = secim !== 'YOK'` — istisnanın dayanağı) · `puan: null` · VOID sebepleri
     (`void: 'nodata'` · `KOPUS_VOID_NEDENI = 'offline'` + `voidEt` `{ void: neden, ...ayrinti }`).
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p15_karne_guard.py · Mutasyon: `sk_p15_karne_mutasyon.py`.
"""
from __future__ import annotations

import importlib.util
import json
import os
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
KARNE15 = TRAIN / "SKP15Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
PROBE = BURASI / "sk_p15_karne_probe.swift"
OLCUM11 = TRAIN / "SKP11GenislikOlcumu.swift"
PARCALAR15 = TRAIN / "SKP15GenislikParcalari.swift"
FIKSTUR_SWIFT = TRAIN / "SKP15GenislikFiksturu.swift"
# UI testi mutasyon kopyasında yoksa depodaki (fikstür emsali).
TEST11 = next((p for p in (KOK / "CryptoHighwayUITests/P11Genislik375Olcum.swift", BURASI.parents[1] / "CryptoHighwayUITests/P11Genislik375Olcum.swift") if p.is_file()), KOK / "CryptoHighwayUITests/P11Genislik375Olcum.swift")
URETEC = BURASI / "sk_p15_375_fikstur_uret.py"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p15_karne_fikstur.json", BURASI / "sk_p15_karne_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")
DURUMLAR = {"bos", "ara", "kopus", "bitti", "hepsiYok"}
# P15 model kesimi (dosya SwiftUI taşımaz ama 2 000+ satır ve başka modellere bağlı; yalnız P15 karnesinin yapıları).
P15_KESIM = ["enum SKTrainAkisSinifi", "enum SKTrainSikismaSecimi", "struct SKTrainSikismaKarnesi", "private func skP15Coz",
             "struct SKCumleSatiri", "extension SKHamJSON: Encodable, Equatable"]

BOS = ["—", "soluk"]
# ── TR elle (sayılar fikstürden elle okundu; sözler Onay TR baytları). `bitti`: 6 kırılım + VOID, cümleli.
TR_ELLE = {
    "bitti": {
        "akisBaslik": "Zorunlu akışa göre kırılım",
        "akisSutunlari": ["AKIŞ", "N", "TUT", "DÖN"],
        "akis[2]": [["KISMEN ÖLÇÜLDÜ", "metin"], ["1", "metin"], ["0", "veri"], ["1", "zarar"]],
        "secim[3]": [["SEÇİLMEDİ", "metin"], ["1", "metin"], BOS],
        "secim[1]": [["TERS", "metin"], ["2", "metin"], ["+$4,70", "veri"]],
        "ozet[0]": ["ÜCRET · %0,1", "-$7,98", "zarar"],
        "ozet[1]": ["BRÜT → NET", "-$3,46 → -$11,44", "zarar"],
        "ozet[2]": ["VOID · VERİ YOK", "2 · ücret -$1,00", "soluk"],
        "dipnotlar": ["VOID: mumlarının borsa kaydı gelmedi. Puan yok; ödenen giriş ücreti geri dönmez.",
                      "VOID: bağlantı çağrı sırasında koptu, seçim anı ölçülemedi. Puan yok.", "Gri satırlar: süre doldu. Tura sayılmaz."],
        "karne[0]": ["ZORUNLU AKIŞ · TUTTU", "0/3", "metin"],
        "karne[1]": ["AKIŞSIZ · TUTTU", "1/2", "metin"],
        "uclu[0]": ["KIRILIM", "6", "metin"],
        "karneBaslik": "Sıkışma turu",
        "bekleme": None,
    },
    "ara": {
        "beklemeAcik": "Cümle 5 sayılan kırılımdan sonra, senin kırılım ve seçimlerinle gelir.\nŞimdiye dek sayılan: 3",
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


# ── Kâhin (pilot P15-T099 `renderK4` · `renderK5`; para KESİN değer, yarım sıfırdan uzağa; iOS rol tablosu).
def para(p1x: int) -> list:
    usd = Decimal(p1x) / 100
    sent = abs(usd * 100).quantize(Decimal(1), rounding=ROUND_HALF_UP)
    govde = f"{sent / 100:,.2f}"
    if sent == 0:
        return ["$" + govde, "soluk"]
    return [("-" if usd < 0 else "+") + "$" + govde, "zarar" if usd < 0 else "veri"]


def kahin(k: dict, acik: bool, en: dict[str, str], oran: float, sebepler: list[str]) -> dict:
    A = {"on": ("sk.train.p15.akis.on", "veri"), "off": ("sk.train.p15.akis.off", "soluk"), "part": ("sk.train.p15.akis.part", "metin")}
    C = {"GIT": "sk.train.p15.secimKisa.GIT", "TERS": "sk.train.p15.secimKisa.TERS", "GEC": "sk.train.p03.gec", "YOK": "sk.train.p03.secilmedi"}
    akis = []
    for s, (a, r) in A.items():
        x = k["akis"][s]
        akis.append([[en[a], r]] + ([[str(x["n"]), "metin"], [str(x["tuttu"]), "veri"], [str(x["geriDondu"]), "zarar"]] if x["n"] > 0 else [BOS] * 3))
    secim = []
    for s, a in C.items():
        x = k["secim"][s]
        secim.append([[en[a], "metin"]] + ([[str(x["n"]), "metin"], para(x["netP1x"]) if x["netP1x"] is not None else BOS] if x["n"] > 0 else [BOS, BOS]))
    islem = any(k["secim"][s]["netP1x"] is not None for s in C)
    fee_et = en["sk.train.etiket.ucret"].replace("%@", f"{oran * 100:g}%")
    # X198: rol BASILAN −$ değerden (`para` yön rolü; sente sıfır soluk).
    ucret = para(-k["ucretP1x"]) if k["ucretP1x"] > 0 else BOS
    bn = [para(k["brutP1x"])[0] + " → " + para(k["netP1x"])[0], para(k["netP1x"])[1]] if islem else BOS
    v = k["void"]
    vh = [str(v["n"]) + (" · " + en["sk.train.p15.ucret"].replace("%@", para(-v["ucretP1x"])[0]) if v["ucretP1x"] > 0 else ""), "soluk"] if v["n"] > 0 else BOS
    void_et = en["sk.train.durum.void"]
    # Pilot :828-830: dipnot VOID SEBEBİNE göre — offline/closed dışı → nodata · offline → kopuş (plan §2.1 ara hâl 8).
    dip = (([en["sk.train.p15.void.nodata"]] if any(s not in ("offline", "closed") for s in sebepler) else [])
           + ([en["sk.train.p15.void.offline"]] if "offline" in sebepler else [])) if v["n"] > 0 else []
    dip += [en["sk.train.p15.griSatir"]] if k["secim"]["YOK"]["n"] > 0 else []
    # X29 · pilot `real` = «5'lik tur bitti»: sefer sürerken ve cümle yokken kare 5 hepsi «—»; kırılım yokken de «—».
    real = k["kirilim"] > 0 and (not acik or bool(k.get("cumle")))

    def d(x):
        return x if real else BOS
    on, off = k["akis"]["on"], k["akis"]["off"]
    uclu = [[en["sk.train.p03.uclu.kirilim"], *d([str(k["kirilim"]), "metin"])],
            [en["sk.train.p15.akis.on"], *d([str(on["n"]), "veri"])],
            [en["sk.train.p03.tuttu"], *d([str(k["tuttu"]), "veri"])]]
    karne = [[en["sk.train.p15.karne.akisTuttu"], *d([f"{on['tuttu']}/{on['n']}", "metin"])],
             [en["sk.train.p15.karne.akissizTuttu"], *d([f"{off['tuttu']}/{off['n']}", "metin"])],
             [en["sk.train.etiket.brutKisa"], *(para(k["brutP1x"]) if real and islem else BOS)],
             [fee_et, *d(para(-k["ucretP1x"]))],
             [en["sk.train.p03.tablo.net"], *(para(k["netP1x"]) if real and islem else BOS)],
             [void_et, *d([str(v["n"]), "soluk"])]]
    yedek = sum(k["secim"][s]["n"] for s in ("GIT", "TERS", "GEC"))  # X27 öncesi karne: pilot `counted()` (KARAR 9)
    sayilan = k["sayilan"]  # X27: Server alanı (fikstür Server 40cf238a çıktısı; alan zorunlu)
    bek_n = lambda n: en["sk.train.p15.karakter.bekliyor"] + "\n" + en["sk.train.p03.karakter.sayilan"].replace("%@", str(n))
    bek = bek_n(sayilan)
    return {
        "akisBaslik": en["sk.train.p15.defter.akis"],
        "akisSutunlari": [en["sk.train.p15.akisKisa.on"], "N", en["sk.train.p03.tablo.tuttu"], en["sk.train.p03.tablo.geriDondu"]],
        "akis": akis,
        "secimBaslik": en["sk.train.p15.defter.secim"],
        "secimSutunlari": [en["sk.train.p03.tablo.secim"], "N", en["sk.train.p03.tablo.net"]],
        "secim": secim,
        "ozet": [[fee_et, *ucret], [en["sk.train.p03.brutNet"], *bn], [void_et, *vh]],
        "dipnotlar": dip,
        "karneBaslik": en["sk.train.p15.karne.baslik"],
        "uclu": uclu,
        "turKarnesiBaslik": en["sk.train.p10.karne.baslik"],
        "karne": karne,
        "bekleme": bek if acik and not k.get("cumle") else None,
        "beklemeAcik": bek if not k.get("cumle") else None,
        "beklemeSunucu97": bek_n(97) if not k.get("cumle") else None,
        "beklemeEski": bek_n(yedek) if not k.get("cumle") else None,
    }


def yol(o, y: str):
    for p in re.findall(r"[^.\[\]]+|\[\d+\]", y):
        o = o[int(p[1:-1])] if p.startswith("[") else o[p]
    return o


def p15_kesim(yasa: dict[str, list[str]]) -> str | None:
    m = oku(MODELLER, yasa)
    out = []
    for imza in P15_KESIM:
        b = DEFTER.blok(m, imza)
        if not b:
            yasa["V1"].append(f"P15 model kesimi yok: `{imza}`")
            return None
        out.append(b)
    return "\n\n".join(out) + "\n"


def davranis(yasa: dict[str, list[str]], k15: str, en: dict[str, str]) -> int:
    saf = blok(k15, "P15-SAF")
    if saf is None:
        yasa["V1"].append("P15-SAF (SKP15Karnesi) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P15-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    ek = p15_kesim(yasa)
    if kesim is None or ek is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p15b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim + "\n" + ek, encoding="utf-8")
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
        k = subprocess.run([str(cikti), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"])], capture_output=True, text=True, timeout=60)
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
    esit("fikstür üç akış sınıfını, TUTTU ve GERİ DÖNDÜ'yü, seçimsizi, VOID ücretini ve kârlı/zararlı seçimi taşır",
         [True] * 6, [all(any(k["akis"][s]["n"] for k in kk.values()) for s in ("on", "off", "part")),
                      any(k["tuttu"] for k in kk.values()) and any(k["geriDondu"] for k in kk.values()),
                      any(k["secim"]["YOK"]["n"] for k in kk.values()), any(k["void"]["ucretP1x"] > 0 for k in kk.values()),
                      any((k["secim"][s]["netP1x"] or 0) > 0 for k in kk.values() for s in ("GIT", "TERS")),
                      any((k["secim"][s]["netP1x"] or 0) < 0 for k in kk.values() for s in ("GIT", "TERS"))])
    esit("fikstür iki VOID sebebini taşır: yalnız nodata · yalnız offline (Server voidEt) · ikisi birden",
         [["nodata"], ["offline"], ["nodata", "offline"]], [next(x["voidSebepleri"] for x in durumlar if x["ad"] == a) for a in ("ara", "kopus", "bitti")])
    esit("fikstür süren seferde cümle yok, biten seferde var, sayılansız bitende yok",
         [None, True, None], [kk["ara"]["cumle"], bool(kk["bitti"]["cumle"]), kk["hepsiYok"]["cumle"]])
    for x in durumlar:
        ad = x["ad"]
        b = kahin(x["karne"], x["durum"] == "ACIK", en, f["ucretOrani"], x["voidSebepleri"])
        gx = next((y for y in g["en"] if y["ad"] == ad), None)
        if gx is None:
            yasa["D"].append(f"{ad}: probe cevabı yok")
            continue
        for alan, v in b.items():
            esit(f"EN {ad} {alan}", v, gx[alan])
        esit(f"EN {ad} sebep bilinmiyorsa VOID dipnotu yok", [d for d in b["dipnotlar"] if not d.startswith("VOID")], gx["dipnotSebepsiz"])
        for anahtar, sefer in (("kare5Acik", True), ("kare5Kapali", False)):
            bk = kahin(x["karne"], sefer, en, f["ucretOrani"], [])
            esit(f"EN {ad} {anahtar} (X29: tur bitene dek «—»)", {"uclu": bk["uclu"], "karne": bk["karne"]}, gx.get(anahtar))
    for ad, alanlar in TR_ELLE.items():
        gx = next((y for y in g["tr"] if y["ad"] == ad), None)
        for y, v in alanlar.items():
            try:
                esit(f"TR {ad} {y}", v, yol(gx, y))
            except (KeyError, IndexError, TypeError):
                yasa["D"].append(f"TR {ad} {y}: probe cevabında yok")
    bz = g["bozuk"]
    hucreler = [h for s in bz["akis"] + bz["secim"] for h in s[1:]] + [[s[1], s[2]] for s in bz["ozet"] + bz["uclu"] + bz["karne"]]
    esit("bozuk karne: her değer «—» (uydurma 0 yok), FEE etiketi oran yoksa «—»", [[BOS] * len(hucreler), "FEE · —", []],
         [hucreler, bz["ozet"][0][0], bz["dipnotlar"]])
    esit("bozuk karne: bekleme sayılanı «—»", True, isinstance(g["bozukBekleme"], str) and g["bozukBekleme"].endswith(": —"))
    return vaka


def kart_kapsam(yasa: dict[str, list[str]]) -> None:
    """X20 · S-P15-K: ders kartının akış kapsam satırı yalnız Server `akisKapsam`ından (kalıp adı / ders kimliği değil),
    «—» okunamadı, iki değer + etiket katalog sözüyle, değer `rdlSoluk` (pilot `dd.soluk`), satır kartta çizilir."""
    dk = yorumsuz(oku(TRAIN / "SKDersKarti.swift", yasa))
    fn = re.search(r"static func akisKapsamSatiri\(_ kart: SKTrainDersKartiDTO\) -> \(etiket: String, deger: String\)\? \{(.*?)\n    \}", dk, re.S)
    fs = fn.group(1) if fn else ""
    if not fn or "guard let hal = SKTrainKartKapsamHali.hal(kart.akisKapsam) else { return nil }" not in fs \
            or 'case .okunamadi: deger = "—"' not in fs or '"sk.train.p15.kapsam.tam"' not in fs or '"sk.train.p15.kapsam.kismi"' not in fs \
            or '"sk.train.kart.akisKapsam"' not in fs or re.search(r"kart\.id|kart\.kalip|\"P15\"|\.sikisma", fs):
        yasa["K"].append("SKDersKarti.akisKapsamSatiri Server `akisKapsam` hâlinden + «—» + üç katalog sözüyle değil (ya da kalıba/kimliğe bakıyor)")
    if "if let a = Self.akisKapsamSatiri(kart) {\n                SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlSoluk)" not in dk:
        yasa["K"].append("ders kartı akış kapsam satırını çizmiyor ya da değer rengi pilotun `dd.soluk`u değil")
    mo = yorumsuz(oku(MODELLER, yasa))
    if "guard let o = k.olcum else { return .okunamadi }" not in mo or "return o.tam ? .tam : .kismi" not in mo or "guard let k else { return nil }" not in mo:
        yasa["K"].append("SKTrainKartKapsamHali.hal alan yok → nil · olcum null → okunamadı · tam/kısmi değil")
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    for k in ("sk.train.kart.akisKapsam", "sk.train.p15.kapsam.tam", "sk.train.p15.kapsam.kismi"):
        if k not in en or k not in tr:
            yasa["S"].append(f"`{k}` EN/TR kataloğunda yok")


def kablo(yasa: dict[str, list[str]], k15: str) -> None:
    kk = yorumsuz(oku(KALIP_KARNE, yasa))
    if not re.search(r'case "P15":\s*SKP15Karnesi\(karne: karne, seferAcik: seferAcik, ucretOrani: ucretOrani, voidSebepleri: p15VoidSebepleri\)', kk):
        yasa["K"].append('SKKalipKarnesi `case "P15"` → SKP15Karnesi(karne:seferAcik:ucretOrani:voidSebepleri:) yok')
    # Engel 1 (I-P15b iniş): VOID dipnotunun sebebi turların `sonuc.void`undan — SKKarne okur, SKKalipKarnesi geçirir.
    ka = yorumsuz(oku(TRAIN / "SKKarne.swift", yasa))
    if not re.search(r"p11Acik: p11Acik,\s*p15VoidSebepleri: p15VoidSebepleri(?:,\s*seferId: sefer\.id, p16TurYeri: p16TurYeri,\s*p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri)?\)", ka) or \
            'sefer.turlar.compactMap { $0.kalip == .sikisma && $0.durum == .void ? $0.sonuc?["void"]?.metinDegeri : nil }' not in ka:
        yasa["K"].append("SKKarne P15 VOID sebeplerini seferin turlarından okuyup karneye geçirmiyor (dipnot sebebe bakmaz)")
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P15"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P15 taşımıyor (karne bölümü çizilmez)")
    ds = yorumsuz(oku(DEFTER.SUNUM, yasa))
    if not re.search(r"if g\.kalip == \.sikisma \{\s*satirlar \+= p15Satirlari\(g\.sonuc, sozluk: soz\)", ds):
        yasa["K"].append("SKDefterSunum.tur() `.sikisma` → `p15Satirlari` bağlı değil")
    saf = dizesiz(yorumsuz(blok(k15, "P15-SAF") or ""))
    istisna = {"$0.sayilan ?? ($0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n)": "eski karne yedeği (X27 öncesi, alan yok)", "$0 * 100": "oran → %"}
    kalan = saf
    for e, ad in istisna.items():
        if saf.count(e) != 1:
            yasa["K"].append(f"istisna `{e}` ({ad}) tek yerde değil ({saf.count(e)} kez)")
        kalan = kalan.replace(e, "x")
    if "let k = SKP15KarneSunum.kur(karne, seferAcik: seferAcik, ucretOrani: ucretOrani, voidSebepleri: voidSebepleri, soz: .uygulama)" not in yorumsuz(k15):
        yasa["K"].append("SKP15Karnesi kare 5'e seferin açıklığını geçirmiyor (X29: tur bitene dek «—»)")
    if "ESKİ KARNE YEDEĞİ" not in k15:
        yasa["K"].append("eski karne yedeğinin gerekçesi kaynakta yazılı değil")
    if "HESAP İSTİSNASI" in k15:
        yasa["K"].append("`sayilan` HESAP İSTİSNASI hâlâ yazılı (X27: Server alanı var, istisna kalktı)")
    mo = yorumsuz(oku(MODELLER, yasa))
    if "let sayilan: Int?" not in mo or "sayilan = try c.decodeIfPresent(Int.self, forKey: .sayilan)" not in mo:
        yasa["K"].append("SKTrainSikismaKarnesi `sayilan`ı isteğe bağlı çözmüyor (X27 öncesi saklı karne düşer ya da alan okunmaz)")
    # Birleştirme (`+ "/" +`, `+ " → " +`, dizi `+`) ve tekli eksi (`-$0.ucretP1x`, ücret işareti) aritmetik değildir.
    kalan = re.sub(r'\+\s*""\s*\+|""\s*\+|\+\s*""|\+\s*ek\b|\+\s*tam\(|\(-\$0|\(-k|-SKTrainPara|\(-v\.', " ", kalan)
    if re.search(r"[\w)\]]\s*[/*]\s*[\w($]|[\w)\]]\s+[-+]\s+[\w($]|\.reduce\(|\.filter\(|\+=|-=", kalan):
        yasa["K"].append("saf blokta istisna dışı aritmetik/sayma var (KARAR 61: sayılar karneden, istemci yalnız biçimler)")
    # 375 pt ölçümü (I-P15b kabulü «EN+TR taşma 0»): P15 parçaları P11 ölçümüne bağlı, yalnız DEBUG, fikstür = Server çıktısı.
    o11, p15, t11 = yorumsuz(oku(OLCUM11, yasa)), oku(PARCALAR15, yasa), oku(TEST11, yasa)
    if "return p + SKP11aGenislikParcalari.parcalar() + SKP15GenislikParcalari.parcalar()" not in o11:
        yasa["K"].append("P15 parçaları 375 ölçümüne (`SKP11GenislikOlcumu.parcalar`) bağlı değil")
    if "\n#if DEBUG\n" not in p15 or not p15.rstrip().endswith("#endif"):
        yasa["K"].append("SKP15GenislikParcalari.swift baştan sona `#if DEBUG` değil")
    for ad in ("p15KarneBos", "p15KarneAra", "p15KarneBitti", "p15KarneHepsiYok", "p15Defter"):
        if f'P(ad: "{ad}"' not in p15:
            yasa["K"].append(f"375 parçası {ad} yok")
    if 'for ad in ["p15KarneBos", "p15KarneAra", "p15KarneBitti", "p15KarneHepsiYok", "p15Defter"]' not in t11:
        yasa["K"].append("P11 375 UI testi P15 parçalarının çizildiğini iddia etmiyor (sessiz düşme)")
    try:
        spec = importlib.util.spec_from_file_location("p15_375_uretec", URETEC)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        mod.KARNE = FIKSTUR
        if oku(FIKSTUR_SWIFT, yasa) != mod.swift():
            yasa["K"].append("SKP15GenislikFiksturu Server çıktısından (`sk_p15_karne_fikstur.json`) üretilmiş hâliyle aynı değil (elle düzenleme)")
    except Exception as e:  # noqa: BLE001
        yasa["V1"].append(f"375 fikstür üreteci koşmadı: {e}")
    if re.search(r"\bkazanc\b|rdlKazanc", yorumsuz(k15)):
        yasa["K"].append("P15 karnesi kazanç yeşili kullanıyor (rol kuralı: TUTTU/artı net `veri`, defter ve P03/P11 ile aynı)")
    if "case .on: return .veri" not in saf or "case .off, .bilinmeyen: return .soluk" not in saf or "case .part: return .metin" not in saf:
        yasa["K"].append("akış rolü on veri · off soluk · part metin değil (539 R: `.vurgu` açık tur rozetinin)")


def sozluk(yasa: dict[str, list[str]], k15: str, kok: Path | None) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    anahtarlar = set(re.findall(r'"(sk\.train\.[A-Za-z0-9.]+)"', k15))
    for a in sorted(anahtarlar):
        if a not in en or a not in tr:
            yasa["S"].append(f"{a} EN/TR'de yok")
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return len(anahtarlar)
    for d in ("en", "tr"):
        c = katalog(kok, d)
        loc = en if d == "en" else tr
        for a in sorted(anahtarlar):
            s = a[len("sk.train."):]
            if s not in c:
                yasa["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan anahtar, A4)")
            elif re.sub(r"\{\{p(\d)\}\}", lambda m: "%@" if c[s].count("{{") == 1 else f"%{m.group(1)}$@", c[s]) != loc.get(a):
                yasa["S"].append(f"{a} {d} aynası Server kataloğundan farklı")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]], kok: Path | None) -> None:
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    sk = oku(kok / "src/features/sk-train/kalip/sikisma.ts", yasa)
    kk = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    if not (sk and kk):
        return
    m = re.search(r"export function sikismaKarnesi\(.*?\n\}", sk, re.S)
    pk = m.group(0) if m else ""
    for a in ("t.durum !== 'VOID' && t.sonuc !== null && typeof t.sonuc.tuttu === 'boolean'", "?? 'part')", "akis: Object.fromEntries(AKIS_ANAHTARLARI",
              "secim: Object.fromEntries(SECIM_ANAHTARLARI", "netP1x: islemNet(a)", "kirilim: biten.length,", "brutP1x:", "ucretP1x: topla(biten.map(ucret)),",
              "netP1x: topla(islemler.map", "void: { n: voidler.length, ucretP1x:", "sayilan: biten.filter((r) => r.sayilir === true).length,"):
        if a not in pk:
            yasa["R"].append(f"sikismaKarnesi `{a}` yok")
    if "const SECIM_ANAHTARLARI = ['GIT', 'TERS', 'GEC', 'YOK'] as const" not in sk or "const AKIS_ANAHTARLARI = ['on', 'off', 'part'] as const" not in sk:
        yasa["R"].append("akış/seçim anahtar sırası Server'da değişti")
    ek = kk[kk.find("export function sikismaEkiKur"):] if "export function sikismaEkiKur" in kk else ""
    km = re.search(r"karne\(_s, g\) \{(.*?)\n    \},", ek, re.S)
    kb = km.group(1) if km else ""
    if "const sayilir = secim !== 'YOK'" not in sk:
        yasa["R"].append("Server `sayilir = secim !== 'YOK'` tanımı değişti (`sayilan` istisnası GİT + TERS + GEÇ sessizce sapar)")
    if "void: 'nodata'" not in sk:
        yasa["R"].append("Server P15 VOID nodata sebebi bulunamadı")
    sc = oku(kok / "src/features/sk-train/train.schema.ts", yasa)
    sm = re.search(r"export const SikismaKarnesiSemasi = z\s*\.object\(\{(.*?)\n  \}\)", sc, re.S)
    if not sm or "    sayilan: z.number().int().min(0),\n" not in sm.group(1):
        yasa["R"].append("SikismaKarnesiSemasi `sayilan` zorunlu int değil (X27)")
    ts = oku(kok / "src/features/sk-train/tur.service.ts", yasa)
    if "export const KOPUS_VOID_NEDENI = 'offline';" not in ts or "sonuc: { void: neden, ...ayrinti }" not in ts or "kismiVoid" in sk:
        yasa["R"].append("Server kopuş VOID'i `{ void: 'offline', … }` değil (fikstürün kopuş turu bu şekle dayanır)")
    if "t.sonuc?.sayilir === true" not in kb or "g.durum !== 'ACIK' && sayilan.kirilim > 0" not in kb or "puan: null" not in kb:
        yasa["R"].append("P15 karne kancası: cümle yalnız biten seferde, sayılanlardan değil ya da puan null değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    kok = ortak_kok()
    k15 = oku(KARNE15, yasa)
    en = strings(STRINGS["en"]) if STRINGS["en"].is_file() else {}
    vaka = davranis(yasa, k15, en) if (k15 and en) else 0
    if k15:
        kablo(yasa, k15)
        kart_kapsam(yasa)
    n = sozluk(yasa, k15, kok)
    sunucu(yasa, kok)
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — sk_p15_karne:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p15_karne:")
        for y, m in kirmizi[:40]:
            print(f"  {y}: {m}")
        return 1
    print(f"✅ sk_p15_karne: D swiftc {vaka} vaka (pilot kâhini EN 5 durum · TR elle {sum(map(len, TR_ELLE.values()))} · bozuk karne) · "
          f"K kablo + istisnalar + akış rolü · S {n} anahtar · R Server S-P15-2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
