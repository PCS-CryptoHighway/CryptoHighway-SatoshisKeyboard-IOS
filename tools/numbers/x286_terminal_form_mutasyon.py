#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — x286_terminal_form_guard.py (X286, 2026-11-15)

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
YUVA = SK / "Terminal/SKKlavyeYuvasi.swift"
SERVIS = SK / "Terminal/SKTerminalServisi.swift"
TAHTA = SK / "Terminal/SKTahtaPaneli.swift"
AJAN = SK / "Terminal/SKAjanPaneli.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("x286_terminal_form_guard.py")

MUTASYONLAR = [
    ("R0 sayı bandı kotasyon kaynaklı (Onay 296 Ş2)", "R KAYNAK", EMIR,
     "guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }",
     "guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .kotasyon); return }"),
    ("R1 tazeleme yine bandı koşulsuz siler", "R TAZELEME", EMIR,
     "                durum.kotasyonBandiniSil()\n", "                durum.durum(nil, kaynak: .kotasyon)\n"),
    ("R2 açılış reddi kotasyon kaynaklı", "R KAYNAK", EMIR,
     "durum.hataGoster(error, kaynak: .acilis)", "durum.hataGoster(error, kaynak: .kotasyon)"),
    ("R3 tazeleme açılış reddini de siler (davranış)", "R açılış reddi kotasyon tazelemesinde silindi", DURUM,
     "        if kaynak == .kotasyon { yaz(nil, kaynak: .kotasyon) }", "        yaz(nil, kaynak: .kotasyon)"),
    ("R4 TP değişince ret kalır", "R GİRDİ", DURUM,
     "formSembolu = sembol; if tpMetni != oldValue { bant.girdiDegisti() }", "formSembolu = sembol"),
    ("R5 girdi kotasyon bandını da siler (davranış)", "R kotasyon bandı girdiyle silindi", DURUM,
     "        if kaynak == .acilis { yaz(nil, kaynak: .acilis) }", "        yaz(nil, kaynak: .acilis)"),
    ("R6 pazar değişince ret kalır", "R GİRDİ", DURUM,
     "        sonKotasyon = nil\n        bant.girdiDegisti()\n", "        sonKotasyon = nil\n"),
    ("K1 başlık yine yalnız kotasyondan", "K BAŞLIK", EMIR,
     "RDLCarpanliMetin(durum.kusanilanKaldirac(servis.acikPozisyonlar).map", "RDLCarpanliMetin(durum.kaldirac.map"),
    ("K2 kaynak pozisyona düşmez", "K SIRA", DURUM,
     "        kaldirac ?? Self.sk1Pozisyonu(acikPozisyonlar)?.leverage\n", "        kaldirac\n"),
    ("K3 yuvanın kademesi ayrı kaynaktan", "K KADEME", YUVA,
     "SKAjan.kademe(kaldirac: kaldirac)", "SKAjan.kademe(kaldirac: durum.kaldirac)"),
    ("T1 DTO kaldıracı çözmez (davranış)", "T yeni gövdede klavye çözülmedi", SERVIS,
     "    var leverage: Double? = nil\n    var keyboard: Klavye? = nil\n", "    var leverage: Double? { nil }\n    var keyboard: Klavye? = nil\n"),
    ("T2 ayrıntı klavye satırını basmaz", "T AYRINTI", TAHTA,
     "            if let klavye = SKTahtaSatiriBicim.klavye(satir, dil: AppLocale.paraDili) {",
     "            if let klavye = Optional<String>.none {"),
    ("T3 ad istemcide uydurulur", "T BİÇİM", TAHTA,
     "        let parca = [p.keyboard?.name,", "        let parca = [Optional(\"Standard\"),"),
    ("I1 ⓘ yine satırın tepesinde", "I ORTA", AJAN,
     "                .frame(minHeight: RDLOlcu.dokunmaTabani)\n        }\n    }", "        }\n    }"),
    ("D1 dipnot yine yok", "D EKSİLTME", EMIR,
     'SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.k.toplamDipnot", d(SKKotasyonToplami.acipKapama(k))), sarar: true)',
     'SKYuzeyDurumu(metin: d(SKKotasyonToplami.acipKapama(k)), sarar: true)'),
    ("D2 dipnot kapanış ücretini unutur (davranış)", "D dipnot açılış maliyetleri + kapanış ücreti", SERVIS,
     "        k.openCosts + k.closeFee + (k.exitSlippageUsd ?? 0)\n", "        k.openCosts + (k.exitSlippageUsd ?? 0)\n"),
    ("D3 TR söz web baytından kayar", "D SÖZ TR", TR,
     "yaklaşık %@ tutardı, artı borçlanma.", "yaklaşık %@ tutar, artı borçlanma."),  # Onay 287 (2c)
    ("D4 EN söz web baytından kayar", "D SÖZ EN", EN,
     "would cost about %@ to open and close", "would cost %@ to open and close"),
    ("S1 satır yine yalnız giriş", "S SATIR", EMIR,
     "deger: d(k.map(SKKotasyonToplami.kayma)))", "deger: d(k?.slippageUsd))"),
    ("S2 kayma çıkışı eklemez (davranış)", "S kayma giriş + çıkış", SERVIS,
     "        k.slippageUsd + (k.exitSlippageUsd ?? 0)\n", "        k.slippageUsd\n"),
    ("S3 dipnot çıkışı eklemez (davranış)", "S dipnot çıkış kaymasını içerir", SERVIS,
     "        k.openCosts + k.closeFee + (k.exitSlippageUsd ?? 0)\n", "        k.openCosts + k.closeFee\n"),
    ("S4 alan zorunlu (eski gövde kırılır)", "S DTO", SERVIS,
     "    var exitSlippageUsd: Double? = nil\n", "    var exitSlippageUsd: Double = 0\n"),
    ("H1 WS kapanışı yine sessiz", "H WS", SERVIS,
     "        karneGoster(k)\n        tetikKapanisiniDuyur(k)\n    }", "        karneGoster(k)\n    }"),
    ("H2 tasfiye hafif sesle (davranış)", "H tasfiye clang", POZ,
     "return (.clang, 0.5, 0.8)", "return (.hiss, 0.45, nil)"),
    ("H3 zararda da chime (davranış)", "H zarar durdur zararda hiss", POZ,
     "return (net >= 0 ? .chime : .hiss, 0.45, nil)", "return (.chime, 0.45, nil)"),
    ("H4 manuel kapanış da duyurulur (davranış)", "H manuel kapanış sessiz", POZ,
     "        guard tetikMi(sebep) else { return nil }\n", ""),
    ("H5 iki yoldan iki ses", "H BİR KEZ", SERVIS,
     ", tetikHaberiId != k.id else { return }", " else { return }"),
    ("H6 haber yeni söz uydurur", "H SÖZ", POZ,
     "        return [SKIslemSebebi.metin(kayit.reason),", '        return [AppLocale.t("sk.terminal.tetik.haber"), SKIslemSebebi.metin(kayit.reason),'),
    ("H7 karne haberi her kapanışta", "H SATIR", POZ,
     "        guard servis.tetikHaberiId == kayit.id, SKTetikKapanisi.tetikMi(kayit.reason) else { return nil }",
     "        guard SKTetikKapanisi.tetikMi(kayit.reason) else { return nil }"),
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
# emsal `tools/numbers/x262_terminal_akis_mutasyon.py`). Elle koşum: python3 tools/numbers/x286_terminal_form_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
