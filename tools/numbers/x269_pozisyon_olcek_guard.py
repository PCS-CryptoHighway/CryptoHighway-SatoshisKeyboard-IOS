#!/usr/bin/env python3
"""x269_pozisyon_olcek_guard — açık pozisyon çizgileri grafiğin ölçeğini zorlamaz (X269, TF 2017 öncesi).

Görülen (kare `TF-2017-kanit/pozisyon-akisi-2/04-A-long-grafik-tam.png`): Fun 1,0× LONG açıkken 544-b
kapsaması LIQ çizgisini sığdırmak için fiyat eksenini açıyor; mumlar tepede düz çizgiye eziliyor,
eksen sayıları kayboluyor. Prototip `sk-prototype/src/screens/terminal/PriceChart.tsx` (Terminal ·
ArenaDuel · ArenaRoyale · lfa/FocusSession hepsi bu bileşen) çizgileri `createPriceLine` ile ekler ve
ölçeğe KATMAZ: lightweight-charts 5.2.1 `_autoscaleInfoImpl` yalnız mumların düşük/yüksek'ini okur;
aralık dışı çizginin y'si bölme dışında kalır → çizgi kırpılır, eksen etiketi yalnız kenara yarım
taşıyorsa yaslanır (`_fixLabelOverlap`), tamamen dışarıdaysa görünmez. Bu nöbet aynısını mühürler.

═══ DENETİMLER ═══
  P1 BAYRAK — `SKFiyatCizgisi` `var olcegeGirer = true` taşır (varsayılan: 544-b kapsaması bugünkü gibi).
  P2 ÇAĞRI — `fiyatCizgileriniUygula` `olcegiKapsa`ya yalnız `istenen.filter(\\.olcegeGirer)` verir.
  P3 YİNE ÇİZİLİR — aynı işlev HER `spec in istenen` için `createPriceLine` / `applyOptions` der (süzgeç
     yok) ve `secenekler` bayrağı okumaz (`lineVisible: true`): aralık içindeki pozisyon çizgisi çizilir.
  P4 POZİSYON ÇİZGİLERİ — kimliği `poz|arena|arena.r|lsa` · `entry|liq|tp|sl|trail` olan her
     `SKFiyatCizgisi(…)` çağrısı `olcegeGirer: false` der; beklenen 11 kimliğin hepsi bulunur.
  P5 BAŞKASI KAPSANIR — Train çizgileri ve emir formu önizlemesi (`form.tp` / `form.sl`) `olcegeGirer:
     false` DEMEZ (544-b: P02 TP 1,5 ATR, P03 RANGE LOW, form TP/SL ekran dışı kalmasın).
  V  VAKUM — `SKFiyatCizgisi(` çağrısı ≥ 30 (taranan kök `CryptoHighway/SK`).
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CH = os.path.join(KOK, "CryptoHighway/NewComponents/Crypto/TradingChart.swift")
SK = os.path.join(KOK, "CryptoHighway/SK")
POZ = re.compile(r"^(poz|arena|arena\.r|lsa)\.(entry|liq|tp|sl|trail)$")
BEKLENEN = {"poz.entry", "poz.liq", "poz.tp", "poz.sl", "poz.trail", "arena.entry", "arena.liq",
            "arena.r.entry", "arena.r.liq", "lsa.entry", "lsa.liq"}


def oku(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def kaynaklar():
    d = {}
    for kok, _, dosyalar in os.walk(SK):
        for ad in dosyalar:
            if ad.endswith(".swift"):
                p = os.path.join(kok, ad)
                d[os.path.relpath(p, KOK)] = oku(p)
    return d


def govde(t, bas):
    i = t.find(bas)
    if i < 0:
        return None
    j = t.find("{", i)
    derin = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            derin += 1
        elif t[k] == "}":
            derin -= 1
            if derin == 0:
                return t[i:k + 1]
    return None


def cagrilar(t):
    """Her `SKFiyatCizgisi(` çağrısının parantez içi (dengeli)."""
    sonuc = []
    for m in re.finditer(r"SKFiyatCizgisi\(", t):
        i, derin = m.end(), 1
        while i < len(t) and derin:
            derin += {"(": 1, ")": -1}.get(t[i], 0)
            i += 1
        sonuc.append(t[m.end():i - 1])
    return sonuc


def denetle(ch, sk):
    k = []
    yapi = govde(ch, "struct SKFiyatCizgisi")
    if not yapi or not re.search(r"\n\s*var olcegeGirer = true\n", yapi):
        k.append("P1 · SKFiyatCizgisi `var olcegeGirer = true` taşımıyor")
    uygula = govde(ch, "func fiyatCizgileriniUygula(") or ""
    if "olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))" not in uygula:
        k.append("P2 · olcegiKapsa yalnız ölçeğe giren çizgileri almıyor (istenen.filter(\\.olcegeGirer))")
    if not re.search(r"for spec in istenen \{", uygula) or "series.createPriceLine(options: spec.secenekler)" not in uygula:
        k.append("P3 · her istenen çizgi createPriceLine almıyor (süzgeç ya da çağrı eksik) — aralık içindeki çizgi çizilmez")
    secenek = govde(yapi or "", "var secenekler:") or ""
    if "olcegeGirer" in secenek or "lineVisible: true" not in secenek:
        k.append("P3 · secenekler ölçek bayrağına bağlı ya da lineVisible true değil — çizgi gizlenir")
    toplam, bulunan = 0, set()
    for yol, t in sorted(sk.items()):
        for c in cagrilar(t):
            toplam += 1
            m = re.match(r'\s*id:\s*"([^"]+)"', c)
            if not m:
                continue
            kimlik = m.group(1)
            hayir = re.search(r"olcegeGirer:\s*false", c) is not None
            if POZ.match(kimlik):
                bulunan.add(kimlik)
                if not hayir:
                    k.append(f"P4 · {yol} {kimlik} pozisyon çizgisi ölçeğe giriyor (olcegeGirer: false yok)")
            elif hayir:
                k.append(f"P5 · {yol} {kimlik} ölçekten çıkarılmış — yalnız pozisyon çizgileri çıkar (544-b)")
    eksik = BEKLENEN - bulunan
    if eksik:
        k.append(f"P4 · pozisyon çizgisi bulunamadı: {', '.join(sorted(eksik))}")
    return k, toplam, len(bulunan)


def main():
    k, toplam, poz = denetle(oku(CH), kaynaklar())
    if toplam < 30:
        k.append(f"V · SKFiyatCizgisi çağrısı {toplam} < 30 (dedektör kör)")
    if k:
        for x in k:
            print("  · " + x)
        print(f"🔴 X269 POZİSYON ÇİZGİSİ ÖLÇEĞİ — {len(k)} bulgu")
        return 1
    print(f"✅ X269 POZİSYON ÇİZGİSİ ÖLÇEĞİ — {poz} pozisyon çizgisi ölçek dışı · {toplam - poz} öteki çizgi 544-b kapsamında · hepsi çizilir")
    return 0


if __name__ == "__main__":
    sys.exit(main())
