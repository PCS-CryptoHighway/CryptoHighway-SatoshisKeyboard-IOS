#!/usr/bin/env python3
"""
X25 ÖLÇER ARALIK NÖBETİ — tek satır ölçeri harf aralığını nereden gelirse gelsin görür (iOS X25 · 549 notu 3da52b84)

═══ NEDEN ═════════════════════════════════════════════════════════════════
`SKTekSatirOlcer` gereken ölçeği HARFSİZ genişlikle hesaplar (`minimumScaleFactor` glifi küçültür, `tracking`i
küçültmez — 544 bulgusu). 549'un ölçeri aralığı yalnız `rdlYazi` yazının İÇİNDEYSE sıfırlayabiliyordu; iki kör yer
kaldı (549 DURUM «Kör kalan» + N4):
  1. Rol ya da `.tracking` ATADA (kapsayıcıda): harfsiz kopya aralığı taşımaya devam ediyordu → hesap eski
     `yuva/doğal` hâline düşüyordu.
  2. `Text`e YAPIŞIK `.tracking(x)` / `.kerning(x)` (eski ekranlar): Text'in kendi değeri ortamdan ezilemez
     (macOS deneyi 11-07: `Text.tracking(5)` dıştan `.tracking(0)` ile 139 pt kalır, View aralığı 99'a iner).
X25: harfsiz kopya `skOlcumDisAraliksiz()` (= içteki `.tracking(0)`) ile atanın aralığını sıfırlar; `skTekSatir`
zincirindeki her elle aralık `skHarfAraligi(x)`ten geçer (aynı çizim, ölçüm kipinde 0 + harf başı bildirim).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  A1 KABLO — ölçerin harfsiz kopyası `skOlcumDisAraliksiz()` çağırır; `skHarfAraligi` ölçüm ortamını okur,
     bildirimi yapar; Release yolu yalnız `.tracking(pt)`; ölçüm bloğu DEBUG içinde.
  A2 PROB — ürünün iki saf bloğu (`HARF-ARALIGI-OLCUM-SAF`, `SK-HARF-ARALIGI`) macOS SwiftUI ile derlenip koşar:
     P1 atadaki View aralığı ölçer kopyasında sıfır · P2 `skHarfAraligi` ölçüm kipinde sıfır + harf başı bildirir ·
     P3 `skHarfAraligi(x)` çizimi `Text.tracking(x)` ile piksel piksel AYNI (görünüm değişmedi) · P4 Release derlemesi
     de aynı çizim · P5 Text'e yapışık aralık ezilemez (yasak A3'ün gerekçesi; SwiftUI değişirse nöbet söyler).
  A3 ZİNCİR — `CryptoHighway/**/*.swift`te her `.skTekSatir()` ifadesi (parantez/küme dengeli geri tarama: kabın
     içindeki yazılar dahil) `.tracking(` / `.kerning(` taşımaz; `SKIkiKatman.swift` (yardımcının evi) hariç.
  V1 VAKUM — en az 874 `skTekSatir` ifadesi tarandı, prob 5 iddia koştu. (#481 + #483 + #485: AX1 rol kuralı tek satır sözleşmesini
     küçültmeyen sözleşmeye taşıdıkça ifade sayısı DÜŞER — 900 → 886 → 874 (#488) ölçülen; taban vakum tabanıdır, kapsam sınırı değil.)
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X25_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KATMAN = UYG / "SK/Bilgi/SKIkiKatman.swift"
# #481 (Ranked kulvar kartı) + #483 (imzalı işlem kaydı · karne · açık kart başlığı) yazıları tek satır sözleşmesinden
# küçültmeyen / saran sözleşmeye taşıdı (rol kuralı; `x443_ax1_train_guard` R18 + R19); #485 (onboarding + AuthOptions marka
# adı, R20) `skTekSatir` taşıyan yazıya dokunmadı (o dosyalarda ifade yoktu). Üç taşımadan sonra birleşik ağaçta ölçülen
# sayı 886 (2026-11-23, `python3 tools/numbers/x25_olcer_aralik_guard.py`) → taban tek değer, ölçülen sayının kendisi: 900 → 886.
# Yeni bir taşıma sayıyı düşürürse taban o işte yeniden ölçülüp indirilir (vakum çapası, kapsam sınırı değil).
# #488 (SK eşiği `SKEsik.swift`, R22): dosyanın 12 `skTekSatir` ifadesi saran / doğal enli sözleşmeye taşındı; ölçülen
# sayı 874 (2026-11-26, aynı komut) → 886 → 874.
ASGARI_IFADE = 874
DEV = {**os.environ, "DEVELOPER_DIR": "/Applications/Xcode.app/Contents/Developer"}

CAPALAR = [
    ("ham.environment(\\.skOlcumAraliksiz, true).fixedSize().skOlcumDisAraliksiz().hidden()",
     "ölçerin harfsiz kopyası atadaki aralığı sıfırlamıyor"),
    ("func skOlcumDisAraliksiz() -> some View { tracking(0) }", "dış aralık sıfırlayıcı değişti"),
    ("func skHarfAraligi(_ pt: CGFloat) -> some View { modifier(SKHarfAraligiUygulayici(pt: pt)) }",
     "skHarfAraligi yardımcısı yok"),
    ("            .tracking(araliksiz ? 0 : pt)\n            .preference(key: SKOlcumHarfAraligiKey.self, value: araliksiz ? pt : 0)",
     "skHarfAraligi ölçüm kipinde sıfırlamıyor / bildirmiyor"),
    ("        #else\n        content.tracking(pt)\n        #endif", "skHarfAraligi Release yolu yalnız tracking değil"),
]

PROB = r'''
import SwiftUI
import AppKit
var bildirilen: CGFloat = -1
@MainActor func gen<V: View>(_ v: V) -> CGFloat { ImageRenderer(content: v.fixedSize()).nsImage?.size.width ?? -1 }
@MainActor func png<V: View>(_ v: V) -> Data? {
    let r = ImageRenderer(content: v.fixedSize()); r.scale = 2
    guard let i = r.nsImage, let t = i.tiffRepresentation else { return nil }
    return NSBitmapImageRep(data: t)?.representation(using: .png, properties: [:])
}
@MainActor func kos() {
    let f = Font.system(size: 20, weight: .black, design: .monospaced)
    let yalin = gen(Text("ABCDEFGH").font(f))
    let araliki = gen(Text("ABCDEFGH").font(f).tracking(5))
    print("P0 \(yalin < araliki ? 1 : 0) \(yalin) \(araliki)")
    #if DEBUG
    func olcer<V: View>(_ ham: V) -> some View { ham.environment(\.skOlcumAraliksiz, true).fixedSize().skOlcumDisAraliksiz() }
    print("P1 \(gen(VStack { olcer(Text("ABCDEFGH").font(f)) }.tracking(5)) == yalin ? 1 : 0)")
    let p2 = gen(olcer(Text("ABCDEFGH").font(f).skHarfAraligi(5)
        .backgroundPreferenceValue(SKOlcumHarfAraligiKey.self) { v in let _ = { bildirilen = v }(); Color.clear }))
    print("P2 \(p2 == yalin && bildirilen == 5 ? 1 : 0) \(p2) \(bildirilen)")
    print("P5 \(gen(olcer(Text("ABCDEFGH").font(f).tracking(5))) == araliki ? 1 : 0)")
    #endif
    let a = png(Text("ABCDEFGH").font(f).tracking(5)), b = png(Text("ABCDEFGH").font(f).skHarfAraligi(5))
    let c = png(Text("Iş 7").font(.system(size: 13, weight: .semibold)).tracking(1.5))
    let d = png(Text("Iş 7").font(.system(size: 13, weight: .semibold)).skHarfAraligi(1.5))
    print("P3 \(a != nil && a == b && c != nil && c == d ? 1 : 0)")
}
@main struct Prob { static func main() { MainActor.assumeIsolated { kos() } } }
'''


def blok(metin: str, ad: str) -> str | None:
    m = re.search(rf"// {ad}:BAS\n(.*?)// {ad}:SON", metin, re.S)
    return m.group(1) if m else None


def prob(katman: str) -> tuple[dict[str, bool], list[str]]:
    h: list[str] = []
    olcum, yardimci = blok(katman, "HARF-ARALIGI-OLCUM-SAF"), blok(katman, "SK-HARF-ARALIGI")
    if olcum is None or yardimci is None:
        return {}, ["V1 VAKUM: HARF-ARALIGI-OLCUM-SAF / SK-HARF-ARALIGI bloğu yok"]
    sonuc: dict[str, bool] = {}
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        (td / "olcum.swift").write_text("import SwiftUI\n" + olcum, encoding="utf-8")
        (td / "yardimci.swift").write_text("import SwiftUI\n" + yardimci, encoding="utf-8")
        (td / "prob.swift").write_text(PROB, encoding="utf-8")
        for kip, bayrak in (("debug", ["-D", "DEBUG"]), ("release", [])):
            dosyalar = [str(td / "yardimci.swift"), str(td / "prob.swift")]
            if kip == "debug":
                dosyalar.insert(0, str(td / "olcum.swift"))
            ikili = td / f"prob-{kip}"
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *bayrak, *dosyalar, "-o", str(ikili)],
                               capture_output=True, text=True, env=DEV)
            if r.returncode != 0:
                h.append(f"A2 PROB ({kip}) derlenmedi — ÖLÇÜLEMEDİ: {(r.stderr or r.stdout).strip()[:300]}")
                continue
            r = subprocess.run([str(ikili)], capture_output=True, text=True, env=DEV, timeout=120)
            for satir in r.stdout.splitlines():
                p = satir.split()
                if p and p[0] in {"P0", "P1", "P2", "P3", "P5"}:
                    anahtar = "P4" if (kip == "release" and p[0] == "P3") else p[0]
                    if kip == "release" and p[0] == "P0":
                        continue
                    sonuc[anahtar] = p[1] == "1"
    adlar = {"P0": "deney zemini (aralık genişletmiyor)", "P1": "atadaki View aralığı ölçer kopyasında sıfırlanmıyor",
             "P2": "skHarfAraligi ölçüm kipinde sıfırlamıyor ya da harf başı bildirmiyor",
             "P3": "skHarfAraligi çizimi Text.tracking ile aynı değil (görünüm değişti)",
             "P4": "Release'de skHarfAraligi çizimi Text.tracking ile aynı değil",
             "P5": "Text'e yapışık aralık artık ezilebiliyor — A3 yasağını yeniden değerlendir"}
    for k, ad in adlar.items():
        if k not in sonuc:
            h.append(f"A2 PROB {k}: sonuç yok — ÖLÇÜLEMEDİ")
        elif not sonuc[k]:
            h.append(f"A2 PROB {k}: {ad}")
    return sonuc, h


def kodsuz(satir: str) -> str:
    """Dize ve yorumları boşalt (küme/parantez sayımı için)."""
    satir = re.sub(r'"(?:\\.|[^"\\])*"', '""', satir)
    return satir.split("//", 1)[0]


def ifade(satirlar: list[str], i: int) -> str:
    """`.skTekSatir()`in uygulandığı ifadenin metni: zincir başına ve açık kalan kümelerin başına kadar geri."""
    on = satirlar[i].split(".skTekSatir()", 1)[0]
    parca = [on]
    derinlik = sum(kodsuz(on).count(c) for c in ")}]") - sum(kodsuz(on).count(c) for c in "({[")
    j = i
    ilk = on
    while j > 0 and (derinlik > 0 or not ilk.strip() or ilk.lstrip().startswith(".")):
        j -= 1
        s = satirlar[j]
        k = kodsuz(s)
        derinlik += sum(k.count(c) for c in ")}]") - sum(k.count(c) for c in "({[")
        parca.insert(0, s)
        ilk = s
    return "\n".join(parca)


def zincir_ihlalleri() -> tuple[int, list[str]]:
    ihlal: list[str] = []
    sayi = 0
    for p in sorted(UYG.rglob("*.swift")):
        if p.name == "SKIkiKatman.swift":
            continue
        satirlar = p.read_text(encoding="utf-8").split("\n")
        for i, s in enumerate(satirlar):
            if ".skTekSatir()" not in kodsuz(s):
                continue
            sayi += 1
            metin = "\n".join(kodsuz(x) for x in ifade(satirlar, i).split("\n"))
            if re.search(r"\.(tracking|kerning)\(", metin):
                ihlal.append(f"{p.relative_to(KOK)}:{i + 1}")
    return sayi, ihlal


def main() -> int:
    hata: list[str] = []
    try:
        katman = KATMAN.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 X25 ÖLÇER ARALIK: SKIkiKatman okunamadı — ÖLÇÜLEMEDİ: {e}")
        return 1
    for metin, ad in CAPALAR:
        if katman.count(metin) != 1:
            hata.append(f"A1 KABLO: {ad}")
    olcum = blok(katman, "HARF-ARALIGI-OLCUM-SAF") or ""
    bas = katman.find("// HARF-ARALIGI-OLCUM-SAF:BAS")
    if bas < 0 or katman.rfind("#if DEBUG", 0, bas) < katman.rfind("#endif", 0, bas):
        hata.append("A1 KABLO: ölçüm bloğu DEBUG dışında")
    if "skOlcumDisAraliksiz" not in olcum:
        hata.append("A1 KABLO: dış aralık sıfırlayıcı ölçüm bloğunda değil")
    sonuc, h = prob(katman)
    hata += h
    sayi, ihlal = zincir_ihlalleri()
    for x in ihlal:
        hata.append(f"A3 ZİNCİR: {x} — tek satır yazıda elle `.tracking`/`.kerning` (ölçer göremez) → `skHarfAraligi(x)`")
    if sayi < ASGARI_IFADE:
        hata.append(f"V1 VAKUM: yalnız {sayi} skTekSatir ifadesi (asgari {ASGARI_IFADE})")
    if hata:
        print("🔴 X25 ÖLÇER ARALIK:")
        for x in hata:
            print("   ✕ " + x)
        return 1
    print(f"✅ x25_olcer_aralik: {sayi} skTekSatir ifadesi elle aralıksız · prob {sum(sonuc.values())}/{len(sonuc)} "
          "(atadaki aralık sıfır · skHarfAraligi ölçülür + aynı çizim Debug/Release · Text'e yapışık aralık ezilemez)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
