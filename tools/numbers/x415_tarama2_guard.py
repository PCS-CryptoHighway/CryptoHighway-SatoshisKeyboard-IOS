#!/usr/bin/env python3
"""X415 TARAMA 2 B — TF 2017 son tarama 2 ae87f5b3 (✗B · ✗C) · mutasyon: x415_tarama2_mutasyon.py

✗B AX1'de bilgi balonu (Limit Fiyat, `ToastMessageView`): başlık büyüyor, açıklama satırı L boyunda kalıyordu (TR + EN;
   `son-tarama-ae87f5b3/en/w4-AX1-limit-price-balloon.png` · `tr/w8-AX1-limit-fiyat-balon.png`). Kök: başlık `.inter(`
   (`Font.custom` → .body ile kendiliğinden büyür), mesaj sabit `.system(size:design: .monospaced)` → iki satır iki ölçek
   yolu. X412'nin 34 tiplik taraması yalnız ÖLÇEKLİ yardımcıyı (`monoOlcekli` …) çağırıp ortamı okumayan görünümü arıyordu;
   bu mesaj hiç ölçeklenmiyordu, kümeye girmedi. Onarım: glif · başlık · mesaj tek çapa `.body` (emsal `KanitTip`), görünüm
   metin boyunu okur (X412 kalıbı).
✗C Başarılar › Çetele: «1000» ayraçsız (Omegatsu Zinciri satırı + düğüm «1000'DE» / «AT 1000»), «+80» tek başına alt
   satırda (`tr/w6-basarilar.png` · `en/w8-achievements-3s.png`). Kök: `Tally.strings` sayıyı `%d` ile alır, satır
   `String($0.esik)`; kaynak satırı tek `HStack`, değer sağ sütunda sarar. Onarım: `TallyMetin.tf` tam sayıyı
   `TallySayi.gruplu` ile `formattedQuantity(_, dil: AppLocale.paraDili)`den geçirir (söz baytı aynı; X313 G21 · X340);
   satır `ViewThatFits` (emsal `CryptoMarketActivityCard.topRow`), basamak ayracı bölünmez; düğümler ölçülen ızgara.

  B1 BALON ÖLÇEĞİ — `ToastMessageView.body`de `.font(.system(size:` ve `.font(.inter(` YOK; glif `.glifOlcekli(normalize(16),
     relativeTo: .body`, başlık `.interOlcekli(normalize(13), relativeTo: .body`, mesaj `.monoOlcekli(normalize(11),
     relativeTo: .body`; glif kutusu `Font.sinirliOlcek(normalize(20), .body)` (×2); görünüm `@Environment(\\.dynamicTypeSize)` okur.
  B2 TEK ÇAPA — gövdedeki her `relativeTo:` `.body` (balonun üç parçası aynı oranla büyür; rol kuralı).
  S1 SAYI ZİNCİRİ — `TallyMetin.tf` → `TallySayi.gruplu(t(key), args, bicim: { formattedQuantity(Int($0), dil:
     AppLocale.paraDili) })` → `TurkceSayiEki.bicimle(g.sablon, g.args`; `zincirBasamakMetni` eşik ve vuruşu
     `formattedQuantity(…, dil: dil)` ile yazar (`String($0.esik)` yok).
  S2 SWIFTC — canlı `Tally.strings` şablonları (EN + TR) + gerçek eşikler: «AT 1,000» · «1.000'DE» · «60'TA» · «100'DE» ·
     «HAT 1.000'DE BİTER» · «SONRAKİ DÜĞÜM 1.000» · `%%` dokunulmaz · konumlu belirteç.
  Ş1 SATIR — `kaynakSatiri` = `ViewThatFits(in: .horizontal)`: (1) `HStack` değer `.lineLimit(1)`, (2) `VStack` ad üstte;
     satırda `minimumScaleFactor` YOK; basamak ayracı `basamakAyraci` = U+00A0 · U+00A0 ve iki birleşimde de kullanılır.
  Ş2 DÜĞÜM IZGARASI — düğümler `TallyDugumIzgarasi(` içinde TEK `ForEach`; sütun sayısı `TallySayi.sutunSayisi` (swiftc:
     8 dar etiket → 8 · AX1 genişliği → 4 · çok geniş → 3 · tek → 1).
  K  KARDEŞ ÖLÇEK (orkestra 1116a9d7, «gezerken görülen kusur kapsam dışı sayılmaz») — ✗B'nin kalıbı uygulamanın her
     yerinde: bir yığının (`HStack` / `VStack` / `ZStack` / `Lazy*`) DOĞRUDAN `Text` / `CountingText` çocuklarından biri metin
     boyuyla büyüyor (`.inter(` · `Font.custom` · `*Olcekli` · `rdl*` · `.rdlYazi(` · semantik stil), kardeşi sabit punto
     (`.font(.system(size:` / `font: .system(size:`) → 0. X412'nin taraması yalnız ölçekli çağrıyı görüyordu; sabit kardeş
     onun kümesinde yoktu. Onarım kalıbı: sabit kardeş kardeşinin çapasıyla ölçeklenir (`monoOlcekli` / `sistemOlcekli`,
     `relativeTo:` = ilk ölçekli kardeşin çapası), görünüm metin boyunu okur (X412 C2 onu ayrıca ölçer). İzin listesi
     `KARDES_IZIN` boş; yeni izin yalnız «KARAR İSTER» gerekçesiyle ve kendiliğinden kapanır (izinli yer temizse 🔴).
     Çivi: `DropMultiplierLockedOverlayHost` şeridi (Inter başlık + mono «COMBO» + sayaç) ölçekli.
  KR ROL ÇAPASI (39. denetim Ş-B2 + 39-delta Ş-D2 · KARAR (a)) — uygulamanın HER `monoOlcekli` / `sistemOlcekli(<punto>,
     relativeTo:` çağrısı (yığın şartı yok; tek başına duran yazı da) kendi ROLÜNÜN çapasını taşır. Rol = puntosu ≤ punto olan
     en büyük `RDLYaziRolu` (tablo `RDLYazi.swift` `punto` + `stil`ten OKUNUR, birebir): 9–11 `.caption2` · 12–13 `.footnote` ·
     14 kart başlığı `.headline` · 15–17 tuş `.footnote` · 18–19 `.title3` · 20–29 `.title2` · ≥ 30 `.largeTitle`. Her çapa
     yargılanır (`.caption` · `.body` … dahil); punto değişkense 🔴 (rolü okunamaz); koşullu punto koşullu çapa ister. Başlık
     da puntosuyla (KARAR (a): 22–28 `.title2` · 32 `.largeTitle`). Muaf: `ToastMessageView` (B2, emsal `KanitTip`).
  VK VAKUM — taranan yığın ≥ 3400 ve ölçekli kardeşli (≥ 2 metin, ≥ 1 ölçekli) yığın ≥ 600 (11-17 ölçüldü: 3469 · 633);
     altı = tarayıcı çürümüş (⚪).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc derler; okunamayan = ⚪ (rc 2).

Kök: `SK_X415_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X415_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
BALON = UYG / "NewComponents/Common/ToastMessageView.swift"
METIN = UYG / "Components/Tally/TallyMetin.swift"
SERIT = UYG / "Components/Tally/TallySeridi.swift"
SAYI = UYG / "Components/Tally/TallySayi.swift"
EK = UYG / "Utils/TurkceSayiEki.swift"
EN = UYG / "Localization/en.lproj/Tally.strings"
TR = UYG / "Localization/tr.lproj/Tally.strings"
PROBE = KOK / "tools/numbers/x415_tarama2_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

YASALAR = {
    "B1": "balon: glif · başlık · mesaj ölçekli, görünüm metin boyunu okur",
    "B2": "balon: tek çapa .body",
    "S1": "Çetele sayısı uygulama dilinin binlik ayracıyla",
    "S2": "swiftc: canlı şablon + gerçek eşik",
    "Ş1": "kaynak satırı: tek satır ya da ad üstte, küçültme yok, ayraç bölünmez",
    "Ş2": "düğüm ızgarası ölçülür",
    "K": "kardeş ölçek: büyüyen yazının kardeşi sabit punto değil",
    "KR": "kardeş ölçek: her yazı kendi rolünün çapasıyla büyür",
}

# "dosya:yığın satırı" → KARAR İSTER gerekçesi. Kendiliğinden kapanır: yer temizlenince izin 🔴 (silinmeli).
# 39-delta KARAR (a): 13 büyük başlık puntosunun rol çapasını aldı (22–28 → .title2 · 32 → .largeTitle) → liste boş.
KARDES_IZIN: dict[str, str] = {}

VAKUM_YIGIN, VAKUM_KARDESLI = 3400, 600
DROP = UYG / "Components/LFAGame/DropMultiplierLockedOverlayHost.swift"


def kodsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"(?<![:\"])//[^\n]*", "", s)


def blok(s: str, bas: str) -> str | None:
    i = s.find(bas)
    if i < 0:
        return None
    j = s.find("{", i + len(bas) - 1)
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return None


def strings(p: Path) -> dict[str, str]:
    t = p.read_text(encoding="utf-8")
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return {m.group(1): m.group(2) for m in re.finditer(r'^\s*"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', t, flags=re.M)}


def balon(yasa: dict) -> None:
    ham = BALON.read_text(encoding="utf-8")
    s = kodsuz(ham)
    g = blok(s, "var body: some View {")
    if g is None:
        yasa["V1"].append("ToastMessageView.body bulunamadı")
        return
    if ".font(.system(size:" in g:
        yasa["B1"].append("balonda sabit `.font(.system(size:` var (metin boyuyla büyümez)")
    if ".font(.inter(" in g:
        yasa["B1"].append("balonda `.font(.inter(` var (çapası rolün değil, gövdenin)")
    for parca, ne in ((".font(.glifOlcekli(normalize(16), relativeTo: .body", "glif"),
                      (".font(.interOlcekli(normalize(13), relativeTo: .body", "başlık"),
                      (".font(.monoOlcekli(normalize(11), relativeTo: .body", "mesaj")):
        if parca not in g:
            yasa["B1"].append(f"{ne} `{parca}` değil")
    if g.count("Font.sinirliOlcek(normalize(20), .body)") != 2:
        yasa["B1"].append("glif kutusu metin boyuyla büyümüyor (`Font.sinirliOlcek(normalize(20), .body)` ×2 değil)")
    tip = blok(s, "struct ToastMessageView: View {") or ""
    govde_disi = tip.replace(g, "")
    if not re.search(r"@Environment\(\\\.dynamicTypeSize\)\s+private\s+var\s+\w+", govde_disi):
        yasa["B1"].append("ToastMessageView metin boyunu okumuyor (boy değişince mono / glif puntosu donar)")
    capalar = re.findall(r"relativeTo:\s*\.(\w+)", g)
    if len(capalar) < 3:
        yasa["B2"].append(f"balonda {len(capalar)} ölçekli parça (beklenen 3)")
    yanlis = [c for c in capalar if c != "body"]
    if yanlis:
        yasa["B2"].append(f"balonda .body dışı çapa: {yanlis}")
    if "Font.sinirliOlcek(" in g and re.search(r"Font\.sinirliOlcek\([^)]*\),\s*\.(?!body)\w+\)", g):
        yasa["B2"].append("glif kutusu .body dışı çapada")


def sayi(yasa: dict) -> None:
    m = kodsuz(METIN.read_text(encoding="utf-8"))
    tf = blok(m, "static func tf(_ key: String, _ args: CVarArg...) -> String {")
    if tf is None:
        yasa["V1"].append("TallyMetin.tf bulunamadı")
    else:
        sade = re.sub(r"\s+", " ", tf)
        if "TallySayi.gruplu(t(key), args, bicim: { formattedQuantity(Int($0), dil: AppLocale.paraDili) })" not in sade:
            yasa["S1"].append("`TallyMetin.tf` tam sayıyı `TallySayi.gruplu` + `formattedQuantity(_, dil: AppLocale.paraDili)`den geçirmiyor")
        if "TurkceSayiEki.bicimle(g.sablon, g.args, dil: AppLocale.code)" not in sade:
            yasa["S1"].append("`TallyMetin.tf` gruplu şablonu TR ekinden geçirmiyor")
    s = kodsuz(SERIT.read_text(encoding="utf-8"))
    z = blok(s, "private var zincirBasamakMetni: String {")
    if z is None:
        yasa["V1"].append("zincirBasamakMetni bulunamadı")
        return
    if "String($0.esik)" in z or "\\($0.esik)" in z:
        yasa["S1"].append("Omegatsu Zinciri eşiği ayraçsız (`String($0.esik)`)")
    if "formattedQuantity($0.esik, dil: dil)" not in z:
        yasa["S1"].append("eşik `formattedQuantity($0.esik, dil: dil)` değil")
    if "formattedQuantity($0.vurus, dil: dil)" not in z:
        yasa["S1"].append("vuruş `formattedQuantity($0.vurus, dil: dil)` değil")
    if "let dil = AppLocale.paraDili" not in z:
        yasa["S1"].append("satırın dili uygulama dili (`AppLocale.paraDili`) değil")
    if z.count("joined(separator: Self.basamakAyraci)") != 2:
        yasa["Ş1"].append("iki birleşim `basamakAyraci` kullanmıyor (satır «· +80» önünde kırılır)")
    if 'static let basamakAyraci = "\\u{00A0}·\\u{00A0}"' not in s:
        yasa["Ş1"].append("`basamakAyraci` bölünmez boşluklu « · » değil")
    k = blok(s, "private func kaynakSatiri(_ ad: String, _ deger: String) -> some View {")
    d = blok(s, "private func kaynakDegeri(_ deger: String) -> some View {")
    if k is None or d is None:
        yasa["V1"].append("kaynakSatiri / kaynakDegeri bulunamadı")
        return
    sade = re.sub(r"\s+", " ", k)
    if not sade.startswith("{ ViewThatFits(in: .horizontal) { HStack("):
        yasa["Ş1"].append("kaynak satırı `ViewThatFits(in: .horizontal)` ile başlamıyor (değer sağ sütunda sarar)")
    h = sade.find("HStack(")
    v = sade.find("VStack(alignment: .leading", h)
    if h < 0 or v < 0:
        yasa["Ş1"].append("aday sırası (1) HStack (2) VStack değil")
    else:
        if ".lineLimit(1)" not in sade[h:v]:
            yasa["Ş1"].append("yan yana adayda değer tek satır değil (`.lineLimit(1)`)")
        if "kaynakAdi(ad) kaynakDegeri(deger)" not in sade[v:]:
            yasa["Ş1"].append("alt alta adayda ad üstte, değer altta değil")
    if "minimumScaleFactor" in k or "minimumScaleFactor" in d:
        yasa["Ş1"].append("kaynak satırında `minimumScaleFactor` (dört değer ayrı puntoda)")
    hat = blok(s, "private var hatBlogu: some View {")
    if hat is None:
        yasa["V1"].append("hatBlogu bulunamadı")
        return
    iz = blok(hat, "TallyDugumIzgarasi(aralik: normalizeWidth(4), satirAraligi: normalizeHeight(8)) {")
    if iz is None:
        yasa["Ş2"].append("düğümler `TallyDugumIzgarasi` içinde değil (sekiz sabit sütun AX1'de sözcük kırar)")
    elif iz.count("ForEach(") != 1 or "ForEach(TallyHatti.dugumler)" not in iz:
        yasa["Ş2"].append("ızgarada tek `ForEach(TallyHatti.dugumler)` yok")
    if re.search(r"HStack\([^)]*\)\s*\{\s*ForEach\(TallyHatti\.dugumler\)", hat):
        yasa["Ş2"].append("düğümler yine sabit `HStack` sırasında")
    lay = blok(s, "struct TallyDugumIzgarasi: Layout {")
    if lay is None:
        yasa["Ş2"].append("`TallyDugumIzgarasi` Layout yok")
    elif "TallySayi.sutunSayisi(adet: subviews.count, enGenis: enGenis, aralik: aralik, genislik: w)" not in lay \
            or "$0.sizeThatFits(.unspecified).width }.max()" not in lay:
        yasa["Ş2"].append("ızgara sütunu en geniş düğümün İDEAL eninden ölçmüyor")


def swiftc(yasa: dict) -> None:
    en, tr = strings(EN), strings(TR)
    vakalar = []  # (yasa, dil, binlik, şablon, sayılar, beklenen)
    def ekle(dil, binlik, anahtar, sayilar, beklenen):
        tablo = en if dil == "en" else tr
        if anahtar not in tablo:
            yasa["V1"].append(f"{dil} `{anahtar}` şablonu yok")
            return
        vakalar.append(("S2", dil, binlik, tablo[anahtar], sayilar, beklenen))
    ekle("en", ",", "tally.locked", [1000], "AT 1,000")
    ekle("en", ",", "tally.locked", [60], "AT 60")
    ekle("en", ",", "tally.next", [1000], "NEXT KNOT AT 1,000")
    ekle("en", ",", "tally.count", [12345], "TALLY 12,345")
    ekle("tr", ".", "tally.locked", [1000], "1.000'DE")
    ekle("tr", ".", "tally.locked", [60], "60'TA")
    ekle("tr", ".", "tally.locked", [100], "100'DE")
    ekle("tr", ".", "tally.locked", [350], "350'DE")
    ekle("tr", ".", "tally.locked", [600], "600'DE")
    ekle("tr", ".", "tally.ceiling", [1000], "HAT 1.000'DE BİTER. SAYIM BİTMEZ.")
    ekle("tr", ".", "tally.next", [1000], "SONRAKİ DÜĞÜM 1.000")
    ekle("tr", ".", "tally.source.each", [30], "HER BİRİ +30")
    vakalar.append(("S2", "en", ",", "%%d %2$d of %1$d", [1000, 2000], "%d 2,000 of 1,000"))
    izgara = [((8, 30, 4, 340), "8"), ((8, 53, 4, 340), "4"), ((8, 100, 4, 340), "3"), ((8, 400, 4, 340), "1"),
              ((8, 42, 4, 370), "8")]
    if not PROBE.exists() or not SAYI.exists() or not EK.exists():
        yasa["V1"].append("probe / TallySayi / TurkceSayiEki yok")
        return
    girdi = "".join(f"B\t{d}\t{b}\t{s}\t" + "\t".join(map(str, n)) + "\n" for (_, d, b, s, n, _) in vakalar)
    girdi += "".join("I\t" + "\t".join(map(str, a)) + "\n" for a, _ in izgara)
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x415-") as d:
        cikti = Path(d) / "probe"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(SAYI), str(EK), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=240)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
        if r.returncode != 0:
            yasa["S2"].append("swiftc derlemedi: " + (r.stderr.strip().splitlines() or ["?"])[0][:200])
            return
        try:
            k = subprocess.run([str(cikti)], input=girdi, capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"probe koşmadı: {e}")
            return
    satirlar = k.stdout.splitlines()
    beklenen = [v[5] for v in vakalar] + [b for _, b in izgara]
    if len(satirlar) != len(beklenen):
        yasa["V1"].append(f"probe {len(satirlar)} satır döndü (beklenen {len(beklenen)})")
        return
    for i, (olan, bek) in enumerate(zip(satirlar, beklenen)):
        if olan != bek:
            if i < len(vakalar):
                _, dl, _, sb, n, _ = vakalar[i]
                yasa["S2"].append(f"{dl} «{sb}» {n} → «{olan}» (beklenen «{bek}»)")
            else:
                yasa["Ş2"].append(f"ızgara {izgara[i - len(vakalar)][0]} → {olan} sütun (beklenen {bek})")


# ── K · kardeş ölçek ─────────────────────────────────────────────────────────────────────────────────────────────────
def k_kodsuz(s: str) -> str:
    """Yorum ve dize içeriği aynı uzunlukta boşlukla örtülür (ofsetler korunur)."""
    s = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), s, flags=re.S)
    s = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: '"' + "x" * (len(m.group(0)) - 2) + '"', s)
    return re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), s)


K_OLCEKLI = re.compile(r"(?:\.font\(|\bfont:)\s*(?:\.inter\(|\.interOlcekli\(|\.monoOlcekli\(|\.sistemOlcekli\(|\.glifOlcekli\("
                       r"|\.rdlAile\(|\.rdlGovde\(|\.rdlBaslik\(|\.rdlEtiket\(|Font\.custom\(|\.custom\(|KanitTip\.|WitnessTip\."
                       r"|\.(?:body|caption2|caption|footnote|headline|subheadline|title3|title2|title|largeTitle|callout)\b)|\.rdlYazi\(")
K_SABIT = re.compile(r"(?:\.font\(|\bfont:)\s*(?:Font)?\.system\(\s*size:")
K_YIGIN = re.compile(r"\b(?:HStack|VStack|ZStack|LazyVStack|LazyHStack)\b\s*(?:\([^{}]*?\))?\s*\{")
K_METIN = re.compile(r"\s*(?:Counting)?Text\(")


def k_kapanis(s: str, j: int) -> int:
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return k
    return len(s)


def k_cocuklar(s: str, bas: int, son: int) -> list[tuple[int, int]]:
    """Derinlik-0 çocuklar: satır `.` `}` `)` `]` `?` `:` ile başlamıyorsa yeni çocuk."""
    out, cur, d, i = [], None, 0, bas
    for satir in s[bas:son].split("\n"):
        st = satir.strip()
        if d == 0 and st and st[0] not in ".})]?:":
            if cur is not None:
                out.append((cur, i))
            cur = i
        d += sum(satir.count(c) for c in "{([") - sum(satir.count(c) for c in "})]")
        i += len(satir) + 1
    if cur is not None:
        out.append((cur, min(i, son)))
    return out


K_DENETIM = re.compile(r"\s*(?:if\b|ForEach\b|Group\b|switch\b)")
K_SAKLI = re.compile(r"\b(?:let|var)\s+(\w+)\s*(?::\s*Font\s*)?(?:=\s*|\{\s*(?:return\s+)?)(?:Font)?\.system\(\s*size:")


def k_metin_cocuklari(s: str, bas: int, son: int, derin: int = 0) -> list[str]:
    """Yığının metin çocukları — Ş-B3 (i): `if` / `else` / `ForEach` / `Group` / `switch` gövdesindeki metin de kardeştir
    (aynı yığında çizilir); denetim çocuğunun her üst düzey `{…}` gövdesi aynı kurala göre açılır."""
    out = []
    for a, b in k_cocuklar(s, bas, son):
        c = s[a:b]
        if K_METIN.match(c):
            out.append(c)
        elif derin < 4 and K_DENETIM.match(c):
            i = a
            while True:
                j = s.find("{", i, b)
                if j < 0:
                    break
                k = k_kapanis(s, j)
                out.extend(k_metin_cocuklari(s, j + 1, k, derin + 1))
                i = k + 1
    return out


def k_tara(ham: str) -> tuple[list[int], int, int]:
    """(ihlal yığın satırları, taranan yığın, ölçekli kardeşli yığın)"""
    s = k_kodsuz(ham)
    # Ş-B3 (ii): saklanan sabit font (`let f = Font.system(size:` · `var f: Font { .system(size:`) `.font(f)` ile verilirse sabittir.
    sakli = sorted(set(K_SAKLI.findall(s)))
    sabit_re = re.compile(K_SABIT.pattern + (r"|\.font\(\s*(?:self\.|Self\.)?(?:" + "|".join(map(re.escape, sakli)) + r")\s*\)" if sakli else ""))
    ihlal, n, nk = [], 0, 0
    for m in K_YIGIN.finditer(s):
        n += 1
        j = m.end() - 1
        metinler = k_metin_cocuklari(s, j + 1, k_kapanis(s, j))
        olcekli = [c for c in metinler if K_OLCEKLI.search(c) and not sabit_re.search(c)]
        sabit = [c for c in metinler if sabit_re.search(c)]
        if len(metinler) >= 2 and olcekli:
            nk += 1
        if olcekli and sabit:
            ihlal.append(s[:m.start()].count("\n") + 1)
    return ihlal, n, nk


def kardes(yasa: dict) -> None:
    n = nk = 0
    bulunan: set[str] = set()
    for p in sorted(UYG.rglob("*.swift")):
        try:
            ih, a, b = k_tara(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"K: {p.name} okunamadı: {e}")
            continue
        n += a
        nk += b
        for satir in ih:
            bulunan.add(f"{p.relative_to(UYG)}:{satir}")
    if n < VAKUM_YIGIN or nk < VAKUM_KARDESLI:
        yasa["V1"].append(f"VK vakum: taranan yığın {n} (< {VAKUM_YIGIN}?) · ölçekli kardeşli {nk} (< {VAKUM_KARDESLI}?)")
        return
    for yer in sorted(bulunan - set(KARDES_IZIN)):
        yasa["K"].append(f"{yer}: büyüyen yazının kardeşi sabit punto")
    for yer in sorted(set(KARDES_IZIN) - bulunan):
        yasa["K"].append(f"izin kendiliğinden kapanmalı (yer temiz): {yer}")
    try:
        d = k_kodsuz(DROP.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"K çivi okunamadı: {e}")
        return
    if "etiket.combo" not in DROP.read_text(encoding="utf-8") or \
            not re.search(r"font:\s*\.monoOlcekli\(normalize\(20\), relativeTo: \.title2", d) or \
            not re.search(r"\.font\(\.monoOlcekli\(normalize\(10\), relativeTo: \.caption2, weight: \.medium\)\)", d):
        yasa["K"].append("çivi: DropMultiplierLockedOverlayHost sayaç (20 → ekran değeri .title2) / «COMBO» (10 → etiket .caption2) "
                         "kendi rolünün çapasıyla ölçekli değil")


RDL = UYG / "Extensions&Enums/RDLYazi.swift"
KR_TABLO: list[tuple[float, str]] = []   # (rol puntosu, rolün stili) — RDLYazi.swift'ten okunur (Ş-D2: birebir)


def kr_tablo_oku() -> list[tuple[float, str]]:
    """`RDLYaziRolu.punto` + `.stil` switch'lerini okur → [(punto, stil)] artan. Okunamazsa []."""
    t = k_kodsuz(RDL.read_text(encoding="utf-8"))
    p = re.search(r"var punto: CGFloat \{(.*?)\n    \}", t, flags=re.S)
    st = re.search(r"var stil: Font\.TextStyle \{(.*?)\n    \}", t, flags=re.S)
    if not p or not st:
        return []
    punto: dict[str, float] = {}
    for roller, deger in re.findall(r"case ([.\w, ]+?): return ([\d.]+)", p.group(1)):
        for r in re.findall(r"\.(\w+)", roller):
            punto[r] = float(deger)
    stil: dict[str, str] = {}
    varsayilan = re.search(r"default: return \.(\w+)", st.group(1))
    for roller, deger in re.findall(r"case ([.\w, ]+?): return \.(\w+)", st.group(1)):
        for r in re.findall(r"\.(\w+)", roller):
            stil[r] = deger
    if not varsayilan:
        return []
    cift = {(n, stil.get(r, varsayilan.group(1))) for r, n in punto.items()}
    return sorted(cift)


