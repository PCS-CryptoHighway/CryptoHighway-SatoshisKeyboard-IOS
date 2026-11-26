#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #457: LFA ray geçişinin ARA KARELERİNDE alt yazı / ad kontrastı ≥ 4,5:1 (2026-11-26)

Bulan: denetci-3, #456 denetimi (uç 6949e1eca), hüküm sk-orkestra #456 yorum 7054471233. Kare
`TF-2017-kanit/x456-lfa-isik/denetci-3/d3b-isik-L-en-bagli-c-1845ms.png`: ULTI penceresi kapanırken yazı pasif
renge ANINDA geçiyor (`.animation(nil, value: lfaStore.canUltimate)`), ama hapın kendi amber göstergesi 0,42 sn
yay ile kayarak yazının altından çıkıyordu → pasif amber alt yazı yarı saydam amberin üstünde 3,60:1 (sol yarı
5,88). Aynı kök ONE/OMEG penceresi kapanırken de vardı (pasif menekşe alt yazı menekşe göstergenin üstünde).
Onarım (`LFAPlayView.rayHapZemini`): gösterge yalnız SEÇİLİ yuvanın hapında görünür; görünürlük yazı rengiyle
aynı karede, animasyonsuz değişir. Kayma korunur (varış hapında yay ile kayarak girer). Son durumlar aynı.

  Y1 GÖRÜNÜRLÜK BAĞI — `rayHapZemini` göstergesi, yay `offset`inden SONRA
     `.opacity(raySecimSirasi == CGFloat(yuva) ? 1 : 0)` + `.animation(nil, value: activeActionSlot)` taşır.
  Y2 ZAMAN ÇİZELGESİ — kod okunur (görünürlük kuralı, yazı geçişinin animasyonu, gösterge opaklıkları, alt yazı
     opaklığı, pasif karışım 0,45, Pro paleti, `acikHap` tarifi) ve üç yuva arasındaki 6 geçişin her biri
     (+ ONE → orta boss fazıyla) 0–1,2 sn, 120 Hz kare kare benzetilir: SwiftUI yayı (response 0,42 · damping
     0,78, kütle 1), her hapta göstergenin örttüğü / örtmediği zemin, o karenin yazı rengi. Yazı genişliği
     KÖTÜMSER alınır (yazı hapın tamamı): gösterge hapın herhangi bir yerindeyse yazı hem örtülü hem açık zeminde
     sayılır → EN / TR farkı (yazı eni) sonucu değiştiremez. Zemin (cam + hapın kendi dolgusu) simülatörde ölçülen
     piksellerdir (aşağıda `CAM`, kaynak kare + bölge). Her karede en düşük kontrast ≥ 4,5.
  Y3 KALİBRASYON — model ölçülen kareyi yeniden üretir: (a) eski kural (gösterge her hapta görünür) ULTI kapanışında
     3,60 ± 0,15 verir (denetçinin karesi 3,60–3,63) — model hatayı GÖRÜR; (b) kalıcı ONE pasif alt yazı 4,70 ± 0,1
     (kare 4,69–4,71); (c) kapalı ULTI örtülü zemin rengi kareyle ±2 aynı (111, 84, 34).
  V1 VAKUM — dosyalar okunur, çıpalar bulunur.

Ölçülemedi (kapsam dışı değil, kanıt yolu yok): Simple / Focus / V / Default temalarının cam pikselleri (kareler
yalnız Pro); Y2 bu temalarda koşmaz. Onarımın yapısal güvencesi her temada aynı: giden hapın yazısı, kendi
göstergesi olmadan, kalıcı pasif hâlindeki zeminle aynı zemindedir.

