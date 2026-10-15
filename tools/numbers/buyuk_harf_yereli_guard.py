#!/usr/bin/env python3
"""
BÜYÜK HARF YERELİ — her büyütme yerelini YAZAR, tek yardımcıdan geçer (sk-dil-tarama, 2026-09-30)

═══ BULGU ════════════════════════════════════════════════════════════════
Efsane karesi (`IOS-efsane/karne/efsane/sonra-en.png`): EN dilde
"TRİAL · CAN'T BE REFORGED" · "VİRTUAL $" · "MATERİAL". `.textCase(.uppercase)`
ortamın `locale`ini okur; ortama uygulama dili konmamış bir kökte (probe,
ayrı `UIHostingController`) CİHAZIN dili kalır → Türkçe cihazda İngilizce
metin noktalı İ alır. Ters yönü aynı sınıftır: `String.uppercased()`
yerelsizdir, Türkçe "seviye" → "SEVIYE".
`yazi_rolu_guard` R5 yalnız `Text(x.uppercased())` biçimini SAYIYORDU
(taban 14); `textCase`in yerelini ve öteki biçimleri görmüyordu.

═══ KURAL ════════════════════════════════════════════════════════════════
Büyük harf TEK yardımcıdan geçer (`CryptoHighway/Utils/BuyukHarf.swift`):
  · `x.buyukHarf(.dil)` — oyuncunun okuduğu çevrilmiş metin, UYGULAMA dili
  · `x.buyukHarf(.kod)` — sembol, sunucu kodu, sunucudan gelen EN ad, anahtar
  · `.appBuyukHarf()`   — `textCase` + uygulama dilinin yereli (görünüm)
  · `rdlYazi` rol kasası da uygulama dilinin yerelini ortama koyar.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  B1 Çıplak `.uppercased()` kodda YOK (yorumlar hariç).
  B2 `uppercased(with:` · `localizedUppercase` · `.textCase(` yalnız
     BuyukHarf.swift'te (ve `rdlYazi`nin `.textCase(rol.kasa)`sında).
  B3 Yardımcı UYGULAMA dilini okur: `UygulamaDili.yerel` `app_language`
     kodundan kurulur ve `AppLocale.locale`/`code` ona bakar; `.dil` kipi
     ona, `.kod` kipi `en_US_POSIX`e bağlı; `appBuyukHarf` ve `rdlYazi`
     ortama uygulama yerelini koyar.
  B4 İNGİLİZCE TERİM TR YERELİYLE BÜYÜTÜLMEZ (sk-tr-terim-buyuk, 2026-10-08;
     kare `IOS-k6-birlesim-6/karne/cekmece-gorev/`: ajan çipleri TR'de
     "BRİEF" · "MY POSİTİON"). Koddaki ham literal (`"Brief"`) çevrilmemiş
     İngilizce terimdir (KARAR 57 K4: ürün/komut adı); `.buyukHarf(.dil)` onu
     TR'de İ'li yapar → literal `.kod` ile büyür ya da BÜYÜK harfle saklanır.
     Rol/parametre/tablo/enum yolundan gelen aynı sınıfı
     `tools/i18n/tr_buyuk_ad_guard.py` K1–K5 ölçer.
  V  VAKUM — ≥ 60 `buyukHarf(` çağrısı (süpürge 103 saydı) ve ≥ 5
     `.appBuyukHarf(` (8); dedektör bir çıpa fikstüründe B1'i görmeli.

MUTASYON: `buyuk_harf_yereli_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
YARDIMCI = KAYNAK / "Utils/BuyukHarf.swift"
APPLOCALE = KAYNAK / "Utils/AppLocale.swift"
RDL = KAYNAK / "Extensions&Enums/RDLYazi.swift"

CIPLAK = re.compile(r"\.uppercased\(\s*\)")
YERELLI = re.compile(r"uppercased\(\s*with:|localizedUppercase|\.textCase\(")
CIPA = 'let x = "trial".uppercased()\nText(y).textCase(.uppercase)\n'
# B4 — ham literal + `.buyukHarf(.dil)`; literalde küçük `i` taşıyan ASCII kelime.
LITERAL_DIL = re.compile(r'"((?:[^"\\]|\\.)*)"\s*\.buyukHarf\(\s*\.dil\s*\)')
CIPA_B4 = 'let c = "Brief".buyukHarf(.dil)\nlet d = "BRIEF".buyukHarf(.dil)\nlet e = "Brief".buyukHarf(.kod)\n'


def b4_tara(ad: str, t: str):
    out = []
    for i, s in enumerate(yorumsuz(t).splitlines(), 1):
        for m in LITERAL_DIL.finditer(s):
            w = [k for k in re.findall(r"[A-Za-z]+", re.sub(r"\\\(.*?\)", " ", m.group(1))) if "i" in k]
            if w:
                out.append(f"{ad}:{i}  \"{m.group(1)[:50]}\" ← {' '.join(w)}")
    return out


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"//.*$", "", t, flags=re.M)


def tara(ad: str, t: str):
    b1, b2 = [], []
    for i, s in enumerate(yorumsuz(t).splitlines(), 1):
        if CIPLAK.search(s):
            b1.append(f"{ad}:{i}  {s.strip()[:90]}")
        if YERELLI.search(s):
            b2.append((f"{ad}:{i}  {s.strip()[:90]}", s))
    return b1, b2


def main() -> int:
    if not YARDIMCI.exists() or not RDL.exists():
        print("🔴 VAKUM: BuyukHarf.swift ya da RDLYazi.swift yok")
        return 1
    # V · çıpa: dedektör kendi fikstüründe iki ihlali de görmeli.
    c1, c2 = tara("çıpa", CIPA)
    if len(c1) != 1 or len(c2) != 1:
        print(f"🔴 VAKUM: çıpa fikstüründe B1={len(c1)} B2={len(c2)} (1/1 beklenir) — dedektör kör")
        return 1
    if len(b4_tara("çıpa", CIPA_B4)) != 1:
        print("🔴 VAKUM: B4 çıpası 1 bulgu vermedi (\"Brief\".buyukHarf(.dil)) — dedektör kör")
        return 1

    kirmizi = []
    buyuk = app = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        rel = str(p.relative_to(KOK))
        t = p.read_text(encoding="utf-8")
        kod = yorumsuz(t)
        buyuk += len(re.findall(r"\.buyukHarf\(\s*\.(?:dil|kod)\s*\)", kod))
        app += kod.count(".appBuyukHarf(")
        b1, b2 = tara(rel, t)
        kirmizi += [f"B4 · İngilizce literal TR yereliyle büyütülüyor (.kod ya da BÜYÜK sakla) → {s}"
                    for s in b4_tara(rel, t)]
        kirmizi += [f"B1 · çıplak büyütme (yerelsiz) → {s}" for s in b1]
        for yer, satir in b2:
            if p == YARDIMCI:
                continue
            if p == RDL and satir.strip() == ".textCase(rol.kasa)":
                continue
            kirmizi.append(f"B2 · yardımcı dışında yerelli büyütme → {yer}")

    y = yorumsuz(YARDIMCI.read_text(encoding="utf-8"))
    if (not re.search(r"Locale\(identifier:\s*c\)", y) or "let c = kod" not in y
            or not re.search(r'forKey:\s*"app_language"', y)):
        kirmizi.append("B3 · `UygulamaDili.yerel` uygulama dil kodundan (`app_language`) kurulmuyor")
    a = yorumsuz(APPLOCALE.read_text(encoding="utf-8")) if APPLOCALE.exists() else ""
    if "static var locale: Locale { UygulamaDili.yerel }" not in a or "UygulamaDili.kod" not in a:
        kirmizi.append("B3 · `AppLocale` dil kodunu/yerelini `UygulamaDili`den okumuyor — iki kaynak")
    if not re.search(r'kodYereli\s*=\s*Locale\(identifier:\s*"en_US_POSIX"\)', y):
        kirmizi.append("B3 · `.kod` kipi yerelsiz (en_US_POSIX) değil")
    # Blok 323 (KARAR 110 (e) eki): `.dil` kelime düzeyinde — İngilizce kalan söz
    # yerelsiz, gerisi uygulama yereliyle (`IngilizceSozler.buyut`); `.kod` yerelsiz.
    if not (re.search(r"let\s+yerel\s*=\s*kip\s*==\s*\.dil\s*\?\s*UygulamaDili\.yerel\s*:\s*UygulamaDili\.kodYereli\b", y)
            and re.search(r"kip\s*==\s*\.dil\s*\?\s*IngilizceSozler\.buyut\(String\(self\),\s*yerel:\s*yerel\)\s*:\s*uppercased\(with:\s*yerel\)", y)):
        kirmizi.append("B3 · `buyukHarf` kipi yerele bağlamıyor (.dil → AppLocale.locale + kelime düzeyi)")
    if not re.search(r"\.textCase\(kasa\)\s*\n\s*\.environment\(\\\.locale,\s*UygulamaDili\.yerel\)", y):
        kirmizi.append("B3 · `appBuyukHarf` ortama uygulama yerelini koymuyor")
    r = yorumsuz(RDL.read_text(encoding="utf-8"))
    if not re.search(r"\.textCase\(rol\.kasa\)\s*\n\s*\.environment\(\\\.locale,\s*AppLocale\.locale\)", r):
        kirmizi.append("B3 · `rdlYazi` kasası uygulama yerelini ortama koymuyor (EN'de TRİAL)")

    if buyuk < 60 or app < 5:
        print(f"🔴 VAKUM: buyukHarf {buyuk} (≥ 60) · appBuyukHarf {app} (≥ 5) — süpürge geri alınmış ya da desen kör")
        return 1
    if kirmizi:
        for s in kirmizi[:40]:
            print(f"  · {s}")
        print(f"🔴 BÜYÜK HARF YERELİ — {len(kirmizi)} ihlal: büyük harf yerelini yazmıyor (TR'de I/İ, EN'de İ).")
        return 1
    print(f"✅ BÜYÜK HARF YERELİ TEK YARDIMCIDA — {buyuk} `buyukHarf(.dil|.kod)` · {app} `appBuyukHarf` · "
          "çıplak `.uppercased()` 0 · İngilizce literal `.dil` 0 · rdlYazi uygulama yerelinde")
    return 0


sys.exit(main())
