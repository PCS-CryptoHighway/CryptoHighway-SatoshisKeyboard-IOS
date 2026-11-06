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
YAZI = U / "Extensions&Enums/RDLYazi.swift"

MUTANTLAR = [
    ("M2 hâl sırası: kapalı meşgulü yutar", "T", TUS, "self = yukleniyor ? .mesgul : (acik ? .acik : .kapali)",
     "self = !acik ? .kapali : (yukleniyor ? .mesgul : .acik)"),
    ("M18 ikincil basış hâli denetlemez (VoiceOver)", "T", TUS, "            guard SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik else { return }\n            SFXManager.shared.haptic(.light)",
     "            SFXManager.shared.haptic(.light)"),
    ('M1 kapalı yine dolu zemin (koyu yazı koyu zeminde)', 'T', TUS, '.background(hal == .acik ? Color.rdlVurgu : Color.clear, in: kose)',
     '.background(hal == .mesgul ? Color.clear : Color.rdlVurgu, in: kose)'),
    ('M3 birincil yine plain stil (kendiliğinden karartır)', 'T', TUS, '                .contentShape(Rectangle())\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)',
     '                .contentShape(Rectangle())\n        }\n        .buttonStyle(.plain)\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)'),
    ('M4 ikincilde meşgulken sebep yazılır', 'T', TUS, '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        if SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali, let sebep {',
     '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        if !acik, let sebep {'),
    ('M16 birincil meşgulde yine disabled', 'T', TUS, '                .contentShape(Rectangle())\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)',
     '                .contentShape(Rectangle())\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(!acik || yukleniyor)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)'),
    ('M17 ikincil meşgulde dokunulur', 'T', TUS, '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)',
     '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)'),
    ('M19 ikincil yine %45 soluk', 'T', TUS, '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)',
     '                .contentShape(kose)\n        }\n        .buttonStyle(SKTusStili())\n        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)\n        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)\n        .opacity(acik && !yukleniyor ? 1 : 0.45)'),
    ('M20 kapalı birincil yazısı koyu kalır', 'T', TUS, '.foregroundStyle(hal == .acik ? Color.rdlVurguUstu : (hal == .mesgul ? Color.rdlVurgu : Color.rdlSoluk))',
     '.foregroundStyle(hal == .mesgul ? Color.rdlVurgu : Color.rdlVurguUstu)'),
    ('M21 kapalı ikincil yazısı kendi renginde', 'T', TUS, '.foregroundStyle(hal == .kapali ? Color.rdlSoluk : renk)',
     '.foregroundStyle(renk)'),
    ('M5 SKTusStili de karartır', 'T', TUS, 'configuration.label.opacity(configuration.isPressed ? 0.75 : 1)',
     'configuration.label.opacity(configuration.isPressed ? 0.75 : 0.5)'),
    ('M6 ikincilde kesik çerçeve yok', 'T', TUS, 'style: hal == .mesgul ? SKTusHali.mesgulCizgisi : SKTusHali.kapaliCizgisi))',
     'style: SKTusHali.kapaliCizgisi))'),
    ('M22 temada soluk kart rengine yaklaşır', 'C', TEMA, 'metin: "DBE7EE", soluk: "7D95A3",',
     'metin: "DBE7EE", soluk: "2A4050",'),
    ("M23 simple zarar eski kırmızı (AA altı)", "C", TEMA, 'zarar: "C23A33",', 'zarar: "D6453D",'),
    ("M24 focus zarar eski gri (AA altı + soluktan açık)", "C", TEMA, 'zarar: "5A5A5A",', 'zarar: "8D8D8D",'),
    ("M25 focus zarar AA geçer ama soluktan koyu değil", "C", TEMA, 'zarar: "5A5A5A",', 'zarar: "6A6A6A",'),
    ("M7 temada vurgu kart rengine yaklaşır", "C", TEMA, 'metin: "DBE7EE", soluk: "7D95A3", vurgu: "2DD4A8",',
     'metin: "DBE7EE", soluk: "7D95A3", vurgu: "1A3A40",'),
    ("M8 fikstür elle oynanır", "F", FIKSTUR, '"isabetOrani":0.75', '"isabetOrani":0.76'),
    ("M9 Normalize ölçüm boyutu Release'e sızar", "K", NORM, "    #if DEBUG\n        if let o = olcumBoyutu { return o }\n        #endif",
     "        if let o = olcumBoyutu { return o }"),
    ("M10 kök kaplaması DEBUG dışı", "K", KOKK, "        #if DEBUG\n        // K4 375 pt ölçümü", "        // K4 375 pt ölçümü"),
    ("M19 parça ideal yükseklikte değil (renderer sıkıştırır)", "K", OLCUM,
     ".frame(width: w)\n                    .fixedSize(horizontal: false, vertical: true)\n", ".frame(width: w)\n"),
    ("M11 tek cihaz (SE yok)", "K", OLCUM, 'Cihaz(ad: "se", alan: CGSize(width: 375, height: 647))', 'Cihaz(ad: "se", alan: CGSize(width: 393, height: 647))'),
    ("M12 KESİK eşiği 0,5", "K", OLCUM, "let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count",
     "let k = kayitlar.filter { $0.olcek < 0.5 }.count"),
    ("M13 test kesiği iddia etmez", "K", TEST, 'XCTAssertTrue(ozet.contains("|kesik=0|")', 'XCTAssertTrue(ozet.contains("|kesik=")'),
    ("M15 iddia bütün metne bakar (kesik gizlenir)", "K", TEST, 'let ozet = String(metin.split(separator: "\\n").first ?? "")', 'let ozet = metin'),
    ("M14 TR koşusu yok", "K", TEST, '    func testTR() { olc("tr") }\n', ""),
    # 544 bulgusu (11-06): ölçer harf aralığını ölçek sanıyordu.
    ("M26 eski hesap: yuva / doğal (aralık da küçülür sanılır)", "O", KATMAN,
     "        return min(1, max(0, (yuva - aralik) / glif))", "        return min(1, yuva / dogal)"),
    ("M27 aralık yuvadan düşülmez", "O", KATMAN, "max(0, (yuva - aralik) / glif)", "max(0, yuva / glif)"),
    ("M34 son harf aralığı düşülmez", "O", KATMAN, "let gerek = dogal - max(0, sonAralik)", "let gerek = dogal"),
    ("M35 rdlYazi harf aralığını bildirmez", "O", YAZI, "value: araliksiz ? rol.araliki * olcek : 0)", "value: 0)"),
    ("M36 ölçek yarım puntodan", "O", KATMAN, ".map { Int(($0 * 100).rounded()) }", ".map { Int(($0 * 2).rounded()) * 50 }"),
    ("M37 çizim hükmü yok sayılır (yalnız hesap)", "O", KATMAN,
     "            case .some(true): return min(hesap, taban - 0.001)\n            case .some(false): return max(hesap, taban)\n",
     "            case .some(true): return hesap\n            case .some(false): return hesap\n"),
    ("M38 çizim adayı seçilmez", "O", KATMAN, "where k[i].hesap < cizimAdayi {", "where k[i].hesap < 0 {"),
    ("M39 aday yalnız eşiğe yakın yazı (rolü dışarıdaki iyimser hesap çizimsiz)", "O", KATMAN, "static let cizimAdayi = 1.0", "static let cizimAdayi = 0.80"),
    ("M40 çizim tek kipi kendisiyle karşılaştırır", "O", KATMAN, "return kuyruk != bas", "return kuyruk != kuyruk"),
    ("M42 çizilemeyen yazı «sığdı» (N1)", "O", KATMAN, "case .none: k[i].cizim = true; k[i].olculemedi = true", "case .none: k[i].cizim = false"),
    ("M43 çizim yoksa nil yerine «aynı» (N1)", "O", KATMAN, "guard let kuyruk = ciz(.tail), let bas = ciz(.head) else { return nil }",
     "let kuyruk = ciz(.tail), bas = ciz(.head)"),
    ("M44 yeniden çizim ortamsız (N2)", "O", KATMAN, ".truncationMode(kip).environment(\\.self, ortam))", ".truncationMode(kip))"),
    ("M45 saf hesap Release'e (N3)", "O", KATMAN, "#if DEBUG\n// TEK-SATIR-OLCEK-SAF:BAS", "// TEK-SATIR-OLCEK-SAF:BAS"),
    ("M41 UI testi bugünkü sebebi iddia etmez", "O", TEST, 'XCTAssertTrue(ozet.contains("|sebep2=SSS|")', 'XCTAssertTrue(ozet.contains("|sebep2=")'),
    ("M46 UI testi rolü dışarıdaki sınamayı iddia etmez", "O", TEST, 'XCTAssertTrue(ozet.contains("|kalibreDis=KSK|")', 'XCTAssertTrue(ozet.contains("|kalibreDis=")'),
    ("M28 eksi ölçek tabana kırpılmaz", "O", KATMAN, "min(1, max(0, (yuva - aralik) / glif))", "min(1, (yuva - aralik) / glif)"),
    ("M29 ölçer harfsizi ölçmez (doğalı iki kez)", "O", KATMAN,
     "ham.environment(\\.skOlcumAraliksiz, true).fixedSize()", "ham.fixedSize()"),
    ("M30 rdlYazi aralık çarpanını uygulamaz", "O", YAZI,
     ".tracking(rol.araliki * olcek * aralikCarpani)", ".tracking(rol.araliki * olcek)"),
    ("M31 Release'te aralık çarpanı ortamdan", "O", YAZI,
     "    #else\n    private var aralikCarpani: CGFloat { 1 }\n    #endif", "    #else\n    private var aralikCarpani: CGFloat { 0 }\n    #endif"),
    ("M32 P10 ölçümü ölçeri sınamaz", "O", OLCUM,
     "            kalibre += kal.kesik ? \"K\" : \"S\"\n", ""),
    ("M33 UI testi sınamayı iddia etmez", "O", TEST, 'XCTAssertTrue(ozet.contains("|kalibre=KSK|")', 'XCTAssertTrue(ozet.contains("|kalibre=")'),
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
