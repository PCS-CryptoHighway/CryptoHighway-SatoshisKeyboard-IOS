#!/usr/bin/env python3
"""x260b_kabuk_soz_guard — TR ekranda kalan kabuk sözleri (X260-B, TF 2017 öncesi).

Sözler Server `src/content/sk/i18n/{en,tr}/*.json` aynasıdır; bu nöbet iOS
kataloğunu ve çekmece kodunu okur (ayna eşitliği `sk_i18n_ayna_guard`ın işi).

═══ DENETİMLER ═══
  F1 Çekmece başlığı dünya adını pil adıyla TEKRARLAMAZ (M0 `ch-sk-m0.html`
     drawerHtml): `sk.bolum.*` değerlerinde «A · A» 0 (EN + TR); kod
     `SKCekmece.baslikMetni` aynı adı tek yazar (kod adı karşılaştırması).
  F2 `sk.bolum.terminal.fun` iki dilde «FUN»; «FUN · RANKED» M0 başlığının
     kendisi, aynen.
  S1 `sk.bolum.store` TR «MAĞAZA», EN «STORE». TR söz yeni değil: aynı rol
     (satın alma mağazası) TR katalogda «Mağaza» (`purchase.guide.a11y`,
     `iap.delivery.pendingBody`) — biri yoksa söz dayanaksız kalır, 🔴.
  K1 Kapalı-durum sözü tek rol (özellik bu sunucuda kapalı): `sk.terminal.kapali`
     cümlesi ile `sk.m3.durum.kapali` etiketi aynı sözleri taşır — etiket,
     cümlenin özne dışı sözlerinin büyük harf hâli; «henüz»/«yet» ikisinde de
     yok (onaylı söz etiket: DENETIM-TR-ONAY-69 :93).
  V  VAKUM — `sk.bolum.*` ≥ 12 anahtar her dilde.
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAT = {d: os.path.join(KOK, f"CryptoHighway/Localization/{d}.lproj/Localizable.strings") for d in ("en", "tr")}
CEKMECE = os.path.join(KOK, "CryptoHighway/SK/Kabuk/SKCekmece.swift")
TR_UST = {"i": "İ", "ı": "I"}


def oku(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def katalog(p):
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', oku(p), re.M))


def tr_buyuk(s):
    return "".join(TR_UST.get(c, c.upper()) for c in s)


def denetle(kat, cekmece):
    k = []
    bolum_say = {}
    for d, c in kat.items():
        bolum = {a: v for a, v in c.items() if a.startswith("sk.bolum.")}
        bolum_say[d] = len(bolum)
        for a, v in bolum.items():
            parca = [p.strip() for p in v.split("·")]
            if len(parca) >= 2 and parca[0] == parca[1]:
                k.append(f"F1 · {d} {a} = «{v}» dünya adı tekrar")
        if c.get("sk.bolum.terminal.fun") != "FUN":
            k.append(f"F2 · {d} sk.bolum.terminal.fun = «{c.get('sk.bolum.terminal.fun')}» (beklenen «FUN»)")
        if c.get("sk.bolum.terminal.ranked") != "FUN · RANKED":
            k.append(f"F2 · {d} sk.bolum.terminal.ranked = «{c.get('sk.bolum.terminal.ranked')}» (M0 başlığı «FUN · RANKED»)")
    g = re.search(r"private func baslikMetni\(.*?\n    \}", cekmece, re.S)
    if not g or not re.search(r"dunyaAdi\.buyukHarf\(\.kod\) == secenek\.etiket\.buyukHarf\(\.kod\)[^\n]*\n\s*\? secenek\.etiket", g.group(0)):
        k.append("F1 · SKCekmece.baslikMetni aynı adı tek yazmıyor (dünya adı == pil adı dalı yok)")
    tr, en = kat["tr"], kat["en"]
    if tr.get("sk.bolum.store") != "MAĞAZA":
        k.append(f"S1 · TR sk.bolum.store = «{tr.get('sk.bolum.store')}» (beklenen «MAĞAZA»)")
    if en.get("sk.bolum.store") != "STORE":
        k.append(f"S1 · EN sk.bolum.store = «{en.get('sk.bolum.store')}» (beklenen «STORE»)")
    for dayanak in ("purchase.guide.a11y", "iap.delivery.pendingBody"):
        if "Mağaza" not in tr.get(dayanak, ""):
            k.append(f"S1 · dayanak {dayanak} TR'de «Mağaza» taşımıyor — MAĞAZA sözü dayanaksız")
    for d, ozne, henuz in (("tr", "Terminal ", "henüz"), ("en", "The terminal is ", "yet")):
        c = kat[d]
        cumle, etiket = c.get("sk.terminal.kapali", ""), c.get("sk.m3.durum.kapali", "")
        if not cumle.startswith(ozne):
            k.append(f"K1 · {d} sk.terminal.kapali özneyle başlamıyor: «{cumle}»")
            continue
        govde = cumle[len(ozne):].rstrip(".")
        beklenen = tr_buyuk(govde) if d == "tr" else govde.upper()
        if etiket != beklenen:
            k.append(f"K1 · {d} etiket «{etiket}» ≠ cümlenin özne dışı sözleri «{beklenen}»")
        if re.search(r"\b" + henuz + r"\b", cumle, re.I) or re.search(r"\b" + henuz + r"\b", etiket, re.I):
            k.append(f"K1 · {d} «{henuz}» onaylı sözde yok (DENETIM-TR-ONAY-69 :93)")
    return k, bolum_say


def main():
    kat = {d: katalog(p) for d, p in KAT.items()}
    k, say = denetle(kat, oku(CEKMECE))
    for d, n in say.items():
        if n < 12:
            k.append(f"V · {d} sk.bolum.* {n} < 12 (dedektör kör)")
    if k:
        for x in k:
            print("  · " + x)
        print(f"🔴 X260-B KABUK SÖZÜ — {len(k)} bulgu")
        return 1
    print(f"✅ X260-B KABUK SÖZÜ — sk.bolum.* EN {say['en']} · TR {say['tr']} tekrar 0 · FUN · MAĞAZA (dayanak 2) · kapalı-durum tek söz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
