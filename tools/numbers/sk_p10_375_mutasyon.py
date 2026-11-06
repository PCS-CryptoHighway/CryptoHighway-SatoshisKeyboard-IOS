#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_p10_375_guard.py (iOS K4 375 pt + meşgul tuş, 2026-11-06). Her mutant kendi yasasını kırmalı;
kaynak her mutanttan sonra bayt bayt geri konur (SHA). Nöbet DEĞİLDİR. Koşarken aynı ağaçta düzenleme yapma.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_p10_375_guard.py")
U = KOK / "CryptoHighway"
TUS = U / "SK/Bilesen/SKPiyasaParcalari.swift"
TEMA = U / "Extensions&Enums/SKTema.swift"
NORM = U / "Utils/Normalize.swift"
KATMAN = U / "SK/Bilgi/SKIkiKatman.swift"
OLCUM = U / "SK/Train/SKP10GenislikOlcumu.swift"
FIKSTUR = U / "SK/Train/SKP10GenislikFiksturu.swift"
KOKK = U / "SK/Kabuk/SKKokKabuk.swift"
TEST = KOK / "CryptoHighwayUITests/P10Genislik375Olcum.swift"

MUTANTLAR = [
    ("M1 meşgul yine soluk", "T", TUS, "var opaklik: Double { self == .kapali ? 0.45 : 1 }", "var opaklik: Double { self == .acik ? 1 : 0.45 }"),
    ("M2 hâl sırası: kapalı meşgulü yutar", "T", TUS, "self = yukleniyor ? .mesgul : (acik ? .acik : .kapali)",
     "self = !acik ? .kapali : (yukleniyor ? .mesgul : .acik)"),
    ("M3 birincil eski soluk satıra döner", "T", TUS, "                .contentShape(Rectangle())\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)",
     "                .contentShape(Rectangle())\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(acik && !yukleniyor ? 1 : 0.45)"),
    ("M4 ikincilde meşgulken sebep yazılır", "T", TUS, "                .contentShape(kose)\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)\n        if SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali, let sebep {",
     "                .contentShape(kose)\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)\n        if !acik, let sebep {"),
    ("M16 birincil meşgulde yine disabled (plain stil karartır)", "T", TUS, "                .contentShape(Rectangle())\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)", "                .contentShape(Rectangle())\n        }\n        .buttonStyle(.plain)\n        .disabled(!acik || yukleniyor)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)"),
    ("M17 ikincil meşgulde dokunulur", "T", TUS, "                .contentShape(kose)\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)", "                .contentShape(kose)\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)"),
    ("M18 ikincil basış hâli denetlemez (VoiceOver)", "T", TUS, "            guard SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik else { return }\n            SFXManager.shared.haptic(.light)",
     "            SFXManager.shared.haptic(.light)"),
    ("M5 meşgulde koyu yazı kalır", "T", TUS, ".foregroundStyle(hal == .mesgul ? Color.rdlVurgu : Color.rdlVurguUstu)",
     ".foregroundStyle(Color.rdlVurguUstu)"),
    ("M6 ikincilde kesik çerçeve yok", "T", TUS, "style: yukleniyor ? SKTusHali.mesgulCizgisi : StrokeStyle(lineWidth: 1)))",
     "style: StrokeStyle(lineWidth: 1)))"),
    ("M7 temada vurgu kart rengine yaklaşır", "C", TEMA, 'metin: "DBE7EE", soluk: "7D95A3", vurgu: "2DD4A8",',
     'metin: "DBE7EE", soluk: "7D95A3", vurgu: "1A3A40",'),
    ("M8 fikstür elle oynanır", "F", FIKSTUR, '"isabetOrani":0.75', '"isabetOrani":0.76'),
    ("M9 Normalize ölçüm boyutu Release'e sızar", "K", NORM, "    #if DEBUG\n        if let o = olcumBoyutu { return o }\n        #endif",
     "        if let o = olcumBoyutu { return o }"),
    ("M10 kök kaplaması DEBUG dışı", "K", KOKK, "        #if DEBUG\n        // K4 375 pt ölçümü", "        // K4 375 pt ölçümü"),
    ("M11 tek cihaz (SE yok)", "K", OLCUM, 'Cihaz(ad: "se", alan: CGSize(width: 375, height: 647))', 'Cihaz(ad: "se", alan: CGSize(width: 393, height: 647))'),
    ("M12 KESİK eşiği 0,5", "K", OLCUM, "let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count",
     "let k = kayitlar.filter { $0.olcek < 0.5 }.count"),
    ("M13 test kesiği iddia etmez", "K", TEST, 'XCTAssertTrue(ozet.contains("|kesik=0|")', 'XCTAssertTrue(ozet.contains("|kesik=")'),
    ("M15 iddia bütün metne bakar (kesik gizlenir)", "K", TEST, 'let ozet = String(metin.split(separator: "\\n").first ?? "")', 'let ozet = metin'),
    ("M14 TR koşusu yok", "K", TEST, '    func testTR() { olc("tr") }\n', ""),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, timeout=300)


def main() -> int:
    temel = kos()
    if temel.returncode != 0:
        print("🔴 temel kırmızı — mutasyon anlamsız:\n" + temel.stdout)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTANTLAR:
        once = yol.read_bytes()
        h0 = sha(yol)
        metin = once.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"🔴 ÇAPA · {ad}: çapa {metin.count(eski)} kez")
            kotu += 1
            continue
        try:
            yol.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            r = kos()
            yakalandi = r.returncode != 0 and any(l.strip().startswith(yasa + " ") for l in r.stdout.splitlines())
        finally:
            yol.write_bytes(once)
        if sha(yol) != h0:
            print(f"🔴 GERİ KONMADI · {ad}")
            return 1
        if yakalandi:
            print(f"✅ · {ad} ({yasa})")
        else:
            kotu += 1
            print(f"🟢 KAÇTI · {ad} ({yasa})\n   {r.stdout.strip()[:300]}")
    son = kos()
    print(f"{len(MUTANTLAR) - kotu}/{len(MUTANTLAR)} mutasyon tuttu · nöbet sonra çıkış {son.returncode}")
    return 1 if kotu or son.returncode else 0


if __name__ == "__main__":
    raise SystemExit(main())
