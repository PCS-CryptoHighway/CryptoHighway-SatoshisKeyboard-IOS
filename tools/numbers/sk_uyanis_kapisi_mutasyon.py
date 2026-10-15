#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_uyanis_kapisi_guard.py (M1-C, 2026-09-24)

  M1  prefetch hesap kaydını yüklemiyor                         → U1 🔴
  M2  İkinci bir yer `SKUyanisKapisi.acik` soruyor              → U2 🔴
  M3  `"sk_uyanis"` başka bir dosyada yazıldı                    → U3 🔴
  M4  sunucu bilinmiyorken cihaz işareti yok sayılıyor           → U4 🔴
  M5  "hesap bitti" kapıyı açıyor (h.52'nin kazancı gitti)       → U4 🔴
  M6  sahne kapıyı kendi hesaplıyor (`SKUyanisKapisi.bitti`)     → U5 🔴
  M7  hesap kaydı kapı kuralını kendisi soruyor                   → U5 🔴
  M8  `startMainFlow` yeniden-giriş kilidi söküldü               → U6 🔴
  M9  `yayinda = true`, çıkış bağlı değil                         → U6 🔴
      (Blok 294: `terminaliAc()` bugün `SKTerminalTusu`ndan çağrılıyor; çapa
      iki yer birden bozar — bayrak açılır VE görünümün çağrısı sökülür.
      Yalnız bayrağı açmak bugün meşrudur: çıkış bağlı, U6 susar.)
  M10 `yayinda` hesaplanan değer oldu                             → U6 🔴
  M11 `-skBeat` okuması `#if DEBUG` dışına çıktı                 → U7 🔴
  M12 tekrar izleyen Classic oyuncusu SK'ye düşüyor (h.46a)      → U8 🔴
  M13 çıkış tablosu ters (yanıtlıya SK)                           → U4 🔴
  M14 `basla()` seçimi koşulsuz SK yazıyor                         → U8 🔴
  M15 eşiğin `-skEsik` okuması `#if DEBUG` dışına çıktı (h.53)     → U7 🔴

Dosyalar geçici bozulur, nöbet koşar, bayt bayt geri yazılır. Bir mutasyon
birden çok yeri birlikte bozabilir (her çapa tam bir kez tutmalı).
Koşum: python3 tools/numbers/sk_uyanis_kapisi_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_uyanis_kapisi_guard.py")
ROOT = KOK / "CryptoHighway/View/RootView.swift"
SAHNE = KOK / "CryptoHighway/SK/Uyanis/SKUyanisRoot.swift"
KURAL = KOK / "CryptoHighway/SK/Cekirdek/SKUyanisKapiKurali.swift"
KAPI = KOK / "CryptoHighway/SK/Uyanis/SKUyanisKapisi.swift"
KAYIT = KOK / "CryptoHighway/SK/Uyanis/SKUyanisHesapKaydi.swift"
KOORD = KOK / "CryptoHighway/Coordinators/AppCoordinator.swift"
ESIK = KOK / "CryptoHighway/SK/Esik/SKEsik.swift"
ARCADE = KOK / "CryptoHighway/SK/Uyanis/SKUyanisArcadeSahnesi.swift"

MUTASYONLAR = [
    ("M1 prefetch kaydı yüklemiyor", "U1", KOORD,
     "await SKUyanisHesapKaydi.yukle(sorguGerekli: SKUyanisKapisi.sorguGerekli)",
     "_ = SKUyanisKapisi.sorguGerekli"),
    ("M2 ikinci kapı sorusu", "U2", SAHNE,
     "struct SKUyanisRoot: View {\n",
     "struct SKUyanisRoot: View {\n    let ikinci = SKUyanisKapisi.acik\n"),
    ("M3 anahtar ikinci dosyada", "U3", SAHNE,
     "struct SKUyanisRoot: View {\n",
     "struct SKUyanisRoot: View {\n    let k = \"sk_uyanis\"\n"),
    ("M4 cihaz yedeği yok sayıldı", "U4", KURAL,
     "case .bilinmiyor: return !cihazBitti", "case .bilinmiyor: return true"),
    ("M5 hesap-bitti kapıyı açıyor", "U4", KURAL,
     "case .bitti: return false", "case .bitti: return true"),
    ("M6 sahne kapıyı kendi hesaplıyor", "U5", SAHNE,
     "struct SKUyanisRoot: View {\n",
     "struct SKUyanisRoot: View {\n    var kendiKapim: Bool { !SKUyanisKapisi.bitti }\n"),
    ("M7 kayıt kapı kuralını soruyor", "U5", KAYIT,
     "    static let tavanMs = 2_000\n",
     "    static let tavanMs = 2_000\n    static var k: Bool { SKUyanisKapiKurali.acik(probe: false, yayinda: true, "
     "hesap: .yok, cihazBitti: false) }\n"),
    ("M8 yeniden-giriş kilidi söküldü", "U6", KOORD,
     "        if let h = uyanisHost, window?.rootViewController === h || savedViewController === h {\n"
     "            return\n        }\n",
     ""),
    ("M9 çıkışsız yayın", "U6", [
        (KAPI, "    static let yayinda = false\n", "    static let yayinda = true\n"),
        (ARCADE, "            SKSesCalar.ortak.cal(.click)\n            akis.terminaliAc()\n",
         "            SKSesCalar.ortak.cal(.click)\n"),
    ]),
    ("M10 yayinda hesaplanan", "U6", KAPI,
     "    static let yayinda = false\n", "    static var yayinda: Bool { false }\n"),
    ("M11 -skBeat DEBUG dışında", "U7", KAPI,
     "        #if DEBUG\n        let a = ProcessInfo.processInfo.arguments\n        guard let ix = a.firstIndex(of: \"-skBeat\")",
     "        #if !DEBUG\n        let a = ProcessInfo.processInfo.arguments\n        guard let ix = a.firstIndex(of: \"-skBeat\")"),
    ("M12 Classic tekrar izleyen SK'ye", "U8", KAPI,
     "        SKUyanisHesapKaydi.tamamlaYaz()\n",
     "        SKUyanisHesapKaydi.tamamlaYaz()\n        SKKabukKarti.yanitla(.sk)\n"),
    ("M13 çıkış tablosu ters", "U4", KURAL,
     "basladigindaYanitliydi ? .secimiKoru : .skTerminal",
     "basladigindaYanitliydi ? .skTerminal : .secimiKoru"),
    ("M14 basla koşulsuz yazıyor", "U8", KAPI,
     "if !yanitliydi && SKUyanisProbu.baslangic == nil {",
     "if SKUyanisProbu.baslangic == nil {"),
    ("M15 -skEsik DEBUG dışında", "U7", ESIK,
     "        #if DEBUG\n        return ProcessInfo.processInfo.arguments.contains(\"-skEsik\")",
     "        #if !DEBUG\n        return ProcessInfo.processInfo.arguments.contains(\"-skEsik\")"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = {p: p.read_bytes() for p in (ROOT, SAHNE, KURAL, KAPI, KAYIT, KOORD, ESIK, ARCADE)}
    if kos()[0] != 0:
        print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE kırmızı; sınav anlamsız.")
        return 1
    gecen = 0
    try:
        for ad, yasa, *bozum in MUTASYONLAR:
            yerler = bozum[0] if len(bozum) == 1 else [tuple(bozum)]
            yeni_metin, tutmayan = {}, []
            for hedef, eski, yeni in yerler:
                metin = yeni_metin.get(hedef, asil[hedef].decode("utf-8"))
                if metin.count(eski) != 1:
                    tutmayan.append(f"{hedef.name} ({metin.count(eski)})")
                    continue
                yeni_metin[hedef] = metin.replace(eski, yeni, 1)
            if tutmayan:
                print(f"🔴 {ad:34s} → ÇAPA TUTMADI: {', '.join(tutmayan)}")
                continue
            try:
                for hedef, metin in yeni_metin.items():
                    hedef.write_text(metin, encoding="utf-8")
                kod, cikti = kos()
            finally:
                for hedef in yeni_metin:
                    hedef.write_bytes(asil[hedef])
            if kod == 1 and f"✕ {yasa} " in cikti:
                gecen += 1
                print(f"🟢 {ad:34s} → {yasa} kırıldı")
            else:
                print(f"🔴 {ad:34s} → {yasa} KIRILMADI (çıkış {kod})")
    finally:
        for p, b in asil.items():
            p.write_bytes(b)
    geri = all(p.read_bytes() == b for p, b in asil.items())
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · geri yazım "
          f"{'✅' if geri else '🔴'}")
    return 0 if gecen == len(MUTASYONLAR) and geri else 1


# Keşif deseni tek parça YAZILMAZ (nobetler.sh onu nöbet sayar).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
