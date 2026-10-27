#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_pazar_yatirilan_guard.py (birlesim-6 tur 17, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
EN_LOC = LOC / "en.lproj" / "Localizable.strings"
TR_LOC = LOC / "tr.lproj" / "Localizable.strings"
TR_ARENA = LOC / "tr.lproj" / "SKArena.strings"
TR_UYANIS = LOC / "tr.lproj" / "SKUyanis.strings"
NOBET = Path(__file__).with_name("tr_pazar_yatirilan_guard.py")
AYAR = KOK / "CryptoHighway" / "Components" / "Settings" / "NotificationsSettingsView.swift"
COACH = KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
BILGI_CH_TR = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "ch.icerik.tr.json"
TERMS = KOK / "CryptoHighway" / "NewComponents" / "Sheets" / "TermsOfUseSheet.swift"
DEFTER_489 = KOK / "tools" / "i18n" / "pazar489_onayli.txt"
ONAYSIZ_489 = KOK / "tools" / "i18n" / "pazar489_onaysiz_tr.txt"

MUTASYONLAR = [
    ("M1 EN konu etiketi geri: MarketPlace", "P1", EN_LOC,
     '"settings.notif.topic.marketplace" = "Marketplace";', '"settings.notif.topic.marketplace" = "MarketPlace";'),
    ("M2 EN primer geri: MarketPlace", "P1", EN_LOC,
     "switch: System, Marketplace, Trade,", "switch: System, MarketPlace, Trade,"),
    ("M3 TR primer geri: MarketPlace", "P2", TR_LOC,
     "anahtarı var: Sistem, Pazar, İşlem,", "anahtarı var: Sistem, MarketPlace, İşlem,"),
    ("M4 TR primer etiketten kayar: Pazar Yeri", "P3", TR_LOC,
     "anahtarı var: Sistem, Pazar, İşlem,", "anahtarı var: Sistem, Pazaryeri, İşlem,"),
    ("M5 TR konu etiketi kayar: Pazar Yeri", "P3", TR_LOC,
     '"settings.notif.topic.marketplace" = "Pazar";', '"settings.notif.topic.marketplace" = "Pazar Yeri";'),
    ("M6 TR boş durum geri: Marketplace'te", "P2", TR_LOC,
     "envanterindeki eşyaları pazarda listele.", "envanterindeki eşyaları Marketplace'te listele."),
    ("M7 TR küçük harf: marketplace aktivitesi", "P2", TR_LOC,
     '"Henüz pazar aktivitesi yok"', '"Henüz marketplace aktivitesi yok"'),
    ("M8 Arena stake geri: ayrılan", "Y1", TR_ARENA,
     '"arena.stake" = "Bakiyenden yatırılan";', '"arena.stake" = "Bakiyenden ayrılan";'),
    ("M9 Clash etiketi geri: BAHİS", "Y1", TR_LOC,
     '"clash.match.stake" = "YATIRILAN";', '"clash.match.stake" = "BAHİS";'),
    ("M10 Uyanış giriş geri: miktar", "Y1", TR_UYANIS,
     '"giriş %@ gold · yatırılan sanal $"', '"giriş %@ gold · miktar sanal $"'),
    ("M11 Uyanış iade 'yatır'sız: tutar", "Y1", TR_UYANIS,
     '"Kilitle aynı seviye: yatırılan tutar geri döndü."', '"Kilitle aynı seviye: tutar geri döndü."'),
    ("M12 Arena bakiye hatası geri: bakiye gerekir", "Y1", TR_ARENA,
     '"Maç için $1.000 yatırmak gerekir"', '"Maç için $1.000 bakiye gerekir"'),
    ("M4b TR primer Pazar'ı düşürür, Pazarlama kalır", "P3", TR_LOC,
     "anahtarı var: Sistem, Pazar, İşlem,", "anahtarı var: Sistem, İşlem,"),
    # iOS Blok 351 · onay 49 §D-4: primer sayısı = çizilen anahtar sayısı (P4)
    ("M15 ayara altıncı anahtar (Sinyal) gelir, primer «Beş» kalır", "P4", AYAR,
     'topicRow(title: AppLocale.t("settings.notif.topic.social"), icon: "person.2.fill", isOn: $topicSocial)',
     'topicRow(title: AppLocale.t("settings.notif.topic.social"), icon: "person.2.fill", isOn: $topicSocial)\n                topicRow(title: AppLocale.t("settings.notif.topic.signal"), icon: "bolt.fill", isOn: $topicSocial)'),
    ("M16 bir anahtar ekrandan kalkar (Sosyal), primer «Beş» kalır", "P4", AYAR,
     'topicRow(title: AppLocale.t("settings.notif.topic.social"), icon: "person.2.fill", isOn: $topicSocial)', 'EmptyView()'),
    ("M17 TR primer sayısı «Altı»ya kayar", "P4", TR_LOC,
     '"notifications.primer.body" = "Beş konu,', '"notifications.primer.body" = "Altı konu,'),
    ("M18 EN primer sayısı \"Six\"e kayar", "P4", EN_LOC,
     '"notifications.primer.body" = "Five topics,', '"notifications.primer.body" = "Six topics,'),
    ("M19 yorumdaki topicRow( sayılmaz (yeşil kalmalı)", None, AYAR,
     "                // 🔴 RIZA KAPISI (§10 C·SOR).", "                // eski: topicRow(title: x)\n                // 🔴 RIZA KAPISI (§10 C·SOR)."),
    # iOS Blok 489 (KARAR 78 c): rol adı P5 · defter P6
    ("M20 TR guide.gold.i2 geri: oyuncu pazarının", "P5", TR_LOC,
     '"guide.gold.i2" = "Reforge bedeli + pazarın para birimi";',
     '"guide.gold.i2" = "Reforge bedeli + oyuncu pazarının para birimi";'),
    ("M21 EN guide.gold.i2 geri: player marketplace", "P5", EN_LOC,
     '"guide.gold.i2" = "Used for reforge cost + Marketplace currency";',
     '"guide.gold.i2" = "Used for reforge cost + player marketplace currency";'),
    ("M22 koçmark TR geri: oyuncu pazarına", "P5", COACH,
     '"Sanal eşyalara ve pazara buradan göz at."', '"Sanal eşyalara ve oyuncu pazarına buradan göz at."'),
    ("M23 koçmark EN geri: player marketplace", "P5", COACH,
     '"Browse virtual items and the Marketplace down here."', '"Browse virtual items and the player marketplace down here."'),
    ("M24 koçmark EN yazım: MarketPlace", "P5", COACH,
     '"Browse virtual items and the Marketplace down here."', '"Browse virtual items and the MarketPlace down here."'),
    ("M25 ⓘ TR pazar yeri", "P5", BILGI_CH_TR,
     "İşlem yaptığın eşya ve pazardaki fiyatı.", "İşlem yaptığın eşya ve pazar yerindeki fiyatı."),
    ("M26 başka Swift sabitinde Pazar Yeri", "P5", TERMS,
     '"CryptoHighway is a mobile strategy', '"Pazar Yeri" + "CryptoHighway is a mobile strategy'),
    ("M27 defter satırı silinir (yazan çıkaramaz)", "P6", DEFTER_489,
     "\tguide.gold.i2\tReforge bedeli + pazarın para birimi\n", "\n"),
    ("M27b onaylı satır onaysız deftere döner (ters kural, onay 142)", "P6", ONAYSIZ_489,
     "defter boş.", "defter boş.\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tguide.gold.i2\tReforge bedeli + pazarın para birimi"),
    ("M28 canlı bayt defterden sapar", "P6", TR_LOC,
     '"guide.gold.i2" = "Reforge bedeli + pazarın para birimi";',
     '"guide.gold.i2" = "Reforge bedeli + pazar para birimi";'),
    ("M29 Swift yorumunda oyuncu pazarı sayılmaz (yeşil kalmalı)", None, COACH,
     '        "terminal.store": ("Mağaza & Pazar",', '        // eski: "oyuncu pazarı"\n        "terminal.store": ("Mağaza & Pazar",'),
    # iOS Blok 490 (onay 142 NOT a): EN cümle içi küçük marketplace
    ("M30 EN boş geçmiş geri: No marketplace activity", "P5", EN_LOC,
     '"history.market.empty" = "No Marketplace activity yet";', '"history.market.empty" = "No marketplace activity yet";'),
    ("M31 EN klavye boş durumu geri: the marketplace", "P5", EN_LOC,
     "LFA drops or the Marketplace, then", "LFA drops or the marketplace, then"),
    ("M32 tür betimi istisnası bayatlar", "P5", EN_LOC,
     "Virtual in-game marketplace — all balances", "Virtual in-game market — all balances"),
    ("M33 API yolu /marketplace sayılmaz (yeşil kalmalı)", None, EN_LOC,
     '"history.market.empty" = "No Marketplace activity yet";', '"history.market.empty" = "No Marketplace activity yet";\n"tmp.yol" = "GET /marketplace/pairs";'),
    ("M13 pazarlık ayrı söz (yeşil kalmalı)", None, TR_LOC,
     "Satıcılarla fiyat pazarlığı için", "Satıcılarla pazarlık için"),
    ("M14 EN kripto staking ayrı rol (yeşil kalmalı)", None, EN_LOC,
     '"MarketPlace" = "Marketplace";', '"MarketPlace" = "Marketplace";\n"tmp.staking" = "staked JUP";'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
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
            tamam = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
