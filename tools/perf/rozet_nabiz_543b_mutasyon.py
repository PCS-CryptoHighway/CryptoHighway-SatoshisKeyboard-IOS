#!/usr/bin/env python3
"""
MUTASYON SINAVI — 543-b · `rozet_nabiz_543b_guard` (2026-11-01)

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasa satırı → `finally` içinde BAYT
BAYT geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("rozet_nabiz_543b_guard.py")
ROZET = KOK / "CryptoHighway" / "SK" / "Bilesen" / "SKCanliRozeti.swift"
NABIZ = KOK / "CryptoHighway" / "Utils" / "AmbientNabiz.swift"
NORM = KOK / "CryptoHighway" / "Utils" / "Normalize.swift"
TEST = KOK / "CryptoHighwayUITests" / "Rozet543bPerfOlcum.swift"
SUNUM = KOK / "CryptoHighway" / "SK" / "Sunum" / "SKSunumPaneli.swift"

MUTASYONLAR = [
    ("M1 rozet eski TimelineView nefesine döndü", ROZET, "R1",
     "                    AmbientNabiz(screenKey: nabizAnahtari, period: periyot,\n"
     "                                 renk: .rdlVeri, bicim: .nokta(dip: 0.5, tepe: 1.0), cap: normalize(6))\n",
     "                    AmbientBreath(screenKey: nabizAnahtari, period: SKCanliRozeti.nabizPeriyodu) { faz in\n"
     "                        nokta.opacity(0.5 + 0.5 * faz)\n                    }\n"),
    ("M2 nabız OFFLINE dalında da kuruldu", ROZET, "R1",
     "            Text(AppLocale.t(\"sk.rozet.cevrimdisi\", value: \"OFFLINE\"))\n",
     "            AmbientNabiz(screenKey: nabizAnahtari, period: 2, renk: .rdlAmber, cap: normalize(6))\n"
     "            Text(AppLocale.t(\"sk.rozet.cevrimdisi\", value: \"OFFLINE\"))\n"),
    ("M3 Düşük Güç kapısı düştü", NABIZ, "R2",
     "            && !ProcessInfo.processInfo.isLowPowerModeEnabled\n", ""),
    ("M4 görünürlük kapısı düştü", NABIZ, "R2", "            && gorunur\n    }\n", "    }\n"),
    ("M5 AmbientGate kaydı düştü", NABIZ, "R2",
     "            .onAppear { AmbientGate.register(screenKey) }\n", ""),
    ("M6 katmana TimelineView sızdı", NABIZ, "R3",
     "        AmbientNabizKatmani(acik: nabizAcik, period: period, renk: UIColor(renk), bicim: bicim)\n",
     "        TimelineView(.animation) { _ in AmbientNabizKatmani(acik: nabizAcik, period: period, renk: UIColor(renk), bicim: bicim) }\n"),
    ("M7 tam tur periyodu değişti (autoreverse yok)", NABIZ, "R3", "        a.autoreverses = true\n", ""),
    ("M8 kare hızı tabanı kalktı", NABIZ, "R3",
     "        a.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20, preferred: 20)\n", ""),
    ("M9 faz duvar saatinden türemiyor", NABIZ, "R3",
     "        a.beginTime = katman.convertTime(CACurrentMediaTime(), from: nil) - gecen\n", ""),
    ("M10 kapı kapanınca animasyon kalıyor", NABIZ, "R4",
     "            layer.removeAnimation(forKey: Self.anahtar)\n", ""),
    ("M11 dinlenme opaklığı değişti", NABIZ, "R4",
     "            case let .nokta(dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)\n",
     "            case let .nokta(dip, tepe): return (Float(tepe), 1)\n"),
    ("M12 updateUIView kapıyı iletmiyor", NABIZ, "R3", "        v.acik = acik\n", ""),
    ("M13 saklanan pencere doğrulanmıyor", NORM, "R5",
     "        if let w = anahtarPencere, w.isKeyWindow, w.windowScene != nil { return w }\n",
     "        if let w = anahtarPencere { return w }\n"),
    ("M14 ölçü de önbelleklendi (insets bir kez)", NORM, "R5",
     "        let insets = window?.safeAreaInsets ?? .zero\n", "        let insets = UIEdgeInsets.zero\n"),
    ("M15 ölçüm penceresinde a11y sorgusu", TEST, "R6",
     "        sleep(bekle)\n", "        sleep(bekle)\n        _ = XCUIApplication().buttons.count\n"),
    ("M16 ⓘ halkası eski TimelineView nefesine döndü", SUNUM, "R1",
     "        AmbientNabiz(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu,\n"
     "                     renk: .rdlVurgu, bicim: .halka(cizgi: 1, olcek: 0.35))\n",
     "        AmbientBreath(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu) { faz in\n"
     "            Circle().stroke(Color.rdlVurgu, lineWidth: 1).scaleEffect(1 + 0.35 * faz).opacity(1 - faz)\n        }\n"),
    ("M18 periyot değişince animasyon yenilenmiyor (Z2)", NABIZ, "R4",
     "        didSet { if period != oldValue { layer.removeAnimation(forKey: Self.anahtar); tazele() } }\n", ""),
    ("M19 Terminal rozeti varsayılan periyodu kaydı", ROZET, "R1",
     "    var periyot = SKCanliRozeti.nabizPeriyodu\n", "    var periyot = 1.4\n"),
    ("M17 halka ölçek animasyonu düştü", NABIZ, "R3",
     "            g.animations = [o, b]\n", "            g.animations = [o]\n            _ = b\n"),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asillar = {p: p.read_bytes() for p in (ROZET, NABIZ, NORM, TEST, SUNUM)}
    satirlar, gecen = [], 0
    try:
        for ad, dosya, yasa, eski, yeni in MUTASYONLAR:
            metin = asillar[dosya].decode("utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"⚪ {ad}: çapa {metin.count(eski)} kez — mutasyon uygulanamadı")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                dosya.write_bytes(asillar[dosya])
            ilgili = [l for l in cikti.splitlines() if "✕" in l and (yasa + " ") in l]
            tuttu = kod == 1 and bool(ilgili)
            gecen += tuttu
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {(ilgili or [cikti[-150:]])[0].strip()[:170]}")
    finally:
        for p, b in asillar.items():
            p.write_bytes(b)
    for s in satirlar:
        print(s)
    son = kos()[0]
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())
