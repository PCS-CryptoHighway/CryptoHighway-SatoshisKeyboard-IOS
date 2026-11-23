#!/usr/bin/env python3
"""x316_poz_rol_guard — Terminal kotasyon satırı tek rol (KARAR 172 · sk-orkestra #316, Server #430 aynası).

Emir kutusu «Size / Entry (est.)» (`sk.terminal.k.*`) büyük harfle, pozisyon paneli «size / entry / mark» küçük
harfle yazıyordu; ikisi de aynı bileşen `SKKotasyonSatiri`. KARAR 172: aynı bileşen, aynı rol, aynı biçim —
etiket baş harfi büyük; tahta cümlesi içindeki küçük harfli kullanım kendi anahtarını alır (bir anahtar iki rol
taşımaz).

═══ DENETİMLER ═══
  R1 ETİKET — SK Swift'inde `SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.(poz|k).X" …` ile çağrılan her
     anahtarın değeri EN + TR katalogda büyük harfle başlar; EN `value:` yedeği EN katalogla aynı. #490: yan yana
     kotasyon bloğunun hücresi (`SKKotasyonCiftleri.Hucre`, `.init(etiket: AppLocale.t(…` aynı rol) de sayılır.
  R2 CÜMLE — `sk.terminal.poz.entry` SK Swift'inde yalnız `SKKotasyonSatiri` / `SKKotasyonCiftleri.Hucre` etiketi olarak geçer (cümle birleştirme
     yok); tahta cümlesi (`SKTahtaSatiriBicim.pozisyon`) `sk.terminal.poz.entryCumle` okur ve o değer iki dilde küçük
     harfle başlar (cümle içi).
  V  VAKUM — R1 ≥ 9 çağrı (pozisyon paneli 9 + emir kutusu 2), R2 tahta çağrısı 1.
"""
import os
import re
import sys

KOK = os.environ.get("SK_X316_KOK") or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CH = os.path.join(KOK, "CryptoHighway")
SK = os.path.join(CH, "SK")
TAHTA = os.path.join(SK, "Terminal/SKTahtaPaneli.swift")
CAGRI = re.compile(r'(?:SKKotasyonSatiri|\.init)\(etiket:\s*AppLocale\.t\("(sk\.terminal\.(?:poz|k)\.[A-Za-z]+)"(?:,\s*value:\s*"([^"]*)")?\)')
TR_UST = {"i": "İ", "ı": "I"}


def oku(p):
    try:
        with open(p, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return None


def katalog(dil):
    s = oku(os.path.join(CH, f"Localization/{dil}.lproj/Localizable.strings")) or ""
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', s, re.M))


def buyuk_mu(s, dil):
    c = s[:1]
    if not c.isalpha():
        return True
    return c == (TR_UST.get(c, c.upper()) if dil == "tr" else c.upper())


def denetle():
    b = []
    kat = {d: katalog(d) for d in ("en", "tr")}
    cagri = 0
    poz_entry_disarida = []
    for kok, _, dosyalar in os.walk(SK):
        for ad in dosyalar:
            if not ad.endswith(".swift"):
                continue
            yol = os.path.join(kok, ad)
            s = oku(yol) or ""
            kod = "\n".join(l for l in s.splitlines() if not l.strip().startswith("//"))
            for m in CAGRI.finditer(kod):
                cagri += 1
                anahtar, yedek = m.group(1), m.group(2)
                for dil in ("en", "tr"):
                    v = kat[dil].get(anahtar)
                    if v is None:
                        b.append(f"R1 · {dil} {anahtar} katalogda yok ({os.path.relpath(yol, CH)})")
                    elif not buyuk_mu(v, dil):
                        b.append(f"R1 · {dil} {anahtar} = «{v}» küçük harfle başlıyor (KARAR 172: etiket baş harfi büyük)")
                if yedek is not None and kat["en"].get(anahtar) is not None and yedek != kat["en"][anahtar]:
                    b.append(f"R1 · {os.path.relpath(yol, CH)} {anahtar} EN yedeği «{yedek}» ≠ katalog «{kat['en'][anahtar]}»")
            for satir in kod.splitlines():
                if '"sk.terminal.poz.entry"' in satir and "SKKotasyonSatiri(etiket:" not in satir and ".init(etiket:" not in satir:
                    poz_entry_disarida.append(f"{os.path.relpath(yol, CH)}: {satir.strip()[:90]}")
    for x in poz_entry_disarida:
        b.append(f"R2 · `sk.terminal.poz.entry` etiket dışında (cümle) kullanılıyor: {x}")
    tahta = oku(TAHTA) or ""
    g = re.search(r"static func pozisyon\(.*?\n    \}", tahta, re.S)
    if not g or '"sk.terminal.poz.entryCumle"' not in g.group(0):
        b.append("R2 · tahta cümlesi (`SKTahtaSatiriBicim.pozisyon`) `sk.terminal.poz.entryCumle` okumuyor")
    for dil in ("en", "tr"):
        v = kat[dil].get("sk.terminal.poz.entryCumle")
        if not v:
            b.append(f"R2 · {dil} sk.terminal.poz.entryCumle katalogda yok (Server #430 aynası)")
        elif buyuk_mu(v, dil) and v[:1].isalpha():
            b.append(f"R2 · {dil} sk.terminal.poz.entryCumle = «{v}» büyük harfle başlıyor (cümle içi küçük)")
    return b, cagri


def main():
    b, n = denetle()
    if n < 11:
        b.append(f"V · R1 çağrı {n} < 11 (dedektör kör)")
    if b:
        for x in b:
            print("  · " + x)
        print(f"🔴 X316 KOTASYON ROLÜ — {len(b)} bulgu")
        return 1
    print(f"✅ X316 KOTASYON ROLÜ — {n} etiket çağrısı baş harfi büyük (EN + TR, yedek = katalog) · poz.entry yalnız etiket · tahta cümlesi poz.entryCumle (küçük)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
