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
   kart kutusu kahramanın rol çapasıyla büyür (`heroKartBoyu` = `Font.sinirliOlcek(normalizeHeight(240), .largeTitle)`,
   emsal X415 balon glif kutusu; L'de ölçek 1 → piksel aynı — Layout kabı L'de kartı 8 pt kaydırdı, ölçüldü); bakiye rolünün
   çapasıyla (32 pt → `.largeTitle`, DERSLER (i) 39-delta), `.inter(` gövde çapası değil.

  O1 ONAY SAYFASI — `SKKapatOnaySayfasi.body`: tek yığın (`let yigin = VStack(`), dönüş `ViewThatFits(in: .vertical)`
              içinde önce `yigin`, sonra `ScrollView(showsIndicators: false) { yigin }`; yığının içinde `ScrollView`
              ya da açıklamada `lineLimit` yok; üst boşluk yığının içinde (L'de piksel aynı).
  C1 CÜZDAN KARTI — `heroBalanceCard`: sabit `.frame(height: normalizeHeight(240))` YOK; `.frame(height: heroKartBoyu)`
              var; bakiye `.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black)` (çıplak
              `.inter(normalize(32)` yok) ve dikeyde sıkışmaz (`fixedSize(horizontal: false, vertical: true)`).
  C2 KUTU      — `heroKartBoyu` = `Font.sinirliOlcek(normalizeHeight(240), .largeTitle)` (AX1 sınırlı, rol çapası
              bakiyeninki); yıldız alanı aynı boyla (`height: heroKartBoyu`); görünüm `@Environment(\.dynamicTypeSize)`
              okur (boy değişince yeniden hesap).
  P1 KAYNAK ŞERİDİ — `MarketProvenanceLine` (orkestra eki; AX1'de iki satır `minimumScaleFactor(0.6)`da da «…» ile
              kesiliyordu, iki satır ayrı oranla küçülüyordu): gövde `SKSigmaMerdiveni { VStack { whisper(edgeLine,
              tekSatir: true); whisper(provenanceLine, tekSatir: true) } } tasarsa: { … tekSatir: false … }`; tek satır dalı
              `.lineLimit(1)`, taşma dalı `.fixedSize(horizontal: false, vertical: true)`; dosyada `minimumScaleFactor` yok.
  P2 DENEME KÖPRÜSÜ — `ReforgeTrialBridgeLine` (aynı tür fısıltı satırı): `SKSigmaMerdiveni { fisilti(bolunmez: false).lineLimit(1) }
              tasarsa: { fisilti(bolunmez: true).fixedSize(horizontal: false, vertical: true) }`; `minimumScaleFactor` yok.
  N1 AYRAÇ (41. denetim Ş1, emsal X415 `basamakAyraci`) — iki fısıltının TAŞMA dalı ekrana « · » yerine
              `TallySeridi.basamakAyraci` (U+00A0 · U+00A0) basar; tek satır dalı aynen (L piksel aynı).
  S1 SEÇİCİ (41. denetim Ş2, KARAR ✗1 = B) — `UnderlineSegmentedPicker`: `SKSigmaMerdiveni { SKEsitIkiliDuzen(aralik: 0)
              { sekmeler } } tasarsa: { VStack(spacing: 0) { sekmeler } }`; etiket `.lineLimit(1)`, punto `skYaziOlcegi`
              ile, `minimumScaleFactor` yok; beş kullanıcı aynı bileşenden (kopya yok).
  S2 BAŞLIK  — `Market.stickyHeader`: `ViewThatFits(in: .horizontal)` önce `HStack { SKOlcekliIdeal(oran:
              SKMetinSozlesmesi.asgariOlcek) { sekmeSecici }; kapatTuslari }`, sonra `VStack(alignment: .trailing, spacing:
              PiyasaKapatTuslari.basUstBoslugu) { sekmeSecici; kapatTuslari }`; üst boşluk ve zemin aynı.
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
SERIT = UYG / "NewComponents/Terminal/MarketProvenanceLine.swift"
DENEME = UYG / "NewComponents/Terminal/ReforgeTrialBridge.swift"
SECICI = UYG / "Components/Common/UnderlineSegmentedPicker.swift"
PIYASA = UYG / "View/Main/Market/Market.swift"
SECICI_KULLANANLAR = ["View/Main/Market/Market.swift", "View/Main/Profile/ProfileSubViews/Trade.swift",
                      "View/Main/Profile/ProfileSubViews/Friends.swift", "View/Main/CryptoHighway/CryptoHighwayHome.swift",
                      "Components/MineRift/BodiesAndChips.swift"]

YASALAR = {"O1": "onay sayfası sığmazsa kayar, açıklama kesilmez",
           "C1": "cüzdan kartı içerikle uzar, bakiye rol çapasıyla",
           "C2": "kart kutusu rol çapasıyla büyür",
           "P1": "Pro kaynak şeridi ortak oranla küçülür, sığmazsa sarar (kesilmez)",
           "P2": "deneme köprüsü fısıltısı aynı kalıpla (kesilmez)",
           "N1": "sarılan fısıltıda « · » satır başında kalmaz (U+00A0)",
           "S1": "sekme seçicisi sözcük ortasından kırılmaz (ortak oran, tabanda alt alta)",
           "S2": "Piyasa sekme başlığı sığmazsa alt alta (KARAR ✗1 = B)",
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
    if ".frame(height: heroKartBoyu)" not in son:
        yasa["C1"].append("kart `.frame(height: heroKartBoyu)` ile uzamıyor")
    if ".interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black)" not in b:
        yasa["C1"].append("bakiye `.largeTitle` çapasıyla değil (DERSLER (i) 39-delta: 32 pt → .largeTitle)")
    t = b.find("Text(P1XSymbol.dolar(toplamGosterim")
    blok = b[t:b.find(".padding(.horizontal", t)] if t >= 0 else ""
    if ".fixedSize(horizontal: false, vertical: true)" not in blok:
        yasa["C1"].append("bakiye dikeyde sıkışabilir (`fixedSize(vertical:)` yok) — kap uzamaz, bakiye küçülür")
    if ".inter(normalize(32)" in b:
        yasa["C1"].append("bakiye hâlâ `.inter(normalize(32)` (gövde çapası)")


def kap(yasa: dict) -> None:
    s = oku(CUZDAN, yasa)
    if s is None:
        return
    if not re.search(r"private var heroKartBoyu: CGFloat \{ Font\.sinirliOlcek\(normalizeHeight\(240\), \.largeTitle\) \}", s):
        yasa["C2"].append("`heroKartBoyu` 240'ı `.largeTitle` çapasıyla (sınırlı) büyütmüyor")
    b = govde(s, "private var heroBalanceCard: some View {") or ""
    if "height: heroKartBoyu," not in b:
        yasa["C2"].append("yıldız alanı kartla aynı boyda değil (sabit 240 kalırsa AX1'de kartın üstü boş)")
    if "@Environment(\\.dynamicTypeSize)" not in s:
        yasa["C2"].append("görünüm metin boyunu okumuyor (boy değişince kutu donar)")


def merdiven(s: str) -> tuple[str, str] | None:
    """İlk `SKSigmaMerdiveni {` → (ilk basamak gövdesi, tasarsa gövdesi)."""
    m = s.find("SKSigmaMerdiveni {")
    if m < 0:
        return None
    a = s.find("{", m)
    k = kapanis(s, a)
    t = re.match(r"\s*tasarsa:\s*\{", s[k + 1:])
    if not t:
        return None
    ta = k + 1 + t.end() - 1
    tk = kapanis(s, ta)
    return s[a:k + 1], s[ta:tk + 1]


def serit(yasa: dict) -> None:
    s = oku(SERIT, yasa)
    if s is None:
        return
    b = govde(s, "var body: some View {")
    if b is None:
        yasa["V1"].append("MarketProvenanceLine.body bulunamadı")
        return
    mm = merdiven(b)
    if mm is None:
        yasa["P1"].append("iki satır `SKSigmaMerdiveni { … } tasarsa: { … }` ile kurulmuyor (ayrı oran / «…»)")
    else:
        ilk, tas = mm
        for satir in ("edgeLine", "provenanceLine"):
            if f"whisper({satir}, tekSatir: true)" not in ilk:
                yasa["P1"].append(f"merdiven basamağında `{satir}` tek satır değil")
            if f"whisper({satir}, tekSatir: false)" not in tas:
                yasa["P1"].append(f"taşma basamağında `{satir}` sarmıyor (eksiltme / kesik)")
        if "VStack(" not in tas:
            yasa["P1"].append("taşma basamağı dikey değil")
    if b.count("whisper(") != 4:
        yasa["P1"].append(f"satırlar merdiven dışında da çiziliyor ({b.count('whisper(')} çağrı, 4 olmalı)")
    w = govde(s, "private func whisper(_ text: String, tekSatir: Bool) -> some View {")
    if w is None:
        yasa["P1"].append("`whisper(_:tekSatir:)` yok")
    else:
        e = w.find("} else {")
        if e < 0 or ".lineLimit(1)" not in w[:e] or ".fixedSize(horizontal: false, vertical: true)" not in w[e:]:
            yasa["P1"].append("tek satır dalı `.lineLimit(1)` / taşma dalı `.fixedSize(vertical:)` değil")
        if ".lineLimit(1)" in w[e:]:
            yasa["P1"].append("taşma dalı tek satıra zorlanıyor")
    if "minimumScaleFactor" in s:
        yasa["P1"].append("satır kendi oranıyla küçülüyor (`minimumScaleFactor`) — ortak oran yalnız merdivenden")


def deneme(yasa: dict) -> None:
    s = oku(DENEME, yasa)
    if s is None:
        return
    mm = merdiven(s)
    if mm is None:
        yasa["P2"].append("fısıltı `SKSigmaMerdiveni` ile kurulmuyor")
    else:
        ilk, tas = mm
        if "fisilti(bolunmez: false).lineLimit(1)" not in ilk:
            yasa["P2"].append("merdiven basamağı tek satır değil")
        if ".fixedSize(horizontal: false, vertical: true)" not in tas or ".lineLimit(1)" in tas:
            yasa["P2"].append("taşma basamağı sarmıyor")
    if "minimumScaleFactor" in s:
        yasa["P2"].append("fısıltı kendi oranıyla küçülüyor (`minimumScaleFactor`)")


def ayrac(yasa: dict) -> None:
    s = oku(SERIT, yasa)
    d = oku(DENEME, yasa)
    if s is None or d is None:
        return
    w = govde(s, "private func whisper(_ text: String, tekSatir: Bool) -> some View {") or ""
    e = w.find("} else {")
    if e < 0 or 'whisperGovde(text.replacingOccurrences(of: " · ", with: TallySeridi.basamakAyraci))' not in w[e:]:
        yasa["N1"].append("kaynak şeridinin taşma dalı ayracı bölünmez yapmıyor («· 1x» satır başında kalır)")
    if e >= 0 and "basamakAyraci" in w[:e]:
        yasa["N1"].append("tek satır dalı da değişti (L'de çizim oynar)")
    if 'fisilti(bolunmez: true).fixedSize(horizontal: false, vertical: true)' not in d or 'fisilti(bolunmez: false).lineLimit(1)' not in d:
        yasa["N1"].append("deneme köprüsü taşma dalında bölünmez ayraç yok")
    if 'replacingOccurrences(of: " · ", with: TallySeridi.basamakAyraci)' not in d:
        yasa["N1"].append("deneme köprüsü ayracı çevirmiyor")


def secici(yasa: dict) -> None:
    s = oku(SECICI, yasa)
    if s is None:
        return
    b = govde(s, "struct UnderlineSegmentedPicker: View {")
    if b is None:
        yasa["V1"].append("UnderlineSegmentedPicker bulunamadı")
        return
    g = govde(b, "var body: some View {") or ""
    mm = merdiven(g)
    if mm is None:
        yasa["S1"].append("seçici `SKSigmaMerdiveni` ile kurulmuyor (etiket dar hücrede sözcük ortasından kırılır)")
    else:
        ilk, tas = mm
        if not re.search(r"SKEsitIkiliDuzen\(aralik:\s*0\)\s*\{\s*sekmeler\s*\}", ilk):
            yasa["S1"].append("merdiven basamağı eşit hücre (`SKEsitIkiliDuzen`) değil — ideal toplamı ölçer, dar hücrede keser")
        if not re.search(r"VStack\(spacing:\s*0\)\s*\{\s*sekmeler\s*\}", tas):
            yasa["S1"].append("tabanda sekmeler alt alta dizilmiyor")
    et = govde(s, "private struct UnderlineSekmeEtiketi: View {")
    if et is None:
        yasa["S1"].append("`UnderlineSekmeEtiketi` yok")
    else:
        if ".lineLimit(1)" not in et:
            yasa["S1"].append("etiket tek satır değil (sözcük ortası kırılma)")
        if "normalize(12) * olcek" not in et or "@Environment(\\.skYaziOlcegi)" not in et:
            yasa["S1"].append("etiket puntosu şerit ölçeğini okumuyor (ortak oran yok)")
        if "minimumScaleFactor" in et:
            yasa["S1"].append("etiket kendi oranıyla küçülüyor")
    if b.count("UnderlineSekmeEtiketi(") != 1:
        yasa["S1"].append("etiket tek yerden çizilmiyor")
    sayi = 0
    for k in SECICI_KULLANANLAR:
        t = oku(UYG / k, yasa)
        if t is None:
            continue
        sayi += t.count("UnderlineSegmentedPicker(")
    if sayi != 5:
        yasa["S1"].append(f"seçiciyi kullanan çağrı {sayi} (5 bekleniyor; kopya ya da kayıp)")


def baslik(yasa: dict) -> None:
    p = oku(PIYASA, yasa)
    if p is None:
        return
    sh = govde(p, "private var stickyHeader: some View {")
    if sh is None:
        yasa["V1"].append("Market.stickyHeader bulunamadı")
        return
    m = re.search(r"ViewThatFits\(in:\s*\.horizontal\)\s*\{", sh)
    if not m:
        yasa["S2"].append("başlık `ViewThatFits(in: .horizontal)` değil (sığmazsa alt alta yok)")
        return
    va = m.end() - 1
    vg = sh[va:kapanis(sh, va) + 1]
    h = vg.find("HStack {")
    v = vg.find("VStack(alignment: .trailing, spacing: PiyasaKapatTuslari.basUstBoslugu) {")
    if h < 0 or v < 0 or not h < v:
        yasa["S2"].append("adaylar yan yana → alt alta sırasında değil (alt alta aralığı tuşların üst boşluğu olmalı)")
    else:
        ha = vg[h:kapanis(vg, vg.find("{", h)) + 1]
        vv = vg[v:kapanis(vg, vg.find("{", v)) + 1]
        if "SKOlcekliIdeal(oran: SKMetinSozlesmesi.asgariOlcek) { sekmeSecici }" not in ha or "kapatTuslari" not in ha:
            yasa["S2"].append("yan yana aday seçiciyi TABAN oranında ölçmüyor (ortak oran basamakları atlanır)")
        if not re.search(r"\{\s*sekmeSecici\s*kapatTuslari\s*\}", vv):
            yasa["S2"].append("alt alta aday seçici üstte, tuşlar altta değil")
    for parca in (".padding(.top, PiyasaKapatTuslari.basUstBoslugu)", ".background(Color.rdlDerinlik)"):
        if parca not in sh:
            yasa["S2"].append(f"başlığın `{parca}` kaybolmuş (X414 / X310)")
    if p.count("UnderlineSegmentedPicker(") != 1 or p.count("PiyasaKapatTuslari {") != 1:
        yasa["S2"].append("seçici / tuşlar tek tanımdan değil")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    sayfa(yasa)
    cuzdan(yasa)
    kap(yasa)
    serit(yasa)
    deneme(yasa)
    ayrac(yasa)
    secici(yasa)
    baslik(yasa)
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
