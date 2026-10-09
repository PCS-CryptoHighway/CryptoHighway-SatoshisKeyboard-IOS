#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_sayi_eki_guard.py (iOS Blok 106, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). S1 mutasyonları yardımcının KURALINI bozar ve
tablonun (swiftc) onu yakaladığını ölçer.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations
import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EK = UYG / "Utils" / "TurkceSayiEki.swift"
LOCALE = UYG / "Utils" / "AppLocale.swift"
FOOTING = UYG / "Components" / "Footing" / "FootingMetin.swift"
RIFT = UYG / "View" / "Main" / "Rift" / "RiftView.swift"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
NOBET = Path(__file__).with_name("tr_sayi_eki_guard.py")
PROBE = Path(__file__).with_name("tr_sayi_eki_probe.swift")
AV = UYG / "Components" / "LFAGame" / "AvDefteri" / "AvDefteriCekirdegi.swift"

MUTASYONLAR = [
    ("M1 sertleşme: ç sert sayılmaz (3'DE)", "S1", EK,
     '["ç", "f", "h", "k", "p", "s", "ş", "t"]', '["f", "h", "k", "p", "s", "ş", "t"]'),
    ("M2 kaynaştırma y düşer (2'İ)", "S1", EK,
     'case .belirtme: cikti = (o.unluyleBiter ? ["y"] : []) + [dar(v)]',
     'case .belirtme: cikti = [dar(v)]'),
    ("M3 kesir yapısı kapanır (parçanın 2'yi)", "S1", EK,
     "return (kesir ? .iyelik : .belirtme, kalan)", "return (.belirtme, kalan)"),
    ("M4 onlar tablosu kayar (kirk → 40'İ)", "S1", EK, '"otuz", "kırk"', '"otuz", "kirk"'),
    ("M5 saat kuralı kapanır (21:00'da)", "S1", EK,
     'if basamak.allSatisfy({ $0 == "0" }) {', "if false {"),
    ("M6 dil kapısı düşer (EN'e de ek yazılır)", "S1", EK,
     'guard turkce(dil), sablon.contains("\'")', 'guard sablon.contains("\'")'),
    ("M7 AppLocale.t yardımcıyı atlar", "S2", LOCALE,
     "TurkceSayiEki.bicimle(bundle(for: code).localizedString(forKey: key, value: nil, table: nil),\n"
     "                              args, dil: code)",
     "String(format: bundle(for: code).localizedString(forKey: key, value: nil, table: nil),\n"
     "                              arguments: args)"),
    ("M8 çoğul yolu düzeltmez", "S2", LOCALE,
     "return TurkceSayiEki.ciktiyiDuzelt(metin, sablon: duzSablon(sablon, key: key, tablo: nil), args, dil: code)", "return metin"),
    ("M9 FootingMetin.tf atlar", "S2", FOOTING,
     "TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)", "String(format: t(key), arguments: args)"),
    ("M10 çağrı yeri String(format:) ile atlar", "S2", RIFT,
     'Text(AppLocale.t("rift.nextKey", k))', 'Text(String(format: AppLocale.t("rift.nextKey"), k))'),
    ("M11 TR'de tanınmayan ek", "S3", TR,
     '"rift.nextKey" = "SONRAKİ ANAHTAR %d\'DE";', '"rift.nextKey" = "SONRAKİ ANAHTAR %d\'NCİ";'),
    ("M12 yardımcı arayüz içe aktarır", "S4", EK, "import Foundation\n", "import Foundation\nimport SwiftUI\n"),
    # Blok 117 — ondalık ve -ki
    ("M14 ondalık virgülü yine atılır (1,00 → yüz)", "S1", EK,
     'if let v = govde.lastIndex(of: ","), v + 1 < govde.count {', "if false, let v = govde.lastIndex(of: \",\") {"),
    ("M15 virgül binlik sayılır (1.000,40 → kırk değil)", "S1", EK,
     'basamak = Array(govde[(v + 1)...]).filter { $0 != "." }', 'basamak = govde.filter { $0 != "." && $0 != "," }'),
    ("M16 -ki uyuma girer (6'dakı)", "S1", EK,
     'if kiYeri, c == "i" || c == "ı" { cikti.append("i"); kiYeri = false; continue }', ""),
    ("M17 ilgi + ki iyelik sanılır (2'sinki)", "S1", EK,
     'if Array(kalan) == ["n"] || Array(kalan.prefix(2)) == ["n", "k"] { return (.ilgi, kalan) }',
     'if Array(kalan) == ["n"] { return (.ilgi, kalan) }'),
    ("M18 Blok 117 iddiaları sessizce silinir (166 → 144 < 160)", "S1", PROBE, "BLOK117", ""),
    # Blok 122 — canlı şablon birebir (S6) + çağrı kapıda (S7)
    ("M19 canlı TR şablonu değişir, probe eskisini sınar", "S6", TR,
     '"equip.toSlot" = "Yuva %d\'e Kuşan";', '"equip.toSlot" = "Yuva %d\'e kuşan";'),
    ("M20 claimDay döngüsünün 28. günü probe'dan düşer", "S6", PROBE,
     '        bak("GÜN %d\'İ AL", [28], "GÜN 28\'İ AL")\n', ""),
    ("M21 çağrı argümansız (ek sabit kalır)", "S7", RIFT,
     'Text(AppLocale.t("rift.nextKey", k))', 'Text(AppLocale.t("rift.nextKey"))'),
    ("M22 istisnanın kapısız geçişi kalkar (bayat istisna)", "S7", AV,
     '"hunt.compass.unranked" : "hunt.compass.board")', '"hunt.compass.unranked" : "hunt.compass.drop")'),
    ("M23 istisna listesi boşaltılır", "S7", NOBET,
     '    "hunt.compass.board": "AvDefteriCekirdegi', '    "hunt.compass.boardX": "AvDefteriCekirdegi'),
    ("M13 yorumdaki atlama sayılmaz (yeşil kalmalı)", None, RIFT,
     'Text(AppLocale.t("rift.nextKey", k))',
     'Text(AppLocale.t("rift.nextKey", k)) // eski: String(format: AppLocale.t("rift.nextKey"), k)'),
]


def _blok117() -> str:
    t = PROBE.read_text(encoding="utf-8")
    i = t.index("        // Ondalık (Blok 117")
    return t[i:t.index("        // İşaret ve sözcük", i)]


MUTASYONLAR = [(ad, y, yol, _blok117() if eski == "BLOK117" else eski, yeni)
               for ad, y, yol, eski, yeni in MUTASYONLAR]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc != 0 and f"✕ {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
            if not tamam:
                print("   " + cikti.strip().replace("\n", "\n   ")[:600])
        kotu += 0 if tamam else 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
