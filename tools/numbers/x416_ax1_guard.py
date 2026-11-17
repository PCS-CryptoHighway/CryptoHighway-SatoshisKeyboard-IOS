#!/usr/bin/env python3
"""X416 AX1 — TF 2017 son tarama 3 (aday bb93d7ef) AX1 ✗1 · ✗4 · ✗5 · mutasyon: x416_ax1_mutasyon.py

Dayanak: Onay 294 kalem 1 (kök sınır AX1 + XL–AX1 yüzey uyumu; DERSLER satır 241) · DERSLER (i) 39-delta (büyük sayı
kendi rolünün çapası; satır 244) · plan § 0.3 rol kuralı.

✗4 Onay sayfası (Pro «Tümünü Kapat» / Piyasa üç tuş — tek gövde `SKKapatOnaySayfasi`): `.medium` sayfada AX1'de yığın
   sayfadan uzundu, SwiftUI açıklama satırını tek satıra sıkıştırıp kesiyordu («…güncel fiyatlard...»). Onarım emsal
   `ItemStageView.bottomPanel`: `ViewThatFits(in: .vertical) { yigin; ScrollView { yigin } }` — sığıyorsa AYNEN,
   sığmıyorsa aynı yığın kayar; satır tam sarar, söz baytı değişmez.
✗5 Cüzdan bakiyesi AX1'de L'dekinden KÜÇÜK: kart `.frame(height: normalizeHeight(240))` SABİTTİ; AX1'de etiket · mühür
   · kural satırı büyüyünce yığın 240'a sığmadı, sıkışan tek öğe `minimumScaleFactor(0.5)` taşıyan bakiye oldu. Onarım:
   kart en az 240, içerik uzunsa içeriğin boyu (`SKAsgariBoyKabi`, Layout emsali `SKOlcekliIdeal`); bakiye rolünün
   çapasıyla (32 pt → `.largeTitle`, DERSLER (i) 39-delta), `.inter(` gövde çapası değil.

  O1 ONAY SAYFASI — `SKKapatOnaySayfasi.body`: tek yığın (`let yigin = VStack(`), dönüş `ViewThatFits(in: .vertical)`
              içinde önce `yigin`, sonra `ScrollView(showsIndicators: false) { yigin }`; yığının içinde `ScrollView`
              ya da açıklamada `lineLimit` yok; üst boşluk yığının içinde (L'de piksel aynı).
  C1 CÜZDAN KARTI — `heroBalanceCard`: sabit `.frame(height: normalizeHeight(240))` YOK; `.modifier(SKAsgariBoy(boy:
              normalizeHeight(240)))` var; bakiye `.interOlcekli(normalize(32), relativeTo: .largeTitle, weight:
              .black)` (çıplak `.inter(normalize(32)` yok).
  C2 KAP       — `SKAsgariBoyKabi`: ideal boy eni koruyup boyu serbest bırakarak sorulur (`height: nil`), sonuç
              `max(boy, …)`, çocuk bulunan boyun TAMAMIYLA önerilir (Spacer doldurur).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur; okunamayan = ⚪ (rc 2).

Kök: `SK_X416_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X416_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAYFA = UYG / "View/Main/Terminal/SKKapatOnaySayfasi.swift"
CUZDAN = UYG / "View/Main/Profile/ProfileSubViews/Wallet.swift"
KAP = UYG / "Components/Common/SKAsgariBoyKabi.swift"

YASALAR = {"O1": "onay sayfası sığmazsa kayar, açıklama kesilmez",
           "C1": "cüzdan kartı içerikle uzar, bakiye rol çapasıyla",
           "C2": "asgari boy kabı içeriği sıkıştırmaz",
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


def kapanis(s: str, ac: int, a: str = "{", k: str = "}") -> int:
    d = 0
    for j in range(ac, len(s)):
        if s[j] == a:
            d += 1
        elif s[j] == k:
            d -= 1
            if d == 0:
                return j
    return -1


def govde(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    a = s.find("{", i + len(imza) - 1 if imza.endswith("{") else i)
    b = kapanis(s, a)
    return s[a:b + 1] if b > 0 else None


def oku(p: Path, yasa: dict) -> str | None:
    try:
        return kodsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return None


def sayfa(yasa: dict) -> None:
    s = oku(SAYFA, yasa)
    if s is None:
        return
    b = govde(s, "var body: some View {")
    if b is None:
        yasa["V1"].append("SKKapatOnaySayfasi.body bulunamadı")
        return
    i = b.find("let yigin = VStack(")
    if i < 0:
        yasa["O1"].append("yığın tek değerde değil (`let yigin = VStack(`) — iki dal aynı yığını göstermeli")
        return
    a = b.find("{", i)
    k = kapanis(b, a)
    yigin_govde = b[a:k + 1]
    sonrasi = b[k + 1:]
    # yığının değiştiricileri dönüşe kadar
    r = sonrasi.find("return ")
    if r < 0:
        yasa["O1"].append("dönüş bulunamadı")
        return
    degistirici, donus = sonrasi[:r], sonrasi[r:]
    if ".padding(.top, normalizeHeight(24))" not in degistirici:
        yasa["O1"].append("üst boşluk yığının içinde değil (iki dalda farklı yerleşir)")
    m = re.match(r"return\s+ViewThatFits\(in:\s*\.vertical\)\s*\{", donus)
    if not m:
        yasa["O1"].append("dönüş `ViewThatFits(in: .vertical)` değil (sığmayan yığın sıkışıp satırı keser)")
        return
    va = m.end() - 1
    vg = donus[va:kapanis(donus, va) + 1]
    adaylar = [x.strip() for x in vg[1:-1].split("\n") if x.strip()]
    if len(adaylar) != 2 or adaylar[0] != "yigin" or not re.fullmatch(
            r"ScrollView\(showsIndicators:\s*false\)\s*\{\s*yigin\s*\}", adaylar[1]):
        yasa["O1"].append(f"adaylar «yigin» → «ScrollView {{ yigin }}» sırasında değil: {adaylar}")
    if "ScrollView" in yigin_govde:
        yasa["O1"].append("yığının içinde kaydırma kabı var (L'de yerleşim oynar)")
    t = yigin_govde.find("Text(govde)")
    if t < 0:
        yasa["O1"].append("açıklama satırı (`Text(govde)`) yok")
    else:
        satir = yigin_govde[t:yigin_govde.find("}", t)]
        if "lineLimit" in satir or "minimumScaleFactor" in satir:
            yasa["O1"].append("açıklama tek satıra / küçültmeye zorlanıyor (söz tam sarar)")


def cuzdan(yasa: dict) -> None:
    s = oku(CUZDAN, yasa)
    if s is None:
        return
    b = govde(s, "private var heroBalanceCard: some View {")
    if b is None:
        yasa["V1"].append("Wallet.heroBalanceCard bulunamadı")
        return
    # kartın kendi değiştiricileri: gövdenin hemen ardından `.sheet`e kadar
    i = s.find("private var heroBalanceCard: some View {")
    son = s[i:i + len(b) + 400]
    if re.search(r"\.frame\(height:\s*normalizeHeight\(240\)\)", b + son):
        yasa["C1"].append("kart SABİT 240 (`.frame(height:)`) — AX1'de bakiye sıkışıp küçülür")
    if ".modifier(SKAsgariBoy(boy: normalizeHeight(240)))" not in b:
        yasa["C1"].append("kart `SKAsgariBoy(boy: normalizeHeight(240))` ile uzamıyor")
    if ".interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black)" not in b:
        yasa["C1"].append("bakiye `.largeTitle` çapasıyla değil (DERSLER (i) 39-delta: 32 pt → .largeTitle)")
    if ".inter(normalize(32)" in b:
        yasa["C1"].append("bakiye hâlâ `.inter(normalize(32)` (gövde çapası)")


def kap(yasa: dict) -> None:
    s = oku(KAP, yasa)
    if s is None:
        return
    b = govde(s, "struct SKAsgariBoyKabi: Layout {")
    if b is None:
        yasa["V1"].append("SKAsgariBoyKabi bulunamadı")
        return
    st = govde(b, "func sizeThatFits(")
    pl = govde(b, "func placeSubviews(")
    if st is None or pl is None:
        yasa["V1"].append("Layout işlevleri bulunamadı")
        return
    if not re.search(r"sizeThatFits\(ProposedViewSize\(width:\s*proposal\.width,\s*height:\s*nil\)\)", st):
        yasa["C2"].append("ideal boy serbest dikey öneriyle sorulmuyor (önerilen boyla sorulursa yine sıkışır)")
    if not re.search(r"height:\s*max\(boy,\s*ideal\.height\)", st):
        yasa["C2"].append("boy `max(boy, ideal.height)` değil")
    if not re.search(r"proposal:\s*ProposedViewSize\(width:\s*bounds\.width,\s*height:\s*bounds\.height\)", pl):
        yasa["C2"].append("çocuk bulunan boyun tamamıyla önerilmiyor (Spacer dolmaz, L'de yerleşim oynar)")
    if "SKAsgariBoyKabi(boy: boy) { content }" not in s:
        yasa["C2"].append("`SKAsgariBoy` sarmalayıcısı kabı kurmuyor")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    sayfa(yasa)
    cuzdan(yasa)
    kap(yasa)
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
        print("x416_ax1: ÖLÇÜLEMEDİ")
        return 2
    print("x416_ax1: " + ("KIRMIZI" if kirmizi else "yeşil"))
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
