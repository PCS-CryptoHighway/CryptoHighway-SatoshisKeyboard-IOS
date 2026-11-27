#!/usr/bin/env python3
"""TRAIN ROL NÖBETİ — iOS Blok 535-a (R3 §7 rol süpürmesi; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 `DENETIM-KAYIP-TRAIN-GORSEL-2026-10-28` §7: aynı rol Train ekranlarında farklı çiziliyordu (TP/ENTRY rengi, geri sayım
 eşiği dört biçim, TUTTU bir yerde renkli bir yerde soluk, karar tuşu üç ses profili + P02 çift ses), ölçüm 10-30 bulgu 1/9/10
 (P03 «HEMEN…» kesik tuş · 409 satırı iki kez · P05 BIRAK + GİRİŞ aynı fiyatta). Kurallar tek saf tabloda
 (`SKTrainRolSunum.swift`, SwiftUI'siz): bu nöbet onu swiftc'de derler, fikstürü çözdürür ve ELLE yazılmış beklenen tabloyla
 karşılaştırır (DAVRANIŞ, DEVIR-534 «Ders 10-29»: alt dize yetmez). Çağıranların tabloya bağlı olduğu ayrıca okunur.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — probe derlenir; seviye (giris veri · tp amber · sl zarar), geri sayım (kalan ≤ 60 amber, üstü/nil govde;
     sınırlar 59,9 · 60 · 60,01 · 0 · eksi), bölge (tuttu veri · geriDondu zarar), ses (basış karar; kabul + dolumlu tur
     artışı → islemAcildi, yoksa yok), hata yeri (sefer/okuma şerit · karar kart), çizgiler (P05 birak → YALNIZ birak;
     pos → giris/tp/sl rol+stil; isaret → +flag +baslangic) beklenen tabloyla birebir.
  S  SAF — `SKTrainRolSunum.swift` yalnız `import Foundation`; `Color`/`SwiftUI` geçmez.
  G  GERİ SAYIM çağıranı — Train'de her `SKM3Bicim.kalan(`/`SKM3Bicim.sure(` geri sayım metni ≤ 6 satırda
     `.foregroundStyle(SKTrainRolSunum.geriSayimRengi(` taşır (≥ 9 yer); Train'de `timeIntervalSince(…) > N ?` renk seçimi 0.
  V  SEVİYE çağıranı — Train'de `SKFiyatCizgisi(id: "train.` 0 (çizgi yalnız `SKTrainRolSunum.fiyatCizgisi`);
     `sk.terminal.tp` / `sk.terminal.sl` / ENTRY (`sk.m3.piyasa.grafik.giris`) kotasyon satırı rengi `SKTrainRolSunum.renk(…)`
     (TP/SL fiyat + net satırı da — Blok 539 G3: P02 pilotunun mint TP'sini 535-a #1 bağlar, `pnlRengi` istisnası kalktı);
     P01 kat satırı `SKTrainRolSunum.renk(.tp/.sl)`.
  B  BÖLGE çağıranı — P03 almadığın satırı sonucu soluk etiketin İÇİNE koymaz, `bolgeSonucRengi(tuttu: tuttu)` ile çizer;
     P04 durum rolü held/broken `bolgeSonucRolu` (`SKBolgeSunum`, 536-i) + `durumRengi` = `d.rol.renk` ve P03 karne tablosu `bolgeSonucRengi`.
  A  SES çağıranı — Train'de `ActionSound.action` · `ActionSound.tradeOpen` · `.successPop` (win dışı) yalnız
     `SKTrainRolGorunumu.swift`te, eşleme tam satır; oynatıcının `turAc`/`kararVer`i birer `cal(basisSesi)` + cevabın turundan `kabulSesi` (tazelemeden önce; P04 kilidi `tradeOpen`); seçim tuşları tek haptik.
  H  HATA YERİ çağıranı — oynatıcıda `hata = h` yalnız `hataYaz` içinde; `turAc`/`kararVer` `.karar`, tazele `.okuma`,
     sefer `.sefer`; P02 karar satırı tek ve her zaman çizilen sinyal kartında (teklif kartında değil).
  T  TUŞ — P03 üç karar tuşu `VStack` içinde (pilot P03-T014:26 column); sıra tablosundaki her tuşun en uzun EN+TR metni
     375 pt genişlikte (normalize s = 375/393, en kötü) `skTekSatir` tabanıyla (0,76) sığar — SF Mono ve Inter ikisinde.
     P03 ayrıca tam puntoda sığar.
  V1 VAKUM — kaynaklar/anahtarlar bulunur, sayımlar asgariyi tutar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_train_rol_535a_guard.py · Mutasyon: `sk_train_rol_535a_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
KALIP = TRAIN / "Kalip"
SAF = TRAIN / "SKTrainRolSunum.swift"
GORUNUM = TRAIN / "SKTrainRolGorunumu.swift"
DEFTER_SUNUM = TRAIN / "SKDefterSunum.swift"
OYN = TRAIN / "SKDersOynatici.swift"
PROBE = Path(__file__).resolve().parent / "sk_train_rol_535a_probe.swift"
INTER = UYG / "Fonts/inter/Inter_18pt-Bold.ttf"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "S", "G", "V", "B", "A", "H", "T", "K", "V1")

# ── D: beklenen tablo (ELLE; orkestra kararları 1–4, ölçüm bulgu 9/10) ─────────────────────────
GERI_SAYIM = [None, -5.0, 0.0, 0.5, 59.9, 60.0, 60.01, 61.0, 3600.0]
GERI_SAYIM_BEKLENEN = ["govde", "amber", "amber", "amber", "amber", "amber", "govde", "govde", "govde"]
# [kabul, kararın turunda önceki dolum, sunucu cevabındaki dolum, P04 bölge kilidi]
KABUL = [[True, 0, 1, False], [True, 1, 1, False], [True, 2, 3, False], [False, 0, 1, False], [True, 1, 0, False],
         [True, 0, 0, True], [False, 0, 0, True], [True, 0, 2, True]]
KABUL_BEKLENEN = ["islemAcildi", "-", "islemAcildi", "-", "-", "islemAcildi", "-", "islemAcildi"]
CIZGI = [
    # P05 BIRAK: sunucu giris/tp/sl de yazsa yalnız BIRAK (pilot P05-T030:493 · :504; ölçüm bulgu 10).
    {"faz": "birak", "giris": 100.0, "tp": 110.0, "sl": 95.0, "birak": 100.0, "isaret": 99.0, "baslangic": 95.0},
    {"faz": "birak", "giris": 100.0},
    {"faz": "pos", "giris": 100.0, "tp": 110.0, "sl": 95.0, "birak": 101.0, "isaret": 99.0, "baslangic": 95.0},
    {"faz": "isaret", "isaret": 99.0, "baslangic": 95.0},
    {"faz": None, "giris": 100.0, "tp": 110.0, "sl": 95.0},
]
GIR = {"id": "train.entry", "fiyat": 100.0, "rol": "veri", "stil": "duz", "baslik": "giris"}
TP = {"id": "train.tp", "fiyat": 110.0, "rol": "amber", "stil": "kesik", "baslik": "tp"}
SL = {"id": "train.sl", "fiyat": 95.0, "rol": "zarar", "stil": "noktali", "baslik": "sl"}
CIZGI_BEKLENEN = [
    [{"id": "train.birak", "fiyat": 100.0, "rol": "soluk", "stil": "noktali", "baslik": "birak"}],
    [],
    [GIR, TP, SL],
    [{"id": "train.flag", "fiyat": 99.0, "rol": "amber", "stil": "kesik", "baslik": "isaret"},
     {"id": "train.baslangic", "fiyat": 95.0, "rol": "zarar", "stil": "noktali", "baslik": "sl"}],
    [GIR, TP, SL],
]
BEKLENEN = {
    "seviye": {"giris": "veri", "tp": "amber", "sl": "zarar"},
    "esik": 60.0,
    "geriSayim": GERI_SAYIM_BEKLENEN,
    "bolge": {"tuttu": "veri", "geriDondu": "zarar"},
    "basis": "karar",
    "kabul": KABUL_BEKLENEN,
    "seritte": {"sefer": True, "okuma": True, "karar": False},
    "cizgiler": CIZGI_BEKLENEN,
}

# ── T: karar tuşu sıraları (DENETIM-OLCULEMEDI-2013 B1 listesi). Ölçü RDL `.tus` rolü: 700 · 15 · 0,20 em;
# tuş iç boşluğu `rdlTusIcBoslugu(.tus)` = 12 + aralık sol, 12 sağ; yanda ikon `.caption` kalın ≈ 13 + 6 aralık.
# (dosya, çapa anahtarı, sütun sayısı, aralık, kart iç boşluğu, ikon yanda mı, anahtarlar)
EKRAN = 375.0
OLCEK = 375.0 / 393.0   # Normalize s = min(w, h); 375 genişlikte en büyüğü w (en kötü durum)
TABAN = 0.76            # SKMetinSozlesmesi.asgariOlcek
SIRALAR = [
    ("SK/Train/Kalip/SKKalipCagri.swift", "P03 çağrı", 1, 8, 12, True, ["sk.train.p03.gir"]),
    ("SK/Train/Kalip/SKKalipCagri.swift", "P03 çağrı", 1, 8, 12, False, ["sk.train.p03.bekle", "sk.train.p03.gec"]),
    # I-P16a (P16-PLAN §3 ders 13 · 535-a T): dört yol alt alta tam genişlik, ikonsuz; TR «GERİ TEST, DEVAM» / «DİNLENME, DEVAM».
    ("SK/Train/Kalip/SKKalipItki.swift", "P16 çağrı", 1, 8, 12, False,
     ["sk.train.p16.yol.DOGRUDAN", "sk.train.p16.yol.GERI_TEST", "sk.train.p16.yol.DINLENME", "sk.train.p16.yol.BASARISIZ"]),
    # I-P17a (P17-PLAN §3 kabul I-P17a · 535-a T): taslak kartı KABUL · RET · YENİDEN alt alta tam genişlik, ikonsuz; 375 pt EN+TR.
    ("SK/Train/Kalip/SKKalipKabulRet.swift", "P17 taslak", 1, 8, 12, False,
     ["sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET", "sk.train.p17.yeniden"]),
    ("SK/Train/Kalip/SKKalipTpSlTur.swift", "P05 işaret", 2, 8, 12, True, ["sk.m3.piyasa.bilet.longAc", "sk.m3.piyasa.bilet.shortAc"]),
    ("SK/Train/Kalip/SKKalipTpSlTur.swift", "P05 işaret", 2, 8, 12, False, ["common.skip"]),
    # Brif 547: P01 tuşu `SKP01Tusu` (SKP01Parcalari) — metin hâlleri; en uzun örnek sayılarla (tur 10 · 1:48:58 ·
    # prototip `fmtDuration` saat biçimi). Yalnız START ROUND n ikonlu (basılabilir hâl).
    ("SK/Train/SKP01Parcalari.swift", "P01 aç", 1, 8, 12, True, ["START ROUND 10", "TUR 10 BAŞLAT"]),
    ("SK/Train/SKP01Parcalari.swift", "P01 hâl", 1, 8, 12, False,
     ["ROUND 10 OPEN · 1:48:58", "TUR 10 AÇIK · 1:48:58", "sk.train.p01.tus.bitti", "sk.rozet.cevrimdisi", "sk.rozet.baglaniyor"]),
    ("SK/Train/Kalip/SKKalipSinyal.swift", "P02 giriş", 1, 8, 12, True, ["sk.m3.piyasa.bilet.longAc", "sk.m3.piyasa.bilet.shortAc"]),
    # Server CHIPS 1,2,5,10,20,33 + son risk (RISK_MAX 50 · ADIM 0,5 → en uzun «%49,5»); sütun `SKKalipSinyal.cipSutunu`.
    ("SK/Train/Kalip/SKKalipSinyal.swift", "P02 risk çipi", 3, 6, 12, False, ["%49,5", "49.5%"]),
    ("SK/Arena/SKArenaOrtak.swift", "Arena", 3, 8, 12, False, ["sk.terminal.long", "sk.terminal.poz.kapat", "sk.terminal.short"]),
    ("SK/Lsa/SKLsaEkrani.swift", "LSA", 3, 8, 12, False, ["sk.terminal.long", "sk.terminal.poz.kapat", "sk.terminal.short"]),
    ("SK/Terminal/SKEmirPaneli.swift", "Terminal emir", 2, 8, 10, True, ["sk.terminal.long", "sk.terminal.short"]),
    ("NewComponents/Crypto/ProActionPanel.swift", "Pro", 2, 8, 12, True, ["sk.pro.tus.reinforce", "sk.pro.tus.attack"]),
    ("NewComponents/Crypto/ProActionPanel.swift", "Pro", 1, 8, 12, False, ["sk.pro.tus.action"]),
]
# `SKPozisyonPaneli` GÜNCELLE/KAPAT `.fixedSize(horizontal: true)` → kendi genişliği, kırpılmaz (T dışı, adıyla).


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return "\n".join(re.sub(r"(^|\s)//.*$", "", l) for l in t.splitlines())


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    if not p.is_file():
        yasa["V1"].append(f"kaynak yok: {p.relative_to(KOK) if KOK in p.parents else p}")
        return ""
    return p.read_text(encoding="utf-8")


def dengeli(t: str, i: int, ac: str = "(", kapa: str = ")") -> str:
    """t[i] == ac → eşleşen kapanışa kadar."""
    d = 0
    for j in range(i, len(t)):
        if t[j] == ac:
            d += 1
        elif t[j] == kapa:
            d -= 1
            if d == 0:
                return t[i:j + 1]
    return t[i:]


def fonksiyon(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    return dengeli(t, j, "{", "}") if j >= 0 else None


def strings(dil: str, yasa: dict[str, list[str]]) -> dict[str, str]:
    t = oku(STRINGS[dil], yasa)
    return {m.group(1): m.group(2) for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M)}


# ── D · S ────────────────────────────────────────────────────────────────────────────────────────
def probe(yasa: dict[str, list[str]], olcu: list[dict]) -> list[float] | None:
    saf = oku(SAF, yasa)
    sunum = oku(DEFTER_SUNUM, yasa)
    if not saf or not sunum:
        return None
    importlar = re.findall(r"^\s*import\s+(\w+)", saf, re.M)
    if importlar != ["Foundation"]:
        yasa["S"].append(f"SKTrainRolSunum import'ları {importlar} (yalnız Foundation)")
    if re.search(r"\b(Color|SwiftUI|View)\b", yorumsuz(saf)):
        yasa["S"].append("SKTrainRolSunum'da Color/SwiftUI/View geçiyor")
    m = re.search(r"^enum SKDefterRol\b[^{]*", sunum, re.M)
    if not m:
        yasa["V1"].append("SKDefterSunum'da `enum SKDefterRol` yok")
        return None
    rol = sunum[m.start():m.end()] + dengeli(sunum, sunum.find("{", m.start()), "{", "}")
    girdi = {"geriSayim": GERI_SAYIM, "kabul": KABUL, "cizgiler": CIZGI, "olcu": olcu}
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256((saf + rol).encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-train-rol-535a-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-rol-535a-") as d:
        if not onbellek.is_file():
            (Path(d) / "rol.swift").write_text("import Foundation\n" + rol + "\n", encoding="utf-8")
            (Path(d) / "saf.swift").write_text(saf, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "rol.swift"), str(Path(d) / "saf.swift"),
                                    str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return None
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return None
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps(girdi), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return None
    out = json.loads(k.stdout)
    for anahtar, beklenen in BEKLENEN.items():
        if out.get(anahtar) != beklenen:
            yasa["D"].append(f"{anahtar}: beklenen {json.dumps(beklenen, ensure_ascii=False)} · çıkan {json.dumps(out.get(anahtar), ensure_ascii=False)}")
    return out.get("olcu")


# ── G ────────────────────────────────────────────────────────────────────────────────────────────
def geri_sayim(yasa: dict[str, list[str]]) -> None:
    yer = 0
    for p in sorted(TRAIN.rglob("*.swift")):
        satirlar = yorumsuz(p.read_text(encoding="utf-8")).splitlines()
        for i, l in enumerate(satirlar):
            if re.search(r"SKM3Bicim\.(kalan|sure)\(", l):
                yer += 1
                pencere = "\n".join(satirlar[i:i + 7])
                if ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(" not in pencere:
                    yasa["G"].append(f"{p.name}:{i + 1} geri sayım rengi tablodan değil")
            if re.search(r"foregroundStyle\(.*timeIntervalSince\(.*\)\s*[<>]=?\s*\d", l):
                yasa["G"].append(f"{p.name}:{i + 1} geri sayım eşiği elle: {l.strip()[:90]}")
    if yer < 9:
        yasa["V1"].append(f"Train geri sayım yeri {yer} < 9")


# ── V ────────────────────────────────────────────────────────────────────────────────────────────
def seviye(yasa: dict[str, list[str]]) -> None:
    sayac = {"tp": 0, "sl": 0, "giris": 0}
    for p in sorted(TRAIN.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        # Seviye/tp-sl-tur çizgileri (P03 aralık · P04 bölge çizgileri madde 4, bu dilimde değil).
        if p != GORUNUM and re.search(r'SKFiyatCizgisi\(\s*id:\s*"train\.(entry|tp|sl|birak|flag|baslangic)"', t):
            yasa["V"].append(f"{p.name}: Train çizgisi elle kuruluyor (yalnız SKTrainRolSunum.fiyatCizgisi)")
        for m in re.finditer(r"SKKotasyonSatiri\(", t):
            cagri = dengeli(t, m.end() - 1)
            for anahtar, ad in (('"sk.terminal.tp"', "tp"), ('"sk.terminal.sl"', "sl"), ('"sk.m3.piyasa.grafik.giris"', "giris")):
                etiket = cagri.split("deger:")[0]
                if anahtar not in etiket or re.search(r'deger:\s*""\s*\)', cagri) or "SKUcretSatiri.etiket(" in etiket:
                    continue  # ücret satırı seviye değeri taşımaz (X313 G27: tutar değer sütununda, `SKUcretSatiri`)
                sayac[ad] += 1
                if f"SKTrainRolSunum.renk(.{ad})" not in cagri:
                    yasa["V"].append(f"{p.name}: {ad.upper()} kotasyon rengi tablodan değil: {' '.join(cagri.split())[:110]}")
        for m in re.finditer(r"katSatiri\(etiket:", t):
            cagri = dengeli(t, m.start() + len("katSatiri"))
            for anahtar, ad in (('"sk.terminal.tp"', "tp"), ('"sk.terminal.sl"', "sl")):
                if anahtar in cagri and f"renk: SKTrainRolSunum.renk(.{ad})" not in cagri:
                    yasa["V"].append(f"{p.name}: P01 {ad.upper()} kat satırı rengi tablodan değil")
    if min(sayac.values()) < 2:
        yasa["V1"].append(f"seviye kotasyon sayımı az: {sayac}")
    cagri = oku(KALIP / "SKKalipCagri.swift", yasa)
    if "SKTrainRolSunum.seviyeCizgisi(.giris" not in cagri:
        yasa["V"].append("P03 GİRİŞ çizgisi SKTrainRolSunum.seviyeCizgisi değil")
    tpsl = oku(KALIP / "SKKalipTpSlTur.swift", yasa)
    if "R.tpSlCizgileri(faz: g.faz" not in tpsl:
        yasa["V"].append("tp-sl-tur süren tur çizgileri SKTrainRolSunum.tpSlCizgileri'nden değil")


# ── B ────────────────────────────────────────────────────────────────────────────────────────────
def bolge(yasa: dict[str, list[str]]) -> None:
    c = yorumsuz(oku(KALIP / "SKKalipCagri.swift", yasa))
    f = fonksiyon(c, "private func almadiginSatiri(") or ""
    if not f:
        yasa["V1"].append("P03 almadiginSatiri yok")
    elif re.search(r"\[[^\]]*sonucMetni[^\]]*\]", f) or ".foregroundStyle(SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu))" not in f:
        yasa["B"].append("P03 PATHS NOT TAKEN: TUTTU/GERİ DÖNDÜ soluk etikette ya da bolgeSonucRengi'siz")
    # Blok 536-i: P04 durum rolü tek tabloda (`SKBolgeSunum.swift` · `SKTrainBolgeDurumu.rol`); kart `durumRengi` onu okur.
    b = yorumsuz(oku(TRAIN / "SKBolgeSunum.swift", yasa))
    for satir in ("case .held: return SKTrainRolSunum.bolgeSonucRolu(tuttu: true)",
                  "case .broken: return SKTrainRolSunum.bolgeSonucRolu(tuttu: false)"):
        if satir not in b:
            yasa["B"].append(f"P04 durum rolü: `{satir}` yok")
    kb = fonksiyon(yorumsuz(oku(KALIP / "SKKalipBolge.swift", yasa)), "static func durumRengi(") or ""
    if " ".join(kb.split()) != "{ d.rol.renk }":
        yasa["B"].append("P04 durumRengi tek tablodan (`d.rol.renk`) değil")
    k = " ".join(yorumsuz(oku(TRAIN / "SKKalipKarnesi.swift", yasa)).split())
    # #458: tablo `SKDefterIzgarasi` hücreleri — TUT hücresi bolgeSonucRengi(tuttu: true), DÖN hücresi (tuttu: false).
    if not re.search(r'KB\.sayi\(r\.n\("tuttu"\)\) : "—", renk: SKTrainRolSunum\.bolgeSonucRengi\(tuttu: true\)\), '
                     r'SKDefterIzgarasi\.Hucre\(metin: var_ \? KB\.sayi\(r\.n\("geriDondu"\)\) : "—", renk: SKTrainRolSunum\.bolgeSonucRengi\(tuttu: false\)\)', k):
        yasa["B"].append("P03 karne tablosu TUTTU/GERİ DÖNDÜ sütunları bolgeSonucRengi değil")


# ── A ────────────────────────────────────────────────────────────────────────────────────────────
KARAR_TUSLARI = ('"sk.m3.piyasa.bilet.longAc"', '"common.skip"', '"sk.train.p03.gir"', '"sk.train.p03.bekle"', '"sk.train.p03.gec"',
                 '"sk.train.p16.yol.', '"sk.train.p17.okuma.', '"sk.train.p17.yeniden"')
ESLEME = ("case .karar: SFXManager.shared.playEnhanced(ActionSound.action, haptic: .light)",
          "case .islemAcildi: SFXManager.shared.playEnhanced(ActionSound.tradeOpen, haptic: .medium)")


def ses(yasa: dict[str, list[str]]) -> None:
    for p in sorted(TRAIN.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        if p == GORUNUM:
            for e in ESLEME:
                if t.count(e) != 1:
                    yasa["A"].append(f"ses eşlemesi tam satır değil: {e}")
            continue
        for desen in ("ActionSound.action", "ActionSound.tradeOpen"):
            if desen in t:
                yasa["A"].append(f"{p.name}: `{desen}` tek ses noktası dışında")
        satirlar = t.splitlines()
        for i, l in enumerate(satirlar):
            if ".successPop" in l and "ActionSound.win" not in " ".join(satirlar[max(0, i - 2):i + 1]):
                yasa["A"].append(f"{p.name}: `.successPop` win dışında: {l.strip()[:90]}")
    o = yorumsuz(oku(OYN, yasa))
    for imza in ("func turAc(", "func kararVer("):
        f = fonksiyon(o, imza)
        if f is None:
            yasa["V1"].append(f"oynatıcıda `{imza}` yok")
            continue
        if f.count("SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)") != 1 or f.count("kabulSesi(oncekiDolum:") != 1:
            yasa["A"].append(f"oynatıcı `{imza}`: basış sesi / kabul sesi tek değil")
        # 535-a d2: gövdede TEK `cal(` (basış); ek `cal(.islemAcildi)` (tazeleden önce ya da sonra) kırmızı.
        if f.count("SKTrainRolSunum.cal(") != 1:
            yasa["A"].append(f"oynatıcı `{imza}`: basış dışında ek ses çağrısı ({f.count('SKTrainRolSunum.cal(')} `cal(`)")
        # 535-a d1 DÜZELT 2: ses sunucu cevabından, tazelemeden ÖNCE (tazele düşse de çalar).
        ks, tz = f.find("kabulSesi(oncekiDolum:"), f.find("await tazele(s.id)")
        if ks < 0 or tz < 0 or ks > tz:
            yasa["A"].append(f"oynatıcı `{imza}`: kabul sesi tazelemeye bağlı")
    # Ek 4b: karar tuşunda bileşenin basış haptiği kapalı (tek profil); bileşenin varsayılanı açık (Train dışı değişmez).
    tus = yorumsuz(oku(UYG / "SK/Bilesen/SKAksiyonTusu.swift", yasa))
    if "var basisHaptigi = true" not in tus or tus.count("if haptik { SFXManager.shared.haptic(.medium) }") != 2 \
            or "SFXManager.shared.haptic(.medium)\n" in tus.replace("if haptik { SFXManager.shared.haptic(.medium) }", ""):
        yasa["A"].append("SKAksiyonTusu basış haptiği parametreye bağlı değil")
    karar_tusu = 0
    for f in ("SKKalipTpSlTur.swift", "SKKalipCagri.swift", "SKKalipSinyal.swift", "SKKalipItki.swift", "SKKalipKabulRet.swift"):
        t = yorumsuz(oku(KALIP / f, yasa))
        for m in re.finditer(r"SKAksiyonTusu\(", t):
            cagri = dengeli(t, m.end() - 1)
            bas = cagri.split("ikon:")[0].split("renk:")[0]
            if any(k in bas for k in KARAR_TUSLARI):
                karar_tusu += 1
                if "basisHaptigi: false" not in cagri:
                    yasa["A"].append(f"{f}: karar tuşu bileşen haptiği açık: {' '.join(bas.split())[:80]}")
    # Brif 547: P01 tuşu SKP01Parcalari'de tek çağrı, metni saf tablodan (`etiket: metin`); haptik tek profil.
    p01 = yorumsuz(oku(UYG / "SK/Train/SKP01Parcalari.swift", yasa))
    for m in re.finditer(r"SKAksiyonTusu\(", p01):
        cagri = dengeli(p01, m.end() - 1)
        karar_tusu += 1
        if "basisHaptigi: false" not in cagri:
            yasa["A"].append("SKP01Parcalari: P01 tuşu bileşen haptiği açık")
    if karar_tusu < 11:
        yasa["V1"].append(f"Train karar tuşu {karar_tusu} < 11")
    ta = fonksiyon(o, "func turAc(") or ""
    kv = fonksiyon(o, "func kararVer(") or ""
    if "let tur = try await SKTrainServisi.ortak.turAc(" not in ta \
            or not any(b in ta for b in ("kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge)",
                                         # I-P18b: P18 okuma seçimi de tahmin kilidi; kendiliğinden kart sessiz (`akisKarti`)
                                         "kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .akis)",
                                         # I-P17a: P17 bölge kilidi de aynı ses profili
                                         "kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis)")):
        yasa["A"].append("turAc kabul sesi cevabın turuna / P04 kilidine bağlı değil")
    if "let once = s.turlar.first { $0.id == turId }?.dolumlar.count ?? 0" not in kv \
            or "let tur = try await SKTrainServisi.ortak.karar(" not in kv or "kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)" not in kv:
        # P16-PLAN §4 S8: kararda tahmin kilidi yalnız `itki` (P04 kilidi açılışta, turAc).
        yasa["A"].append("kararVer kabul sesi kararın turundaki dolum artışına / P16 tahmin kilidine bağlı değil")
    # 535-a d2: `.islemAcildi` oynatıcıda adıyla geçmez (yalnız saf `kabulSesi` döndürür); dosyada `cal(` tam 3
    # (turAc basış · kararVer basış · `kabulSesi` içindeki tek `cal(ses)`).
    if ".islemAcildi" in o or o.count("SKTrainRolSunum.cal(") != 3:
        yasa["A"].append(f"oynatıcı: `tradeOpen` kabulSesi dışından çalınabiliyor (`cal(` {o.count('SKTrainRolSunum.cal(')} · `.islemAcildi` {o.count('.islemAcildi')})")
    k = fonksiyon(o, "private func kabulSesi(") or ""
    if not re.search(r"SKTrainRolSunum\.kabulSesi\(kabul: true, oncekiDolum: oncekiDolum, sonrakiDolum: tur\.dolumlar\.count,\s*bolgeKilidi: bolgeKilidi\)", k):
        yasa["A"].append("oynatıcı kabulSesi saf kurala bağlı değil")
    # 535-a d1 DÜZELT 3: seçim tuşu (P01 kat −/+ · P02 risk çipi) tek haptik `selectionChange`.
    tps = yorumsuz(oku(KALIP / "SKKalipTpSlTur.swift", yasa))
    kat = fonksiyon(tps, "private func katTusu(") or ""
    sin = yorumsuz(oku(KALIP / "SKKalipSinyal.swift", yasa))
    cip = fonksiyon(sin, "private func riskCipleri(") or ""
    for ad, govde in (("P01 kat tuşu", kat), ("P02 risk çipi", cip)):
        if "basisHaptigi: false" not in govde or "SFXManager.shared.haptic(.selectionChange)" not in govde:
            yasa["A"].append(f"{ad}: tek haptik değil (bileşen haptiği açık ya da selectionChange yok)")


# ── H ────────────────────────────────────────────────────────────────────────────────────────────
def hata(yasa: dict[str, list[str]]) -> None:
    o = yorumsuz(oku(OYN, yasa))
    hy = fonksiyon(o, "private func hataYaz(") or ""
    if "if SKTrainRolSunum.seritte(kaynak) { hata = h }" not in hy:
        yasa["H"].append("hataYaz saf kurala bağlı değil")
    disari = o.replace(hy, "") if hy else o
    if re.search(r"(?<![\w.])(?<!let )hata\s*=(?!=)\s*(?=\S)(?!nil\b)", disari):
        yasa["H"].append("oynatıcıda `hata =` hataYaz dışında")
    for imza, kaynak in (("func turAc(", ".karar"), ("func kararVer(", ".karar"), ("private func tazele(_ id: String)", ".okuma"),
                         ("private func seferiGetir(", ".sefer"),
                         ("private func sonBitenSeferiGetir(", ".okuma")):
        f = fonksiyon(o, imza) or ""
        if not re.search(r"hataYaz\([^,]+, " + re.escape(kaynak) + r"\)", f):
            yasa["H"].append(f"oynatıcı `{imza}` hata kaynağı {kaynak} değil")
    s = yorumsuz(oku(KALIP / "SKKalipSinyal.swift", yasa))
    if s.count("if let h = kararHatasi") != 1:
        yasa["H"].append(f"P02 karar satırı {s.count('if let h = kararHatasi')} yerde (1)")
    serit = fonksiyon(s, "private var serit: some View") or ""
    if "if let h = kararHatasi" not in serit or "h.kararReddi ? .rdlZarar : .rdlSoluk" not in serit:
        yasa["H"].append("P02 karar satırı sinyal kartında değil ya da 400/409 rengi tabloya aykırı")
    # Ek 4a: okuma düşüşü yalnız şeritte (dokunulur); kalıp kartı `okumaHatasi`nin metnini çizmez.
    for f in sorted(KALIP.glob("*.swift")):
        t = yorumsuz(f.read_text(encoding="utf-8"))
        if re.search(r"let \w+ = baglam\.okumaHatasi", t):
            yasa["H"].append(f"{f.name}: oynatıcının okuma sebebi kartta ikinci kez yazılıyor")
    tur = yorumsuz(oku(TRAIN / "SKTurDurumu.swift", yasa))
    if not re.search(r"if let yenidenSor \{\s*Button \{\s*SKTrainRolSunum\.cal\(SKTrainRolSunum\.basisSesi\)\s*yenidenSor\(\)", tur) \
            or "yenidenSor: durum.okumaHatasi != nil ? { ritim += 1 } : nil" not in o:
        yasa["H"].append("şerit okuma satırı dokunulur değil (yeniden sor) ya da oynatıcı bağlamıyor")
    tz = fonksiyon(o, "private func tazele(_ id: String)") or ""
    if "if okumaHatasi != nil, hata == okumaHatasi { hata = nil }" not in tz:
        yasa["H"].append("okuma dönünce şeritteki okuma satırı düşmüyor (bayat sebep)")
    c = yorumsuz(oku(KALIP / "SKKalipCagri.swift", yasa))
    if "if let h = kararHatasi, h != .pencereKapali" not in c:
        yasa["H"].append("P03: 409 WINDOW_CLOSED tuşların yerinde VE hata satırında (çift)")


# ── T ────────────────────────────────────────────────────────────────────────────────────────────
def tus_yerlesimi(yasa: dict[str, list[str]]) -> None:
    s = oku(KALIP / "SKKalipSinyal.swift", yasa)
    if "static let cipSutunu = 3" not in s or "count: Self.cipSutunu" not in s or \
            re.search(r"HStack\([^)]*\)\s*\{\s*ForEach\(riskler", s):
        yasa["T"].append("P02 risk çipleri 3 sütunlu ızgarada değil (tablodaki sütun sayısı kaynağa bağlı değil)")
    c = oku(KALIP / "SKKalipCagri.swift", yasa)
    i = c.find('AppLocale.t("sk.train.p03.gir"')
    if i < 0:
        yasa["V1"].append("P03 gir tuşu yok")
        return
    once = c[:i]
    v, h = once.rfind("VStack("), once.rfind("HStack(")
    if v < 0 or h > v:
        yasa["T"].append("P03 karar tuşları yan yana (HStack) — pilot P03-T014:26 alt alta")
    else:
        blok = dengeli(c, c.find("{", v), "{", "}")
        if not all(k in blok for k in ('"sk.train.p03.gir"', '"sk.train.p03.bekle"', '"sk.train.p03.gec"')) or "HStack(" in blok:
            yasa["T"].append("P03 üç tuş aynı VStack'te değil")


def olcu_girdisi(yasa: dict[str, list[str]]) -> tuple[list[dict], list[tuple]]:
    en, tr = strings("en", yasa), strings("tr", yasa)
    olcu, satirlar = [], []
    for dosya, ad, n, aralik, kart, ikon, anahtarlar in SIRALAR:
        kaynak = oku(UYG / dosya, yasa)
        for a in anahtarlar:
            if a.startswith("sk.") or a.startswith("common."):
                if f'"{a}"' not in kaynak:
                    yasa["V1"].append(f"{dosya}: `{a}` çağıranda yok")
                if en.get(a) is None or tr.get(a) is None:
                    yasa["V1"].append(f"`{a}` katalogda yok")
                    continue
                # `.tus` rolü `.textCase(.uppercase)` uygulama diliyle: TR'de i → İ.
                metinler = [en[a].upper(), tr[a].replace("i", "İ").upper()]
            else:
                metinler = [a]
            for m in metinler:
                for aile in ("sfMono", "inter"):
                    olcu.append({"metin": m, "punto": 15 * OLCEK, "aralik": 0.20 * 15 * OLCEK, "aile": aile, "font": str(INTER)})
                    satirlar.append((ad, n, aralik, kart, ikon, m, aile))
    return olcu, satirlar


def tus_sigmasi(yasa: dict[str, list[str]], olculer: list[float] | None, satirlar: list[tuple], rapor: list[str]) -> None:
    if olculer is None or len(olculer) != len(satirlar):
        yasa["V1"].append("tuş ölçüsü alınamadı")
        return
    ekran_pad, ic = 12 * OLCEK, (12 + 3 + 12) * OLCEK
    for (ad, n, aralik, kart, ikon, metin, aile), w in zip(satirlar, olculer):
        yer = (EKRAN - 2 * ekran_pad - 2 * kart - (n - 1) * aralik * OLCEK) / n
        sabit = ic + ((13 + 6 * OLCEK) if ikon else 0)
        tam = w + sabit
        taban = w * TABAN + sabit
        if taban > yer:
            yasa["T"].append(f"{ad} «{metin}» ({aile}) kesilir: taban {taban:.1f} > yer {yer:.1f} pt")
        if ad == "P03 çağrı" and tam > yer:
            yasa["T"].append(f"P03 «{metin}» ({aile}) tam puntoda sığmıyor: {tam:.1f} > {yer:.1f}")
        rapor.append(f"{ad:14} {metin:20} {aile:6} tam {tam:6.1f} · taban {taban:6.1f} · yer {yer:6.1f}")


def isaret_adi(yasa: dict[str, list[str]]) -> None:
    """K (545): P05 işaret çizgisi + işaret kartı satırı tek ad: `sk.train.p05.iz.isaret` (FLAG · İŞARET);
    P02'nin «SIGNAL CLOSE» (`sk.train.p02.kural.kapanis`) P05 yüzeyinde görünmez."""
    g = yorumsuz(oku(GORUNUM, yasa))
    if "case .isaret: return AppLocale.t(\"sk.train.p05.iz.isaret\"" not in g:
        yasa["K"].append("çizgi başlığı .isaret → sk.train.p05.iz.isaret değil")
    if "p02.kural.kapanis" in g:
        yasa["K"].append("SKTrainRolGorunumu P02 «SIGNAL CLOSE» anahtarını taşıyor")
    t = yorumsuz(oku(KALIP / "SKKalipTpSlTur.swift", yasa))
    if "p02.kural.kapanis" in t:
        yasa["K"].append("P05 işaret kartı satırı P02 «SIGNAL CLOSE» anahtarında")
    if "sk.train.p05.iz.isaret" not in t:
        yasa["K"].append("P05 işaret kartı satırı sk.train.p05.iz.isaret değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    olcu, satirlar = olcu_girdisi(yasa)
    if not INTER.is_file():
        yasa["V1"].append("Inter Bold yok")
    olculer = probe(yasa, olcu)
    geri_sayim(yasa)
    seviye(yasa)
    bolge(yasa)
    ses(yasa)
    hata(yasa)
    tus_yerlesimi(yasa)
    isaret_adi(yasa)
    rapor: list[str] = []
    tus_sigmasi(yasa, olculer, satirlar, rapor)
    if "-v" in sys.argv:
        print("\n".join(rapor))
    if yasa["V1"]:
        print("⚠️ sk_train_rol_535a_guard ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"   V1 {s}")
        return 2
    kirmizi = [y for y in YASALAR if yasa[y]]
    if kirmizi:
        print(f"🔴 sk_train_rol_535a_guard — {len(kirmizi)} yasa kırmızı")
        for y in kirmizi:
            for s in yasa[y]:
                print(f"   {y} {s}")
        return 1
    print(f"✅ sk_train_rol_535a_guard — {len(YASALAR) - 1} yasa · tuş ölçüsü {len(rapor)} · çizgi fikstürü {len(CIZGI)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