Koşum: python3 tools/numbers/x457_ray_gecis_kontrast_guard.py · Mutasyon: `x457_ray_gecis_kontrast_mutasyon.py`.
"""
from __future__ import annotations

import math
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
TEMA = KOK / "CryptoHighway/Extensions&Enums/SKTema.swift"
RENK = KOK / "CryptoHighway/Extensions&Enums/Color.swift"

ESIK = 4.5
YAY = "RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78))"
GORUNURLUK = ".opacity(raySecimSirasi == CGFloat(yuva) ? 1 : 0)"
# Simülatörde ölçülen hap zemini (cam + hapın kendi pasif dolgusu, gösterge yok), sRGB.
# Kaynak: TF-2017-kanit/x456-lfa-isik/denetci-3/, kontrast.swift (medyan zemin), 1206 × 2622 kare.
CAM = {
    "L": {  # d3b-…-L-en-bagli-*  (alt yazı satırı y 2228–2254)
        0: [(53, 52, 44), (46, 49, 46)],   # d3b-isik-L-en-bagli-c-1845ms x 200–300 · k-one-secili x 200–385
        1: [(33, 42, 47), (33, 41, 46)],   # k-one-secili x 545–662 · k-ulti-acik x 545–662
        2: [(41, 46, 63)],                 # k-ulti-acik x 860–975 (+ c-1845ms aynı)
    },
    "AX1": {  # d3b-…-AX1-tr-bagli-*  (alt yazı satırı y 2188–2220)
        0: [(46, 49, 46)],                 # k-one-secili x 165–415
        1: [(33, 43, 47), (33, 42, 47)],   # k-one-secili · k-ulti-acik x 535–672
        2: [(41, 46, 63)],                 # k-ulti-acik x 858–975
    },
}
OLCULEN_ULTI_ORTULU = (111, 84, 34)   # c-1845ms x 320–380 medyan zemin
OLCULEN_ULTI_KAYMA = 3.60             # c-1845ms x 320–380 (denetçi 3,63)
OLCULEN_ONE_PASIF = 4.70              # k-ulti-acik x 860–975 (denetçi 4,69–4,70)


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def hexrgb(h: str) -> tuple[float, float, float]:
    v = int(h, 16)
    return (float(v >> 16 & 255), float(v >> 8 & 255), float(v & 255))


def ust(src, a, alt):
    return tuple(s * a + b * (1 - a) for s, b in zip(src, alt))


def karis(a, b, f):
    return tuple(x + (y - x) * f for x, y in zip(a, b))


def lum(p) -> float:
    def lin(c):
        s = c / 255
        return s / 12.92 if s <= 0.04045 else ((s + 0.055) / 1.055) ** 2.4
    return 0.2126 * lin(p[0]) + 0.7152 * lin(p[1]) + 0.0722 * lin(p[2])


def oran(a, b) -> float:
    la, lb = lum(a), lum(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def yay(t: float, response=0.42, zeta=0.78) -> float:
    """SwiftUI spring(response:dampingFraction:) adım yanıtı 0 → 1 (kütle 1, ω0 = 2π / response)."""
    if t <= 0:
        return 0.0
    w0 = 2 * math.pi / response
    wd = w0 * math.sqrt(1 - zeta * zeta)
    return 1 - math.exp(-zeta * w0 * t) * (math.cos(wd * t) + zeta * w0 / wd * math.sin(wd * t))


def kolay(t: float, d=0.25) -> float:
    if t <= 0:
        return 0.0
    if t >= d:
        return 1.0
    x = t / d
    return x * x * (3 - 2 * x)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y1", "Y2", "Y3", "V1")}
    try:
        ham = LFA.read_text(encoding="utf-8")
        tema = TEMA.read_text(encoding="utf-8")
        renk = RENK.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x457_ray_gecis_kontrast: V1 · dosya okunamadı: {e}")
        return 1
    t = yorumsuz(ham)

    # ── Kodu oku ────────────────────────────────────────────────────────────
    zb = blok(t, "private func rayHapZemini(", "\n    }\n")
    if zb is None:
        yasa["V1"].append("`rayHapZemini` yok")
        zb = ""
    m = re.search(r"\.offset\(x: \(raySecimSirasi - CGFloat\(yuva\)\) \* \(w \+ g\)\)\s*"
                  r"\.animation\(" + re.escape(YAY) + r", value: activeActionSlot\)(?P<sonra>(?:\s*\.[a-zA-Z]+\([^\n]*\))*)", zb)
    if not m:
        yasa["V1"].append("göstergenin yaylı `offset` zinciri bulunamadı")
        sonra = ""
    else:
        sonra = m.group("sonra")
    gorunurluk_var = GORUNURLUK in sonra
    gorunurluk_anlik = bool(re.search(re.escape(GORUNURLUK) + r"\s*\.animation\(nil, value: activeActionSlot\)", sonra))
    if not gorunurluk_var:
        yasa["Y1"].append("gösterge her hapta görünür (giden hapın göstergesi pasif yazının altında kayar)")
    elif not gorunurluk_anlik:
        yasa["Y1"].append("görünürlük animasyonlu (giden gösterge yazı geçtikten sonra sönerek kalır)")

    ub = blok(t, "private var ultimateButton: some View", "private var rightButton: some View") or ""
    rb = blok(t, "private var rightButton: some View", "private func chainHintLabel(") or ""
    if not ub or not rb:
        yasa["V1"].append("ultimateButton / rightButton bulunamadı")
    yazi_anlik = {0: ".animation(nil, value: lfaStore.canUltimate)" in ub, 2: ".animation(nil, value: lfaStore.canOmegatsu)" in rb}

    sr = blok(t, "private func raySecimRengi(", "\n    }\n") or ""
    op = {}
    for yuva, ad in ((0, "brandAmber"), (1, "brandCyan"), (2, "brandPurple")):
        mm = re.search(r"Color\." + ad + r"\.opacity\(([0-9.]+)\)", sr)
        if not mm:
            yasa["V1"].append(f"`raySecimRengi` {ad} opaklığı okunamadı")
        op[yuva] = float(mm.group(1)) if mm else 0.0
    ma = re.search(r"static let rayAltYaziOpakligi: Double = ([0-9.]+)", t)
    mk = re.search(r"active \? tint\.opacity\(([0-9.]+)\) : tint\.mixCompat\(with: Color\.rdlMetin, by: ([0-9.]+)\)", t)
    if not ma or not mk:
        yasa["V1"].append("alt yazı opaklığı / `lfaDugmeYazisi` karışımı okunamadı")
        return rapor(yasa, None)
    alt_op, akt_op, pasif_kar = float(ma.group(1)), float(mk.group(1)), float(mk.group(2))

    pm = re.search(r"case \.pro:\s*return SKPalet\((?P<g>[^)]*)\)", tema)
    mi = re.search(r'static let inkOnGold = Color\(hex: "([0-9A-Fa-f]{6})"\)', renk)
    if not pm or not mi:
        yasa["V1"].append("Pro paleti / `inkOnGold` okunamadı")
        return rapor(yasa, None)
    pal = dict(re.findall(r'(\w+): "([0-9A-Fa-f]{6})"', pm.group("g")))
    try:
        amber, mor, cyan, metin = (hexrgb(pal[k]) for k in ("amber", "menekse", "vurgu", "metin"))
        metin_hex, mor_hex, amber_hex = pal["metin"], pal["menekse"], pal["amber"]
    except KeyError as e:
        yasa["V1"].append(f"Pro paletinde {e} yok")
        return rapor(yasa, None)
    murekkep = hexrgb(mi.group(1))

    def acik_dolgu(h: str):
        # LFAPlayView.acikHap (Pro: L ≥ 0,30 olduğu gibi · arada metne doğru 0,05 adımla açılır)
        l = lum(hexrgb(h))
        if l >= 0.30 or l <= 0.12:
            return hexrgb(h)
        o = 0.0
        while o < 1 and lum(tuple(round(c) for c in karis(hexrgb(h), hexrgb(metin_hex), o))) < 0.30:
            o += 0.05
        return tuple(round(c) for c in karis(hexrgb(h), hexrgb(metin_hex), min(o, 1)))

    dolgu = {0: acik_dolgu(amber_hex), 2: acik_dolgu(mor_hex)}
    renk_yuva = {0: amber, 1: cyan, 2: mor}
    beyaz = metin

    def yazi(yuva: int, slot: int, faz: bool):
        """(ad rengi, ad α, alt yazı rengi, alt α, açık hap mı) — LFAPlayView hap gövdeleri."""
        if yuva == 1:
            if slot == 1:
                return beyaz, akt_op, beyaz, akt_op * alt_op, False
            return beyaz, 1.0, karis(beyaz, metin, pasif_kar), alt_op, False
        if slot == yuva:  # açık hap: opak dolgu + koyu mürekkep
            return murekkep, 1.0, murekkep, alt_op, True
        pas = karis(renk_yuva[yuva], metin, pasif_kar)
        if yuva == 2 and faz:
            return pas, 1.0, beyaz, akt_op * alt_op, False
        return pas, 1.0, pas, alt_op, False

    def kare_en_dusuk(cam, yuva, bas, son, faz, t_s, gorunur_var, gorunur_anlik, yazi_anlik_y):
        sira = bas + (son - bas) * yay(t_s)
        o = abs(sira - yuva)
        w_orani = 94.0 / 102.0  # hap eni / (en + aralık) — LFAPlayView rayHapGenislik 94 · rayHapAraligi 8
        if not gorunur_var:
            a_ind = op[yuva]
        elif gorunur_anlik:
            a_ind = op[yuva] if son == yuva else 0.0
        else:  # görünürlük dış yayla söner
            hedef = 1.0 if son == yuva else 0.0
            onceki = 1.0 if bas == yuva else 0.0
            a_ind = op[yuva] * (onceki + (hedef - onceki) * min(max(yay(t_s), 0), 1))
        zeminler = []
        if o > 1e-6 or a_ind == 0:
            zeminler.append(cam)
        if a_ind > 0 and o < w_orani:
            zeminler.append(ust(renk_yuva[yuva], a_ind, cam))
        if not zeminler:
            zeminler.append(cam)
        yeni = yazi(yuva, son, faz)
        eski = yazi(yuva, bas, False)
        f = 1.0 if yazi_anlik_y else kolay(t_s)
        en_dusuk = 99.0
        for z in zeminler:
            # açık hap dolgusu (opak) — yazı geçişi animasyonluysa dolgu da sönerek gider/gelir
            a_d = (1.0 if yeni[4] else 0.0) * f + (1.0 if eski[4] else 0.0) * (1 - f)
            zz = ust(dolgu[yuva], a_d, z) if yuva in dolgu and a_d > 0 else z
            for i_renk, i_a in ((0, 1), (2, 3)):
                renk_t = karis(eski[i_renk], yeni[i_renk], f)
                a_t = eski[i_a] + (yeni[i_a] - eski[i_a]) * f
                en_dusuk = min(en_dusuk, oran(ust(renk_t, a_t, zz), zz))
        return en_dusuk

    def cizelge(gorunur_var, gorunur_anlik, yanlik):
        sonuc = {}
        for boy, tablo in CAM.items():
            for yuva in (0, 1, 2):
                for cam in tablo[yuva]:
                    for bas in (0, 1, 2):
                        for son in (0, 1, 2):
                            if bas == son:
                                continue
                            for faz in ((False, True) if son == 1 and bas == 2 else (False,)):
                                for n in range(0, 145):
                                    ts = n / 120.0
                                    c = kare_en_dusuk(cam, yuva, bas, son, faz, ts, gorunur_var, gorunur_anlik,
                                                      yanlik.get(yuva, True))
                                    k = (boy, yuva)
                                    if k not in sonuc or c < sonuc[k][0]:
                                        sonuc[k] = (c, bas, son, faz, ts)
        return sonuc

    # Y3 kalibrasyon
    kal_eski = cizelge(False, False, {0: True, 2: True})
    ulti_eski = min(kal_eski[(b, 0)][0] for b in CAM)
    if abs(ulti_eski - OLCULEN_ULTI_KAYMA) > 0.15:
        yasa["Y3"].append(f"model eski kuralda ULTI kapanışını {ulti_eski:.2f} veriyor, kare {OLCULEN_ULTI_KAYMA} (± 0,15)")
    ortulu = tuple(round(c) for c in ust(amber, op[0], CAM["L"][0][0]))
    if max(abs(a - b) for a, b in zip(ortulu, OLCULEN_ULTI_ORTULU)) > 2:
        yasa["Y3"].append(f"örtülü ULTI zemini model {ortulu} · kare {OLCULEN_ULTI_ORTULU}")
    _, _, one_alt, one_a, _ = yazi(2, 1, False)
    one_pasif = oran(ust(one_alt, one_a, CAM["L"][2][0]), CAM["L"][2][0])
    if abs(one_pasif - OLCULEN_ONE_PASIF) > 0.1:
        yasa["Y3"].append(f"ONE pasif alt yazı model {one_pasif:.2f} · kare {OLCULEN_ONE_PASIF}")

    # Y2 çizelge — kodun bugünkü hâli
    sonuc = cizelge(gorunurluk_var, gorunurluk_anlik, yazi_anlik)
    adlar = {0: "ULTI", 1: "DOKUN", 2: "ONE/OMEG"}
    for (boy, yuva), (c, bas, son, faz, ts) in sorted(sonuc.items()):
        if c < ESIK:
            yasa["Y2"].append(f"{boy} {adlar[yuva]}: geçiş {bas}→{son}{' (boss)' if faz else ''} t={ts * 1000:.0f} ms "
                              f"kontrast {c:.2f}:1 < {ESIK}")
    return rapor(yasa, (sonuc, ulti_eski, one_pasif))


def rapor(yasa, ek) -> int:
    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x457_ray_gecis_kontrast")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    sonuc, ulti_eski, one_pasif = ek
    en = {}
    for (boy, yuva), (c, *_r) in sonuc.items():
        en[boy] = min(en.get(boy, 99), c)
    ozet = " · ".join(f"{b}-EN/TR {en[b]:.2f}" for b in sorted(en))
    yuva_ozet = " · ".join(f"{ad} {min(sonuc[(b, y)][0] for b in ('L', 'AX1')):.2f}"
                           for y, ad in ((0, "ULTI"), (1, "DOKUN"), (2, "ONE")))
    print(f"✅ x457_ray_gecis_kontrast: 4 yasa · Y1 gösterge yalnız seçili hapta, animasyonsuz · Y2 6 geçiş + boss, "
          f"0–1,2 sn 120 Hz, en düşük {ozet} ({yuva_ozet}) ≥ 4,5 · Y3 kalibrasyon: eski kural ULTI {ulti_eski:.2f} "
          f"(kare 3,60), ONE pasif {one_pasif:.2f} (kare 4,70)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
