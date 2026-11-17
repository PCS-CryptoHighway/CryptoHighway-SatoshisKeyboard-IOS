#!/usr/bin/env python3
"""X417 AX1 PRO — TF 2017 son tarama 3 (aday bb93d7ef) AX1 ✗2 · ✗3 · ✗6 · ✗7 · mutasyon: x417_ax1_pro_mutasyon.py

Onay 294 kalem 1 (AX1 sınırı + XL–AX1 yüzey uyumu; DERSLER satır 241 · 244 i). Kareler `TF-2017-kanit/x417-ax1-pro/`.

✗2 Pro fiyat kartı: büyük fiyat ve 24sa değerleri iki satıra bölünüyor, CANLI / SANAL hapları iz koduyla üst üste,
   «Tümü» «Tü» kesik. Kök: `CoinValue` fiyat sütunu ile 24 saat tablosu tek `HStack`te yarışıyordu; `TimeSelect` beş
   çip ile iz kodu tek satırda. Onarım Onay 292 kalem 5 «sığmazsa alt alta», tetik ÖLÇÜM (doğal enler + aralık > en).
✗3 Pro alt bölüm: «ANAHT/AR», «AÇILA/N» (etiket sütunu sabit 52 pt) ve sekmeler kesik («Pozisy…»). Onarım: `Grid`
   etiket sütunu doğal enle (en az 52); `DoctrineSegmentedControl` ORTAK oran (Onay 294 1.d), tabanda alt alta.
✗6 Train sayaç etiketleri kesik. Onarım: `SKSigmaMerdiveni` + `SKEsitIkiliDuzen`, tabanda alt alta.
✗7 Çekmece mod seçici «SATOSHI'S KE…». Onarım: `SKKabukAnahtari` aynı kural (`DoctrineSegmentedControl.dizilim`).

  F1 FİYAT KARTI  — `CoinValue`: `FIYAT-KARTI-DIZILIM` saf karar (fiyat + aralık + tablo > kart); gövde iki dizilim
                    (`if altAltaDizilim` → `VStack` fiyat sütunu merdivenli + tablo; değilse bugünkü `HStack`); üç ölçü
                    (`fiyatDogal` · `tabloDogal` · `kartEni`); fiyat tek satır (`skTekSatir`); merdivenin `tasarsa`
                    dikey, rozetler + iz iki basamakta aynı yardımcıdan.
  A1 ARALIK SATIRI — `TimeSelect`: `ARALIK-IZ-DIZILIM` saf karar; alt alta dizilimde çip hücresi alta taşmaz (`alt: 0`),
                    kodun hücresi üstte 0 (`skIzKomsuPayi`); `TimeButtons` doğal eni yayar (`AralikSatiriDogalEni`).
  K1 KAPI KARTI   — `KeyNetworkSerit`: iki alan tek `Grid`te, etiket `.fixedSize()` + `minWidth` 52; sabit
                    `.frame(width: normalizeWidth(52)` yok.
  S1 DİLİM        — `DoctrineSegmentedControl`: `SEGMENT-ORTAK-ORAN` saf karar, yazı ve ikon `* oran`, `AnyLayout`
                    yan yana / alt alta, dilim başına `minimumScaleFactor` yok, ölçü kopyası ölçek 1.
  T1 SAYAÇ        — `SKTrainKoku.sayaclar`: `SKSigmaMerdiveni { SKEsitIkiliDuzen … } tasarsa: { VStack … }`, üç sayaç tek
                    yardımcıdan (`sayacUclusu` × 2), eksiltme yok.
  M1 MOD SEÇİCİ   — `SKKabukAnahtari`: `DoctrineSegmentedControl.dizilim` çağrısı, `skYaziOlcegi` = ortak oran,
                    `AnyLayout`, ölçü kopyası ölçek 1.
  G1 GEOMETRİ (swiftc, üç saf blok + `ORTAK-ORAN`) — L ölçüleri yan yana, AX1 ölçüleri alt alta; dilim oranı tabandan
                    küçük olmaz; sığmayan dilim alt alta düşer; ölçü dizgesi tick'te sabit (40. denetim Ş1).
  F1 ek (40. denetim Ş1) — fiyat ve tablo ölçü kopyaları CANLI değeri ölçmez: `olcuDizgesi` (rakam → «0») + fiyatta
                    `.monospacedDigit()`; tick'te ek gövde geçişi ve eşikte salınım yok.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, bloklar bulunur, swiftc koşar; okunamayan = ⚪ (rc 2).

Kök: `SK_X417_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X417_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
FIYAT = UYG / "NewComponents/Crypto/CoinValue.swift"
ARALIK = UYG / "NewComponents/Crypto/TimeSelect.swift"
CIPLER = UYG / "Components/CryptoMarket/TimeButtons.swift"
KAPI = UYG / "Components/KeyNetwork/KeyNetworkSerit.swift"
DILIM = UYG / "NewComponents/Common/DoctrineSegmentedControl.swift"
TRAIN = UYG / "SK/Train/SKTrainKoku.swift"
MOD = UYG / "SK/Kabuk/SKKabukAnahtari.swift"
SOZ = UYG / "SK/Bilgi/SKIkiKatman.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

YASALAR = {"F1": "Pro fiyat kartı sığmazsa alt alta (ölçüm)",
           "A1": "aralık satırı: iz kodu sığmazsa çiplerin altında",
           "K1": "kapı kartı etiketleri kelime ortasından bölünmez",
           "S1": "dilim kontrolü ortak oran, tabanda alt alta",
           "T1": "Train sayaçları merdiven + alt alta",
           "M1": "mod seçici ortak oran, tabanda alt alta",
           "G1": "geometri (swiftc)",
           "V1": "ölçülebilirlik"}


def kodsuz(s: str) -> str:
    """Satır yorumlarını atar (dize içi `//` korunur)."""
    out = []
    for satir in s.split("\n"):
        i, tirnak = 0, False
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                tirnak = not tirnak
            if not tirnak and satir.startswith("//", i):
                satir = satir[:i]
                break
            i += 1
        out.append(satir)
    return "\n".join(out)


def kapanis(s: str, ac: int) -> int:
    d = 0
    for k in range(ac, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return k
    return -1


def govde(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    a = s.find("{", i)
    b = kapanis(s, a)
    return s[a:b + 1] if b > 0 else None


def ham(p: Path, yasa: dict) -> str | None:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return None


def blok(s: str, ad: str, yasa: dict) -> str | None:
    m = re.search(rf"// {ad}:BAS\n(.*?)\n\s*// {ad}:SON", s, re.S)
    if not m:
        yasa["V1"].append(f"`{ad}` bloğu bulunamadı")
        return None
    return m.group(1)


def fiyat(yasa: dict, bloklar: dict) -> None:
    h = ham(FIYAT, yasa)
    if h is None:
        return
    bloklar["fiyat"] = blok(h, "FIYAT-KARTI-DIZILIM", yasa)
    s = kodsuz(h)
    b = govde(s, "var body: some View {")
    if b is None:
        yasa["V1"].append("CoinValue.body bulunamadı")
        return
    if not re.search(r"if altAltaDizilim \{\s*VStack\(alignment: \.leading[^{]*\{\s*fiyatSutunu\(merdivenli: true\)\s*"
                     r"istatistikSutunu", b):
        yasa["F1"].append("alt alta dizilim yok (fiyat sütunu merdivenli + tablo altında)")
    if not re.search(r"\} else \{\s*[^}]*HStack \{\s*fiyatSutunu\(merdivenli: false\)\s*Spacer\(\)\s*istatistikSutunu", b):
        yasa["F1"].append("yan yana dizilim bugünkü `HStack { … Spacer() … }` değil (L değişir)")
    if "Self.altAlta(fiyat: fiyatDogal, tablo: tabloDogal, kart: kartEni)" not in s:
        yasa["F1"].append("dizilim kararı üç ölçüden okunmuyor")
    for olcu in ("fiyatDogal = $0", "tabloDogal = $0", "kartEni = $0"):
        if s.count(olcu) != 1:
            yasa["F1"].append(f"ölçü yok / çift: `{olcu}`")
    ist = govde(s, "private var istatistikSutunu: some View {") or ""
    if not re.search(r"istatistikTablosu\(olcu: true\)\s*\.fixedSize\(\)", ist) or "istatistikTablosu(olcu: false)" not in ist:
        yasa["F1"].append("tablo ölçü kopyası kısıtsız + temsilî değil (canlı uç her tick'te yeniden ölçülür)")
    tab = govde(s, "private func istatistikTablosu(olcu: Bool) -> some View {") or ""
    if tab.count("Text(tabloDegeri(") != 3 or "olcu ? Self.olcuDizgesi(metin) : metin" not in s:
        yasa["F1"].append("tablo değerleri ölçüde temsilî dizgeden geçmiyor (3 beklenir)")
    # 40. denetim Ş1: fiyatın ölçü kopyası canlı değeri ölçmez (tick'te ek gövde geçişi + eşikte salınım).
    if not re.search(r"Text\(Self\.olcuDizgesi\(priceDigits\(price\)\)\)\s*\.font\(Self\.fiyatYazisi\)\s*"
                     r"\.monospacedDigit\(\)\s*\.fixedSize\(\)\s*\.hidden\(\)", s):
        yasa["F1"].append("fiyat ölçü kopyası canlı fiyatı ölçüyor (temsilî dizge + `.monospacedDigit()` değil)")
    fs = govde(s, "private func fiyatSutunu(merdivenli: Bool) -> some View {")
    if fs is None:
        yasa["F1"].append("`fiyatSutunu` yok")
        return
    if not re.search(r"Text\(priceDigits\(price\)\)\s*\.font\(Self\.fiyatYazisi\)\s*\.foregroundStyle\(Color\.rdlMetin\)\s*"
                     r"\.skTekSatir\(\)", fs):
        yasa["F1"].append("büyük fiyat tek satır sözleşmesinden geçmiyor (iki satıra bölünür)")
    m = fs.find("SKSigmaMerdiveni {")
    if m < 0:
        yasa["F1"].append("alt alta dizilimde üst satır `SKSigmaMerdiveni` ile kurulmuyor (hap koda biner)")
        return
    ilk_b = kapanis(fs, fs.find("{", m))
    tm = re.match(r"\s*tasarsa:\s*\{", fs[ilk_b + 1:])
    if not tm:
        yasa["F1"].append("merdivenin `tasarsa` basamağı yok")
        return
    ta = ilk_b + 1 + tm.end() - 1
    tasar = fs[ta:kapanis(fs, ta) + 1]
    ilk = fs[m:ilk_b + 1]
    if not tasar.lstrip("{ \n").startswith("VStack("):
        yasa["F1"].append("`tasarsa` dikey değil (rozetler + iz alt satıra inmeli)")
    for p in ("nabizVeDolar", "rozetlerVeIz"):
        if ilk.count(p) != 1 or tasar.count(p) != 1:
            yasa["F1"].append(f"`{p}` iki basamakta birer kez değil")
    r = govde(s, "private var rozetlerVeIz: some View {") or ""
    for p in ("SKCanliRozeti(durum: besleme)", "SKSanalDolarRozeti()", 'SKIzKodu("FKEZ4MKK")'):
        if r.count(p) != 1:
            yasa["F1"].append(f"rozet / iz eksik ya da çift: {p} (eksiltme yok)")
    if s.count('SKIzKodu("FKEZ4MKK")') != 1 or s.count('SKIzKodu("FKY52M35")') != 1:
        yasa["F1"].append("iz kodu yardımcının dışında da çiziliyor")


def aralik(yasa: dict, bloklar: dict) -> None:
    h = ham(ARALIK, yasa)
    c = ham(CIPLER, yasa)
    if h is None or c is None:
        return
    bloklar["aralik"] = blok(h, "ARALIK-IZ-DIZILIM", yasa)
    s = kodsuz(h)
    b = govde(s, "var body: some View {")
    if b is None:
        yasa["V1"].append("TimeSelect.body bulunamadı")
        return
    if "Self.altAlta(cipler: ciplerDogal, kod: kodEni, satir: satirEni)" not in s:
        yasa["A1"].append("dizilim kararı üç ölçüden okunmuyor")
    if not re.search(r"if altAltaDizilim \{.*?VStack\(alignment: \.trailing.*?TimeButtons\(.*?"
                     r"komsuPayi: AralikKomsuPayi\(ust: komsuPayi\.ust, alt: 0\)\).*?izKodu\s*"
                     r"\.environment\(\\\.skIzKomsuPayi, AralikKomsuPayi\(ust: 0, alt: komsuPayi\.alt\)\)", b, re.S):
        yasa["A1"].append("alt alta dizilim: çip hücresi alta taşar ya da kodun hücresi çiplere biner")
    if ".onPreferenceChange(AralikSatiriDogalEni.self) { ciplerDogal = $0 }" not in b:
        yasa["A1"].append("çip satırının doğal eni okunmuyor")
    if "kodEni = $0" not in s or "satirEni = $0" not in b:
        yasa["A1"].append("kod / satır eni ölçülmüyor")
    if "Color.clear.preference(key: AralikSatiriDogalEni.self, value: g.size.width)" not in kodsuz(c):
        yasa["A1"].append("`TimeButtons` çip satırının doğal enini yaymıyor")
    if s.count('SKIzKodu("MAG4JXT2")') != 1:
        yasa["A1"].append("iz kodu tek yerden çizilmiyor")


def kapi(yasa: dict) -> None:
    h = ham(KAPI, yasa)
    if h is None:
        return
    s = kodsuz(h)
    a = govde(s, "private func alan(_ etiket: String, _ deger: String) -> some View {")
    if a is None:
        yasa["K1"].append("`alan` yok")
        return
    if ".frame(width: normalizeWidth(52)" in a:
        yasa["K1"].append("etiket sütunu sabit 52 pt (AX1'de «ANAHT/AR»)")
    if not re.search(r"GridRow\(alignment: \.firstTextBaseline\)", a):
        yasa["K1"].append("alan bir `GridRow` değil (iki etiket aynı sütun eni almaz)")
    if not re.search(r"\.rdlYazi\(\.satir\)\s*\.foregroundStyle\(Color\.rdlSolukIkincil\)\s*\.lineLimit\(1\)\s*"
                     r"\.fixedSize\(\)\s*\.frame\(minWidth: normalizeWidth\(52\), alignment: \.leading\)", a):
        yasa["K1"].append("etiket doğal eninde tek satır + en az 52 değil")
    b = govde(s, "var body: some View {") or ""
    if not re.search(r"Grid\(alignment:[^\n]*\{\s*alan\(\"wayin\.key\.label\".*?alan\(\"wayin\.opens\.label\"", b, re.S):
        yasa["K1"].append("iki alan tek `Grid`te değil")


def dilim(yasa: dict, bloklar: dict) -> None:
    h = ham(DILIM, yasa)
    if h is None:
        return
    bloklar["dilim"] = blok(h, "SEGMENT-ORTAK-ORAN", yasa)
    s = kodsuz(h)
    if "minimumScaleFactor" in s:
        yasa["S1"].append("dilim adı tek tek ölçekleniyor (rol kuralı: aynı rol aynı boy)")
    d = govde(s, "private func dilimAdi(_ item: Item, secili: Bool, oran: CGFloat) -> some View {") or ""
    if ".font(.inter(normalize(12) * oran" not in d or ".font(.system(size: normalize(10) * oran" not in d:
        yasa["S1"].append("yazı ve ikon ortak oranla çarpılmıyor")
    b = govde(s, "var body: some View {") or ""
    if not re.search(r"d\.altAlta \? AnyLayout\(VStackLayout\(.*?\)\)\s*: AnyLayout\(HStackLayout\(", b, re.S):
        yasa["S1"].append("tabanda alt alta dizilim yok (`AnyLayout`)")
    if "dilimAdi(item, secili: isSelected, oran: d.oran)" not in b:
        yasa["S1"].append("çizilen ad ortak oranı almıyor")
    if not re.search(r"dilimAdi\(item, secili: true, oran: 1\)\s*\.fixedSize\(\)\s*\.hidden\(\)", b):
        yasa["S1"].append("ölçü kopyası ölçek 1 + kalın + kısıtsız değil")
    for p in (".onPreferenceChange(DilimAdiDogalEni.self) { adDogal = $0 }", "kontrolEni = $0"):
        if p not in b:
            yasa["S1"].append(f"ölçü okunmuyor: `{p}`")


def train(yasa: dict) -> None:
    h = ham(TRAIN, yasa)
    if h is None:
        return
    s = kodsuz(h)
    b = govde(s, "private func sayaclar(_ s: SKTrainHomeDTO.Sayaclar) -> some View {")
    if b is None:
        yasa["T1"].append("`sayaclar` yok")
        return
    if not re.search(r"SKSigmaMerdiveni \{\s*SKEsitIkiliDuzen\(aralik: normalizeWidth\(8\)\) \{ sayacUclusu\(s\) \}\s*\}"
                     r"\s*tasarsa: \{\s*VStack\(spacing: normalizeWidth\(8\)\) \{ sayacUclusu\(s\) \}\s*\}", b):
        yasa["T1"].append("sayaçlar merdiven (eşit üçte bir) + alt alta değil")
    u = govde(s, "private func sayacUclusu(_ s: SKTrainHomeDTO.Sayaclar) -> some View {") or ""
    for p in ('"sk.train.bolum.dersler"', '"sk.train.etiket.karneOrtalama"', '"sk.train.etiket.seri"'):
        if u.count(p) != 1:
            yasa["T1"].append(f"sayaç eksik / çift: {p} (eksiltme yok)")
    if s.count('"sk.train.etiket.karneOrtalama"') != 1:
        yasa["T1"].append("sayaç yardımcının dışında da çiziliyor")


def mod(yasa: dict) -> None:
    h = ham(MOD, yasa)
    if h is None:
        return
    s = kodsuz(h)
    if "DoctrineSegmentedControl.dizilim(dogal: adDogal, kontrol: kontrolEni" not in s:
        yasa["M1"].append("mod seçici dilim kuralını (`DoctrineSegmentedControl.dizilim`) kullanmıyor")
    if not re.search(r"d\.altAlta \? AnyLayout\(VStackLayout\(.*?\)\) : AnyLayout\(HStackLayout\(", s):
        yasa["M1"].append("tabanda alt alta dizilim yok")
    y = govde(s, "private func yaka(_ kabuk: KabukModu, oran: CGFloat) -> some View {") or ""
    if ".environment(\\.skYaziOlcegi, oran)" not in y:
        yasa["M1"].append("yaka adı ortak oranı almıyor")
    o = govde(s, "private var olcuKopyalari: some View {") or ""
    if ".environment(\\.skYaziOlcegi, 1)" not in o or ".fixedSize()" not in o or "adEnleri[kabuk] = $0" not in o:
        yasa["M1"].append("ölçü kopyası ölçek 1 + kısıtsız değil")
    if ".background { olcuKopyalari }" not in s:
        yasa["M1"].append("ölçü kopyaları çizilmiyor (oran hep 1)")


PROBE = r'''
func yaz(_ ad: String, _ ok: Bool, _ ek: String) { print("\(ok ? "OK" : "FAIL") G1\(ad) \(ek)") }
// L (402 pt, EN, kare `sonra-en-L-pro`): fiyat ≈ 146 · tablo ≈ 113 · kart ≈ 346 → yan yana.
yaz("1", !F.altAlta(fiyat: 146, tablo: 113, kart: 346), "L fiyat kartı yan yana")
// AX1 (kare `son-tarama-bb93d7ef/tr/w3-AX1-pro`): fiyat ≈ 240 · tablo ≈ 200 → alt alta.
yaz("2", F.altAlta(fiyat: 240, tablo: 200, kart: 346), "AX1 fiyat kartı alt alta")
yaz("3", !F.altAlta(fiyat: 0, tablo: 200, kart: 346), "ölçü yokken bugünkü dizilim")
yaz("4", !A.altAlta(cipler: 205, kod: 59, satir: 346), "L çip + kod yan yana")
yaz("5", A.altAlta(cipler: 250, kod: 113, satir: 346), "AX1 kod çiplerin altında")
let l = D.dizilim(dogal: 80, kontrol: 370, adet: 3, icPay: 12, aralik: 2, kapPayi: 2)
yaz("6", l.oran == 1 && !l.altAlta, "L dilim oran 1 yan yana (\(l.oran))")
let a = D.dizilim(dogal: 110, kontrol: 370, adet: 3, icPay: 12, aralik: 2, kapPayi: 2)
yaz("7", !a.altAlta && a.oran >= SKMetinSozlesmesi.asgariOlcek && a.oran < 1 && 110 * a.oran <= (366 - 4) / 3 - 24,
    "AX1 dilim ortak oranla sığar (\(a.oran))")
let k = D.dizilim(dogal: 200, kontrol: 270, adet: 2, icPay: 0, aralik: 0, kapPayi: 2)
yaz("8", k.altAlta && 200 * k.oran <= 266, "AX1 mod seçici alt alta, tam genişlikte sığar (\(k.oran))")
let o1 = F.olcuDizgesi("63.979,54"), o2 = F.olcuDizgesi("63.803,63"), o3 = F.olcuDizgesi("$34,4 Mr")
yaz("9", o1 == o2 && o1 == "00.000,00" && o3 == "$00,0 Mr", "ölçü dizgesi tick'te sabit, ayraç korunur (\(o1) · \(o3))")
'''


def geometri(yasa: dict, bloklar: dict) -> None:
    if any(bloklar.get(k) is None for k in ("fiyat", "aralik", "dilim")):
        return
    h = ham(SOZ, yasa)
    if h is None:
        return
    oran = blok(h, "ORTAK-ORAN", yasa)
    a = re.search(r"static let asgariOlcek: CGFloat = ([0-9.]+)", h)
    if oran is None or not a:
        yasa["V1"].append("sözleşme sabitleri okunamadı")
        return
    kaynak = ("import Foundation\n"
              f"enum SKMetinSozlesmesi {{\n    static let asgariOlcek: CGFloat = {a.group(1)}\n"
              "    static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, asgariOlcek]\n"
              f"{oran}\n}}\n"
              f"enum F {{\n{bloklar['fiyat']}\n}}\nenum A {{\n{bloklar['aralik']}\n}}\nenum D {{\n{bloklar['dilim']}\n}}\n"
              + PROBE)
    with tempfile.TemporaryDirectory(prefix="x417-") as t:
        src = Path(t) / "main.swift"
        src.write_text(kaynak, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")],
                               env=env, capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                e = [x for x in d.stderr.splitlines() if "error:" in x][:1]
                yasa["V1"].append(f"probe derlenmedi: {e[0][-200:] if e else d.stderr.strip()[-200:]}")
                return
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return
    n = 0
    for s in k.stdout.splitlines():
        m = re.match(r"(OK|FAIL) G1(\d+) (.*)", s)
        if not m:
            continue
        n += 1
        if m.group(1) == "FAIL":
            yasa["G1"].append(f"G1.{m.group(2)} {m.group(3)[:200]}")
    if n != 9:
        yasa["V1"].append(f"probe {n} vaka bastı (9 beklenir)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    bloklar: dict[str, str | None] = {}
    fiyat(yasa, bloklar)
    aralik(yasa, bloklar)
    kapi(yasa)
    dilim(yasa, bloklar)
    train(yasa)
    mod(yasa)
    geometri(yasa, bloklar)
    kirmizi = False
    for k, ad in YASALAR.items():
        if yasa[k]:
            print(f"{'⚪' if k == 'V1' else '🔴'} {k} {ad}:")
            for h in yasa[k]:
                print(f"     · {h}")
            kirmizi = True
        else:
            print(f"✅ {k} {ad}")
    if yasa["V1"]:
        print("x417_ax1_pro: ÖLÇÜLEMEDİ")
        return 2
    print("x417_ax1_pro: " + ("KIRMIZI" if kirmizi else "yeşil"))
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
