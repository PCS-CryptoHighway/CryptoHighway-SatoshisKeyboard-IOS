#!/usr/bin/env python3
"""X379 · DOKTRİNLİ ZEMİN BOŞTA ANA THREAD'İ SÜRMEZ (TF 2017 yükleme şartı · 2026-11-17)

═══ KAPATILAN KUSUR (ölçüldü, `TF-2017-kanit/x379-doktrin-zemin/`) ═════
Doktrin kuşanmış oyuncunun Activity'si 60 sn dokunulmadan beklerken ana thread 110–125 ms/s (Bushido · Tempest · Tetsu;
doktrinsiz 9 ms/s). Kök `Components/LFAGame/FocusChamberEnvironment.swift` `startAmbient`: üç
`withAnimation(.easeInOut(duration:).repeatForever(autoreverses: true))` (`breath` 3,4 sn · `drift` 5 sn · Tempest `flicker`
1,5 sn) her ekran karesinde SwiftUI animasyon enterpolasyonu + görüntü listesi + CA commit koşturuyordu. Katman dökümü
(aynı süreçte iki an): her karede gerçekten değişen İKİ özellik vardı — amblem kabının ölçeği (`.scaleEffect`, breath) ve
zerre katmanlarının konumu (`.position`, drift). Işıma / örs gradyanı, zerre dolgu rengi, Tempest şimşeklerinin çizgi ve
gölge rengi canlandırılamıyor: sürücünün SON değerinde (1) sabit duruyorlardı. Onarım: iki özellik Core Animation'da
(aynı katman türü, aynı uçlar, aynı eğri, render sunucusu); animasyonsuz tüketiciler aynı sabit değeri (çalışırken 1,
dururken 0) bir hesaplanan özellikten okur.

═══ YASALAR ════════════════════════════════════════════════════════════
K  KÖK: FCE'de `repeatForever` YOK; `@State` `breath` / `drift` / `flicker` YOK; yerlerinde başlangıç anları
   `@State private var nefesT0: CFTimeInterval? = nil` · `simsekT0`; animasyonsuz tüketicilerin değeri
   `breath { nefesT0 == nil ? 0 : 1 }` · `flicker { simsekT0 == nil ? 0 : 1 }`.
D  KAPILAR AYNI: `startAmbient` `AmbientGate.legacyLoopAllowed` (ambientOn + !Hareketi Azalt + !Düşük Güç) ve
   `activeWorn != nil || neutralWorld` ile korunur; an yalnız durgunken yazılır (`if nefesT0 == nil`; süren sürücü yeniden
   başlamaz = eski `breath` zaten 1 iken `withAnimation` boş geçerdi); şimşek yalnız Tempest'te; `stopAmbient` ikisini
   `disablesAnimations` işleminde `nil` yapar; çağıranlar aynı (`onAppear` · `fxAmbientOn` · `wornRaw` · `onDisappear`).
E  EĞRİ AYNI (`FCENefes`): bacak süreleri 3.4 (nefes) · 5.0 (sürüklenme); `CAMediaTimingFunction(name: .easeInEaseOut)`
   (= SwiftUI `.easeInOut` Bézier 0.42, 0, 0.58, 1); `autoreverses = true`; `repeatCount = .infinity`;
   `isRemovedOnCompletion = false`; `beginTime = katman.convertTime(t0, from: nil)` (faz `startAmbient` anından).
U  UÇLAR AYNI (sayıyla): amblem durgun ölçeği `(0.97 + 0.06 * intensity) / 0.97`, nefes genliği `0.05 / 0.97`; eski
   `(0.97 + 0.05 * breath + 0.06 * intensity) / 0.97` ile breath ∈ [0,1] × intensity ∈ [0,1] (101 × 11 örnek) 1e-12 içinde
   eşit. Animasyon `"transform.scale"` `olcek → olcek + nefesGenlik`, `nefesSure`. Zerre: alfa
   `CGFloat(m.alpha) * (0.4 + 0.6 * energy) * (0.6 + 0.4 * breath)`, boy `m.size * (1 + 0.3 * intensity)`, merkez
   `(m.x * w, (m.y * h) - drift * yukselis * m.speed)` ve `yukselis = normalize(24 + 26 * intensity)`; animasyon yalnız
   `"position.y"` (`suruklenmeSure`), renkte animasyon YOK (eskisinde de yoktu). Animasyonsuz tüketicilerin formülleri
   bayt aynı (ışıma · örs · üç şimşek · gölge).
S  KATMAN SIRASI / SARMAL: amblemde `.scaleEffect(` YOK (ölçek kabın içinde, merkez çapalı); `.position` sonra `.shadow(color:
   cfg.accent.opacity(0.3 * energy), radius: normalize(8 * energy))` aynen; zerreler `if fxAmbientOn { motif; particles }`
   içinde, motiften sonra (eski sıra).
Y  YAŞAM DÖNGÜSÜ: `ChwWarpEmblemView` ve `ZerreGorunumu` — pencereye girişte (`didMoveToWindow`) ve öne dönüşte
   (`didBecomeActiveNotification`) aynı `t0` ile kurar; pencere yokken / `t0` yokken kurmaz; eklemeden önce aynı anahtarı
   söker (çift ekleme / hızlanma yok). Köprüler `Animatable` (yalnız amblem ölçeği / zerre `intensity`: eski SwiftUI
   enterpolasyonu geçişlerde aynen; renk ve çizgi atlar).
Y0 VAKUM: dosya ve gövdeler bulunur; yoksa kırmızı. Yorumlar maskelenir. `SK_X379_KOK=<kök>` ile başka kökten okunur.
Çıkış: 0 yeşil · 1 kırmızı.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X379_KOK", str(KOK))) / "CryptoHighway"
FCE = CH / "Components/LFAGame/FocusChamberEnvironment.swift"


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), metin, flags=re.S)
    return re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)


def duz(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def govde(metin: str, bas: str) -> str | None:
    m = re.search(bas, metin)
    if not m:
        return None
    i = metin.find("{", m.end() - 1)
    if i < 0:
        return None
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return metin[i:j + 1]
    return None


def main() -> int:
    if not FCE.exists():
        print(f"Y0 🔴 VAKUM: {FCE} yok — bu nöbet ÖLÇMÜYOR.")
        return 1
    ham = yorumsuz(FCE.read_text(encoding="utf-8"))
    t = duz(ham)
    ih: list[str] = []
    g = {}
    for ad, bas in (("start", r"private func startAmbient\(\)"), ("stop", r"private func stopAmbient\(\)"),
                    ("nefes", r"enum FCENefes"), ("anim", r"static func animasyon\("),
                    ("amblem", r"private func chwEmblem\("), ("zerreK", r"private struct ZerreKatmani"),
                    ("zerreG", r"final class ZerreGorunumu"), ("chwV", r"private final class ChwWarpEmblemView"),
                    ("kopru", r"private struct ChwWarpEmblemKoprusu"), ("kur", r"private func kur\(\)"),
                    ("nefesiKur", r"private func nefesiKur\(\)"), ("dunya", r"private func world\(")):
        b = govde(ham, bas)
        if b is None:
            print(f"Y0 🔴 VAKUM: `{bas}` gövdesi bulunamadı.")
            return 1
        g[ad] = duz(b)

    # K
    rf = len(re.findall(r"\.\s*repeatForever\b", ham))
    if rf:
        ih.append(f"K FCE'de `repeatForever` × {rf} — SwiftUI kare sürücüsü geri geldi.")
    for ad in ("breath", "drift", "flicker"):
        if re.search(rf"@State\s+private\s+var\s+{ad}\b", ham):
            ih.append(f"K `@State private var {ad}` geri geldi (animasyonla sürülen durum).")
    for parca, neden in (
        ("@State private var nefesT0: CFTimeInterval? = nil", "nefes başlangıç anı yok"),
        ("@State private var simsekT0: CFTimeInterval? = nil", "şimşek başlangıç anı yok"),
        ("private var breath: CGFloat { nefesT0 == nil ? 0 : 1 }", "animasyonsuz tüketicilerin `breath` değeri (çalışırken 1, dururken 0) değil"),
        ("private var flicker: CGFloat { simsekT0 == nil ? 0 : 1 }", "animasyonsuz tüketicilerin `flicker` değeri değil"),
    ):
        if parca not in t:
            ih.append(f"K {neden}: `{parca}`")

    # D
    s = g["start"]
    for parca, neden in (
        ("guard AmbientGate.legacyLoopAllowed else { return }", "kanonik kapı (ambientOn · Hareketi Azalt · Düşük Güç)"),
        ("guard activeWorn != nil || neutralWorld else { return }", "doktrin / nötr dünya kapısı"),
        ("let simdi = CACurrentMediaTime() if nefesT0 == nil { nefesT0 = simdi }", "an yalnız durgunken yazılmıyor"),
        ('if activeWorn?.rawValue == "tempest", simsekT0 == nil { simsekT0 = simdi }', "şimşek yalnız Tempest'te değil"),
    ):
        if parca not in s:
            ih.append(f"D startAmbient: {neden} — `{parca}` yok.")
    if s.find("legacyLoopAllowed") > s.find("nefesT0 = simdi"):
        ih.append("D kapı anın yazılmasından SONRA (kapalıyken de sürücü kurulur).")
    if ("var t = Transaction(); t.disablesAnimations = true withTransaction(t) { nefesT0 = nil; simsekT0 = nil; "
            "investiture = 0; bossDilate = 0; heldBreath = 0 }") not in g["stop"]:
        ih.append("D stopAmbient anları `disablesAnimations` işleminde `nil` yapmıyor (ya da öteki snap'ler düştü).")
    for parca in (".onAppear { intensity = phase.level startAmbient() }",
                  ".onChange(of: fxAmbientOn) { _, on in if on { startAmbient() } else { stopAmbient() } }",
                  "if activeWorn != nil { startAmbient() } else { stopAmbient() if neutralWorld { startAmbient() } }",
                  ".onDisappear { stopAmbient() }"):
        if parca not in t:
            ih.append(f"D çağıran değişti: `{parca}` yok.")

    # E
    n = g["nefes"]
    for parca, neden in (("static let nefesSure: Double = 3.4", "nefes bacağı 3,4 sn değil"),
                         ("static let suruklenmeSure: Double = 5.0", "sürüklenme bacağı 5 sn değil")):
        if parca not in n:
            ih.append(f"E {neden}.")
    a = g["anim"]
    for parca, neden in (("a.autoreverses = true", "geri dönüş yok"), ("a.repeatCount = .infinity", "sonsuz tekrar değil"),
                         ("a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)", "eğri SwiftUI `.easeInOut` değil"),
                         ("a.beginTime = katman.convertTime(t0, from: nil)", "faz `t0`dan değil"),
                         ("a.isRemovedOnCompletion = false", "animasyon arka planda düşer"),
                         ("a.duration = sure", "bacak süresi parametreden değil")):
        if parca not in a:
            ih.append(f"E FCENefes.animasyon: {neden} (`{parca}` yok).")
    if "preferredFrameRateRange" in a or "speed" in a:
        ih.append("E FCENefes.animasyon kare hızını / hızı değiştiriyor (eski repeatForever yerel kare hızındaydı).")

    # U — amblem
    m1 = re.search(r"let olcek = \(([\d.]+) \+ ([\d.]+) \* intensity\) / ([\d.]+)", g["amblem"])
    m2 = re.search(r"let nefesGenlik: CGFloat = ([\d.]+) / ([\d.]+)", g["amblem"])
    if not m1 or not m2:
        ih.append("U amblem ölçeği / nefes genliği okunamadı.")
    else:
        b0, bi, bd = (float(x) for x in m1.groups())
        gn, gd = (float(x) for x in m2.groups())
        sap = max(abs(((b0 + bi * i) / bd + br * gn / gd) - (0.97 + 0.05 * br + 0.06 * i) / 0.97)
                  for br in (k / 100 for k in range(101)) for i in (k / 10 for k in range(11)))
        if sap > 1e-12:
            ih.append(f"U amblem ölçeği eski `(0.97 + 0.05 * breath + 0.06 * intensity) / 0.97` eğrisinden {sap:.4g} sapıyor.")
    if ('kap.add(FCENefes.animasyon("transform.scale", from: olcek, to: olcek + nefesGenlik, '
            'sure: FCENefes.nefesSure, t0: t0, katman: kap), forKey: FCENefes.anahtar)') not in g["nefesiKur"]:
        ih.append("U amblem nefes animasyonu `transform.scale` olcek → olcek + nefesGenlik (nefesSure) değil.")
    if "kap.transform = CATransform3DMakeScale(olcek, olcek, 1)" not in g["nefesiKur"]:
        ih.append("U amblem modeli durgun ölçekte değil.")
    # U — zerre
    z = g["zerreK"]
    for parca, neden in (
        ("CGFloat(m.alpha) * (0.4 + 0.6 * energy) * (0.6 + 0.4 * breath)", "alfa formülü"),
        ("m.size * (1 + 0.3 * intensity)", "boy formülü"),
        ("CGPoint(x: m.x * w, y: (m.y * h) - drift * yukselis * m.speed)", "merkez formülü"),
        ("let yukselis = normalize(24 + 26 * intensity)", "yükseliş genliği"),
        ("merkez0: Self.merkez(m, w: w, h: h, drift: 0, yukselis: yukselis)", "drift 0 ucu"),
        ("merkez1: Self.merkez(m, w: w, h: h, drift: 1, yukselis: yukselis)", "drift 1 ucu"),
        ("renk: renk.withAlphaComponent(renk.cgColor.alpha * Self.alfa(m, energy: energy, breath: breath)).cgColor", "renk sabit değil"),
    ):
        if parca not in z:
            ih.append(f"U zerre {neden} değişti: `{parca[:80]}`")
    k = g["kur"]
    if ('l.add(FCENefes.animasyon("position.y", from: l.position.y, to: y, sure: FCENefes.suruklenmeSure, t0: t0, katman: l), '
            'forKey: FCENefes.anahtar)') not in k:
        ih.append("U zerre sürüklenmesi `position.y` drift 0 → 1 (suruklenmeSure) değil.")
    if "backgroundColor\"" in k or 'animasyon("backgroundColor' in k or 'animasyon("opacity' in k:
        ih.append("U zerre renginde animasyon var — eskisinde dolgu rengi canlanmıyordu (görünüm değişir).")
    for parca, neden in (("l.anchorPoint = .zero", "çapa sol üst değil (SwiftUI katmanı)"),
                         ("l.cornerRadius = boy / 2", "daire değil"), ("l.cornerCurve = .circular", "köşe eğrisi")):
        if parca not in k:
            ih.append(f"U zerre katmanı: {neden}.")
    # U — animasyonsuz tüketiciler bayt aynı
    dunya = g["dunya"]
    for parca in ("cfg.accent.opacity((0.10 + 0.22 * energy) * (0.7 + 0.3 * breath))",
                  "endRadius: max(w, h) * (0.5 + 0.14 * energy + 0.06 * breath)"):
        if parca not in dunya:
            ih.append(f"U ışıma formülü değişti: `{parca}`")
    for parca in ("cfg.accent.opacity((0.14 + 0.26 * energy) * (0.8 + 0.2 * breath))",
                  ".stroke(cfg.accent.opacity((0.10 + 0.45 * flicker) * energy), lineWidth: normalize(2 + energy))",
                  ".shadow(color: cfg.accent.opacity(0.5 * flicker * energy), radius: normalize(8))",
                  ".stroke(cfg.accent.opacity((0.08 + 0.25 * (1 - flicker)) * energy), lineWidth: normalize(1.5))",
                  ".stroke(cfg.accent.opacity(0.35 * (1 - flicker)), lineWidth: normalize(2.5))"):
        if parca not in t:
            ih.append(f"U animasyonsuz tüketici değişti: `{parca}`")

    # S
    am = g["amblem"]
    if ".scaleEffect(" in am:
        ih.append("S amblemde `.scaleEffect(` — ölçek yine SwiftUI'de (kare başına enterpolasyon).")
    if ("ChwWarpEmblem( accent: cfg.accent, energy: energy, base: base, lineWidth: lw, driveEnabled: driveEnabled, "
            "olcek: olcek, nefesGenlik: nefesGenlik, nefesT0: nefesT0 ) .position(x: w * 0.5, y: emblemY ?? h * 0.34) "
            ".shadow(color: cfg.accent.opacity(0.3 * energy), radius: normalize(8 * energy))") not in am:
        ih.append("S amblem çağrısı / konum / gölge sarmalı değişti.")
    if "if fxAmbientOn { motif(cfg, w: w, h: h, energy: energy) particles(cfg, w: w, h: h, energy: energy) }" not in dunya:
        ih.append("S zerreler `fxAmbientOn` kapısında motiften sonra değil (katman sırası).")
    if "ZerreKatmani(motes: Mote.seed(cfg.moteCount), accent: cfg.accent, energy: energy, breath: breath, intensity: intensity, w: w, h: h, nefesT0: nefesT0) .frame(width: w, height: h)" not in t:
        ih.append("S zerre katmanı çağrısı değişti.")

    # Y
    for ad, kurucu in (("chwV", "nefesiKur()"), ("zerreG", "kur()")):
        v = g[ad]
        dmw = govde(v, r"override func didMoveToWindow\(\)")
        if not dmw or kurucu not in dmw:
            ih.append(f"Y {ad}: pencereye girişte `{kurucu}` yok (itip dönünce nefes kurulmaz).")
        bl = v[v.find("didBecomeActiveNotification"):][:200] if "didBecomeActiveNotification" in v else ""
        if kurucu not in bl:
            ih.append(f"Y {ad}: öne dönüşte (`didBecomeActive`) `{kurucu}` yok.")
    if "kap.removeAnimation(forKey: FCENefes.anahtar) guard let t0 = nefesT0, nefesGenlik != 0, window != nil else { return }" not in g["nefesiKur"]:
        ih.append("Y amblem: eklemeden önce sökme / pencere kapısı yok.")
    if "l.removeAnimation(forKey: FCENefes.anahtar)" not in k or "guard let t0 = nefesT0, window != nil else { return }" not in k:
        ih.append("Y zerre: eklemeden önce sökme / pencere kapısı yok.")
    if "var animatableData: CGFloat { get { olcek } set { olcek = newValue } }" not in g["kopru"]:
        ih.append("Y amblem köprüsü yalnız ölçeği enterpole etmiyor (eski scaleEffect geçişi).")
    if "var animatableData: CGFloat { get { intensity } set { intensity = newValue } }" not in z:
        ih.append("Y zerre köprüsü yalnız `intensity`yi enterpole etmiyor (renk atlamalı, çerçeve enterpole).")

    if ih:
        print("🔴 x379_doktrin_zemin_guard KIRMIZI:")
        for x in ih:
            print("   " + x)
        return 1
    print("🟢 x379_doktrin_zemin_guard: FCE'de repeatForever 0 · amblem ölçeği + zerre konumu Core Animation'da "
          "(eğri / uçlar / faz / kapılar / yaşam döngüsü aynı) · animasyonsuz tüketiciler sabit (K D E U S Y)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
