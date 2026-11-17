#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x404_ajan_ondalik_guard.py` (X404, 2026-11-17)

  M1  · SKAjanKomut.sayi eski hâline döner (virgül silinir → «1,5» = 15)          → K1
  M2  · SKAjan.sayi silme listesine «,» geri girer                                 → K1
  M3  · SKAjan.fiyatOku `Double(` ile doğrudan okur                                → K2
  M4  · SKAjanDurumu dili cihaz bölgesinden (`Locale.current`)                     → K3
  M5  · SKAjan.komut gerçek takasa sabit `.en` verir                               → K3
  M6  · SKAjanBaglam.dil varsayılan `.en` kazanır (çağıran dilini unutabilir)      → K3
  M7  · «1,500» dil yerine hep binlik (TR 1500 olur)                               → P
  M8  · iki ayraçta İLK ayraç ondalık sayılır («1,250.5» nil)                      → P
  M9  · gruplar üçlü denetlenmez («1,2,3» = 123)                                   → P
  M10 · önü 0 olan «0,500» binlik okunur (500)                                     → P
  M11 · VAKUM: probe tablosundan bir satır düşer                                   → V
  M12 · VAKUM: SKAjanKomut yolu bulunamaz                                          → V

Her mutasyon dosyayı GERÇEKTEN değiştirmeli ve DERLENEBİLİR olmalı (P mutantında «derlenmedi» = KAÇTI sayılır);
her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x404_ajan_ondalik_guard.py"
KOMUT = U / "SK/Cekirdek/SKAjanKomut.swift"
AJAN = U / "SK/Cekirdek/SKAjan.swift"
DURUM = U / "SK/Terminal/SKAjanDurumu.swift"
KORUNAN = [NOBET, KOMUT, AJAN, DURUM]

MUT = [
    ("M1 eski sayi()", KOMUT, 'miktarOku(s.replacingOccurrences(of: "$", with: ""), dil: dil) ?? 0',
     'Double(s.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")) ?? 0', "K1"),
    ("M2 SKAjan.sayi virgül siler", AJAN, 'for c in ["$", "%", "x", "X"]', 'for c in ["$", ",", "%", "x", "X"]', "K1"),
    ("M3 fiyatOku Double(", AJAN, "guard let n = SKAjanKomut.miktarOku(t, dil: dil) else { return .nan }",
     "guard let n = Double(t) else { return .nan }", "K2"),
    ("M4 dil cihazdan", DURUM, "gorevlerAcik: gorevlerAcik,\n                             dil: AppLocale.paraDili)",
     "gorevlerAcik: gorevlerAcik,\n                             dil: SKParaDili(kod: Locale.current.identifier))", "K3"),
    ("M5 takas sabit EN", AJAN, "SKAjanKomut.takasAyristir(text, dil: b.dil)", "SKAjanKomut.takasAyristir(text, dil: .en)", "K3"),
    ("M6 dil varsayılanlı", AJAN, "    public var dil: SKParaDili\n", "    public var dil: SKParaDili = .en\n", "K3"),
    ("M7 1,500 hep binlik", KOMUT, 'if binlikOlabilir && dil.binlik == "," {', "if binlikOlabilir {", "P"),
    ("M8 ilk ayraç ondalık", KOMUT, 'guard let son = s.lastIndex(where: { $0 == "," || $0 == "." })',
     'guard let son = s.firstIndex(where: { $0 == "," || $0 == "." })', "P"),
    ("M9 grup denetimi yok", KOMUT, "g.dropFirst().allSatisfy({ $0.count == 3 })", "g.dropFirst().allSatisfy({ !$0.isEmpty })", "P"),
    ("M10 önü 0 binlik", KOMUT, ' && on.first != "0"', "", "P"),
    ("M11 vakum: vaka düşer", NOBET, '("15", "15.0", "15.0"), ', "", "V"),
    ("M12 vakum: yol kör", NOBET, 'KOMUT = CEKIRDEK / "SKAjanKomut.swift"', 'KOMUT = CEKIRDEK / "SKAjanKomutYok.swift"', "V"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=1200)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
                sonuc.append(False)
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            geri()
            derlenmedi = "derlenmedi" in cikti
            yakaladi = rc != 0 and f"{iz} ·" in cikti and not derlenmedi
            neden = "yakalandı" if yakaladi else ("DERLENMEDİ (mutant geçersiz)" if derlenmedi else "KAÇTI")
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {neden}")
            if not yakaladi:
                print("   " + cikti.strip().replace("\n", "\n   ")[:600])
            sonuc.append(yakaladi)
    finally:
        geri()
    rc, _ = kos()
    bayt = all(p.read_bytes() == b for p, b in yedek.items())
    tamam = all(sonuc) and rc == 0 and bayt
    print(f"{'✅' if tamam else '🔴'} X404 AJAN ONDALIK MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'} · baytlar {'aynı' if bayt else 'FARKLI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
