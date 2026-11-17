#!/usr/bin/env python3
"""X411 SON TARAMA A — TF 2017 son tarama 85860e80 (✗1 · ✗4 · ✗5) · mutasyon: x411_son_tarama_mutasyon.py

✗1 Piyasa: tutar alanına dokununca üstte boş şerit, üst çubuk ≈ 66 pt aşağıda (`son-tarama-85860e80/tr/w2-piyasa-klavye-
   ust-bos-serit.png`). Ölçüldü (SK-ork-2017, 11-17, geçici günlük): klavyeyle `Market`in dış `GeometryReader`ı 812 → 444
   pt'ye iner (alt güvenli alan 368 = klavye + yığının «Tamam» çubuğu `SKAltKapsul`); içteki ZStack / VStack yalnız
   klavyenin payını geri alıyordu, kalan 66 pt başı aşağı itiyordu (VStack 62 → 128, kaydırma kabı 1 pt). Onarım: dış kap
   da bütün alt güvenli alanı yok sayar (`.ignoresSafeArea(edges: .bottom)`); klavyeyi ekran kendisi taşır (emir
   kontrollerinin `keyboard.height` payı). Sonra: VStack 62–874, kontroller 320–524 (klavye çerçevesi 524).
✗4 Item Terminal «Limit Fiyat» kilit balonu kesik («Limit, satış tara…»): `ToastMessageView` metni `lineLimit(1)` +
   0.85 küçültme. Onarım: başlık ve mesaj sarar (`balonSatirSiniri`), küçültme yok, zemin sarılınca da köşeli hap.
✗5 Kapat onay sayfası: aynı tablonun değerleri farklı boy (adet 14 kalın, uPnL `minimumScaleFactor(0.7)` ile küçük).
   Onarım (rol kuralı, plan § 0.3): ad `.satirMetni`, değer `.buyukDeger` — tek hücre (`kapatTabloAdi` / `kapatTabloDegeri`),
   küçültme yok, satır önce değere yer verir. Pro'nun sayfası da bu gövde (X403); sözler / baytlar değişmez.

  K  KLAVYE  — `Market.body`nin dış `GeometryReader { geo in … }` kapanışını İZLEYEN ilk modifier
              `.ignoresSafeArea(edges: .bottom)` (bölge kısıtsız: `.keyboard` tek başına ölçüldü, işe yaramadı);
              içteki VStack ile ZStack `.ignoresSafeArea(.keyboard, edges: .bottom)` (iki site) ve kontrollerin alt payı `keyboard.height`
              (klavyeyi ekran taşır); X400 şart A: `basUzanir` iOS 17'de `false` (aynı `#available(iOS 18.0, *)`).
  B  BALON   — `ToastMessageView`: dosyada `lineLimit(1)` ve `minimumScaleFactor` YOK; iki `Text` de
              `.lineLimit(Self.balonSatirSiniri)` + `.fixedSize(horizontal: false, vertical: true)`; sınır ≥ 2; zemin
              katmanları `RoundedRectangle(cornerRadius: normalize(Self.balonKosesi)` (Capsule zemini yok). Rol taraması:
              `.showInAppToast` yayınını balonla çizen her host `ToastMessageView(` kurar (kendi tek satırlık balonu yok).
  R  ROL     — `SKKapatOnaySayfasi` tablosu: `minimumScaleFactor` yok; tabloda `.font(` yok; iki `.kapatTabloAdi()` iki
              `.kapatTabloDegeri(renk:`; ad = `.rdlYazi(.satirMetni)`, değer = `.rdlYazi(.buyukDeger)` + `lineLimit(1)`
              + `.fixedSize(horizontal: true, vertical: false)`; iki değer de `.layoutPriority(1)`; uPnL yaş katmanını korur
              (`.skPnlYasi(an: pnlAn` X165).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur; okunamayan = ⚪ (rc 2).

Kök: `SK_X411_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X411_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PIYASA = UYG / "View/Main/Market/Market.swift"
BALON = UYG / "NewComponents/Common/ToastMessageView.swift"
SAYFA = UYG / "View/Main/Terminal/SKKapatOnaySayfasi.swift"

YASALAR = {"K": "Piyasa klavyesi: dış kap alt güvenli alanı yok sayar",
           "B": "bilgi balonu sarar, küçültmez",
           "R": "kapat sayfası tablosu tek rol",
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
    """`s[ac] == '{'` → eşleşen `}` indeksi; yoksa -1."""
    d = 0
    for k in range(ac, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return k
    return -1


def fonksiyon(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    a = s.find("{", i)
    b = kapanis(s, a)
    return s[a:b + 1] if b > 0 else None


def klavye(yasa: dict) -> None:
    try:
        s = kodsuz(PIYASA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"Market.swift okunamadı: {e}")
        return
    govde = fonksiyon(s, "var body: some View {")
    if govde is None:
        yasa["V1"].append("Market.body bulunamadı")
        return
    i = govde.find("GeometryReader { geo in")
    if i < 0:
        yasa["V1"].append("Market.body dış GeometryReader bulunamadı")
        return
    b = kapanis(govde, govde.find("{", i))
    if b < 0:
        yasa["V1"].append("GeometryReader kapanışı bulunamadı")
        return
    sonra = govde[b + 1:].strip()
    m = re.match(r"\.(\w+)\(([^)]*)\)", sonra)
    if not m or m.group(1) != "ignoresSafeArea" or m.group(2).replace(" ", "") != "edges:.bottom":
        yasa["K"].append(f"dış GeometryReader'ı izleyen ilk modifier `.ignoresSafeArea(edges: .bottom)` değil: "
                         f"«{sonra[:60]}»")
    ic = govde[i:b]
    if ic.count(".ignoresSafeArea(.keyboard, edges: .bottom)") != 2:
        yasa["K"].append("içteki iki kap (VStack + ZStack) klavyeyi yok saymıyor "
                         f"(`.ignoresSafeArea(.keyboard, edges: .bottom)` × {ic.count('.ignoresSafeArea(.keyboard, edges: .bottom)')}, beklenen 2)")
    if not re.search(r"\.padding\(\.bottom,\s*keyboard\.height\s*>\s*0\s*\?\s*keyboard\.height\s*:", ic):
        yasa["K"].append("emir kontrollerinin alt payı `keyboard.height` değil (klavyeyi ekran taşımalı)")
    bu = fonksiyon(s, "private var basUzanir: Bool {")
    if bu is None:
        yasa["V1"].append("basUzanir bulunamadı")
    elif "guard cubukIcerikte else { return false }" not in bu or "if #available(iOS 18.0, *) { return true }" not in bu \
            or not bu.rstrip("}").rstrip().endswith("return false"):
        yasa["K"].append("X400 şart A: `basUzanir` iOS 17'de false değil")


def balon(yasa: dict) -> None:
    try:
        s = kodsuz(BALON.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"ToastMessageView.swift okunamadı: {e}")
        return
    if re.search(r"\.lineLimit\(\s*1\s*\)", s):
        yasa["B"].append("balonda `lineLimit(1)` var (söz kesilir)")
    if "minimumScaleFactor" in s:
        yasa["B"].append("balonda `minimumScaleFactor` var (balonlar ayrı puntoda)")
    m = re.search(r"static let balonSatirSiniri\s*=\s*(\d+)", s)
    if not m:
        yasa["B"].append("`balonSatirSiniri` sabiti yok")
    elif int(m.group(1)) < 2:
        yasa["B"].append(f"`balonSatirSiniri` = {m.group(1)} (< 2, söz kesilir)")
    govde = fonksiyon(s, "var body: some View {")
    if govde is None:
        yasa["V1"].append("ToastMessageView.body bulunamadı")
        return
    metinler = [m.start() for m in re.finditer(r"\bText\(", govde)]
    if len(metinler) != 2:
        yasa["B"].append(f"balonda {len(metinler)} Text (beklenen 2: başlık + mesaj)")
    for k, bas in enumerate(metinler):
        son = metinler[k + 1] if k + 1 < len(metinler) else govde.find("Spacer(", bas)
        parca = govde[bas:son if son > 0 else len(govde)]
        if ".lineLimit(Self.balonSatirSiniri)" not in parca or ".fixedSize(horizontal: false, vertical: true)" not in parca:
            yasa["B"].append(f"balon Text #{k + 1} sarmıyor (`lineLimit(Self.balonSatirSiniri)` + dikey `fixedSize`)")
    z = govde.find(".background(")
    zemin = govde[z:govde.find(".overlay(alignment: .leading)", z)] if z >= 0 else ""
    if not zemin:
        yasa["V1"].append("balon zemini bulunamadı")
    else:
        if "Capsule(" in zemin:
            yasa["B"].append("balon zemini Capsule (sarılınca köşeler metni keser)")
        if zemin.count("RoundedRectangle(cornerRadius: normalize(Self.balonKosesi)") != 3:
            yasa["B"].append("balon zemininin üç katmanı `balonKosesi` köşeli hap değil")
    # Rol taraması: `.showInAppToast` yayınını çizen her host ortak balonu kurar.
    hostlar = 0
    for p in UYG.rglob("*.swift"):
        try:
            t = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if "publisher(for: .showInAppToast)" not in t:
            continue
        if "inlineError" in t:   # ItemStageView: bant kendi satırında (balon değil, kesif-3 § 7)
            continue
        hostlar += 1
        if "ToastMessageView(" not in t:
            yasa["B"].append(f"{p.relative_to(UYG)}: `.showInAppToast` host'u ortak balonu (`ToastMessageView`) kurmuyor")
    if hostlar < 2:
        yasa["V1"].append(f"balon host'u {hostlar} (beklenen ≥ 2: SK kökü + Classic)")


def rol(yasa: dict) -> None:
    try:
        s = kodsuz(SAYFA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"SKKapatOnaySayfasi.swift okunamadı: {e}")
        return
    if "minimumScaleFactor" in s:
        yasa["R"].append("sayfada `minimumScaleFactor` var (değerlerden biri küçülür)")
    a = s.find("VStack(spacing: normalizeHeight(12)) {")
    b = s.find(".cardStyle()", a)
    if a < 0 or b < 0:
        yasa["V1"].append("tablo (VStack 12 … cardStyle) bulunamadı")
        return
    tablo = s[a:b]
    if ".font(" in tablo:
        yasa["R"].append("tabloda elle `.font(` (rol değil)")
    if tablo.count(".kapatTabloAdi()") != 2:
        yasa["R"].append(f"tabloda {tablo.count('.kapatTabloAdi()')} `.kapatTabloAdi()` (beklenen 2)")
    degerler = [m.start() for m in re.finditer(r"\.kapatTabloDegeri\(renk:", tablo)]
    if len(degerler) != 2:
        yasa["R"].append(f"tabloda {len(degerler)} `.kapatTabloDegeri(renk:` (beklenen 2)")
    for k, d in enumerate(degerler):
        son = tablo.find("Divider()", d)
        if ".layoutPriority(1)" not in tablo[d:son if son > 0 else len(tablo)]:
            yasa["R"].append(f"değer #{k + 1} satırda önce yer almıyor (`.layoutPriority(1)`)")
    if len(degerler) == 2 and ".skPnlYasi(an: pnlAn" not in tablo[degerler[1]:]:
        yasa["R"].append("uPnL değeri yaş katmanını kaybetti (X165 `.skPnlYasi(an: pnlAn`)")
    ad = fonksiyon(s, "func kapatTabloAdi(")
    dh = fonksiyon(s, "func kapatTabloDegeri(")
    if ad is None or dh is None:
        yasa["V1"].append("`kapatTabloAdi` / `kapatTabloDegeri` bulunamadı")
        return
    if ".rdlYazi(.satirMetni)" not in ad or ".font(" in ad:
        yasa["R"].append("`kapatTabloAdi` rolü `.satirMetni` değil")
    if ".rdlYazi(.buyukDeger)" not in dh or ".font(" in dh:
        yasa["R"].append("`kapatTabloDegeri` rolü `.buyukDeger` değil")
    if ".lineLimit(1)" not in dh or ".fixedSize(horizontal: true, vertical: false)" not in dh:
        yasa["R"].append("`kapatTabloDegeri` tek satır + yatay `fixedSize` değil (değer küçülür / kesilir)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    klavye(yasa)
    balon(yasa)
    rol(yasa)
    kirmizi = False
    for k, ad in YASALAR.items():
        if yasa[k]:
            isaret = "⚪" if k == "V1" else "🔴"
            print(f"{isaret} {k} {ad}:")
            for h in yasa[k]:
                print(f"     · {h}")
            kirmizi = True
        else:
            print(f"✅ {k} {ad}")
    if yasa["V1"]:
        print("x411_son_tarama: ÖLÇÜLEMEDİ")
        return 2
    print("x411_son_tarama: " + ("KIRMIZI" if kirmizi else "yeşil"))
    return 1 if kirmizi else 0


if __name__ == "__main__":
    raise SystemExit(main())