def kr_bant(n: float) -> str:
    """Rol = puntosu ≤ n olan en büyük rol (taban rolün altı en küçük rol); çapa o rolün `stil`i. 14 → kart başlığı `.headline`."""
    aday = [st for pn, st in KR_TABLO if pn <= n]
    return aday[-1] if aday else KR_TABLO[0][1]


KR_CAGRI = re.compile(r"\.(?:mono|sistem)Olcekli\((?:normalize\()?\s*([^,]*?)\)?\s*,\s*relativeTo:\s*")
# Rol tablosunun çapaları (+ .body: süpürmenin eski kardeş çapası). `.caption` · `.subheadline` · `.callout` · `.headline`
# rol tablosunda değil — önceki dilimlerin kendi seçimi (DayLedger · Hunt · RecordHall · Sefer · WhatRemains); KR onları
# yargılamaz, sayar.


def kr_capa(c: str, i: int) -> str:
    d, j = 0, i
    while j < len(c):
        ch = c[j]
        if ch in "([":
            d += 1
        elif ch in ")]":
            if d == 0:
                break
            d -= 1
        elif ch == "," and d == 0:
            break
        j += 1
    return c[i:j].strip()


def kr_beklenen(boy: str) -> str | None:
    e = boy.strip()
    if re.fullmatch(r"\d+(?:\.\d+)?", e):
        return "." + kr_bant(float(e))
    t = re.fullmatch(r"(.+?)\s*\?\s*(\d+(?:\.\d+)?)\s*:\s*(\d+(?:\.\d+)?)", e)
    if t:
        a, b = kr_bant(float(t.group(2))), kr_bant(float(t.group(3)))
        return "." + a if a == b else f"{t.group(1).strip()} ? .{a} : .{b}"
    return None


