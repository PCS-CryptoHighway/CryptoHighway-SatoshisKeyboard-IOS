#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — x262_terminal_akis_guard.py (X262, 2026-11-15)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway/SK"
EMIR = SK / "Terminal/SKEmirPaneli.swift"
DURUM = SK / "Terminal/SKTerminalDurumu.swift"
SERVIS = SK / "Terminal/SKTerminalServisi.swift"
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
TAHTA = SK / "Terminal/SKTahtaPaneli.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("x262_terminal_akis_guard.py")

MUTASYONLAR = [
    ("M1 kotasyon yine hep LONG", "Q KOTASYON", EMIR,
     "side: durum.secilenYon.rawValue,", "side: SKYon.long.rawValue,"),
    ("M2 kotasyon anahtarı tarafsız", "Q ANAHTAR", DURUM,
     '"\\(sembol)|\\(marjMetni)|\\(secilenYon.rawValue)"', '"\\(sembol)|\\(marjMetni)"'),
    ("M3 taraf guard'dan sonra yazılır", "Q BASIŞ", EMIR,
     "        durum.secilenYon = yon\n        guard !durum.mesgul else { return }",
     "        guard !durum.mesgul else { return }\n        durum.secilenYon = yon"),
    ("M4 SHORT vurgusu yine önerilen yönden", "Q VURGU", EMIR,
     "secili: acik && durum.secilenYon == .short)", "secili: acik && durum.onerilenYon == .short)"),
    ("M5 SK·AI önerisi tarafı seçmez", "Q AJAN", DURUM,
     "var onerilenYon: SKYon? { didSet { if let y = onerilenYon { secilenYon = y } } }", "var onerilenYon: SKYon?"),
    ("M6 boş teminat yine sessiz", "M SESSİZ", EMIR,
     "else { durum.durum(.teminatYok, kaynak: .acilis); return }", "else { return }"),
    ("M6b dolu teminat yine «Önce teminat gir» (Onay 296 Ş2)", "M OKUNAMAZ", EMIR,
     "        guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }\n", ""),
    ("M7 EN söz Onay 284 baytından kayar", "M SÖZ EN", EN,
     '"sk.terminal.hata.teminat" = "Enter a margin first";', '"sk.terminal.hata.teminat" = "Enter margin first";'),
    ("M8 başa baş ham değer", "B KARNE", POZ,
     "SKKarneEkseni.basaBas(kayit.breakEvenMovePct, long: long)", "kayit.breakEvenMovePct"),
    ("M9 başa baş SHORT'ta da artı (davranış)", "B short 0.22", POZ,
     "return long ? abs(pct) : -abs(pct)", "return abs(pct)"),
    ("M10 Ücretler yine elle eksi", "Z ELLE İŞARET", POZ,
     "SKSanalDolar.pnl(-abs(kayit.costs.total), dil: AppLocale.paraDili)",
     '"-" + SKSanalDolar.metin(kayit.costs.total, dil: AppLocale.paraDili)'),
    ("M11 tahta DTO pozisyonu çözmez", "T DTO", SERVIS,
     "    var position: SKTahtaPozisyonuDTO? = nil\n", "    var pozisyonYok: SKTahtaPozisyonuDTO? = nil\n"),
    ("M12 tahta tarafı JSON'dan okunmaz (davranış)", "T yeni gövde", SERVIS,
     "case id, handle, pnlPct, marketId, rank, side, position", "case id, handle, pnlPct, marketId, rank, position"),
    ("M13 ana satır yine hep «↑»", "T OK", TAHTA,
     '(SKTahtaSatiriBicim.short(satir) ? "↓ " : "↑ ") + $0', '"↑ " + $0'),
    ("M14 ana satır rengi hep veri", "T RENK", TAHTA,
     "(SKTahtaSatiriBicim.short(satir) ? Color.rdlZarar : Color.rdlVeri))", "Color.rdlVeri)"),
    ("M15 kopya tarafı forma yazmaz", "T KOPYA", TAHTA,
     "        if let y = satir.side.flatMap(SKYon.init(rawValue:)) { durum.secilenYon = y }\n", ""),
    ("M16 ayrıntıda yaş ham milisaniye", "T AYRINTI", TAHTA,
     "SKGecenSure.kisa(p.ageMs / 1000, dil: dil)", "String(p.ageMs)"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=600)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    tutulan = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = dosya.read_bytes()
        ozet = sha(dosya)
        metin = once.decode("utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s → çapa %d kez (tek olmalı)" % (ad, metin.count(eski)))
            continue
        dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
        try:
            rc, cikti = kos()
        finally:
            dosya.write_bytes(once)
        if sha(dosya) != ozet:
            print("🔴 %s → geri yükleme baytı tutmadı" % ad)
            return 1
        if rc == 1 and yasa in cikti:
            tutulan += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet «%s»i YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s" % (tutulan, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if tutulan == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/odul_seridi_mutasyon.py`). Elle koşum: python3 tools/numbers/x262_terminal_akis_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
