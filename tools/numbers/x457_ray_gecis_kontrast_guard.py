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
  Y4 BOŞ AN ≤ 50 ms (#457 denetim, denetci-3 + alfa) — görünürlük animasyonsuz olduğundan giden gösterge 1 karede
     söner; varış göstergesi kırpılı alanın dışından kayarak gelir. ULTI ↔ ONE/OMEG (iki yuva) sıçramasında yol
     2 × (w + g) → ≈ 111 ms hiçbir hapta gösterge yoktu. Uzaklık bir yuvaya sınırlı
     (`min(max(raySecimSirasi - CGFloat(yuva), -1), 1) * (w + g)`) → her geçişte «hiçbir hapta gösterge
     hap eninin ≥ %5'ini kaplamıyor» süresi ≤ 50 ms (aynı yay modeli, 1 ms adım).
  Y5 ÖBÜR TEMALAR — aynı model `SKTema.palet`in bütün temalarında (Default, Simple, Focus, V, Highway, Phosphor,
     Dojo, Ledger) palet koddan okunarak koşar. Cam rengi (`.ultraThinMaterial` + sahne) tema tokenında YOK →
     cam vekili = tema `zemin` tokenı + hapın kendi pasif dolgusu. Kapı: her temada GEÇİŞİN en düşük kontrastı
     KALICI durumların en düşüğünün altına inmez (− 0,005) — geçiş yeni bir okunmazlık doğurmaz. Mutlak değerler
     raporlanır, kapı değildir: ölçülemedi — material camının tema başına rengi kodda token değil, kare yalnız Pro.
  Y6 SK KABUĞU, ÖLÇÜLEN CAM (#514) — temalı ray yalnız SK kabuğunda (Classic sabit Pro). `X514TemaKontrastKare` karelerinden
     hap başına cam (`CAM_SK`) ve seçili DOKUN'un ölçülen zemini (`SECILI_SK`), 5 tema (V · Pro · Simple · Focus · Default) ×
     L / AX1: kalıcı durumların (DOKUN seçili · ULTI açık · ONE seçili, boss fazı dahil) ad ve alt yazısı ≥ 4,5. Mürekkep koddan:
     seçili DOKUN ve pasif yazının ucu `Color.rdlRayMurekkebi` (Pro + açık temalar `rdlMetin`, öbür koyular #FFFFFF).
  Y7 KALİBRASYON (#514) — eski mürekkeple (`rdlMetin`) model kareyi yeniden üretir: V L DOKUN seçili alt yazı 3,02 · V pasif
     ONE alt yazı (ULTI açık) 4,41, ± 0,1.
  V1 VAKUM — dosyalar okunur, çıpalar bulunur.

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
# #514 — SK kabuğu › Train › Dōjō (temalı ray; Classic sabit Pro), hap başına ÖLÇÜLEN cam (gösterge yok, hapın kendi pasif
# dolgusu dahil), sRGB. Kaynak: `X514TemaKontrastKare` kareleri (klon SK-514, 1206 × 2622), `kontrast.swift` medyan zemin;
# ULTI · ONE = `k-sakin` (L x 180–400 / 860–970, alt yazı satırı y 2326–2354), DOKUN = `k-ulti-acik` (x 520–690, gösterge
# ULTI'de). ONE iki değer: sakin · ULTI açıkken (ULTI parıltısı komşuyu açar).
CAM_SK = {
    "L": {
        "v":          {0: [(55, 49, 36)], 1: [(46, 42, 32)], 2: [(55, 49, 50), (58, 51, 50)]},
        "pro":        {0: [(46, 44, 42)], 1: [(32, 41, 46)], 2: [(41, 41, 60), (41, 45, 62)]},
        "simple":     {0: [(224, 224, 225)], 1: [(233, 233, 235)], 2: [(220, 220, 221)]},
        "focus":      {0: [(224, 224, 225)], 1: [(233, 233, 235)], 2: [(220, 220, 221)]},
        "varsayilan": {0: [(48, 55, 51)], 1: [(36, 49, 51)], 2: [(46, 53, 65), (46, 56, 67)]},
    },
    "AX1": {  # AX1 kareleri: alt yazı satırı y 2292–2320 (x 175–405 · 530–675 · 865–965)
        "v":          {0: [(55, 49, 36)], 1: [(45, 41, 32)], 2: [(55, 49, 50), (58, 51, 50)]},
        "pro":        {0: [(46, 44, 42)], 1: [(32, 41, 46)], 2: [(41, 41, 60), (41, 45, 63)]},
        "simple":     {0: [(224, 224, 225)], 1: [(234, 234, 235)], 2: [(220, 220, 221)]},
        "focus":      {0: [(224, 224, 225)], 1: [(234, 234, 235)], 2: [(220, 220, 221)]},
        "varsayilan": {0: [(48, 55, 51)], 1: [(36, 49, 51)], 2: [(46, 53, 65), (46, 56, 67)]},
    },
}
# Seçili DOKUN'un ÖLÇÜLEN zemini (cam + gösterge + hapın iç parıltısı; `k-sakin` alt yazı satırı, x 520–690 / 530–675).
# AX1'de hap büyük, parıltı alt yazıya yakın: model (cam ⊕ gösterge) zeminden 2–4 birim açık → Y6 ikisini de sınar.
SECILI_SK = {
    "L":   {"v": (109, 82, 22), "pro": (36, 91, 82), "simple": (164, 164, 165), "focus": (164, 164, 165), "varsayilan": (38, 97, 86)},
    "AX1": {"v": (112, 84, 21), "pro": (37, 94, 84), "simple": (161, 161, 162), "focus": (161, 161, 162), "varsayilan": (38, 100, 88)},
}
# Eski mürekkep (`rdlMetin`) modelinin kareyle buluşması (#514 Y7): V L DOKUN seçili alt yazı · V ONE pasif alt yazı (ULTI açık).
OLCULEN_SK_V_DOKUN = 3.02
OLCULEN_SK_V_ONE = 4.41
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
    yasa: dict[str, list[str]] = {k: [] for k in ("Y1", "Y2", "Y3", "Y4", "Y5", "Y6", "Y7", "V1")}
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
    mkirp = re.search(r"min\(max\(raySecimSirasi - CGFloat\(yuva\), -([0-9.]+)\), ([0-9.]+)\)", zb)
    kirpik = float(mkirp.group(2)) if mkirp and mkirp.group(1) == mkirp.group(2) else None  # None = sınırsız
    m = re.search(r"\.offset\(x: (?:\(raySecimSirasi - CGFloat\(yuva\)\)|min\(max\(raySecimSirasi - CGFloat\(yuva\), -[0-9.]+\), [0-9.]+\)) \* \(w \+ g\)\)\s*"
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
    mk = re.search(r"active \? tint\.opacity\(([0-9.]+)\) : tint\.mixCompat\(with: Color\.(rdlMetin|rdlRayMurekkebi), by: ([0-9.]+)\)", t)
    if not ma or not mk:
        yasa["V1"].append("alt yazı opaklığı / `lfaDugmeYazisi` karışımı okunamadı")
        return rapor(yasa, None)
    alt_op, akt_op, pasif_kar = float(ma.group(1)), float(mk.group(1)), float(mk.group(3))
    pasif_uc_murekkep = mk.group(2) == "rdlRayMurekkebi"
    # #514 RAY MÜREKKEBİ (`Color.rdlRayMurekkebi`): Pro ve açık temalar `rdlMetin`, öbür koyular #FFFFFF (M0 seçili hap `#fff`).
    rol_murekkep = bool(re.search(r'static var rdlRayMurekkebi: Color \{\s*let t = TemaYonetici\.ortak\.etkinTema\s*'
                                  r'return t == \.pro \|\| t\.acik \? rdlMetin : Color\(hex: "FFFFFF"\)\s*\}', renk))

    mi = re.search(r'static let inkOnGold = Color\(hex: "([0-9A-Fa-f]{6})"\)', renk)
    if not mi:
        yasa["V1"].append("`inkOnGold` okunamadı")
        return rapor(yasa, None)
    murekkep_altin = hexrgb(mi.group(1))
    paletler = {}
    for ad, govde in re.findall(r"case \.(\w+):\s*return SKPalet\(([^)]*)\)", tema):
        paletler[ad] = dict(re.findall(r'(\w+): "([0-9A-Fa-f]{6})"', govde))
    gerekli = ("amber", "menekse", "vurgu", "metin", "zemin", "vurguUstu")
    eksik = [a for a, p in paletler.items() if any(k not in p for k in gerekli)]
    if "pro" not in paletler or len(paletler) < 9 or eksik:
        yasa["V1"].append(f"`SKTema.palet` okunamadı ({len(paletler)} tema, eksik alan: {eksik})")
        return rapor(yasa, None)

    dokun_tint_metin = 'actionSubLabel("lfa.action.tap.sub", active: isActive, tint: Color.rdlMetin)' in t
    dokun_tint_murekkep = ('actionSubLabel("lfa.action.tap.sub", active: isActive, tint: isActive ? Color.rdlRayMurekkebi : Color.rdlMetin)'
                           in t)
    dokun_ad_murekkep = ".foregroundStyle(isActive ? Color.rdlRayMurekkebi.opacity(0.95) : lfaDugmeYazisi(Color.rdlMetin, active: false))" in t
    w_orani = 94.0 / 102.0  # hap eni / (en + aralık) — LFAPlayView rayHapGenislik 94 · rayHapAraligi 8

    def tema_acik(pal) -> bool:  # SKTema.acik — zemin parlaklığı (doğrusal olmayan ağırlıklı) > 0,5
        z = hexrgb(pal["zemin"])
        return (0.2126 * z[0] + 0.7152 * z[1] + 0.0722 * z[2]) / 255 > 0.5

    def model(pal, ad_tema="?", eski_murekkep=False):
        renk_yuva = {0: hexrgb(pal["amber"]), 1: hexrgb(pal["vurgu"]), 2: hexrgb(pal["menekse"])}
        metin = hexrgb(pal["metin"])
        if rol_murekkep and not eski_murekkep:
            murekkep = metin if (ad_tema == "pro" or tema_acik(pal)) else (255.0, 255.0, 255.0)
        else:
            murekkep = metin
        pasif_uc = murekkep if (pasif_uc_murekkep and not eski_murekkep) else metin
        dokun_akt = murekkep if (dokun_tint_murekkep and not eski_murekkep) else metin
        dokun_ad = murekkep if (dokun_ad_murekkep and not eski_murekkep) else metin

        def acik_hap(h: str):
            # LFAPlayView.acikHap — (dolgu, mürekkep)
            l = lum(hexrgb(h))
            if l >= 0.30:
                return hexrgb(h), murekkep_altin
            if l <= 0.12 or lum(metin) <= l:
                return hexrgb(h), hexrgb(pal["vurguUstu"])
            o = 0.0
            while o < 1 and lum(tuple(round(c) for c in karis(hexrgb(h), metin, o))) < 0.30:
                o += 0.05
            return tuple(round(c) for c in karis(hexrgb(h), metin, min(o, 1))), murekkep_altin

        acik = {0: acik_hap(pal["amber"]), 2: acik_hap(pal["menekse"])}

        def yazi(yuva: int, slot: int, faz: bool):
            """(ad rengi, ad α, alt yazı rengi, alt α, açık hap mı) — LFAPlayView hap gövdeleri."""
            if yuva == 1:  # DOKUN: seçiliyken ad + alt yazı `rdlRayMurekkebi` (#514), pasif `rdlMetin` (tint'ler koddan)
                if dokun_tint_murekkep or dokun_tint_metin:
                    akt_alt, pas_alt = dokun_akt, metin
                else:
                    akt_alt = pas_alt = (255.0, 255.0, 255.0)
                if slot == 1:
                    return dokun_ad, akt_op, akt_alt, akt_op * alt_op, False
                return karis(metin, pasif_uc, pasif_kar), 1.0, karis(pas_alt, pasif_uc, pasif_kar), alt_op, False
            if slot == yuva:  # açık hap: opak dolgu + mürekkep
                return acik[yuva][1], 1.0, acik[yuva][1], alt_op, True
            pas = karis(renk_yuva[yuva], pasif_uc, pasif_kar)
            if yuva == 2 and faz:
                return pas, 1.0, metin, akt_op * alt_op, False
            return pas, 1.0, pas, alt_op, False
        return renk_yuva, acik, yazi

    def uzaklik(bas, son, yuva, ts, kirp):
        a, b = bas - yuva, son - yuva
        if kirp is not None:
            a, b = max(-kirp, min(kirp, a)), max(-kirp, min(kirp, b))
        return a + (b - a) * yay(ts)  # offset modifier'ının DEĞERİ yaylanır

    def gosterge_a(yuva, bas, son, ts, gorunur_var, gorunur_anlik):
        if not gorunur_var:
            return op[yuva]
        if gorunur_anlik:
            return op[yuva] if son == yuva else 0.0
        hedef = 1.0 if son == yuva else 0.0
        onceki = 1.0 if bas == yuva else 0.0
        return op[yuva] * (onceki + (hedef - onceki) * min(max(yay(ts), 0), 1))

    def kare_en_dusuk(md, cam, yuva, bas, son, faz, ts, gorunur_var, gorunur_anlik, kirp, yazi_anlik_y):
        renk_yuva, acik, yazi = md
        o = abs(uzaklik(bas, son, yuva, ts, kirp))
        a_ind = gosterge_a(yuva, bas, son, ts, gorunur_var, gorunur_anlik)
        zeminler = []
        if o > 1e-6 or a_ind == 0:
            zeminler.append(cam)
        if a_ind > 0 and o < w_orani:
            zeminler.append(ust(renk_yuva[yuva], a_ind, cam))
        if not zeminler:
            zeminler.append(cam)
        yeni = yazi(yuva, son, faz)
        eski = yazi(yuva, bas, False)
        f = 1.0 if yazi_anlik_y else kolay(ts)
        en_dusuk = 99.0
        for z in zeminler:
            a_d = (1.0 if yeni[4] else 0.0) * f + (1.0 if eski[4] else 0.0) * (1 - f)
            zz = ust(acik[yuva][0], a_d, z) if yuva in acik and a_d > 0 else z
            for i_renk, i_a in ((0, 1), (2, 3)):
                renk_t = karis(eski[i_renk], yeni[i_renk], f)
                a_t = eski[i_a] + (yeni[i_a] - eski[i_a]) * f
                en_dusuk = min(en_dusuk, oran(ust(renk_t, a_t, zz), zz))
        return en_dusuk

    def gecisler():
        for bas in (0, 1, 2):
            for son in (0, 1, 2):
                if bas != son:
                    for faz in ((False, True) if son == 1 and bas == 2 else (False,)):
                        yield bas, son, faz

    def cizelge(md, cam_tablosu, gorunur_var, gorunur_anlik, kirp, yanlik):
        sonuc = {}
        for boy, tablo in cam_tablosu.items():
            for yuva in (0, 1, 2):
                for cam in tablo[yuva]:
                    for bas, son, faz in gecisler():
                        for n in range(0, 145):
                            ts = n / 120.0
                            c = kare_en_dusuk(md, cam, yuva, bas, son, faz, ts, gorunur_var, gorunur_anlik, kirp,
                                              yanlik.get(yuva, True))
                            k = (boy, yuva)
                            if k not in sonuc or c < sonuc[k][0]:
                                sonuc[k] = (c, bas, son, faz, ts)
        return sonuc

    def kalici_en_dusuk(md, cam_tablosu):
        _, acik, yazi = md
        en = 99.0
        for tablo in cam_tablosu.values():
            for yuva in (0, 1, 2):
                for cam in tablo[yuva]:
                    for slot in (0, 1, 2):
                        for faz in ((False, True) if yuva == 2 and slot == 1 else (False,)):
                            y = yazi(yuva, slot, faz)
                            z = ust(renk_yuva_of(md)[yuva], op[yuva], cam) if slot == yuva else cam
                            if y[4]:
                                z = acik[yuva][0]
                            for i_renk, i_a in ((0, 1), (2, 3)):
                                en = min(en, oran(ust(y[i_renk], y[i_a], z), z))
        return en

    def renk_yuva_of(md):
        return md[0]

    pro = model(paletler["pro"], "pro")

    # Y3 kalibrasyon (Pro, ölçülen cam)
    kal_eski = cizelge(pro, CAM, False, False, None, {0: True, 2: True})
    ulti_eski = min(kal_eski[(b, 0)][0] for b in CAM)
    if abs(ulti_eski - OLCULEN_ULTI_KAYMA) > 0.15:
        yasa["Y3"].append(f"model eski kuralda ULTI kapanışını {ulti_eski:.2f} veriyor, kare {OLCULEN_ULTI_KAYMA} (± 0,15)")
    ortulu = tuple(round(c) for c in ust(pro[0][0], op[0], CAM["L"][0][0]))
    if max(abs(a - b) for a, b in zip(ortulu, OLCULEN_ULTI_ORTULU)) > 2:
        yasa["Y3"].append(f"örtülü ULTI zemini model {ortulu} · kare {OLCULEN_ULTI_ORTULU}")
    _, _, one_alt, one_a, _ = pro[2](2, 1, False)
    one_pasif = oran(ust(one_alt, one_a, CAM["L"][2][0]), CAM["L"][2][0])
    if abs(one_pasif - OLCULEN_ONE_PASIF) > 0.1:
        yasa["Y3"].append(f"ONE pasif alt yazı model {one_pasif:.2f} · kare {OLCULEN_ONE_PASIF}")

    # Y2 çizelge — kodun bugünkü hâli (Pro, ölçülen cam)
    sonuc = cizelge(pro, CAM, gorunurluk_var, gorunurluk_anlik, kirpik, yazi_anlik)
    adlar = {0: "ULTI", 1: "DOKUN", 2: "ONE/OMEG"}
    for (boy, yuva), (c, bas, son, faz, ts) in sorted(sonuc.items()):
        if c < ESIK:
            yasa["Y2"].append(f"{boy} {adlar[yuva]}: geçiş {bas}→{son}{' (boss)' if faz else ''} t={ts * 1000:.0f} ms "
                              f"kontrast {c:.2f}:1 < {ESIK}")

    # Y4 boş an — hiçbir hapta gösterge hap eninin ≥ %5'ini kaplamıyor
    bos_en = 0.0
    bos_gecis = None
    for bas, son, _faz in gecisler():
        bos = 0
        for n in range(0, 1201):
            ts = n / 1000.0
            gorunen = 0.0
            for yuva in (0, 1, 2):
                if gosterge_a(yuva, bas, son, ts, gorunurluk_var, gorunurluk_anlik) <= 0:
                    continue
                o = abs(uzaklik(bas, son, yuva, ts, kirpik))
                gorunen = max(gorunen, max(0.0, 1 - o / w_orani))  # kaplanan en / hap eni
            if gorunen < 0.05:
                bos += 1
        if bos > bos_en:
            bos_en, bos_gecis = bos, (bas, son)
    if bos_en > 50:
        yasa["Y4"].append(f"geçiş {bos_gecis[0]}→{bos_gecis[1]}: {bos_en:.0f} ms hiçbir hapta gösterge yok (> 50 ms)")

    # Y5 öbür temalar — cam vekili = tema zemini + hapın pasif dolgusu (ULTI amber .06 · ONE menekşe .08)
    temalar = {}
    for ad, pal in paletler.items():
        if ad == "pro":
            continue
        md = model(pal, ad)
        zemin = hexrgb(pal["zemin"])
        cam_v = {"vekil": {0: [ust(md[0][0], 0.06, zemin)], 1: [zemin], 2: [ust(md[0][2], 0.08, zemin)]}}
        gec = cizelge(md, cam_v, gorunurluk_var, gorunurluk_anlik, kirpik, yazi_anlik)
        gec_en = min(v[0] for v in gec.values())
        kal_en = kalici_en_dusuk(md, cam_v)
        temalar[ad] = (gec_en, kal_en)
        if gec_en < kal_en - 0.005:
            yuva, (c, bas, son, faz, ts) = min(((k[1], v) for k, v in gec.items()), key=lambda x: x[1][0])
            yasa["Y5"].append(f"{ad}: geçiş {bas}→{son} t={ts * 1000:.0f} ms {adlar[yuva]} {c:.2f}:1 < kalıcı en düşük "
                              f"{kal_en:.2f} (geçiş yeni okunmazlık doğuruyor)")

    # Y6 (#514) — SK kabuğunda ÖLÇÜLEN camla her temanın KALICI durumları (DOKUN seçili · ULTI açık · ONE seçili) ≥ 4,5:
    # ad ve alt yazı, üç hap. Y7 — eski mürekkeple model kareyi yeniden üretir (V DOKUN 3,02 · V ONE pasif 4,41, ± 0,1).
    sk_en = {}
    for boy, tablo in CAM_SK.items():
        for ad, camlar in tablo.items():
            md = model(paletler[ad], ad)
            en = kalici_en_dusuk(md, {boy: camlar})
            z = SECILI_SK[boy][ad]
            d = md[2](1, 1, False)
            en = min(en, oran(ust(d[0], d[1], z), z), oran(ust(d[2], d[3], z), z))
            sk_en[(boy, ad)] = en
            if en < ESIK:
                yasa["Y6"].append(f"SK {boy} {ad}: kalıcı durum en düşük {en:.2f}:1 < {ESIK}")
    v_eski = model(paletler["v"], "v", eski_murekkep=True)
    cam_v = CAM_SK["L"]["v"]
    z_dokun = ust(v_eski[0][1], op[1], cam_v[1][0])
    _, _, d_alt, d_a, _ = v_eski[2](1, 1, False)
    v_dokun = oran(ust(d_alt, d_a, z_dokun), z_dokun)
    _, _, o_alt, o_a, _ = v_eski[2](2, 0, False)
    v_one = oran(ust(o_alt, o_a, cam_v[2][1]), cam_v[2][1])
    if abs(v_dokun - OLCULEN_SK_V_DOKUN) > 0.1 or abs(v_one - OLCULEN_SK_V_ONE) > 0.1:
        yasa["Y7"].append(f"eski mürekkep modeli V DOKUN {v_dokun:.2f} (kare {OLCULEN_SK_V_DOKUN}) · V ONE pasif {v_one:.2f} "
                          f"(kare {OLCULEN_SK_V_ONE}) ± 0,1 tutmuyor")
    return rapor(yasa, (sonuc, ulti_eski, one_pasif, bos_en, temalar, sk_en, v_dokun, v_one))


def rapor(yasa, ek) -> int:
    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x457_ray_gecis_kontrast")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    sonuc, ulti_eski, one_pasif, bos_en, temalar, sk_en, v_dokun, v_one = ek
    en = {}
    for (boy, yuva), (c, *_r) in sonuc.items():
        en[boy] = min(en.get(boy, 99), c)
    ozet = " · ".join(f"{b}-EN/TR {en[b]:.2f}" for b in sorted(en))
    yuva_ozet = " · ".join(f"{ad} {min(sonuc[(b, y)][0] for b in ('L', 'AX1')):.2f}"
                           for y, ad in ((0, "ULTI"), (1, "DOKUN"), (2, "ONE")))
    tema_ozet = " · ".join(f"{a} {g:.2f}/{k:.2f}" for a, (g, k) in temalar.items())
    print(f"✅ x457_ray_gecis_kontrast: 8 yasa · Y1 gösterge yalnız seçili hapta, animasyonsuz · Y2 Pro 6 geçiş + boss, "
          f"0–1,2 sn 120 Hz, en düşük {ozet} ({yuva_ozet}) ≥ 4,5 · Y3 kalibrasyon: eski kural ULTI {ulti_eski:.2f} "
          f"(kare 3,60), ONE pasif {one_pasif:.2f} (kare 4,70) · Y4 boş an en çok {bos_en:.0f} ms ≤ 50 · "
          f"Y5 geçiş/kalıcı en düşük (cam vekili = tema zemini, mutlak değer ölçülemedi): {tema_ozet} · "
          f"Y6 SK ölçülen camda kalıcı en düşük: {' · '.join(f'{b} {a} {v:.2f}' for (b, a), v in sk_en.items())} ≥ 4,5 · "
          f"Y7 eski mürekkep V DOKUN {v_dokun:.2f} (kare 3,02) · V ONE {v_one:.2f} (kare 4,41)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