def kardes_rol(yasa: dict) -> int:
    """KR — 39-delta: uygulamanın HER `monoOlcekli` / `sistemOlcekli` çağrısı (yığın şartı yok, tek başına duran yazı da),
    her çapa yargılanır (rol tablosu dışı `.caption` · `.headline` … da), punto değişkense ⚪ değil 🔴 (rolü okunamaz)."""
    global KR_TABLO
    try:
        KR_TABLO = kr_tablo_oku()
    except OSError as e:
        yasa["V1"].append(f"KR: RDLYazi.swift okunamadı: {e}")
        return 0
    if len({st for _, st in KR_TABLO}) < 5:
        yasa["V1"].append(f"KR: rol tablosu okunamadı ({KR_TABLO})")
        return 0
    n = 0
    for p in sorted(UYG.rglob("*.swift")):
        if p.name in ("ToastMessageView.swift", "Font.swift"):
            continue
        try:
            s = k_kodsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"KR: {p.name}: {e}")
            continue
        for k in KR_CAGRI.finditer(s):
            n += 1
            capa = kr_capa(s, k.end())
            bek = kr_beklenen(k.group(1))
            satir = s[:k.start()].count("\n") + 1
            if bek is None:
                yasa["KR"].append(f"{p.relative_to(UYG)}:{satir}: punto «{k.group(1).strip()}» değişken — rolü okunamaz (koşullu sabit ya da literal ister)")
            elif re.sub(r"\s+", "", capa) != re.sub(r"\s+", "", bek):
                yasa["KR"].append(f"{p.relative_to(UYG)}:{satir}: punto {k.group(1).strip()} çapası {capa} (rolün çapası {bek})")
    return n


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    yasa["V1"] = []
    for p in (BALON, METIN, SERIT, SAYI, EK, EN, TR, PROBE):
        if not p.exists():
            yasa["V1"].append(f"dosya yok: {p.relative_to(KOK)}")
    if not yasa["V1"]:
        try:
            balon(yasa)
            sayi(yasa)
            swiftc(yasa)
            kardes(yasa)
            if kardes_rol(yasa) < 150:
                yasa["V1"].append("KR vakum: rol çapası denetlenen ölçekli kardeş < 150")
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {e}")
    kirmizi = [k for k, v in yasa.items() if v and k != "V1"]
    for k in YASALAR:
        if yasa[k]:
            print(f"🔴 {k} {YASALAR[k]}")
            for s in yasa[k]:
                print(f"     · {s}")
        else:
            print(f"✓ {k} {YASALAR[k]}")
    if yasa["V1"]:
        print("⚪ V1 ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"     · {s}")
        return 2
    print("🟢 x415_tarama2 temiz (balon tek çapa · Çetele sayısı gruplu · satır tek parça · düğüm ızgarası ölçülür · kardeş ölçek 0)"
          if not kirmizi else "🔴 x415_tarama2 KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
