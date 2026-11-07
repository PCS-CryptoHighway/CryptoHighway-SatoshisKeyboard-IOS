#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — `sk_p12_elle_guard` (I-P12a). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile
koşar; depoya yazılmaz. Her mutant nöbeti kırmızıya (1) düşürmeli. (Nöbet değildir: kuyruğu `raise SystemExit`.)"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

NOBET = Path(__file__).with_name("sk_p12_elle_guard.py")
T = "CryptoHighway/SK/Train/"
KAL, PAR, MOD, OLC, FIK = (T + "Kalip/SKKalipTpSlTur.swift", T + "SKP12Parcalari.swift", T + "SKTrainModelleri.swift",
                           T + "SKP12GenislikOlcumu.swift", T + "SKP12aGenislikFiksturu.swift")

MUTANTLAR = [
    # K · kip
    ("K1 p12 kipi P05'ten sonra", KAL, "        if Self.p12Kipi(s) { return .p12 }\n        if s[\"FLAG_MS\"]?.deger.sayi != nil { return .p05 }\n",
     "        if s[\"FLAG_MS\"]?.deger.sayi != nil { return .p05 }\n        if Self.p12Kipi(s) { return .p12 }\n"),
    ("K2 FLAG_MS yasak listeden düşer", KAL, '"TP_SL_VARSAYILAN", "FLAG_MS",', '"TP_SL_VARSAYILAN",'),
    ("K3 TP_KAT yasak listeye girer", KAL, '"STOP_VARSAYILAN", "IVLER"]', '"STOP_VARSAYILAN", "IVLER", "TP_KAT"]'),
    ("K4 ELLE_KAPANIS 0 da P12", KAL, 's["ELLE_KAPANIS"]?.deger.sayi == 1 else', 's["ELLE_KAPANIS"]?.deger.sayi != nil else'),
    ("K5 yasak adlar sınanmaz", KAL, "return !p12YasakAdlar.contains { s[$0] != nil }", "return true"),
    ("K6 P01 dalı değişir", KAL, 'let adim = s["TP_SL_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz {',
     'let adim = s["TP_SL_ADIM"]?.deger.sayi, adim >= 0, enCok >= enAz {'),
    ("K7 SL_ATR 0 da P12", KAL, 'guard let sl = s["SL_ATR"]?.deger.sayi, sl > 0,', 'guard let sl = s["SL_ATR"]?.deger.sayi, sl >= 0,'),
    # H · saf hâl tablosu
    ("H1 409 OFFLINE sonra sınanır", PAR, "        if offlineCevap { return .cevrimdisi }\n        if !canliVar {",
     "        if !canliVar {"),
    ("H2 çift kapanıyor/kayıtta açık", PAR, "acikTur && hal == .acik && !mesgul", "acikTur && hal != .cevrimdisi && !mesgul"),
    ("H3 ROUND_CLOSED hata satırı", PAR, "if turKapali { return .yenile }", "if turKapali { return .hata }"),
    ("H4 sonra süresi yukarı", PAR, "return Int(((a - b) / 1000).rounded(.down))", "return Int(((a - b) / 1000).rounded(.up))"),
    ("H5 tanınmayan sonra okunamadı", PAR, "            // Tanınmayan değer (KARAR 149): uydurma söz yok.\n            return .yok",
     "            return .okunamadi(i: n)"),
    ("H6 HAND dışı tur son tur", PAR, 'guard res == "HAND", let i,', "guard let i,"),
    ("H7 besleme canlıyken OFFLINE", PAR, "return beslemeCanli ? .kayitOkunuyor : .cevrimdisi", "return .cevrimdisi"),
    # C · çift
    ("C1 TUT kapatır", KAL, "tut: { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) })", "tut: { Task { await p12Kapat(t) } })"),
    ("C2 TUT ayrı görünüm", PAR, '            ortak(etiket: AppLocale.t("sk.train.p12.tut", value: "HOLD"),',
     '            ortakTut(etiket: AppLocale.t("sk.train.p12.tut", value: "HOLD"),'),
    ("C3 TUT VoiceOver terminal sözü", PAR, 'vo: AppLocale.t("sk.train.p12.tut.a11y"', 'vo: AppLocale.t("sk.terminal.poz.kapat"'),
    ("C4 kapat kararı yanlış", MOD, '["islem": .metin("kapat")]', '["islem": .metin("close")]'),
    ("C5 çift kilidi yalnız meşgul", KAL, "acik: SKP12Sunum.ciftAcik(acikTur: true, hal: hal, mesgul: mesgul),", "acik: !mesgul,"),
    ("C6 ortak tuşun kilidi sabit", PAR, "boy: .esnek(asgariYukseklik: 44), acik: acik,\n                      basisHaptigi: false, basildi: eylem)",
     "boy: .esnek(asgariYukseklik: 44), acik: true,\n                      basisHaptigi: false, basildi: eylem)"),
    ("C7 tur kararı dolu", MOD, "static let turKarari: [String: SKHamJSON] = [:]", 'static let turKarari: [String: SKHamJSON] = ["slAtr": .sayi(1)]'),
    # R · cevap
    ("R1 ROUND_CLOSED satır yazar", KAL, "case .kabul, .yenile: kararHatasi = nil", "case .kabul: kararHatasi = nil\n        case .yenile: kararHatasi = h"),
    ("R2 OFFLINE ara hâli kalkmaz", KAL, "        .onChange(of: p12CanliAni) { _, _ in p12OfflineCevap = false }\n", ""),
    ("R3 OFFLINE hata satırı", KAL, "            kararHatasi = nil\n            p12OfflineCevap = true", "            kararHatasi = h"),
    ("R4 meşgulken ikinci istek", KAL, "    private func p12Kapat(_ t: SKTrainTurDTO) async {\n        guard !mesgul else { return }\n",
     "    private func p12Kapat(_ t: SKTrainTurDTO) async {\n"),
    # A · ara hâller
    ("A1 açık turda önizleme sorar", KAL, "guard case .p12? = kip, surenTur == nil, baglam.sefer.durum == .acik else { return false }",
     "guard case .p12? = kip, baglam.sefer.durum == .acik else { return false }"),
    ("A2 LOADING P11 sözü", KAL, 'bekleniyorMetni: AppLocale.t("sk.train.p12.yukleniyor", value: "LOADING")',
     'bekleniyorMetni: AppLocale.t("sk.train.p11.yukleniyor", value: "LOADING")'),
    ("A3 kapanıyor notu yok", PAR, 'case .kapaniyor: return AppLocale.t("sk.train.p12.kapaniyor", value: "Closing at the next live trade…")',
     'case .kapaniyor: return AppLocale.t("sk.train.p12.kararNotu", value: "Close now or hold.")'),
    ("A4 besleme ayrımı yok", KAL, "SKTerminalBeslemeOkuyucu(sembol: SKTerminalBeslemeSaati.temizle(t.sembol)) { d, _, _ in",
     "SKTerminalBeslemeOkuyucu(sembol: t.sembol) { d, _, _ in"),
    ("A7 ATR yokken START açık", KAL, "if let o = p12Onizleme { return o.canli == nil ? .fiyatYok : (o.atr == nil || o.plan == nil ? .bekleniyor : .canli) }",
     "if let o = p12Onizleme { return o.canli == nil ? .fiyatYok : .canli }"),
    ("A8 OFFLINE'da START açık", KAL, "if let o = p12Onizleme { return o.canli == nil ? .fiyatYok : (",
     "if let o = p12Onizleme { return o.canli == nil ? .canli : ("),
    ("A5 kapanan bilet çizilmez", KAL, "            SKP12KapananBilet(sonuc: s, netP1x: net, dolum: son.dolumlar.first)\n", "            EmptyView()\n"),
    ("A6 kapanan rozet HAND sözü yok", PAR, 'res == "HAND" ? AppLocale.t("sk.train.p12.elleKapandi", value: "HAND CLOSE") : SKP12Bicim.yol(res)',
     "SKP12Bicim.yol(res)"),
    # D · defter
    ("D1 blok defteri çizer", KAL, "        SKYuzeyKarti {\n            SKP12SonTurKarti(son: p12SonTur)\n        }\n",
     "        SKYuzeyKarti {\n            SKP12SonTurKarti(son: p12SonTur)\n        }\n        // SKP12Karnesi(karne: [:])\n"),
    # S · sözlük
    ("S1 iOS'ta doğan söz", PAR, 'vo: AppLocale.t("sk.train.p12.kapat.a11y"', 'vo: AppLocale.t("sk.train.p12.kapatUydurma.a11y"'),
    # F · fikstür
    ("F1 fikstür elle düzenlendi", FIK, '"giris":86230.01,"hedefNetP1x":7342', '"giris":86230.01,"hedefNetP1x":7343'),
    ("F2 375 ölçümü parçasız", OLC, "        p += SKP12aGenislikParcalari.parcalar()\n", ""),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
