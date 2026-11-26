#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #447: TF 2017 son tarama 8 (aday cbad2db57) Classic LFA ray hapları (2026-11-20)

Kanıt `TF-2017-kanit/son-tarama-8-cbad2db5/` (tr/t5-L-lfa-oturum-ulti-isigi-dokun-hapina-tasiyor · en/t3-AX1-classic-lfa-ray);
M0 `M0/m0/ch-sk-m0.html` `.lfab` (yatay kapsül, `border-radius: 999px`, alt yazı `<small>`).
Kök: #443 hapları ESNEK yaptı (`.frame(minHeight: …, maxHeight: .infinity)` + rayda `.fixedSize(horizontal: false,
vertical: true)`): AX1'de üç hap ≈ 96 × 96 daire; LFA oturumunda ULTI'nin seçim ışığı (matchedGeometry kapsülü) komşu
hapa taştı. Onarım: ray SABİT geometri, yazı tavanlı ölçekle büyür.

  G1 SABİT HAP — üç hap `.frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))`;
     LFAPlayView'da `maxHeight: .infinity` ve `minHeight: normalizeWidth(Self.rayHapYuksekligi)` YOK; ray `HStack`inde
     dikey `fixedSize` YOK; `rayHapYuksekligi` 56 (L aynı), `rayHapGenislik` 94.
  G2 KAPSÜL — `rayHapBoyu`: L ve altında 56; büyürken `min(max(56, boy), rayHapGenislik * 0.8)` → hap hiçbir boyda
     daireye dönmez (yükseklik ≤ genişliğin %80'i).
  O1 TAVANLI ÖLÇEK — `rayTavani` `.extraLarge`; `rayOlcegi` = tavanlı / uygulama ölçeği, `min(1, …)`; adlar
     `.environment(\\.skYaziOlcegi, Self.rayOlcegi)` (rayda, tek yer), alt yazı puntosu ve aralığı `* Self.rayOlcegi`.
  D1 DÜZEN — büyüyen boyda ikon adın yanında: üç hapta `Self.rayUstDuzen {` (ikon + ad), `rayUstDuzen` L ve altında
     `VStackLayout`, büyüyünce `HStackLayout`; hap boyu `max(rayIkonKutusu, satir) + 2 + satir * 2 + 6` (≤ %80 sınırı G2).
  I1 IŞIK KENDİ HAPINDA (#456, son tarama 9 b6dfcdc5) — #447'nin rayın arka katmanındaki TEK kayan kapsülü ULTI
     penceresi (1,9 sn) kapanırken DOKUN SALDIR'ın üstünden kayıyordu. Şimdi her hap kendi zeminini çizer:
     `rayHapZemini(yuva)` = cam + gösterge (`frame(width: w, height: h)`, yer `(raySecimSirasi - CGFloat(yuva)) * (w + g)`),
     `.clipShape(Capsule())` ile hapın kapsülüne kırpılı; üç hap `.background { rayHapZemini(0|1|2) }`; rayda ortak
     gösterge katmanı (`raySecimKatmani`) ve `matchedGeometryEffect` YOK.
  P1 BASILI HAP — zemin hapın Button ETİKETİNİN içinde (`} label: {` … `.buttonStyle(LFAPressStyle())` arası):
     `LFAPressStyle` etiketi `scaleEffect` ile küçültür → gösterge hapla aynı ölçek, aynı animasyon.
  K1 KAYMA ANİMASYONU VAR — gösterge `.animation(…spring 0.42/0.78…, value: activeActionSlot)` taşır (hapın kendi
     `canUltimate` animasyonunu ezer, üç hapta aynı yay) ve yeri `raySecimSirasi`ndan (activeActionSlot) türer; rayda da yay.
  S1 GÖLGE KOMŞUYA UZANMAZ — üç hapın renkli `.shadow`u `radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0`;
     `rayGolgeYaricapi` < hap aralığının yarısı (`rayHapAraligi / 2`).
  A1 ALT YAZI — kesilmez, küçülmez: `minimumScaleFactor` yok, `.lineLimit(2)`, ortalı, dikey `fixedSize`.
  A2 ALT YAZI ROLÜ (#456, M0 `.lfab` 11 px / `.lfab small` 9 px, opacity .8) — alt yazı puntosu ve aralığı
     `rozet × rayAltYaziOrani (9/11)`, `rayAltYaziOpakligi` 0.8; ad `eylem` ile aynı tasarım puntosundan küçük kalır.
  U1 AÇIK HAP MÜREKKEBİ (#456 denetim, denetci-3 RET: ULTI açıkken beyaz yazı açık altın camda 2,2–2,8:1; ONE/OMEG
     açıkken 2,5–3,4) — zincir penceresi açıkken hap OPAK dolgu (`Self.ultiAcik.dolgu` / `Self.oneAcik.dolgu`) alır,
     ikon + ad + alt yazı `Self.<hap>Acik.murekkep`; `acikHap`: dolgu L ≥ 0,30 → `inkOnGold`, L ≤ 0,12 → `rdlVurguUstu`,
     arada temanın metin rengine doğru L ≥ 0,30'a açılır; geçiş `.animation(nil, value: …)` ile ANİMASYONSUZ.
  B1 BASILI HAP SOLMAZ — üç hap `LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik)`, `rayBasiliOpaklik` 1.0
     (0,82 soluklaşma alt yazıyı 3,8–4,4:1'e düşürüyordu); `LFAPressStyle` opaklığı parametreden.
  A3 ALT YAZI BAŞLIKTAN BAĞIMSIZ (#513 denetim, denetci-3 RET) — resmi CH'de hap alt yazısı yok (`:636–660`); alt yazı
     ölçüsü `rayBaslikPuntosu`na bağlanmaz, `rozet` × 9/11 ≥ 8,2 pt (L) iki kabukta aynı.
  R1 RESMİ CH HAP BAŞLIĞI (#513, #450 ölçümü) — Classic'in referansı resmi CH 1.3 kabuğu: `LFAPlayView.swift:643,688,765`
     TAP · ULTI · ONE/OMEG `.font(.system(size: normalize(9), weight: .black, design: .monospaced))`. Bizde üç hap adı
     `.rdlYazi(.eylem, punto: rayBaslikPuntosu)`; `rayBaslikPuntosuClassic` 9; SK kabuğunda (kök ya da itilen) `eylem`
     rolünün kendisi (10, SK yüzeyi değişmez); `rdlYazi(_:punto:)` yalnız puntoyu çarpar (`puntoCarpani`). Resmi CH dosyası
     okunabiliyorsa üç başlığın puntosu ondan okunur ve 9 ile karşılaştırılır (yoksa ⚪ not, kırmızı değil).
  V1 VAKUM — dosya okunur, çıpalar bulunur.

Koşum: python3 tools/numbers/x447_lfa_ray_guard.py · Mutasyon: `x447_lfa_ray_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
RDL = KOK / "CryptoHighway/Extensions&Enums/RDLYazi.swift"
RESMI_CH = Path.home() / "Desktop/ch-repos/CryptoHighwayIOS/CryptoHighway/View/Main/Game/LFAPlayView.swift"
BASLIK = ".rdlYazi(.eylem, punto: rayBaslikPuntosu)"
CERCEVE = ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))"


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("G1", "G2", "O1", "D1", "I1", "P1", "K1", "S1", "A1", "A2", "A3", "U1", "B1", "R1", "V1")}
    try:
        ham = LFA.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x447_lfa_ray: V1 · dosya okunamadı: {e}")
        return 1
    t = yorumsuz(ham)

    # G1
    n_cerceve = t.count(CERCEVE)
    if n_cerceve != 3:
        yasa["G1"].append(f"üç hap sabit çerçeve almıyor ({n_cerceve}/3 `{CERCEVE}`)")
    ray = yorumsuz(blok(ham, "MARK: - Action Buttons", "MARK: - Pump Animation") or "")
    if not ray:
        yasa["V1"].append("ray bölgesi (Action Buttons … Pump Animation) bulunamadı")
    if "maxHeight: .infinity" in ray:
        yasa["G1"].append("rayda esnek yükseklik (`maxHeight: .infinity`) — hap içeriğe göre uzar, ışık taşar")
    if "minHeight:" in ray:
        yasa["G1"].append("hap `minHeight` ile esnek (sabit `rayHapBoyu` olmalı)")
    rb = blok(t, "private var actionButtons: some View", ".padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))")
    if rb is None:
        yasa["V1"].append("actionButtons bulunamadı")
    elif ".fixedSize(" in rb:
        yasa["G1"].append("ray `HStack`i `fixedSize` taşıyor (esnek hap boyu)")
    if "static let rayHapYuksekligi: CGFloat = 56" not in t or "static let rayHapGenislik: CGFloat = 94" not in t:
        yasa["G1"].append("hap L ölçüsü değişti (94 × 56, M0 kapsülü)")

    # G2 + O1
    o = blok(ham, "// LFA-RAY-OLCEGI:BAS", "// LFA-RAY-OLCEGI:SON")
    if o is None:
        yasa["V1"].append("LFA-RAY-OLCEGI bloğu yok")
    else:
        g = yorumsuz(o)
        if "static let rayTavani: UIContentSizeCategory = .extraLarge" not in g:
            yasa["O1"].append("ray tavanı `.extraLarge` değil")
        if "return min(1, tavanli / uygulama)" not in g or "min(kategori, rayTavani)" not in g:
            yasa["O1"].append("`rayOlcegi` tavanlı/uygulama oranı (≤ 1) değil")
        if "guard oran > 1.001 else { return rayHapYuksekligi }" not in g:
            yasa["G2"].append("L ve altında hap 56 değil")
        if "return min(max(rayHapYuksekligi, boy), rayHapGenislik * 0.8)" not in g:
            yasa["G2"].append("hap yüksekliği genişliğin %80'iyle sınırlı değil (daireye döner)")
    if rb is not None and rb.count(".environment(\\.skYaziOlcegi, Self.rayOlcegi)") != 1:
        yasa["O1"].append("ray adları tavanlı ölçeği almıyor (`skYaziOlcegi` rayda tek yer)")

    # D1
    if ray.count("Self.rayUstDuzen {") != 3:
        yasa["D1"].append(f"üç hapta ikon + ad uyarlanır düzende değil ({ray.count('Self.rayUstDuzen {')}/3)")
    if o is not None:
        g = yorumsuz(o)
        if not re.search(r"\? AnyLayout\(HStackLayout\(spacing: normalizeWidth\(4\)\)\)\s*: AnyLayout\(VStackLayout\(spacing: normalizeHeight\(2\)\)\)", g):
            yasa["D1"].append("`rayUstDuzen`: büyüyünce yan yana, L'de alt alta değil")
        if "let boy = max(rayIkonKutusu, satir) + 2 + satir * 2 + 6" not in g:
            yasa["D1"].append("hap boyu yan yana düzenin ölçüsünden hesaplanmıyor")

    # I1
    if "matchedGeometryEffect" in ray or "raySecimKatmani" in ray:
        yasa["I1"].append("ortak kayan gösterge katmanı / `matchedGeometryEffect` geri geldi — ışık komşu hapın üstünden geçer")
    sk = yorumsuz(blok(ham, "// LFA-RAY-SECIM:BAS", "// LFA-RAY-SECIM:SON") or "")
    zb = blok(sk, "private func rayHapZemini(", "\n    }\n") if sk else None
    if not sk:
        yasa["V1"].append("LFA-RAY-SECIM bloğu yok")
    elif zb is None:
        yasa["I1"].append("`rayHapZemini(yuva)` yok (hap kendi zeminini çizmiyor)")
    else:
        if not re.search(r"Capsule\(\)\.fill\(raySecimRengi\(yuva\)\)\s*\.frame\(width: w, height: h\)\s*"
                         r"\.offset\(x: (?:\(raySecimSirasi - CGFloat\(yuva\)\)|min\(max\(raySecimSirasi - CGFloat\(yuva\), -1\), 1\)) \* \(w \+ g\)\)", zb):
            yasa["I1"].append("`rayHapZemini`: gösterge hap boyunda değil ya da yeri `(sıra − yuva) × (w + g)` değil")
        if "Capsule().fill(.ultraThinMaterial)" not in zb:
            yasa["I1"].append("`rayHapZemini`: cam zemin yok")
        if not re.search(r"\.frame\(width: w, height: h\)\s*\.clipShape\(Capsule\(\)\)", zb):
            yasa["I1"].append("`rayHapZemini` hapın kapsülüne kırpılmıyor (ışık komşu hapa çizilir)")
    for n in range(3):
        if ray.count(f".background {{ rayHapZemini({n}) }}") != 1:
            yasa["I1"].append(f"yuva {n} hapı kendi zeminini (`rayHapZemini({n})`) tam bir kez taşımıyor")
    if ray.count("Capsule().fill(.ultraThinMaterial)") != 0:
        yasa["I1"].append("hap cam zeminini `rayHapZemini` dışında çiziyor")

    # P1
    for ad, n in (("normalButton", 1), ("ultimateButton", 0), ("rightButton", 2)):
        hb = blok(ray, f"private var {ad}: some View", ".buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))")
        etiket = hb[hb.find("} label: {"):] if hb and "} label: {" in hb else ""
        if f".background {{ rayHapZemini({n}) }}" not in etiket:
            yasa["P1"].append(f"`{ad}`: zemin/gösterge Button etiketinde değil — basılınca hap küçülür, gösterge küçülmez")
    try:
        ps = yorumsuz((KOK / "CryptoHighway/Components/Common/LFAPressStyle.swift").read_text(encoding="utf-8"))
        pb = blok(ps, "struct LFAPressStyle: ButtonStyle", "\n}\n") or ""
        if not re.search(r"configuration\.label\s*\.scaleEffect\(configuration\.isPressed \?", pb):
            yasa["P1"].append("`LFAPressStyle` etiketi basılınca ölçeklemiyor")
    except OSError:
        yasa["V1"].append("LFAPressStyle.swift okunamadı")

    # K1
    if not re.search(r"\.animation\(RDLMotion\.honest\(\.spring\(response: 0\.42, dampingFraction: 0\.78\)\), value: activeActionSlot\)", ray):
        yasa["K1"].append("rayda seçim kayma animasyonu yok (`.animation(…spring…, value: activeActionSlot)`)")
    if zb is not None and ".animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)" not in zb:
        yasa["K1"].append("göstergenin kendi yay animasyonu yok (hapın `canUltimate` animasyonu kaymayı bozar)")
    if sk and ("switch activeActionSlot { case .left: return 0; case .center: return 1; case .right: return 2 }" not in sk):
        yasa["K1"].append("gösterge yeri seçili yuvadan türemiyor (kayma yok)")

    # S1
    # Hap gölgeleri: hap düzeyinde (12 boşluk girinti) `.shadow(color: … : .clear, …)`; zincir ipucu kapsülünün kendi gölgesi
    # rayın 28 pt üstünde, ilk 3 açılışta görünür — hap değil.
    golge = re.findall(r"\n            \.shadow\(color: [^\n]*\)", ray)
    golge = [x.strip() for x in golge]
    iyi = [x for x in golge if x.endswith("radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)")]
    if len(golge) != 3 or len(iyi) != 3:
        yasa["S1"].append(f"hap gölgesi komşuya uzanabilir ({len(iyi)}/{len(golge)} gölge `rayGolgeYaricapi`, y 0)")
    m = re.search(r"static let rayGolgeYaricapi: CGFloat = ([0-9.]+)", t)
    a2 = re.search(r"static let rayHapAraligi: CGFloat = ([0-9.]+)", t)
    if not m or not a2 or not float(m.group(1)) < float(a2.group(1)) / 2:
        yasa["S1"].append("gölge yarıçapı hap aralığının yarısından küçük değil")

    # A1
    ab = blok(t, "private func actionSubLabelBody(", "static let rayHapGenislik")
    if ab is None:
        yasa["V1"].append("actionSubLabelBody bulunamadı")
    else:
        if ".minimumScaleFactor(" in ab:
            yasa["A1"].append("alt yazı küçülüyor (`minimumScaleFactor`)")
        if ".lineLimit(2)" not in ab or ab.count(".lineLimit(") != 1:
            yasa["A1"].append("alt yazı en çok iki satır değil (`.lineLimit(2)`)")
        if ".fixedSize(horizontal: false, vertical: true)" not in ab or ".multilineTextAlignment(.center)" not in ab:
            yasa["A1"].append("alt yazı ortalı sarmıyor")
        if "* Self.rayOlcegi, relativeTo: rol.stil" not in ab or not re.search(r"\.tracking\(rol\.araliki[^\n]*\* Self\.rayOlcegi\)", ab):
            yasa["O1"].append("alt yazı tavanlı ölçeği almıyor (punto + aralık)")
        if "normalize(rol.punto) * Self.rayAltYaziOrani * Self.rayOlcegi" not in ab \
                or ".tracking(rol.araliki * Self.rayAltYaziOrani * Self.rayOlcegi)" not in ab:
            yasa["A2"].append("alt yazı başlıkla aynı boy (M0 `.lfab small` 9/11 oranı punto + aralığa uygulanmıyor)")
        # A3 (#513 denetim): alt yazı başlık puntosundan BAĞIMSIZ — Classic başlık 9'a inince alt yazı küçülmez.
        if "rayBaslikPuntosu" in ab or "olcu" in ab:
            yasa["A3"].append("alt yazı ölçüsü başlığa bağlı (`rayBaslikPuntosu`) — Classic'te 8,2 → 7,4 pt küçülür, resmi CH'de alt yazı yok")
        if ".opacity(Self.rayAltYaziOpakligi)" not in ab:
            yasa["A2"].append("alt yazı ikincil değil (M0 opacity .8)")
        if "let rol = RDLYaziRolu.rozet" not in ab:
            yasa["A2"].append("alt yazı rolü `rozet` değil")
    m9 = re.search(r"static let rayAltYaziOrani: CGFloat = 9\.0 / 11\.0\b", t)
    mo = re.search(r"static let rayAltYaziOpakligi: Double = 0\.8\b", t)
    if not m9:
        yasa["A2"].append("`rayAltYaziOrani` M0 oranı (9.0 / 11.0) değil")
    if not mo:
        yasa["A2"].append("`rayAltYaziOpakligi` M0 opaklığı (0.8) değil")

    # U1
    ub = blok(ray, "private var ultimateButton: some View", ".buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))") or ""
    rb2 = blok(ray, "private var rightButton: some View", ".buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))") or ""
    um = yorumsuz(blok(ham, "// LFA-RAY-ULTI-MUREKKEP:BAS", "// LFA-RAY-ULTI-MUREKKEP:SON") or "")
    if not ub or not rb2 or not um:
        yasa["V1"].append("ultimateButton / rightButton / LFA-RAY-ULTI-MUREKKEP bulunamadı")
    else:
        for ad, hb, kos, ac in (("ULTI", ub, "lfaStore.canUltimate", "ultiAcik"), ("ONE/OMEG", rb2, "lfaStore.canOmegatsu", "oneAcik")):
            if not re.search(r"if " + re.escape(kos) + r" \{\s*Capsule\(\)\.fill\(Self\." + ac + r"\.dolgu\)\s*\}", hb):
                yasa["U1"].append(f"{ad} açıkken opak dolgu yok (yazı açık camda < 4,5:1)")
            n_m = hb.count(f"{kos} ? Self.{ac}.murekkep")
            if n_m != 3:
                yasa["U1"].append(f"{ad} açıkken ikon + ad + alt yazı açık hap mürekkebini almıyor ({n_m}/3)")
            if f".animation(nil, value: {kos})" not in hb:
                yasa["U1"].append(f"{ad} dolgu + mürekkep geçişi animasyonlu (ara karede koyu yazı koyu camda)")
        if "Color.rdlMetin" in ub or "? .white" in ub or "? .white" in rb2:
            yasa["U1"].append("açık hapta beyaz / `rdlMetin` yazı rengi kaldı")
        if "if l >= 0.30 { return (Color(hex: hex), Color.inkOnGold) }" not in um:
            yasa["U1"].append("`acikHap`: açık dolguda (L ≥ 0,30) koyu `inkOnGold` değil")
        if "if l <= 0.12 || goreliParlaklik(hex: metin) <= l { return (Color(hex: hex), Color.rdlVurguUstu) }" not in um:
            yasa["U1"].append("`acikHap`: koyu dolguda (L ≤ 0,12) `rdlVurguUstu` değil")
        if "while oran < 1, goreliParlaklik(hex: karisim(hex, metin, oran)) < 0.30 { oran += 0.05 }" not in um:
            yasa["U1"].append("`acikHap`: ara parlaklıktaki dolgu L ≥ 0,30'a açılmıyor (menekşe 4,2–4,6:1 kalır)")
        if "0.2126 * lin(v >> 16 & 0xFF) + 0.7152 * lin(v >> 8 & 0xFF) + 0.0722 * lin(v & 0xFF)" not in um:
            yasa["U1"].append("`goreliParlaklik` WCAG göreli parlaklığı değil")
        if "static var ultiAcik: (dolgu: Color, murekkep: Color) { acikHap(Color.brandAmberHex) }" not in um \
                or "static var oneAcik: (dolgu: Color, murekkep: Color) { acikHap(Color.brandPurpleHex) }" not in um:
            yasa["U1"].append("açık hap tarifleri kimlik renginden (amber / menekşe) türemiyor")
    # B1
    if ray.count(".buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))") != 3:
        yasa["B1"].append("üç hap basılı opaklığı `rayBasiliOpaklik` ile vermiyor")
    if not re.search(r"static let rayBasiliOpaklik: Double = 1\.0\b", t):
        yasa["B1"].append("basılı hap soluyor (`rayBasiliOpaklik` 1.0 değil) — alt yazı basılıyken < 4,5:1")
    try:
        if ".opacity(configuration.isPressed ? basiliOpaklik : 1.0)" not in ps:
            yasa["B1"].append("`LFAPressStyle` basılı opaklığı parametreden almıyor")
    except NameError:
        yasa["V1"].append("LFAPressStyle okunamadı")

    # R1
    resmi_not = ""
    n_baslik = ray.count(BASLIK)
    if n_baslik != 3:
        yasa["R1"].append(f"üç hap adı yüzeyin başlık puntosunu almıyor ({n_baslik}/3 `{BASLIK}`)")
    if ".rdlYazi(.eylem)" in ray:
        yasa["R1"].append("rayda çıplak `.rdlYazi(.eylem)` (Classic'te 10 pt, resmi CH 9)")
    mc = re.search(r"static let rayBaslikPuntosuClassic: CGFloat = ([0-9.]+)\b", t)
    if not mc or float(mc.group(1)) != 9:
        yasa["R1"].append("`rayBaslikPuntosuClassic` 9 değil (resmi CH 1.3 hap başlığı 9 pt)")
    bb = yorumsuz(blok(ham, "// LFA-RAY-BASLIK:BAS", "// LFA-RAY-BASLIK:SON") or "")
    if not bb:
        yasa["V1"].append("LFA-RAY-BASLIK bloğu yok")
    elif "(skKabukIcinde || skItilenEkran) ? RDLYaziRolu.eylem.punto : Self.rayBaslikPuntosuClassic" not in bb:
        yasa["R1"].append("başlık puntosu kabuğa göre ayrılmıyor (SK `eylem.punto` · Classic 9)")
    try:
        rdl = yorumsuz(RDL.read_text(encoding="utf-8"))
        if not re.search(r"case \.bolum, \.eylem, \.ad: return 10\b", rdl):
            yasa["R1"].append("`eylem` rolü 10 değil — SK yüzeyleri ve öbür Classic eylem yerleri değişti")
        if "normalize(rol.punto) * olcek * puntoCarpani," not in rdl \
                or "private var puntoCarpani: CGFloat { punto.map { $0 / rol.punto } ?? 1 }" not in rdl:
            yasa["R1"].append("`RDLYaziUygulayici` yüzey puntosunu uygulamıyor (`puntoCarpani`)")
        mr = re.search(r"case ([^\n]*\.rozet[^\n]*): return ([0-9.]+)", rdl)
        mo9 = re.search(r"static let rayAltYaziOrani: CGFloat = ([0-9.]+) / ([0-9.]+)", t)
        alt = float(mr.group(2)) * float(mo9.group(1)) / float(mo9.group(2)) if mr and mo9 else 0.0
        if alt < 8.18:
            yasa["A3"].append(f"alt yazı L tasarım puntosu {alt:.2f} < 8,2 (rozet × 9/11; Classic alt yazı küçülmez)")
        if "modifier(RDLYaziUygulayici(rol: rol, punto: punto))" not in rdl:
            yasa["R1"].append("`rdlYazi(_:punto:)` puntoyu uygulayıcıya geçirmiyor")
    except OSError as e:
        yasa["V1"].append(f"RDLYazi.swift okunamadı: {e}")
    try:
        rc = RESMI_CH.read_text(encoding="utf-8")
        bul = re.findall(r'Text\((?:"TAP"|"ULTI"|lfaStore\.canOmegatsu \? "OMEG" : "ONE")\)\s*'
                         r'\.font\(\.system\(size: normalize\(([0-9.]+)\), weight: \.black, design: \.monospaced\)\)', rc)
        if len(bul) != 3:
            yasa["R1"].append(f"resmi CH dosyasında üç hap başlığı bulunamadı ({len(bul)}/3) — çıpa bayat")
        elif mc and any(float(x) != float(mc.group(1)) for x in bul):
            yasa["R1"].append(f"Classic başlık {mc.group(1)} ≠ resmi CH {bul}")
        else:
            resmi_not = f" (resmi CH {'/'.join(bul)} okundu)"
    except OSError:
        resmi_not = " (⚪ resmi CH dosyası bu makinede yok — yalnız sabit denetlendi)"

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x447_lfa_ray")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x447_lfa_ray: {n_cerceve} hap sabit çerçeve · {len(yasa)} yasa · G1 esnek boy yok · G2 kapsül (≤ %80) · "
          f"O1 tavan XL, adlar + alt yazı aynı oran · D1 büyüyünce ikon adın yanında · I1 ışık kendi hapında (kırpılı) · P1 gösterge basılı hapla küçülür · K1 kayma var · S1 gölge < aralık/2 · A1 alt yazı ≤ 2 satır, küçülmez · A2 alt yazı M0 9/11 + .8 · A3 alt yazı başlıktan bağımsız ≥ 8,2 · U1 açık hap: opak dolgu + mürekkep · B1 basılı hap solmaz · R1 Classic hap başlığı 9 = resmi CH{resmi_not}, SK eylem 10")
    return 0


if __name__ == "__main__":
    sys.exit(main())
