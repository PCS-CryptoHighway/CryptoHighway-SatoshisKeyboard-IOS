#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x447_lfa_ray_guard.py` (#447, 2026-11-20; #456 M24–M34, 2026-11-21; #513 M47–M55, 2026-11-26). Dosya GERÇEKTEN değiştirilir, her koşudan sonra bayt bayt
geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x447_lfa_ray_guard.py"
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
PRESS = KOK / "CryptoHighway/Components/Common/LFAPressStyle.swift"
RDL = KOK / "CryptoHighway/Extensions&Enums/RDLYazi.swift"
CER = ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))"

MUT = [
    ("M1 #443 esnek hap geri", CER, ".frame(width: normalizeWidth(Self.rayHapGenislik))\n            .frame(minHeight: normalizeWidth(Self.rayHapYuksekligi), maxHeight: .infinity)", "G1"),
    ("M2 sabit 56 (AX1'de taşar)", CER, ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(56))", "G1"),
    ("M3 rayda fixedSize", "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n",
     "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n        .fixedSize(horizontal: false, vertical: true)\n", "G1"),
    ("M4 L boyu değişir", "static let rayHapYuksekligi: CGFloat = 56", "static let rayHapYuksekligi: CGFloat = 60", "G1"),
    ("M5 daire sınırı yok", "return min(max(rayHapYuksekligi, boy), rayHapGenislik * 0.8)", "return max(rayHapYuksekligi, boy)", "G2"),
    ("M6 L'de de büyür", "guard oran > 1.001 else { return rayHapYuksekligi }", "guard oran > 0 else { return rayHapYuksekligi }", "G2"),
    ("M7 tavan AX1", "static let rayTavani: UIContentSizeCategory = .extraLarge", "static let rayTavani: UIContentSizeCategory = .accessibilityMedium", "O1"),
    ("M8 oran 1'i aşar", "return min(1, tavanli / uygulama)", "return tavanli / uygulama", "O1"),
    ("M9 adlar tavansız", "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n", "", "O1"),
    ("M10 alt yazı tavansız", "* Self.rayAltYaziOrani * Self.rayOlcegi, relativeTo", "* Self.rayAltYaziOrani, relativeTo", "O1"),
    ("M11 alt yazı küçülür", "            .lineLimit(2)\n", "            .lineLimit(2)\n            .minimumScaleFactor(0.85)\n", "A1"),
    ("M12 alt yazı tek satır", "            .lineLimit(2)\n", "            .lineLimit(1)\n", "A1"),
    ("M13 alt yazı sarmaz", "            .lineLimit(2)\n            .fixedSize(horizontal: false, vertical: true)\n", "            .lineLimit(2)\n", "A1"),
    ("M14 ikon yine üstte (büyüyünce)", "? AnyLayout(HStackLayout(spacing: normalizeWidth(4)))", "? AnyLayout(VStackLayout(spacing: normalizeHeight(2)))", "D1"),
    ("M15 bir hap uyarlanmaz", "                Self.rayUstDuzen {\n", "                Group {\n", "D1"),
    ("M16 hap boyu üç satır+ikon", "let boy = max(rayIkonKutusu, satir) + 2 + satir * 2 + 6", "let boy = rayIkonKutusu + 4 + satir * 3 + 4", "D1"),
    ("M17 gösterge kaymaz (yer sabit)", ".offset(x: min(max(raySecimSirasi - CGFloat(yuva), -1), 1) * (w + g))", ".offset(x: 0)", "I1"),
    ("M18 gösterge hap boyunu aşar", "Capsule().fill(raySecimRengi(yuva))\n                .frame(width: w, height: h)", "Capsule().fill(raySecimRengi(yuva))\n                .frame(width: w * 1.4, height: h)", "I1"),
    ("M19 bir hap zeminsiz", "            .background { rayHapZemini(0) }\n", "", "I1"),
    ("M20 kayma animasyonu yok", ".animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)\n    }", ".transaction { $0.animation = nil }\n    }", "K1"),
    ("M21 yer seçimden türemez", "switch activeActionSlot { case .left: return 0; case .center: return 1; case .right: return 2 }", "switch activeActionSlot { case .left: return 1; case .center: return 1; case .right: return 1 }", "K1"),
    ("M22 gölge eski yarıçap", "radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)", "radius: 8, y: 2)", "S1"),
    ("M23 gölge yarıçapı büyür", "static let rayGolgeYaricapi: CGFloat = 3", "static let rayGolgeYaricapi: CGFloat = 6", "S1"),
    # #456 — son tarama 9 (b6dfcdc5): ışık komşu hapa · basılı hap ↔ gösterge · alt yazı rolü
    ("M24 #447 ortak kayan katman geri (ışık DOKUN'un üstünden geçer)", "        .padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))\n",
     "        .background(alignment: .leading) { raySecimKatmani }\n        .padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))\n", "I1"),
    ("M25 zemin kırpılmaz (ışık komşuya taşar)", "        .frame(width: w, height: h)\n        .clipShape(Capsule())\n", "        .frame(width: w, height: h)\n", "I1"),
    ("M26 gösterge rengi hep seçili yuvanın (ULTI amberi DOKUN'da)", "Capsule().fill(raySecimRengi(yuva))", "Capsule().fill(raySecimRengi(Int(raySecimSirasi)))", "I1"),
    ("M27 zemin etiketin dışında (basılınca küçülmez)", [
        ("            .background { rayHapZemini(1) }\n            .shadow(color: isActive", "            .shadow(color: isActive"),
        ("        .buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))\n    }\n\n    // MARK: - Ultimate Button",
         "        .buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))\n        .background { rayHapZemini(1) }\n    }\n\n    // MARK: - Ultimate Button")], None, "P1"),
    ("M28 LFAPressStyle ölçeği yok", ".scaleEffect(configuration.isPressed ? 0.92 : 1.0)", ".scaleEffect(1.0)", "P1", PRESS),
    ("M29 göstergenin kendi yayı yok (canUltimate 0,25 sn ezer)", "                .animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)\n                // LFA-RAY-GECIS",
     "                // LFA-RAY-GECIS", "K1"),
    ("M30 alt yazı başlıkla aynı boy", "normalize(rol.punto) * Self.rayAltYaziOrani * Self.rayOlcegi", "normalize(rol.punto) * Self.rayOlcegi", "A2"),
    ("M31 alt yazı aralığı başlık oranında", ".tracking(rol.araliki * Self.rayAltYaziOrani * Self.rayOlcegi)", ".tracking(rol.araliki * Self.rayOlcegi)", "A2"),
    ("M32 alt yazı ikincil değil", "            .opacity(Self.rayAltYaziOpakligi)\n", "", "A2"),
    ("M33 oran 1 (M0 değil)", "static let rayAltYaziOrani: CGFloat = 9.0 / 11.0", "static let rayAltYaziOrani: CGFloat = 1.0", "A2"),
    ("M34 opaklık 1", "static let rayAltYaziOpakligi: Double = 0.8", "static let rayAltYaziOpakligi: Double = 1.0", "A2"),
    # #456 denetim (denetci-3 RET) — açık hap kontrastı + basılı hap
    ("M35 ULTI açık dolgu yok", "                    if lfaStore.canUltimate {\n                        Capsule().fill(Self.ultiAcik.dolgu)\n                    }\n", "", "U1"),
    ("M36 ULTI açık ad yine beyaz", "lfaStore.canUltimate ? Self.ultiAcik.murekkep : lfaDugmeYazisi(Color.brandAmber, active: false)",
     "lfaStore.canUltimate ? Color.rdlMetin.opacity(0.95) : lfaDugmeYazisi(Color.brandAmber, active: false)", "U1"),
    ("M37 ULTI açık alt yazı beyaz", "tint: lfaStore.canUltimate ? Self.ultiAcik.murekkep : Color.brandAmber)", "tint: lfaStore.canUltimate ? .white : Color.brandAmber)", "U1"),
    ("M38 ULTI geçiş animasyonlu", "            .animation(nil, value: lfaStore.canUltimate)\n", "", "U1"),
    ("M39 açık dolguda beyaz mürekkep", "if l >= 0.30 { return (Color(hex: hex), Color.inkOnGold) }", "if l >= 0.30 { return (Color(hex: hex), Color.rdlVurguUstu) }", "U1"),
    ("M40 menekşe açılmaz (4,2–4,6:1)", "while oran < 1, goreliParlaklik(hex: karisim(hex, metin, oran)) < 0.30 { oran += 0.05 }", "", "U1"),
    ("M41 OMEG açık dolgu yok", "                    if lfaStore.canOmegatsu {\n                        Capsule().fill(Self.oneAcik.dolgu)\n                    }\n", "", "U1"),
    ("M42 OMEG adı beyaz", "lfaStore.canOmegatsu ? Self.oneAcik.murekkep : lfaDugmeYazisi(Color.brandPurple, active: false)",
     "lfaStore.canOmegatsu ? Color.rdlMetin.opacity(0.95) : lfaDugmeYazisi(Color.brandPurple, active: false)", "U1"),
    ("M43 OMEG geçiş animasyonlu", "            .animation(nil, value: lfaStore.canOmegatsu)\n", "", "U1"),
    ("M44 basılı hap yine solar", "static let rayBasiliOpaklik: Double = 1.0", "static let rayBasiliOpaklik: Double = 0.82", "B1"),
    ("M45 bir hap varsayılan basış", ".buttonStyle(LFAPressStyle(basiliOpaklik: Self.rayBasiliOpaklik))\n        .disabled(!lfaStore.canUltimate)",
     ".buttonStyle(LFAPressStyle())\n        .disabled(!lfaStore.canUltimate)", "B1"),
    ("M46 LFAPressStyle parametreyi yok sayar", ".opacity(configuration.isPressed ? basiliOpaklik : 1.0)", ".opacity(configuration.isPressed ? 0.82 : 1.0)", "B1", PRESS),
    # #513 — Classic hap başlığı = resmi CH 1.3 (9 pt); SK eylem 10 kalır; alt yazı başlığın 9/11'i
    ("M47 Classic başlık yine 10", "static let rayBaslikPuntosuClassic: CGFloat = 9", "static let rayBaslikPuntosuClassic: CGFloat = 10", "R1"),
    ("M48 bir hap çıplak eylem", ".rdlYazi(.eylem, punto: rayBaslikPuntosu)", ".rdlYazi(.eylem)", "R1"),
    ("M49 SK kabuğu da 9 olur", "(skKabukIcinde || skItilenEkran) ? RDLYaziRolu.eylem.punto : Self.rayBaslikPuntosuClassic",
     "Self.rayBaslikPuntosuClassic", "R1"),
    ("M50 uygulayıcı yüzey puntosunu yok sayar", "normalize(rol.punto) * olcek * puntoCarpani,", "normalize(rol.punto) * olcek,", "R1", RDL),
    ("M51 overload puntoyu geçirmez", "modifier(RDLYaziUygulayici(rol: rol, punto: punto))", "modifier(RDLYaziUygulayici(rol: rol))", "R1", RDL),
    ("M52 eylem rolü global 9 (SK değişir)", "case .bolum, .eylem, .ad: return 10", "case .bolum, .eylem, .ad: return 9", "R1", RDL),
    ("M53 alt yazı yine başlığa bağlı (Classic 7,4)", "normalize(rol.punto) * Self.rayAltYaziOrani * Self.rayOlcegi, relativeTo",
     "normalize(rayBaslikPuntosu) * Self.rayAltYaziOrani * Self.rayOlcegi, relativeTo", "A3"),
    ("M54 alt yazı aralığı başlığa bağlı", ".tracking(rol.araliki * Self.rayAltYaziOrani * Self.rayOlcegi)",
     ".tracking(rol.araliki * rayBaslikPuntosu / rol.punto * Self.rayAltYaziOrani * Self.rayOlcegi)", "A3"),
    ("M55 rozet küçülür (alt yazı < 8,2)", "case .etiket, .rozet, .bilgi: return 10", "case .etiket, .rozet, .bilgi: return 9", "A3", RDL),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=120)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {LFA: LFA.read_bytes(), PRESS: PRESS.read_bytes(), RDL: RDL.read_bytes()}
    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı'}")
        if rc != 0:
            print(cikti)
            return 1
        for m in MUT:
            ad, eski, yeni, iz = m[:4]
            dosya = m[4] if len(m) > 4 else LFA
            ciftler = eski if isinstance(eski, list) else [(eski, yeni)]
            t = dosya.read_text(encoding="utf-8")
            bayat = [e for e, _ in ciftler if t.count(e) == 0]
            if bayat:
                print(f"✕ {ad}: çıpa yok — sınav bayat")
                sonuc.append(False)
                continue
            for e, y in ciftler:
                t = t.replace(e, y, 1)
            dosya.write_text(t, encoding="utf-8")
            rc, cikti = kos()
            dosya.write_bytes(yedek[dosya])
            ok = rc != 0 and f"  {iz} ·" in cikti
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if ok else 'KAÇTI'}")
            sonuc.append(ok)
    finally:
        for d, b in yedek.items():
            d.write_bytes(b)
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} #447/#456 LFA RAY MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
