#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — dil_rol_guard.py (dil-rol dilimi, 2026-10-06)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). ⚠ Nöbet DEĞİLDİR (kaynağı yazar).
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("dil_rol_guard.py")

MUTASYONLAR = [
    ("D1 başarım başlığı yine sabit EN", "L1", UYG / "Components/Animations/AchievementCelebrationOverlay.swift",
     'headerLabel: String = AppLocale.t("ach.cer.header"),', 'headerLabel: String = "◇  ACHIEVEMENT UNLOCKED  ◇",'),
    ("D2 profil satırı yine Showcase", "L1", UYG / "View/Main/Profile/Profile.swift",
     'itemTitle: AppLocale.t("profile.item.showcase"),', 'itemTitle: "Showcase",'),
    ("D3 oran satırına · sim geri", "L1", UYG / "NewComponents/Terminal/TerminalCashCardInfo.swift",
     'return "1 \\(baseName) = \\(kotaTutari(lastPriceText))"',
     'return "1 \\(baseName) = \\(kotaTutari(lastPriceText)) · sim"'),
    ("D4 TR başarım başlığı EN kopyası", "L2", TR,
     '"ach.cer.header" = "◇  BAŞARIM AÇILDI  ◇";', '"ach.cer.header" = "◇  ACHIEVEMENT UNLOCKED  ◇";'),
    ("D5 TR konu yine MarketPlace", "L2", TR,
     '"settings.notif.topic.marketplace" = "Pazar";', '"settings.notif.topic.marketplace" = "MarketPlace";'),
    ("D6 % çipi yine sabit nokta", "G1", UYG / "SK/Terminal/SKEmirPaneli.swift",
     "durum.marjMetni = SKTerminalDurumu.girdiMetni((b * oran * 100).rounded(.down) / 100, hane: 2, dil: AppLocale.paraDili)",
     'durum.marjMetni = String(format: "%.2f", (b * oran * 100).rounded(.down) / 100)'),
    ("D7 girdi kapısı ayracı dilden almaz", "G1", UYG / "SK/Terminal/SKTerminalDurumu.swift",
     'return ham.replacingOccurrences(of: ".", with: dil.ondalik)', "return ham"),
    ("D8 ajan ön dolumu kapıyı atlar", "G1", UYG / "SK/Terminal/SKAjanDurumu.swift",
     "d.tpMetni = SKTerminalDurumu.girdiMetni(tp, dil: AppLocale.paraDili)", "d.tpMetni = Self.sayiMetni(tp)"),
    # Çapa bugünkü koda taşındı (iOS Blok 347): `fetchSignalProgress()` artık iki yerde (açılış + `tekrarBasis`
    # tazelemesi); bozulan yalnız AÇILIŞ bloğundaki çağrı — kendi K10 yorum satırıyla tek.
    ("D9 seri açılışta okunmaz", "S1", UYG / "SK/Kabuk/SKUstBar.swift",
     "// dil-rol K10: seri de açılışta okunur — tek biçim baştan.\n                    signalVM.fetchSignalProgress()\n",
     "// dil-rol K10: seri de açılışta okunur — tek biçim baştan.\n"),
    ("D10 okunmamış seri DAY ONE der", "S1", UYG / "SK/Kabuk/SKUstBar.swift",
     "} else if depo.ozet.seri == 0 {", "} else {"),
    ("D11 Ayarlar başlığı yine ad ya da —", "P1", UYG / "View/Main/Settings/Settings.swift",
     'name: authVM.user?.gorunenAd ?? "—"', 'name: authVM.user?.name ?? "—"'),
    ("D12 sıfır oran yine basılır", "O1", UYG / "NewComponents/Terminal/TerminalCashCardInfo.swift",
     "guard let v = Double(lastPriceText), v.isFinite, v > 0 else {",
     "guard let v = Double(lastPriceText), v.isFinite else {"),
    ("D13 Gold ödemesinde künye SANAL $", "O1", UYG / "NewComponents/Terminal/TerminalValueCard.swift",
     "                        Text(quoteUnit.buyukHarf(.kod))", '                        Text(AppLocale.t("sim.badge"))'),
    ("D14 şerit yine just now", "Z1", UYG / "NewComponents/Common/TopNavigatorBar.swift",
     'if secs < 60 { return AppLocale.t("nav.sync.now") }', 'if secs < 60 { return "just now" }'),
    ("D15 Merge Fall süresi kapıyı atlar", "Z1", UYG / "SK/MergeFall/SKMergeFallOyunu.swift",
     "return SKGecenSure.kisa(simdi.timeIntervalSince(an), dil: AppLocale.paraDili)",
     'return "\\(Int(simdi.timeIntervalSince(an)) / 60)m"'),
    ("D16 TR birim yine tek harf", "Z1", UYG / "SK/Cekirdek/SKGecenSure.swift",
     'if s < 60 { return tr ? "\\(s) sn" : "\\(s)s" }', 'if s < 60 { return "\\(s)s" }'),
    ("D16b gün kademesi geri gelir (Blok 383)", "Z1", UYG / "SK/Cekirdek/SKGecenSure.swift",
     '        let kalan = String(format: "%02d", dk % 60)\n',
     '        if dk / 60 >= 24 { return tr ? "\\(dk / 1440) gün" : "\\(dk / 1440)d" }\n        let kalan = String(format: "%02d", dk % 60)\n'),
    ("D17 DAY ONE yine sabit", "Z2", UYG / "Extensions&Enums/ZeroLaw.swift",
     'static var dayOne: String { dil("DAY ONE", "İLK GÜN") }', 'static var dayOne: String { "DAY ONE" }'),
    ("D18 Omegatsu kartı DAY ONE literali", "Z2", UYG / "Components/LFAGame/LFAOmegatsuResultHost.swift",
     "Text(verbatim: ZeroLaw.dayOne)", 'Text(verbatim: "DAY ONE")'),
    # KARAR 64 / 65
    ("D19 gün defteri yine En uzun seri", "K64", UYG / "Localization/tr.lproj/DayLedger.strings",
     '"dayLedger.row.kalici.enUzunSeri" = "En uzun Streak";', '"dayLedger.row.kalici.enUzunSeri" = "En uzun seri";'),
    ("D20 tören yine Seri kırılsa", "K64", TR,
     "Mühürlendi. Streak kırılsa bile senin kalır.", "Mühürlendi. Seri kırılsa bile senin kalır."),
    ("D21 Sefer yine Serinin", "K64", UYG / "Localization/tr.lproj/Sefer.strings",
     '"sefer.slot.1.opens" = "Streak\'in ilk gününde açılır.";', '"sefer.slot.1.opens" = "Serinin ilk gününde açılır.";'),
    ("D22 sayfa yine Günlük Görev", "K65", TR,
     '"page.dailyChallenge" = "Günlük Operasyon";', '"page.dailyChallenge" = "Günlük Görev";'),
    ("D23 EN şerit yine DAILY OPS", "K65", UYG / "Localization/en.lproj/Localizable.strings",
     '"activity.quest.dailyOps" = "DAILY QUESTS";', '"activity.quest.dailyOps" = "DAILY OPS";'),
    ("D24 set köprüsü yine sabit EN", "L1", UYG / "View/Main/Profile/ProfileSubViews/Inventory.swift",
     '? AppLocale.plural("relic.bridge", remaining, set.title)',
     '? "◇  \\(remaining) RELIC\\(remaining == 1 ? \"\" : \"S\") FROM \\(set.title)  ◇"'),
    ("D25 Signal seri kapsülü yine DAY", "L1", UYG / "Components/Signal/SignalStreakBar.swift",
     'Text(s > 0 ? SKSayi.sayi(Double(s), hane: 0, dil: AppLocale.paraDili) : ZeroLaw.dayOneParcalari.ust)', 'Text(s > 0 ? SKSayi.sayi(Double(s), hane: 0, dil: AppLocale.paraDili) : "DAY")'),
    ("D26 marj eki yine USD", "U1", UYG / "SK/Terminal/SKEmirPaneli.swift",
     # #516: 089868dba (X261) alana `acik: !formKapali` ekledi — çapa aynı marj alanının bugünkü satırı.
     'yerTutucu: "0", ek: AppLocale.t("sim.badge"), acik: !formKapali)', 'yerTutucu: "0", ek: "USD", acik: !formKapali)'),
    ("D27 profil ilanı yine 5000 USD", "U1", UYG / "Components/Trade/TradeItem.swift",
     'var requestPrice: String = "—"', 'var requestPrice: String = "5200 USD"'),
    ("D28 eşya pazarı başlığı ham kod", "U1", UYG / "NewComponents/Sheets/SelectPairSheet.swift",
     'Text("\\(pair.baseItemName)/\\(P1XSymbol.birimAdi(pair.quoteAsset, itemAdi: pair.quoteItemName, dil: AppLocale.paraDili))")',
     'Text("\\(pair.baseItemName)/\\(pair.quoteItemName ?? pair.quoteAsset)")'),
    # SK-m1c kabul turu 59799879 (K6 · I-K6-7)
    ("D29 grafik giriş çizgisi yine ENTRY", "L1", UYG / "SK/Terminal/SKTerminalKoku.swift",
     # #516: f6f4eef90 (X269) çizgiye `olcegeGirer: false` ekledi — aynı giriş çizgisi etiketi.
     'baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"), olcegeGirer: false))', 'baslik: "ENTRY", olcegeGirer: false))'),
    ("D30 terminal yüzde çipi yine % sonda", "L1", UYG / "SK/Terminal/SKEmirPaneli.swift",
     # #516: 089868dba (X261) çipe `acik:` ekledi, etiket ayrı satıra indi — aynı yüzde çipi etiketi.
     ': SKSayi.bps(oran * 10_000, dil: AppLocale.paraDili, hane: 0...0),', ': "\\(Int(oran * 100))%",'),
    ("D31 Signal dağılımı yine %55.0", "L1", UYG / "View/Main/Signal/Signal.swift",
     'let percentageText = SKSayi.bps(asset.percentage * 100, dil: AppLocale.paraDili, hane: 0...1)',
     'let percentageText = "%\\(asset.percentage)"'),
    ("D32 ödünç yine / h", "L1", UYG / "SK/Terminal/SKEmirPaneli.swift",
     'AppLocale.t("terminal.perHour", SKSanalDolar.metin($0.borrowPerHour, dil: AppLocale.paraDili)) }',
     'SKSanalDolar.metin($0.borrowPerHour, dil: AppLocale.paraDili) + " / h" }'),
    ("D33 TR saat birimi EN kopyası", "L2", TR, '"terminal.perHour" = "%@ / sa";', '"terminal.perHour" = "%@ / h";'),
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
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta %d kez — sınav bayat." % (ad, metin.count(eski)))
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


# Keşif deseni bilerek tek parça yazılmaz (emsal `sk_pnl_renk_mutasyon.py`).
_kod = main()
sys.exit(_kod)
