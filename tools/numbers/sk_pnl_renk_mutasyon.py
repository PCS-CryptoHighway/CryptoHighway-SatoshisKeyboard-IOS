#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_pnl_renk_guard.py (TF 2009 K3, 2026-10-03)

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
KART = SK / "Terminal/SKPozisyonPaneli.swift"
DOLAR = SK / "Cekirdek/SKSanalDolar.swift"
PARCALAR = SK / "Bilesen/SKPiyasaParcalari.swift"
TAHTA = SK / "Terminal/SKTahtaPaneli.swift"
GECMIS = SK / "Terminal/SKIslemGecmisi.swift"
STRIKE = SK / "Uyanis/SKUyanisStrikeSahnesi.swift"
NOBET = Path(__file__).with_name("sk_pnl_renk_guard.py")

MUTASYONLAR = [
    ("M1 kart PnL rengi ham değere döner", "R1", KART,
     "renk: m.map { skParaYonRengi($0.pnlNet) } ?? .rdlSoluk)", "renk: (m?.pnlNet ?? 0) < 0 ? .rdlZarar : .rdlVeri)"),
    ("M2 tahta yüzde rengi ham", "R1", TAHTA,
     ".foregroundStyle(skYuzdeYonRengi(ben.pnlPct))", ".foregroundStyle(ben.pnlPct >= 0 ? Color.rdlVeri : Color.rdlZarar)"),
    ("M3 yön ham değerden", "R2", DOLAR,
     "guard let sent = mutlakSent(usd), sent != 0 else { return 0 }", "guard usd.isFinite, usd != 0 else { return 0 }"),
    # K6 · I-K6-1: yüzde işareti `SKSayi.yuzde`de (dilli imza; harness onu okur).
    ("M4 yüzde sıfırda işaretli", "R2", SK / "Cekirdek/SKSayi.swift",
     'let isaret = govdeSifir(govde) ? "" : (p < 0 ? "-" : "+")', 'let isaret = p == 0 ? "" : (p < 0 ? "-" : "+")'),
    ("M5 isaretli cent sıfırında eksi basar", "R2", DOLAR,
     'return (usd < 0 && sent != 0 ? "-" : "+") + "$" + govde(sent, dil)', 'return (usd < 0 ? "-" : "+") + "$" + govde(sent, dil)'),
    # #518: 01021f730 (X364) iki geçit `switch` yerine tek kural `skYonRengi(_:)`e devreder → çapa devrin argümanı.
    ("M6 para renk geçidi ham", "R3", PARCALAR,
     "    skYonRengi(SKSanalDolar.yon(usd))", "    skYonRengi(usd < 0 ? -1 : 1)"),
    ("M7 yüzde renk geçidi ham", "R3", PARCALAR,
     "    skYonRengi(SKSanalDolar.yuzdeYonu(pct))", "    skYonRengi(pct < 0 ? -1 : (pct > 0 ? 1 : 0))"),
    # R4 · PnL çifti (dil-rol, TF 2009 K3 kalıntısı)
    ("M8 kart tutarı sıfırda + basan isaretli'ye döner", "R4a", KART,
     "m.map { SKSanalDolar.pnl($0.pnlNet, dil: AppLocale.paraDili) }",
     "m.map { SKSanalDolar.isaretli($0.pnlNet, dil: AppLocale.paraDili) }"),
    ("M9 kart yüzdesi tutardan kopar", "R4b", KART,
     # K6 · I-K6-2: terminal çağrıları dilli (`dil: AppLocale.paraDili`).
     'Text(verbatim: m.map { SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi($0.pnlPct, tutar: $0.pnlNet), dil: AppLocale.paraDili) } ?? "")',
     'Text(verbatim: m.map { SKSanalDolar.yuzde($0.pnlPct, dil: AppLocale.paraDili) } ?? "")'),
    ("M10 geçmiş satırı aynı satırda ham yüzde", "R4b", GECMIS,
     "SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd), dil: AppLocale.paraDili)",
     "SKSanalDolar.yuzde(kayit.pnlPct, dil: AppLocale.paraDili)"),
    ("M11 Strike sonucu ham yüzde", "R4b", STRIKE,
     "SKStrikeBicim.yuzde(SKSanalDolar.pnlYuzdesi(pct, tutar: net), dil: AppLocale.paraDili)",
     "SKStrikeBicim.yuzde(pct, dil: AppLocale.paraDili)"),
    ("M12 pnl sıfırda + basar", "R4c", DOLAR,
     "yon(usd) == 0 ? metin(usd, dil: dil) : isaretli(usd, dil: dil)", "isaretli(usd, dil: dil)"),
    # KARAR 160 c · X262: yön tersine — pnlYuzdesi tutar sıfırda yüzdeyi SIFIRLARSA kırmızı.
    ("M13 pnlYuzdesi tutar sıfırda yüzdeyi sıfırlar (TF 2009 K3 fazlası geri)", "R4a", DOLAR,
     "        _ = usd\n        return pct", "        return yon(usd) == 0 ? 0 : pct"),
    ("M13b pnlYuzdesi yüzdeyi yarıya indirir (davranış)", "R4c", DOLAR,
     "        _ = usd\n        return pct", "        _ = usd\n        return pct / 2"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
