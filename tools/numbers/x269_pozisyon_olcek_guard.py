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
  P6 EKSEN SAYILARI — `eksenGizlemeyiOlc` gizleme oranını `SKOlcekKapsami.olcumMerkezi`nde ölçer: ölçeğe
     giren merkezlerin (canlı + `olcegeGirer`) en küçüğü; ölçek dışı çizgi yalnız başka merkez yoksa. Önce
     en düşük merkez ($189 LIQ) seçiliyordu → 20 pt ≈ fiyatın %15'i → görünür bütün eksen sayıları gizli.
     Saf blok (OLCEK-KAPSAM-SAF) `swiftc` ile derlenir, 6 vaka koşulur.
  V  VAKUM — `SKFiyatCizgisi(` çağrısı ≥ 30 (taranan kök `CryptoHighway/SK`).
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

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


DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
# (olcekte, olcekDisi, beklenen) — Swift kaynak metni; nil = geçerli merkez yok.
VAKALAR = [
    ("[64800]", "[189, 64790]", "64800.0"),            # 1,0× LONG: LIQ ölçek dışı, oran canlıda
    ("[64800, 65100]", "[]", "64800.0"),               # Train / form çizgileri: en küçük (544-b, X102 gibi)
    ("[]", "[189, 64790]", "189.0"),                   # canlı yok, yalnız pozisyon çizgisi: eski davranış
    ("[.nan, 0, -1]", "[]", "nil"),                    # geçersiz fiyat merkez olmaz
    ("[.infinity]", "[5]", "5.0"),
    ("[]", "[]", "nil"),
]


def saf_kos(ch):
    """OLCEK-KAPSAM-SAF bloğunu swiftc ile derleyip `olcumMerkezi` vakalarını koşar → (bulgular, ölçülebildi)."""
    b, e = ch.find("// OLCEK-KAPSAM-SAF:BAS"), ch.find("// OLCEK-KAPSAM-SAF:SON")
    if b < 0 or e < 0:
        return ["P6 · OLCEK-KAPSAM-SAF bloğu yok"], True
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True, timeout=60,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return ["P6 · swiftc bulunamadı — ölçülemedi"], False
    ana = "\n".join(f'print(SKOlcekKapsami.olcumMerkezi(olcekte: {a}, olcekDisi: {d}).map {{ "\\($0)" }} ?? "nil")'
                     for a, d, _ in VAKALAR)
    with tempfile.TemporaryDirectory() as t:
        kaynak, cikti = os.path.join(t, "main.swift"), os.path.join(t, "probe")
        with open(kaynak, "w", encoding="utf-8") as f:
            f.write(ch[b:e] + "\n" + ana + "\n")
        try:
            d = subprocess.run([swiftc, kaynak, "-o", cikti], capture_output=True, text=True, timeout=240,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return ["P6 · saf blok derlenmedi: " + (d.stderr.strip().splitlines() or ["?"])[0][:160]], True
            r = subprocess.run([cikti], capture_output=True, text=True, timeout=30)
        except subprocess.TimeoutExpired:
            return ["P6 · swiftc / probe süre aştı — ölçülemedi"], False
    satir = r.stdout.split()
    k = []
    for (a, d, bek), gor in zip(VAKALAR, satir + ["?"] * len(VAKALAR)):
        if gor != bek:
            k.append(f"P6 · olcumMerkezi(olcekte: {a}, olcekDisi: {d}) = {gor} (beklenen {bek})")
    return k, True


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
    olc = govde(ch, "func eksenGizlemeyiOlc(") or ""
    if "SKOlcekKapsami.olcumMerkezi(olcekte: [canli].compactMap { $0 } + etiketli.filter(\\.olcegeGirer).map(\\.fiyat)" not in olc \
            or "olcekDisi: etiketli.filter { !$0.olcegeGirer }.map(\\.fiyat))" not in olc \
            or "let c = c0 else" not in olc or "merkezler.min()" in olc:
        k.append("P6 · eksenGizlemeyiOlc oranı ölçeğe giren merkezde ölçmüyor — ekran dışı LIQ eksen sayılarını gizler")
    eksik = BEKLENEN - bulunan
    if eksik:
        k.append(f"P4 · pozisyon çizgisi bulunamadı: {', '.join(sorted(eksik))}")
    return k, toplam, len(bulunan)


def main():
    ch = oku(CH)
    k, toplam, poz = denetle(ch, kaynaklar())
    saf, olculdu = saf_kos(ch)
    k += saf
    if toplam < 30:
        k.append(f"V · SKFiyatCizgisi çağrısı {toplam} < 30 (dedektör kör)")
    if k:
        for x in k:
            print("  · " + x)
        print(f"🔴 X269 POZİSYON ÇİZGİSİ ÖLÇEĞİ — {len(k)} bulgu")
        return 1
    print(f"✅ X269 POZİSYON ÇİZGİSİ ÖLÇEĞİ — {poz} pozisyon çizgisi ölçek dışı · {toplam - poz} öteki çizgi 544-b kapsamında · hepsi çizilir · eksen oranı ölçekte (swiftc {len(VAKALAR)} vaka)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
