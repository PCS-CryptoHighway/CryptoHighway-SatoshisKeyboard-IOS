#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x457_ray_gecis_kontrast_guard.py` (#457, 2026-11-26). Dosya GERÇEKTEN değiştirilir, her koşudan
sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez. M0 = düzeltme geri alındı (#456 ucu).
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x457_ray_gecis_kontrast_guard.py"
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
RENK = KOK / "CryptoHighway/Extensions&Enums/Color.swift"

GOR = "                .opacity(raySecimSirasi == CGFloat(yuva) ? 1 : 0)\n"
NIL = "                .animation(nil, value: activeActionSlot)\n"
YAY = "                .animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)\n"

MUT = [
    ("M0 düzeltme geri alındı (gösterge her hapta, giden gösterge pasif yazının altında kayar)", GOR + NIL, "", "Y2"),
    ("M1 görünürlük animasyonlu (yazı anında, gösterge sönerek: eşzamanlılık bozuk)", GOR + NIL, GOR, "Y1"),
    ("M2 görünürlük yayla söner (yazı anında, gösterge 0,42 sn)", GOR + NIL, GOR + YAY, "Y2"),
    ("M3 ters koşul", "raySecimSirasi == CGFloat(yuva) ? 1 : 0", "raySecimSirasi != CGFloat(yuva) ? 1 : 0", "Y1"),
    ("M4 görünürlük yaydan önce (yay opaklığı da taşır)", YAY + "                // LFA-RAY-GECIS", "                // LFA-RAY-GECIS", "Y1"),
    ("M5 ULTI yazı geçişi animasyonlu (gösterge anında, yazı + dolgu 0,25 sn)", "            .animation(nil, value: lfaStore.canUltimate)\n", "", "Y2"),
    ("M6 ONE/OMEG yazı geçişi animasyonlu", "            .animation(nil, value: lfaStore.canOmegatsu)\n", "", "Y2"),
    ("M7 alt yazı daha saydam (0,6)", "static let rayAltYaziOpakligi: Double = 0.8", "static let rayAltYaziOpakligi: Double = 0.6", "Y2"),
    ("M8 DOKUN göstergesi koyu (0,30 → 0,55)", "case 1: return Color.brandCyan.opacity(0.30)", "case 1: return Color.brandCyan.opacity(0.55)", "Y2"),
    # #457 denetim (alfa): boş an + öbür temalar
    ("M9 uzaklık sınırsız (ULTI ↔ ONE ≈ 111 ms göstergesiz)", "min(max(raySecimSirasi - CGFloat(yuva), -1), 1) * (w + g)", "(raySecimSirasi - CGFloat(yuva)) * (w + g)", "Y4"),
    ("M10 sınır iki yuva", "min(max(raySecimSirasi - CGFloat(yuva), -1), 1) * (w + g)", "min(max(raySecimSirasi - CGFloat(yuva), -2), 2) * (w + g)", "Y4"),
    ("M11 DOKUN alt yazısı yine sabit beyaz (Simple/Focus)",
     'actionSubLabel("lfa.action.tap.sub", active: isActive, tint: isActive ? Color.rdlRayMurekkebi : Color.rdlMetin)',
     'actionSubLabel("lfa.action.tap.sub", active: isActive, tint: .white)', "Y5"),
    # #514 — SK kabuğu, ölçülen cam (Y6) + kalibrasyon (Y7)
    ("M12 seçili DOKUN alt yazısı yine `rdlMetin` (V 3,02)",
     'tint: isActive ? Color.rdlRayMurekkebi : Color.rdlMetin)', 'tint: Color.rdlMetin)', "Y6"),
    ("M13 seçili DOKUN adı yine `rdlMetin` (V 3,82)",
     ".foregroundStyle(isActive ? Color.rdlRayMurekkebi.opacity(0.95) : lfaDugmeYazisi(",
     ".foregroundStyle(isActive ? Color.rdlMetin.opacity(0.95) : lfaDugmeYazisi(", "Y6"),
    ("M14 pasif yazının ucu yine `rdlMetin` (V ONE 4,41)",
     "tint.mixCompat(with: Color.rdlRayMurekkebi, by: 0.45)", "tint.mixCompat(with: Color.rdlMetin, by: 0.45)", "Y6"),
    ("M15 seçili DOKUN göstergesi koyu (0,30 → 0,45, Default/V)", "case 1: return Color.brandCyan.opacity(0.30)",
     "case 1: return Color.brandCyan.opacity(0.45)", "Y6"),
    ("M16 rol her temada `rdlMetin` (Color.swift)", 'return t == .pro || t.acik ? rdlMetin : Color(hex: "FFFFFF")',
     'return t == .pro || t.acik ? rdlMetin : rdlMetin', "Y6", RENK),
    ("M17 rol açık temada da beyaz (Simple/Focus 1:1)", 'return t == .pro || t.acik ? rdlMetin : Color(hex: "FFFFFF")',
     'return t == .pro ? rdlMetin : Color(hex: "FFFFFF")', "Y6", RENK),
    ("M18 alt yazı daha saydam (0,8 → 0,7)", "static let rayAltYaziOpakligi: Double = 0.8",
     "static let rayAltYaziOpakligi: Double = 0.7", "Y6"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=120)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = LFA.read_bytes()
    yedek_renk = RENK.read_bytes()
    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, eski, yeni, iz, *dosya in MUT:
            hedef = dosya[0] if dosya else LFA
            t = hedef.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa {t.count(eski)} kez — sınav bayat")
                sonuc.append(False)
                continue
            hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            LFA.write_bytes(yedek)
            RENK.write_bytes(yedek_renk)
            ok = rc != 0 and f"  {iz} ·" in cikti
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if ok else 'KAÇTI'}")
            sonuc.append(ok)
    finally:
        LFA.write_bytes(yedek)
        RENK.write_bytes(yedek_renk)
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} #457/#514 RAY KONTRAST MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
