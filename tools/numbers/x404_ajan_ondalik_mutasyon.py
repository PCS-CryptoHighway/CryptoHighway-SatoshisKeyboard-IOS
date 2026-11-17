#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x404_ajan_ondalik_guard.py` (X404 + 28. denetim KARAR (B) · B1 · B2 + Onay 296 Ş1 · Ş2, 2026-11-17)

  M1  · SKAjanKomut.sayi eski hâline döner (virgül silinir → «1,5» = 15)          → K1
  M2  · SKAjan.sayiOkuma silme listesine «,» geri girer                            → K1
  M3  · SKAjan.fiyatOkuma `Double(` ile doğrudan okur                              → K2
  M4  · form `SKTerminalDurumu.sayi` ikinci kurala döner (virgül → nokta)          → K2
  M5  · belirsiz girdi ondalık okunur (A kuralı: «1,500» = 1,5)                    → P
  M6  · belirsiz yalnız virgülde (B2: «1.500» = 1,5)                               → P
  M7  · belirsiz marj denetimi düşer (ön dolum çıkar)                              → K3
  M7b · okunamayan marj (`1,2,3`) sorulmaz (Onay 296 Ş1)                           → K3
  M7c · marj sözü `tetikSayiIste` değil genel menü (Onay 296 kalem 1 a)            → K3
  M8  · belirsiz koşul fiyatı denetimi düşer                                       → K3
  M9  · form açılışı okunamayan tetikle gider (tetik sessizce düşer)               → K3
  M9b · dolu ama okunamayan teminat yine «Önce teminat gir» (Ş2-2)                 → K3
  M9c · pozisyon kartı okunamayan alanı atlar, öteki gider (Ş2-3)                  → K3
  M9d · bant anahtarı `sk.terminal.hata.sayi` değil                                → K3
  M9e · TR söz Onay 296 baytından kayar                                            → K3
  M9f · `okunur` hep doğru (form bandı probe'u)                                    → P
  M10 · `girdiMetni` dolgusu düşer (`187.125` ön dolumu okunmaz)                   → K3
  M11 · belirsiz kaldıraç (`2.500x`) NaN ile kaldıraç notu basar                   → P
  M12 · gruplar üçlü denetlenmez («1,2,3» = 123)                                   → P
  M13 · iki ayraçta İLK ayraç ondalık sayılır                                      → P
  M14 · virgüllü binlik reddedilir («1,250,000» nil — prototiple adsız sapma)      → E
  M15 · VAKUM: okuma tablosundan bir satır düşer                                   → V
  M16 · VAKUM: prototip ölçeri bulunamaz                                           → V
  M17 · VAKUM: SKAjanKomut yolu bulunamaz                                          → V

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
FORM = U / "SK/Terminal/SKTerminalDurumu.swift"
EMIR = U / "SK/Terminal/SKEmirPaneli.swift"
POZ = U / "SK/Terminal/SKPozisyonPaneli.swift"
SERVIS = U / "SK/Terminal/SKTerminalServisi.swift"
AJAN_DURUM = U / "SK/Terminal/SKAjanDurumu.swift"
TR = U / "Localization/tr.lproj/Localizable.strings"
KORUNAN = [NOBET, KOMUT, AJAN, FORM, EMIR, POZ, SERVIS, AJAN_DURUM, TR]

MUT = [
    ("M1 eski sayi()", KOMUT, 'miktarOku(s.replacingOccurrences(of: "$", with: "")) ?? 0',
     'Double(s.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")) ?? 0', "K1"),
    ("M2 sayiOkuma virgül siler", AJAN, 'for c in ["$", "%", "x", "X"]', 'for c in ["$", ",", "%", "x", "X"]', "K1"),
    ("M3 fiyatOkuma Double(", AJAN, "let o = SKAjanKomut.miktarOkuma(t)",
     "let o: SKMiktarOkuma = Double(t).map { .deger($0) } ?? .gecersiz", "K2"),
    ("M4 form ikinci kural", FORM, "static func sayi(_ s: String) -> Double? { okuma(s).deger }",
     'static func sayi(_ s: String) -> Double? { Double(s.replacingOccurrences(of: ",", with: ".")) }', "K2"),
    ("M5 belirsiz = ondalık", KOMUT, "                return .belirsiz\n",
     '                return .deger(Double(on + "." + arka) ?? 0)\n', "P"),
    ("M6 belirsiz yalnız virgül", KOMUT, "if arka.count == 3 && (1...3).contains(on.count)",
     'if s[i] == "," && arka.count == 3 && (1...3).contains(on.count)', "P"),
    ("M7 marj denetimi yok", AJAN,
     "            if sayiKelimeleri.contains(where: { sayiOkuma($0).deger == nil }) { return SKAjanCevap(.marjSayiIste) }\n", "", "K3"),
    ("M7b okunamayan marj sorulmaz (Ş1)", AJAN, "if sayiKelimeleri.contains(where: { sayiOkuma($0).deger == nil })",
     "if sayiKelimeleri.contains(where: { sayiOkuma($0) == .belirsiz })", "K3"),
    ("M7c marj sözü genel menüye döner", AJAN_DURUM, 'case .marjSayiIste: return t("sk.ajan.tetikSayiIste", "long sol", "250")',
     'case .marjSayiIste: return t("sk.ajan.bos")', "K3"),
    ("M8 koşul denetimi yok", AJAN,
     "        if okumalar.contains(.belirsiz) { return SKAjanCevap(.kosulPiyasaFiyatIste) }\n", "", "K3"),
    ("M9 form tetik denetimi yok", EMIR,
     "guard SKTerminalDurumu.okunur([durum.tpMetni, durum.slMetni, durum.trailMetni]) else {",
     "guard true || SKTerminalDurumu.okunur([durum.tpMetni, durum.slMetni, durum.trailMetni]) else {", "K3"),
    ("M9b dolu teminat yine «Önce teminat gir»", EMIR,
     "        guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }\n", "", "K3"),
    ("M9c pozisyon kartı okunamayanı atlar", POZ,
     "        guard SKTerminalDurumu.okunur([tpMetni, slMetni, trailMetni]) else { satir = .sayiOkunamadi; return }\n", "", "K3"),
    ("M9d bant anahtarı kayar", SERVIS, 'case .sayiOkunamadi: return "sk.terminal.hata.sayi"',
     'case .sayiOkunamadi: return "sk.terminal.hata.tetik"', "K3"),
    ("M9e TR söz Onay 296 baytından kayar", TR,
     '"sk.terminal.hata.sayi" = "Düz bir sayı gir — binlik ayırıcı yok, sembol yok.";',
     '"sk.terminal.hata.sayi" = "Düz bir sayı gir - binlik ayırıcı yok, sembol yok.";', "K3"),
    ("M9f okunur hep doğru (form bandı)", FORM,
     "metinler.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty || sayi($0) != nil }",
     "metinler.allSatisfy { _ in true }", "P"),
    ("M10 girdiMetni dolgusu yok", FORM, 'let dolgu = SKAjanKomut.miktarOkuma(ham) == .belirsiz ? "0" : ""',
     'let dolgu = ""', "K3"),
    ("M11 kaldıraç NaN notu", AJAN, "case let istenen = sayi(kk), !istenen.isNaN, istenen != k",
     "case let istenen = sayi(kk), istenen != k", "P"),
    ("M12 grup denetimi yok", KOMUT, "g.dropFirst().allSatisfy({ $0.count == 3 })", "g.dropFirst().allSatisfy({ !$0.isEmpty })", "P"),
    ("M13 ilk ayraç ondalık", KOMUT, 'guard let son = s.lastIndex(where: { $0 == "," || $0 == "." })',
     'guard let son = s.firstIndex(where: { $0 == "," || $0 == "." })', "P"),
    ("M14 virgüllü binlik reddi", KOMUT, 'guard let t = gruplu(s, virgul > 0 ? "," : ".") else { return .gecersiz }',
     'guard virgul == 0, let t = gruplu(s, ".") else { return .gecersiz }', "E"),
    ("M15 vakum: satır düşer", NOBET, '("12,50", "12.5"), ', "", "V"),
    ("M16 vakum: prototip ölçeri yok", NOBET, 'PROTOTIP = KOK / "tools/numbers/x404_prototip_takas.mjs"',
     'PROTOTIP = KOK / "tools/numbers/x404_prototip_yok.mjs"', "V"),
    ("M17 vakum: yol kör", NOBET, 'KOMUT = CEKIRDEK / "SKAjanKomut.swift"', 'KOMUT = CEKIRDEK / "SKAjanKomutYok.swift"', "V"),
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
    print(f"{'✅' if tamam else '🔴'} X404 AJAN ONDALIK (B) MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'} · baytlar {'aynı' if bayt else 'FARKLI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
