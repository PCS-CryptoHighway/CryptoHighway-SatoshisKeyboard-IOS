#!/usr/bin/env python3
"""
KABUK KİMLİK NÖBETİ — bir kabuk yuvası aynı `content`i iki dalda çizemez
(2026-10-22, iOS Blok 381 · DERSLER KARAR 119 O1; dal `sk-ios-ustcam-381`)

═══ KAPATILAN KUSUR (ölçüldü, Blok 371 karnesi `karne/ilk-371/SAYIM.md`) ═══
Pro › ACTIVITY ilk dokunuşta ActivityView iki kez kuruluyordu (R1: doğum 2,
ölüm 1, `fetchEquippedItems` 4; 2 koşu × EN/TR). Kök `SKUstCamYuvasi`:
`if icerikte { content.overlay(…) } else { content.safeAreaInset(…) }`.
`icerikte` (`cubukIcerikte`) çipe dokununca `true → false` döner; `content`
öteki dala geçer, SwiftUI onu YENİ kimlik sayar: alt ağacın bütün `@State`/
`@StateObject`ı sıfırlanır, her `.task` iki kez koşar (iptal edilen ilki de
ağ çağrısını yapıyordu). Dalsız ikiz (R4) ve Train yolu (R3): doğum 1, çağrı 2.
Düzeltme O1: `content` tek kez, dal yalnız bindirme/inset kapanışının içinde.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 `CryptoHighway/SK/Kabuk/**/*.swift` içindeki her `ViewModifier` gövdesinde
   (`func body(content: Content) -> some View`) `content` aynı `if/else`
   zincirinin ya da aynı `switch`in İKİ ayrı dalında geçmez. Tek istisna
   `if #available(…)`: işletim sistemi sürümü süreç boyunca değişmez, dal
   çalışma anında dönemez. (`#if` derleme dalıdır, `if` sayılmaz.)
Y2 `SKUstCamYuvasi` (O1 biçimi): gövdede `content` TAM BİR kez, hiçbir `{`
   bloğunun içinde değil (gövde derinliği 0); dal yalnız kapanışlarda:
   `.overlay(alignment: .top) {` içinde `if icerikte { SKSaatSeridi() }`,
   `.safeAreaInset(edge: .top, spacing: 0) {` içinde
   `if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }`. Eksiltme
   yok: saat şeridi ve üst cam ikisi de yerinde.
Y0 VAKUM: kabuk klasörü, en az bir ViewModifier gövdesi ve `SKUstCamYuvasi`
   bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir.
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK_DIZINI = KOK / "CryptoHighway" / "SK" / "Kabuk"
KABUK = KABUK_DIZINI / "SKKabuk.swift"
GOVDE = r"func body\(content: Content\) -> some View"
CONTENT = re.compile(r"\bcontent\b")


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (uzunluk korunur)."""
    out = []
    i, n = 0, len(metin)
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif metin.startswith("/*", i):
            j = metin.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", metin[i:j])); i = j
        elif c == '"':
            j = i + 1
            while j < n and metin[j] != '"':
                j += 2 if metin[j] == "\\" else 1
            j = min(j + 1, n)
            out.append('"' + " " * max(0, j - i - 2) + ('"' if j - i >= 2 else "")); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def kapanis(metin: str, ac: int) -> int:
    """`metin[ac] == '{'` → eşleşen `}`ün indeksi (yoksa -1)."""
    d = 0
    for j in range(ac, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return j
    return -1


def govdeler(metin: str):
    """(satır, struct adı, gövde başı, gövde sonu) — `{` ile `}` arası, maskeli metinde."""
    for m in re.finditer(GOVDE, metin):
        ac = metin.find("{", m.end())
        son = kapanis(metin, ac) if ac >= 0 else -1
        if son < 0:
            continue
        adlar = re.findall(r"struct (\w+)\s*:\s*ViewModifier", metin[:m.start()])
        yield metin[:m.start()].count("\n") + 1, (adlar[-1] if adlar else "?"), ac + 1, son


def dallar(govde: str):
    """Gövdedeki her if/else zinciri ve switch: (tür, koşul, [dal metinleri])."""
    sonuc = []
    for m in re.finditer(r"(?<![#\w])(if|switch)\b", govde):
        once = govde[:m.start()].rstrip()
        if m.group(1) == "if" and re.search(r"(?<![#\w])else$", once):
            continue  # `else if` zincirin parçası; zinciri baştaki `if` okur
        ac = govde.find("{", m.end())
        if ac < 0:
            continue
        kosul = govde[m.end():ac].strip()
        son = kapanis(govde, ac)
        if son < 0:
            continue
        if m.group(1) == "switch":
            ic = govde[ac + 1:son]
            parca = re.split(r"(?m)^\s*(?:case\b|default\s*:)", ic)
            sonuc.append(("switch", kosul, parca[1:]))
            continue
        kollar = [govde[ac + 1:son]]
        j = son + 1
        while True:
            e = re.match(r"\s*else\s*", govde[j:])
            if not e:
                break
            j += e.end()
            if govde.startswith("if", j) and not re.match(r"\w", govde[j + 2:j + 3]):
                ac2 = govde.find("{", j)
            elif govde.startswith("{", j):
                ac2 = j
            else:
                break
            son2 = kapanis(govde, ac2)
            if son2 < 0:
                break
            kollar.append(govde[ac2 + 1:son2])
            j = son2 + 1
        sonuc.append(("if", kosul, kollar))
    return sonuc


def derinlik0(govde: str, konum: int) -> bool:
    return govde[:konum].count("{") == govde[:konum].count("}")


def main() -> int:
    ihlaller = []
    dosyalar = sorted(KABUK_DIZINI.rglob("*.swift")) if KABUK_DIZINI.is_dir() else []
    if not dosyalar or not KABUK.is_file():
        print("🔴 KABUK KİMLİK İHLALİ: Y0 kabuk klasörü / SKKabuk.swift bulunamadı — vakum.")
        return 1
    toplam = istisna = 0
    ust = None
    for p in dosyalar:
        m = maskele(p.read_text(encoding="utf-8", errors="replace"))
        for satir, ad, bas, son in govdeler(m):
            toplam += 1
            g = m[bas:son]
            if ad == "SKUstCamYuvasi" and p == KABUK:
                ust = g
            for tur, kosul, kollar in dallar(g):
                icerenler = sum(1 for k in kollar if CONTENT.search(k))
                if icerenler < 2:
                    continue
                if tur == "if" and kosul.startswith("#available("):
                    istisna += 1
                    continue
                ihlaller.append(f"Y1 {p.relative_to(KOK)}:{satir} `{ad}`: `content` aynı `{tur} {kosul}` yapısının "
                                f"{icerenler} dalında — dal dönünce alt ağaç yeni kimlikle yeniden kurulur.")
    if toplam == 0 or ust is None:
        print(f"🔴 KABUK KİMLİK İHLALİ: Y0 ViewModifier gövdesi {toplam} · `SKUstCamYuvasi` "
              f"{'yok' if ust is None else 'var'} — vakum.")
        return 1

    # Y2 — SKUstCamYuvasi O1 biçimi.
    konumlar = [x.start() for x in CONTENT.finditer(ust)]
    if len(konumlar) != 1:
        ihlaller.append(f"Y2 `SKUstCamYuvasi` gövdesinde `content` {len(konumlar)} kez (tam 1).")
    elif not derinlik0(ust, konumlar[0]):
        ihlaller.append("Y2 `SKUstCamYuvasi` `content`i bir blok/dal içinde çiziyor (gövde derinliği 0 değil).")
    duz = re.sub(r"\s+", " ", ust)
    for kalip in (r"\.overlay\(alignment: \.top\) \{ if icerikte \{ SKSaatSeridi\(\) \} \}",
                  r"\.safeAreaInset\(edge: \.top, spacing: 0\) \{ if !icerikte \{ SKUstCam\(dunya: dunya, etkinCip: etkinCip\) \} \}"):
        if not re.search(kalip, duz):
            ihlaller.append(f"Y2 `SKUstCamYuvasi`: `{kalip.replace(chr(92), '')}` yok — dal kapanışın içinde değil ya da öğe eksik.")

    if ihlaller:
        print(f"🔴 KABUK KİMLİK İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: DERSLER KARAR 119 (O1) · iOS 371 karnesi `karne/ilk-371/SAYIM.md` · DURUM.md › Blok 381.")
        return 1
    print(f"✅ KABUK KİMLİK TEMİZ: {len(dosyalar)} kabuk dosyası · {toplam} ViewModifier gövdesi · `content` iki dalda 0 "
          f"(`#available` istisnası {istisna}) · `SKUstCamYuvasi` content 1, derinlik 0, saat şeridi + üst cam kapanışta")
    return 0


sys.exit(main())
