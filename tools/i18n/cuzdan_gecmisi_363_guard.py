#!/usr/bin/env python3
"""CÜZDAN GEÇMİŞİ NÖBETİ — iOS Blok 363 (DERSLER KARAR 115 S3; Server Blok 361 · web Blok 362)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 `KARAR-NOTU-CUZDAN-GECMISI-2026-10-16.md` §1.3 ölçtü: `/sk/wallet` `activity[]`
 döndürüyor (Server 359/361), iOS `SKCuzdanDurumuDTO` alanı çözmüyor, sheet
 satır çizmiyor; M0 cüzdan sheet'inde ACTIVITY bölümü (ⓘ `wallet.activity`)
 çizili. KARAR 115: "iOS ve RN `activity` alanını çözüp M0'daki ACTIVITY
 bölümünü çizer; etiket kaynağın adıdır; 'Game activity' yalnız bilinmeyen tür."

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 DTO — `SKCuzdanDurumuDTO.activity: [SKCuzdanHareketDTO]?` (add-only,
     opsiyonel: eski Server göndermezse bölüm OFFLINE'ı dürüstçe yazar);
     `SKCuzdanHareketDTO` alanları Server kökü `CuzdanGovdesi.activity`
     (`cuzdan.service.ts`) ile BİREBİR (kind · usdCents · gold · items ·
     createdAt), `SKCuzdanKalemDTO` = `{itemCode, quantity}`. Kök `activity`
     taşımıyorsa ÖLÇÜLEMEDİ değil — çapa `SERVER_361_ALANLAR` ile ölçülür.
  E1 EŞLEME TAM — Server `EconomyMutationKind` (kök enum ∪ çapa `KINDS_361`,
     71 tür) eksi iz türleri (kök `ETKINLIK_DISI_TURLERI`; kökte yoksa çapa
     `IZ_361`, 7 tür): kalan HER türün `uyanis.cuzdan.hareket.<KIND>` satırı
     EN + TR tabloda ve `SKUyanisMetin.enYedek`te var; iz türlerinin satırı
     YOK (satır olmaz, etiket de olmaz); `…hareket.diger` ("Game activity")
     var. Üçüncü hâl (enum'da olup ne görünür ne iz) kırmızı.
  W1 WEB 362 — web `account.json` `activity.kind.*` (dal `w-laser-349` ucu
     642364c, origin aynı; ayna 10-16 tazelendi) EN ve TR söz iOS'ta BAYT
     BAYT aynı (KARAR 57: aynı rol aynı söz). Adlı sapma yalnız `WEB_SAPMA`da (gerekçeyle); sapma web'le
     eşitlenirse bayat 🔴. Web'de olmayan tür `IOS_EK` (web dilimine rapor;
     642364c'de 0: web 64 türün hepsini adlandırıyor).
     Boş hâl başlık + sebep (`…bos.baslik` + `…bos`) = web `activity.emptyServer`;
     kalem satırları (`kalem.gold/h2o/copy/boost/klavye/master/kozmetik`)
     web `activity.gold/item.*` ile aynı söz (`{{n}}` ↔ `%@`).
  L1 LİTERAL 0 — `SKUyanisCuzdanHareketleri.swift`te oyuncuya görünen metin
     literali 0: harf taşıyan her literal ya `uyanis.*` anahtarıdır (EN + TR
     tabloda ve enYedek'te VAR) ya `TEKNIK` kümesindedir (ⓘ kimliği ·
     eşya kodu · tarih biçimi · saat dilimi · glif adı). ⓘ `SKBilgiDugmesi(kimlik:
     "wallet.activity")` var.
  S1 SHEET — `SKUyanisBaglantiSahnesi.swift` cüzdan sheet'i
     `SKUyanisCuzdanHareketleri(` çizer; bölüm üç hâli adıyla taşır:
     `durum?.activity` (liste) · `emptyState` dört parça + `…hareket.bos` (boş) ·
     `SKM3KokDurumu.offline.metin` (okunamadı / eski Server).
     404 (modül bayrağı kapalı) bölümde `SKM3KokDurumu.kapali.metin` «BU
     SUNUCUDA AÇIK DEĞİL» der, `uyanis.cuzdan.kapali` DEMEZ (orkestra KARARI
     onay 69 D-2; KARAR 57 + 22 d: aynı bayrak hareketleri de kapatır).
     Sınır: sheet'in bağlama kartı kendi «Hesap bağlama henüz açık değil.»
     sözünü korur (`SKUyanisBaglantiSahnesi` sebep satırı).
  I1 ⓘ AYNASI — iOS `wallet.icerik.json` + `.tr.json` › `wallet.activity`
     Server kökü ile bayt bayt (ayna.py kuralı). SERVER_ONCE: Server 361
     (cdd24ec6) ⓘ cümlesini KARAR 115 §4.2 ile yeniledi (`BILGI_361`); dalın
     kökü (313) henüz taşımıyor → iOS kök metnini taşır. Kök `BILGI_361`i
     yazınca 🔴 «SERVER 361 İNDİ → `ayna.py --yaz`, istisnayı sil».
  Y1 YEDEK — `uyanis.cuzdan.*` her EN satırı enYedek ile bayt bayt.
  K1 DEFTER — yeni TR satırlar `karar110_onaysiz_tr.txt`te bayt bayt
     (KARAR 81: onay başka göz; `rol_sozu_319` K1 tabloyla karşılaştırır).
     Onay 63 (DENETIM-TR-ONAY-63-IOS-2026-10-16 §A): 74/78 ONAY → `ONAY63`
     ters kural (deftere dönerse 🔴; TR değer çivili bayt). §B DÜZELT 4
     yeni baytla defterde kaldı → onay 64 (DENETIM-TR-ONAY-64-IOS-2026-10-16)
     4/4 ONAY → `ONAY64` aynı ters kural; V1 74 + 4 = 78 (defter 0).
  V1 VAKUM — kök enum ≥ 71 · web tablosu ≥ 65 · EN tablo ≥ 150 satır ·
     Server dosyaları okunur.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
Mutasyon: `SK_SUNUCU_WORKTREE=<kök> python3 tools/i18n/cuzdan_gecmisi_363_mutasyon.py`.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
SERVIS = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanServisi.swift"
GORUNUM = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanHareketleri.swift"
SAHNE = UYG / "SK" / "Uyanis" / "SKUyanisBaglantiSahnesi.swift"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
EN = LOC / "en.lproj" / "SKUyanis.strings"
TR = LOC / "tr.lproj" / "SKUyanis.strings"
TR_AD = "CryptoHighway/Localization/tr.lproj/SKUyanis.strings"
BILGI_EN = UYG / "SK" / "Bilgi" / "icerik" / "wallet.icerik.json"
BILGI_TR = UYG / "SK" / "Bilgi" / "icerik-tr" / "wallet.icerik.tr.json"
DEFTER = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
SRV_CUZDAN = "src/features/sk-cuzdan/cuzdan.service.ts"
SRV_EKONOMI = "src/features/memoryCore/economy.service.ts"
SRV_BILGI_EN = "src/content/sk/info/wallet.icerik.json"
SRV_BILGI_TR = "src/content/sk/info-tr/wallet.icerik.tr.json"

ONEK = "uyanis.cuzdan.hareket."
DIGER = ONEK + "diger"
BOS = ONEK + "bos"
BOS_BASLIK = ONEK + "bos.baslik"
BOS_KAPI = ONEK + "bos.kapi"
AN = ONEK + "an"
BASLIK = "uyanis.cuzdan.hareketler"
KALEM = {"gold": "uyanis.cuzdan.kalem.gold", "h2o": "uyanis.cuzdan.kalem.h2o", "copy": "uyanis.cuzdan.kalem.copy",
         "boost": "uyanis.cuzdan.kalem.boost", "keyboard": "uyanis.cuzdan.kalem.klavye",
         "master": "uyanis.cuzdan.kalem.master", "cosmetic": "uyanis.cuzdan.kalem.kozmetik",
         "other": "uyanis.cuzdan.kalem.diger"}

# Server 361 cdd24ec6 `EconomyMutationKind` (71) — çapa; kök enum bundan geriye düşemez.
KINDS_361 = (
    "DAILY_CHALLENGE_REWARD DAILY_RETURN_REWARD STREAK_DAILY_REWARD STREAK_MILESTONE QUEST_REWARD GENERIC_REWARD "
    "IAP_GRANT LFA_HARVEST LFA_ULTIMATE_GOLD AD_REWARD MINIGAME_REWARD SEASON_REWARD SEASON_PASS_GRANT EVENT_REWARD "
    "VIP_STIPEND ORDER_REWARD TRADE_SETTLEMENT MARKET_FILL SUBSCRIPTION_STIPEND ADMIN_ADJUSTMENT TRIAL_GRANT TALLY_MARK "
    "IDENTITY_RENAME SHOWCASE_SLOT_PURCHASE NAME_COLOR_PURCHASE SK_STARTER_PACK SK_ARCADE_STAKE SK_ARCADE_PAYOUT "
    "SK_ARCADE_REFUND SK_POSITION_OPEN SK_POSITION_CLOSE SK_LEGEND_CLAIM SK_LEGEND_SHIELD SK_VOTE_LOCK SK_VOTE_RETURN "
    "SK_EVENT_BUY SK_EVENT_PAYOUT SK_EVENT_REFUND SK_LAUNCH_FEE SK_TOKEN_TRADE SK_CREATOR_FEES SK_MANIP_OPEN "
    "SK_MANIP_CLOSE SK_INVITE_REWARD SK_GIFT_SEND SK_GIFT_CLAIM SK_GIFT_RETURN SK_LFK_REWARD SK_LFK_FORGE_COST "
    "SK_FOCUS_STAKE SK_FOCUS_PAYOUT SK_MERGE_FALL_REWARD SK_ARENA_STAKE SK_ARENA_PAYOUT SK_ARENA_REFUND "
    "SK_BTC_FALL_PAYOUT SK_M4_COSMETIC CARAVAN_OFFICIAL_PURCHASE SK_STARTER_KIT SK_FORGE_COST SK_PACK_OPEN "
    "SK_PACK_BUYBACK SK_STREAK_REWARD SK_QUEST_REWARD SK_TRAIN_REWARD SK_TRIAL SK_H2O_TOPUP SK_AD_H2O "
    "SK_CUTOFF_REWARD SK_COIN_KASA_BUY SK_COIN_KASA_SELL"
).split()
# Server 361 `ETKINLIK_DISI_TURLERI` (KARAR 115 S1): para taşımayan iz türleri — satır olmaz.
IZ_361 = ("TRIAL_GRANT", "TALLY_MARK", "STREAK_MILESTONE", "IDENTITY_RENAME", "SHOWCASE_SLOT_PURCHASE",
          "NAME_COLOR_PURCHASE", "CARAVAN_OFFICIAL_PURCHASE")
SERVER_361_ALANLAR = ("kind", "usdCents", "gold", "items", "createdAt")
SERVER_361_KALEM = ("itemCode", "quantity")

# Web 362 `src/i18n/{en,tr}/account.json` › `activity.kind.*` — dal `w-laser-349` ucu 642364c (origin aynı, 10-16 ölçüldü).
WEB_362: dict[str, tuple[str, str]] = {
    'SK_STARTER_PACK': ('Starter pack', 'Başlangıç paketi'),
    'SK_STARTER_KIT': ('Starter kit', 'Başlangıç kiti'),
    'SK_FORGE_COST': ('Quantum Reforge strike', 'Quantum Reforge vuruşu'),
    'SK_PACK_OPEN': ('Pack opened', 'Paket açıldı'),
    'SK_PACK_BUYBACK': ('Pack sold back', 'Paket geri satıldı'),
    'SK_CUTOFF_REWARD': ('Cutoff reward', 'Kesim ödülü'),
    'SK_STREAK_REWARD': ('Daily Streak reward', 'Daily Streak ödülü'),
    'SK_QUEST_REWARD': ('Quest reward', 'Görev ödülü'),
    'SK_TRIAL': ('Trial keyboard', 'Deneme klavyesi'),
    'SK_POSITION_OPEN': ('Position opened', 'Pozisyon açıldı'),
    'SK_POSITION_CLOSE': ('Position closed', 'Pozisyon kapandı'),
    'SK_ARCADE_STAKE': ('Arcade entry', 'Arcade girişi'),
    'SK_ARCADE_REFUND': ('Arcade refund', 'Arcade iadesi'),
    'SK_ARCADE_PAYOUT': ('Arcade payout', 'Arcade ödemesi'),
    'SK_ARENA_STAKE': ('PvP Arena stake', "PvP Arena'ya yatırılan"),
    'SK_ARENA_REFUND': ('PvP Arena refund', 'PvP Arena iadesi'),
    'SK_ARENA_PAYOUT': ('PvP Arena payout', 'PvP Arena ödemesi'),
    'SK_EVENT_BUY': ('Event market stake', 'Olay piyasasına yatırılan'),
    'SK_EVENT_REFUND': ('Event market refund', 'Olay piyasası iadesi'),
    'SK_MANIP_OPEN': ('Manipulation position opened', 'Manipülasyon pozisyonu açıldı'),
    'SK_MANIP_CLOSE': ('Manipulation position closed', 'Manipülasyon pozisyonu kapandı'),
    'SK_TOKEN_TRADE': ('Token launch trade', 'Token lansmanı işlemi'),
    'SK_LAUNCH_FEE': ('Token launch fee', 'Token lansmanı ücreti'),
    'SK_CREATOR_FEES': ('Creator fees', 'Yaratıcı ücreti'),
    'SK_LEGEND_CLAIM': ("Satoshi's Keyboard claim", "Satoshi's Keyboard alındı"),
    'SK_VOTE_LOCK': ('Vote locked', 'Oy kilitlendi'),
    'SK_VOTE_RETURN': ('Vote returned', 'Oy iade edildi'),
    'SK_FOCUS_STAKE': ('Focus session stake', 'Odak seansına yatırılan'),
    'SK_FOCUS_PAYOUT': ('Focus session payout', 'Odak seansı ödemesi'),
    'SK_LFK_REWARD': ('LFK reward', 'LFK ödülü'),
    'SK_MERGE_FALL_REWARD': ('Merge Fall reward', 'Merge Fall ödülü'),
    'SK_BTC_FALL_PAYOUT': ('BTC Fall payout', 'BTC Fall ödemesi'),
    'SK_INVITE_REWARD': ('Invite reward', 'Davet ödülü'),
    'SK_GIFT_SEND': ('Gift sent', 'Hediye gönderildi'),
    'SK_GIFT_CLAIM': ('Gift claimed', 'Hediye alındı'),
    'SK_GIFT_RETURN': ('Gift returned', 'Hediye geri döndü'),
    'LFA_HARVEST': ('Laser Yield', 'Laser Verimi'),
    'DAILY_CHALLENGE_REWARD': ('Daily Op reward', 'Günlük Operasyon ödülü'),
    'DAILY_RETURN_REWARD': ('Daily Return reward', 'Günlük Dönüş ödülü'),
    'STREAK_DAILY_REWARD': ('Daily Streak reward', 'Daily Streak ödülü'),
    'QUEST_REWARD': ('Daily Quests reward', 'Günlük Görevler ödülü'),
    'GENERIC_REWARD': ('Reward', 'Ödül'),
    'IAP_GRANT': ('Store purchase', 'Mağaza alımı'),   # Onay 289 (4) c1f1b8276cbc
    'LFA_ULTIMATE_GOLD': ('LFA Gold bonus', 'LFA Gold bonusu'),
    'AD_REWARD': ('Ad reward', 'Reklam ödülü'),
    'MINIGAME_REWARD': ('Game reward', 'Oyun ödülü'),
    'SEASON_REWARD': ('Highway Pass reward', 'Highway Pass ödülü'),
    'SEASON_PASS_GRANT': ('Premium Pass', 'Premium Pass'),
    'EVENT_REWARD': ('Live Events reward', 'Canlı Etkinlikler ödülü'),
    'VIP_STIPEND': ('VIP stipend', 'VIP ödeneği'),
    'ORDER_REWARD': ('Convergence win', 'Convergence galibiyeti'),
    'TRADE_SETTLEMENT': ('Trade settlement', 'İşlem kapanışı'),
    'MARKET_FILL': ('Market fill', 'Piyasa dolumu'),
    'SUBSCRIPTION_STIPEND': ('Subscription stipend', 'Abonelik ödeneği'),
    'ADMIN_ADJUSTMENT': ('Balance correction', 'Bakiye düzeltmesi'),
    'SK_LEGEND_SHIELD': ('Daily shield', 'Günlük kalkan'),
    'SK_EVENT_PAYOUT': ('Event market payout', 'Olay piyasası ödemesi'),
    'SK_LFK_FORGE_COST': ('LFK + and reforge strike', 'LFK + ve Reforge vuruşu'),  # web TR harf: onay 256 (X69 web dilimi)
    'SK_M4_COSMETIC': ('Cosmetic reward', 'Kozmetik ödülü'),
    'SK_TRAIN_REWARD': ('Train reward', 'Train ödülü'),
    'SK_H2O_TOPUP': ('H2O purchase', 'H2O alımı'),
    'SK_AD_H2O': ('Ad H2O reward', 'Reklam H2O ödülü'),
    'SK_COIN_KASA_BUY': ('Live price desk buy', 'Canlı fiyat masası alımı'),
    'SK_COIN_KASA_SELL': ('Live price desk sell', 'Canlı fiyat masası satışı'),
    'other': ('Game activity', 'Oyun hareketi'),
}
WEB_362_BOS = ('No activity yet. The starter pack, packs, Quantum Reforge strikes and rewards show up here as the game server records them.', 'Henüz hareket yok. Başlangıç paketi, paketler, Quantum Reforge vuruşları ve ödüller oyun sunucusu kaydettikçe burada görünür.')
WEB_362_KALEM = {'h2o': ('{{n}} H2O', '{{n}} H2O'), 'copy': ('{{n}}x Copy Scroll', '{{n}}x Copy Scroll'), 'boost': ('{{n}}x Boost Scroll', '{{n}}x Boost Scroll'), 'keyboard': ('{{n}}x keyboard', '{{n}}x klavye'), 'master': ('{{n}}x Master', '{{n}}x Master'), 'cosmetic': ('{{n}}x cosmetic', '{{n}}x kozmetik'), 'other': ('{{n}}x {{code}}', '{{n}}x {{code}}')}
WEB_362_GOLD = ('{{n}} gold', '{{n}} gold')

# KARAR 57 (aynı rol her TR yüzeyde tek söz): web 362 TR'sinden adlı sapma. Bugün boş — kural canlı kalır.
WEB_SAPMA: dict[str, tuple[str, str, str]] = {
    # (iOS TR, web TR, gerekçe). Kapanan sapmalar (tarihçe):
    # · 900e486: DAILY_CHALLENGE_REWARD «Günlük Operasyon ödülü» (KARAR 57), ORDER_REWARD «Convergence galibiyeti» (KARAR 59 m).
    # · 5e97147 (ayna 642364c, 10-16): TRADE_SETTLEMENT «İşlem kapanışı» (orkestra kanonu onay 63 D-6, KARAR 103 a + 104 c)
    #   ve EVENT_REWARD «Canlı Etkinlikler ödülü» (onay 63 §B-3) web'de iOS baytına geldi → BAYAT oldu, silindi.
}
# EN sapması (aynı kural EN'de; web eşitlenince BAYAT 🔴). 5e97147: EVENT_REWARD "Live Events reward" web'e geldi → silindi.
WEB_SAPMA_EN: dict[str, tuple[str, str, str]] = {
}
# Web 362'de olmayan türler — iOS adı kaynağın adıyla (KARAR 115 §4.3); web dilimine rapor. Bugün boş:
# 5e97147 (ayna 642364c) dokuz türü iOS 293dcad6 + onay 63 §B baytıyla adlandırdı (SK_LEGEND_SHIELD · SK_EVENT_PAYOUT ·
# SK_LFK_FORGE_COST · SK_M4_COSMETIC · SK_TRAIN_REWARD · SK_H2O_TOPUP · SK_AD_H2O · SK_COIN_KASA_BUY/SELL — kasa kanonu
# orkestra onay 63 D-9, KARAR 22 d) → hepsi WEB_362 üzerinden ölçülür.
IOS_EK: dict[str, tuple[str, str]] = {
    # iOS Blok 433-I (KARAR 128, Server 421 `SEFER_KALIBRASYON`): web'de Sefer yüzeyi yok — web dilimine rapor.
    'SEFER_KALIBRASYON': ('Outbound calibration', 'Gidiş kalibrasyonu'),
}

# Onay 63 (DENETIM-TR-ONAY-63-IOS-2026-10-16 §A, başka göz; KARAR 81 c): 78 satırın 74'ü ONAY → defterden çıktı.
# Ters kural: deftere dönerse 🔴; TR tablo değeri bu çiviyle bayt bayt (sapma = yeni söz → yeni satır, yeni onay).
ONAY63: dict[str, str] = {
    "uyanis.cuzdan.hareketler": "HAREKETLER",
    "uyanis.cuzdan.hareket.bos": "Başlangıç paketi, paketler, Quantum Reforge vuruşları ve ödüller oyun sunucusu kaydettikçe burada görünür.",
    "uyanis.cuzdan.hareket.bos.baslik": "Henüz hareket yok",
    "uyanis.cuzdan.hareket.bos.kapi": "Burada ne görünür ›",
    "uyanis.cuzdan.hareket.an": "%@ UTC",
    "uyanis.cuzdan.kalem.gold": "%@ gold",
    "uyanis.cuzdan.kalem.h2o": "%@ H2O",
    "uyanis.cuzdan.kalem.copy": "%@x Copy Scroll",
    "uyanis.cuzdan.kalem.boost": "%@x Boost Scroll",
    "uyanis.cuzdan.kalem.klavye": "%@x klavye",
    "uyanis.cuzdan.kalem.master": "%@x Master",
    "uyanis.cuzdan.kalem.kozmetik": "%@x kozmetik",
    "uyanis.cuzdan.kalem.diger": "%1$@x %2$@",
    "uyanis.cuzdan.hareket.diger": "Oyun hareketi",
    "uyanis.cuzdan.hareket.DAILY_CHALLENGE_REWARD": "Günlük Operasyon ödülü",
    "uyanis.cuzdan.hareket.DAILY_RETURN_REWARD": "Günlük Dönüş ödülü",
    "uyanis.cuzdan.hareket.STREAK_DAILY_REWARD": "Daily Streak ödülü",
    "uyanis.cuzdan.hareket.QUEST_REWARD": "Günlük Görevler ödülü",
    "uyanis.cuzdan.hareket.GENERIC_REWARD": "Ödül",
    "uyanis.cuzdan.hareket.IAP_GRANT": "Mağaza alımı",
    "uyanis.cuzdan.hareket.LFA_HARVEST": "Laser Verimi",
    "uyanis.cuzdan.hareket.LFA_ULTIMATE_GOLD": "LFA Gold bonusu",
    "uyanis.cuzdan.hareket.AD_REWARD": "Reklam ödülü",
    "uyanis.cuzdan.hareket.MINIGAME_REWARD": "Oyun ödülü",
    "uyanis.cuzdan.hareket.SEASON_REWARD": "Highway Pass ödülü",
    "uyanis.cuzdan.hareket.SEASON_PASS_GRANT": "Premium Pass",
    "uyanis.cuzdan.hareket.VIP_STIPEND": "VIP ödeneği",
    "uyanis.cuzdan.hareket.ORDER_REWARD": "Convergence galibiyeti",
    "uyanis.cuzdan.hareket.TRADE_SETTLEMENT": "İşlem kapanışı",
    "uyanis.cuzdan.hareket.MARKET_FILL": "Piyasa dolumu",
    "uyanis.cuzdan.hareket.SUBSCRIPTION_STIPEND": "Abonelik ödeneği",
    "uyanis.cuzdan.hareket.ADMIN_ADJUSTMENT": "Bakiye düzeltmesi",
    "uyanis.cuzdan.hareket.SK_STARTER_PACK": "Başlangıç paketi",
    "uyanis.cuzdan.hareket.SK_ARCADE_STAKE": "Arcade girişi",
    "uyanis.cuzdan.hareket.SK_ARCADE_PAYOUT": "Arcade ödemesi",
    "uyanis.cuzdan.hareket.SK_ARCADE_REFUND": "Arcade iadesi",
    "uyanis.cuzdan.hareket.SK_POSITION_OPEN": "Pozisyon açıldı",
    "uyanis.cuzdan.hareket.SK_POSITION_CLOSE": "Pozisyon kapandı",
    "uyanis.cuzdan.hareket.SK_LEGEND_CLAIM": "Satoshi's Keyboard alındı",
    "uyanis.cuzdan.hareket.SK_VOTE_LOCK": "Oy kilitlendi",
    "uyanis.cuzdan.hareket.SK_VOTE_RETURN": "Oy iade edildi",
    "uyanis.cuzdan.hareket.SK_EVENT_BUY": "Olay piyasasına yatırılan",
    "uyanis.cuzdan.hareket.SK_EVENT_PAYOUT": "Olay piyasası ödemesi",
    "uyanis.cuzdan.hareket.SK_EVENT_REFUND": "Olay piyasası iadesi",
    "uyanis.cuzdan.hareket.SK_LAUNCH_FEE": "Token lansmanı ücreti",
    "uyanis.cuzdan.hareket.SK_TOKEN_TRADE": "Token lansmanı işlemi",
    "uyanis.cuzdan.hareket.SK_CREATOR_FEES": "Yaratıcı ücreti",
    "uyanis.cuzdan.hareket.SK_MANIP_OPEN": "Manipülasyon pozisyonu açıldı",
    "uyanis.cuzdan.hareket.SK_MANIP_CLOSE": "Manipülasyon pozisyonu kapandı",
    "uyanis.cuzdan.hareket.SK_INVITE_REWARD": "Davet ödülü",
    "uyanis.cuzdan.hareket.SK_GIFT_SEND": "Hediye gönderildi",
    "uyanis.cuzdan.hareket.SK_GIFT_CLAIM": "Hediye alındı",
    "uyanis.cuzdan.hareket.SK_GIFT_RETURN": "Hediye geri döndü",
    "uyanis.cuzdan.hareket.SK_LFK_REWARD": "LFK ödülü",
    "uyanis.cuzdan.hareket.SK_FOCUS_STAKE": "Odak seansına yatırılan",
    "uyanis.cuzdan.hareket.SK_FOCUS_PAYOUT": "Odak seansı ödemesi",
    "uyanis.cuzdan.hareket.SK_MERGE_FALL_REWARD": "Merge Fall ödülü",
    "uyanis.cuzdan.hareket.SK_ARENA_STAKE": "PvP Arena'ya yatırılan",
    "uyanis.cuzdan.hareket.SK_ARENA_PAYOUT": "PvP Arena ödemesi",
    "uyanis.cuzdan.hareket.SK_ARENA_REFUND": "PvP Arena iadesi",
    "uyanis.cuzdan.hareket.SK_BTC_FALL_PAYOUT": "BTC Fall ödemesi",
    "uyanis.cuzdan.hareket.SK_STARTER_KIT": "Başlangıç kiti",
    "uyanis.cuzdan.hareket.SK_FORGE_COST": "Quantum Reforge vuruşu",
    "uyanis.cuzdan.hareket.SK_PACK_OPEN": "Paket açıldı",
    "uyanis.cuzdan.hareket.SK_PACK_BUYBACK": "Paket geri satıldı",
    "uyanis.cuzdan.hareket.SK_STREAK_REWARD": "Daily Streak ödülü",
    "uyanis.cuzdan.hareket.SK_QUEST_REWARD": "Görev ödülü",
    "uyanis.cuzdan.hareket.SK_TRAIN_REWARD": "Train ödülü",
    "uyanis.cuzdan.hareket.SK_TRIAL": "Deneme klavyesi",
    "uyanis.cuzdan.hareket.SK_H2O_TOPUP": "H2O alımı",
    "uyanis.cuzdan.hareket.SK_AD_H2O": "Reklam H2O ödülü",
    "uyanis.cuzdan.hareket.SK_CUTOFF_REWARD": "Kesim ödülü",
    "uyanis.cuzdan.hareket.SK_COIN_KASA_BUY": "Canlı fiyat masası alımı",
    "uyanis.cuzdan.hareket.SK_COIN_KASA_SELL": "Canlı fiyat masası satışı",
}
# Onay 64 (DENETIM-TR-ONAY-64-IOS-2026-10-16 §A, başka göz; KARAR 81 c): onay 63 §B'nin 4 DÜZELT satırı 4/4 ONAY →
# defterden çıktı (defter 0). Ters kural + çivili bayt (ONAY63 ile aynı kural).
# Onay 97 (DENETIM-TR-ONAY-97-KALIB-2026-10-23, başka göz): iOS Blok 433-I'nin SEFER_KALIBRASYON etiketi ONAY →
# defterden çıktı; aynı ters kural (TR değer çivili bayt; sha `kalib433_onayli.txt` + sefer_kalibrasyon_433_guard K1).
# Onay 293 (DENETIM-TR-ONAY-293.md Kalem 4 · KARAR 44 b): «Sefer kalibrasyonu» → «Gidiş kalibrasyonu» (sha256[:12] 21f87d7074ae).
ONAY97: dict[str, str] = {
    "uyanis.cuzdan.hareket.SEFER_KALIBRASYON": "Gidiş kalibrasyonu",
}

ONAY64: dict[str, str] = {
    "uyanis.cuzdan.hareket.SK_LFK_FORGE_COST": "LFK + ve Reforge vuruşu",  # harf: onay 256 (X69, KARAR 121 c)
    "uyanis.cuzdan.hareket.SK_M4_COSMETIC": "Kozmetik ödülü",
    "uyanis.cuzdan.hareket.EVENT_REWARD": "Canlı Etkinlikler ödülü",
    "uyanis.cuzdan.hareket.SK_LEGEND_SHIELD": "Günlük kalkan",
}

# Server 361 cdd24ec6 ⓘ `wallet.activity` › nedir (KARAR 115 §4.2) — dalın kökü yazınca SERVER İNDİ.
BILGI_361 = "Every change the game ledger records to your balances, newest first."

# L1: harf taşıyan literal yalnız bunlar olabilir (anahtar dışı).
TEKNIK = {"wallet.activity", "H2O", "REFINEMENT_COPY_SCROLL", "REFINEMENT_BOOST_SCROLL", "SK_KEYBOARD", "SK_MASTER",
          "SK_COSMETIC", "yyyy-MM-dd HH:mm", "en_US_POSIX", "UTC", "tray"}   # tray = boş hâl glifi (SF Symbol)

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
YEDEK_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)+)":\s*"((?:[^"\\]|\\.)*)",?\s*$', re.M)
_KACIS = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'", "0": "\0"}


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: _KACIS.get(m.group(1), m.group(1)), s)


def tablo(p: Path) -> dict[str, str]:
    return {coz(a): coz(v) for a, v in SATIR.findall(p.read_text(encoding="utf-8"))}


def yedek(metin: str) -> dict[str, str]:
    m = re.search(r"static let enYedek: \[String: String\] = \[(.*?)\n    \]", metin, re.S)
    return {coz(a): coz(v) for a, v in YEDEK_SATIR.findall(m.group(1))} if m else {}


def swift_literaller(metin: str) -> list[tuple[int, str]]:
    """(satır, değer) — `//` ve `/* */` yorumları atlanır; `\\(…)` yer tutucu olur."""
    cikti, i, n, satir, yorum = [], 0, len(metin), 1, 0
    while i < n:
        c = metin[i]
        if c == "\n":
            satir += 1
            i += 1
            continue
        if yorum == 0 and metin.startswith("//", i):
            j = metin.find("\n", i)
            i = n if j < 0 else j
            continue
        if metin.startswith("/*", i):
            yorum += 1
            i += 2
            continue
        if yorum and metin.startswith("*/", i):
            yorum -= 1
            i += 2
            continue
        if yorum:
            i += 1
            continue
        if c == '"':
            j, govde, derin = i + 1, [], 0
            while j < n:
                d = metin[j]
                if derin:
                    if d == "(":
                        derin += 1
                    elif d == ")":
                        derin -= 1
                        if derin == 0:
                            govde.append("⟨⟩")
                    j += 1
                    continue
                if d == "\\":
                    if metin.startswith("\\(", j):
                        derin = 1
                        j += 2
                        continue
                    govde.append(_KACIS.get(metin[j + 1], metin[j + 1]) if j + 1 < n else "")
                    j += 2
                    continue
                if d == '"':
                    break
                if d == "\n":
                    satir += 1
                govde.append(d)
                j += 1
            cikti.append((satir, "".join(govde)))
            i = j + 1
            continue
        i += 1
    return cikti


def enum_oku(ts: str) -> list[str]:
    i = ts.find("export type EconomyMutationKind =")
    if i < 0:
        return []
    out: list[str] = []
    for line in ts[i:].splitlines()[1:]:
        s = line.strip()
        if s.startswith("|"):
            m = re.match(r"\|\s*'([A-Z_0-9]+)'", s)
            if m:
                out.append(m.group(1))
        elif s.startswith(("/", "*")) or s == "":
            continue
        else:
            break
    return out


def iz_oku(ts: str) -> list[str] | None:
    m = re.search(r"ETKINLIK_DISI_TURLERI[^=]*=\s*\[(.*?)\]", ts, re.S)
    return re.findall(r"'([A-Z_0-9]+)'", m.group(1)) if m else None


def server_alanlar(ts: str) -> tuple[list[str], list[str]] | None:
    m = re.search(r"activity:\s*Array<\{(.*?)^\s*\}>;", ts, re.S | re.M)
    if not m:
        return None
    blok = m.group(1)
    ust = re.findall(r"^\s*(\w+):", blok, re.M)
    k = re.search(r"items:\s*Array<\{([^}]*)\}>", blok)
    return ust, (re.findall(r"(\w+):", k.group(1)) if k else [])


def ios_alanlar(sw: str, ad: str) -> list[str] | None:
    m = re.search(r"struct " + ad + r"\b[^{]*\{(.*?)\n\}", sw, re.S)
    return re.findall(r"^\s*let (\w+):", m.group(1), re.M) if m else None


def bilgi(p: Path) -> dict | None:
    try:
        return json.loads(p.read_text(encoding="utf-8"))["sayfalar"]["wallet.activity"]
    except (OSError, KeyError, ValueError):
        return None


def defter_oku() -> dict[tuple[str, str], str]:
    out = {}
    if DEFTER.is_file():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.strip() and not s.startswith("#"):
                p = s.split("\t")
                if len(p) == 3:
                    out[(p[0], coz(p[1]))] = coz(p[2])
    return out


def main() -> int:
    bulgu: list[str] = []
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        raise
    try:
        srv_cuzdan = (sunucu / SRV_CUZDAN).read_text(encoding="utf-8")
        srv_ekonomi = (sunucu / SRV_EKONOMI).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2
    for p in (SERVIS, GORUNUM, SAHNE, METIN, EN, TR, BILGI_EN, BILGI_TR):
        if not p.is_file():
            bulgu.append(f"V1 dosya yok: {p.relative_to(KOK)}")
    if bulgu:
        print(f"🔴 cuzdan_gecmisi_363_guard: {len(bulgu)} bulgu")
        for b in bulgu:
            print("   ·", b)
        return 1
    servis = SERVIS.read_text(encoding="utf-8")
    gorunum = GORUNUM.read_text(encoding="utf-8")
    sahne = SAHNE.read_text(encoding="utf-8")
    en, tr = tablo(EN), tablo(TR)
    yd = yedek(METIN.read_text(encoding="utf-8"))

    # D1 DTO
    if not re.search(r"^\s*let activity: \[SKCuzdanHareketDTO\]\?", servis, re.M):
        bulgu.append("D1 `SKCuzdanDurumuDTO.activity: [SKCuzdanHareketDTO]?` yok (add-only, opsiyonel)")
    ios_h = ios_alanlar(servis, "SKCuzdanHareketDTO")
    ios_k = ios_alanlar(servis, "SKCuzdanKalemDTO")
    srv = server_alanlar(srv_cuzdan)
    srv_h, srv_k = srv if srv else (list(SERVER_361_ALANLAR), list(SERVER_361_KALEM))
    if srv is None:
        bulgu.append(f"V1 Server kökü ({sunucu.name}) `CuzdanGovdesi.activity` taşımıyor — çapa 361 ile ölçüldü, "
                     "ama kök bu bloğun önkoşulu olan Server 361'den geride")
    for ad, got, bek in (("SKCuzdanHareketDTO", ios_h, srv_h), ("SKCuzdanKalemDTO", ios_k, srv_k)):
        if got is None:
            bulgu.append(f"D1 `struct {ad}` yok")
        elif list(got) != list(bek):
            bulgu.append(f"D1 `{ad}` alanları {got} ≠ Server {bek} (birebir, aynı sıra)")
    for ad, got, bek in (("Server activity", srv_h, SERVER_361_ALANLAR), ("Server items", srv_k, SERVER_361_KALEM)):
        if tuple(got) != tuple(bek):
            bulgu.append(f"D1 {ad} alanları {got} ≠ çapa 361 {list(bek)} — Server sözleşmesi değişti, DTO ve çapa yenilenir")

    # E1 eşleme
    kok_enum = enum_oku(srv_ekonomi)
    if len(kok_enum) < 71:
        bulgu.append(f"V1 VAKUM kök enum {len(kok_enum)} < 71")
    iz = iz_oku(srv_cuzdan)
    if iz is None:
        iz = list(IZ_361)
        # Dalın kökü (313 zinciri) Server 361'den geride: iz listesi çapa ile ölçülür; not, bulgu değil.
        print(f"ⓘ  kök {sunucu.name} `ETKINLIK_DISI_TURLERI` taşımıyor — iz listesi çapa 361 ({len(iz)})", file=sys.stderr)
    hepsi = sorted(set(KINDS_361) | set(kok_enum))
    gorunur = [k for k in hepsi if k not in iz]
    for k in gorunur:
        a = ONEK + k
        for ad, t in (("EN", en), ("TR", tr), ("enYedek", yd)):
            if a not in t or not t[a].strip():
                bulgu.append(f"E1 {ad} {a} yok — tür görünür, etiketi yok (KARAR 115: etiket kaynağın adı)")
    for k in iz:
        if ONEK + k in en or ONEK + k in tr or ONEK + k in yd:
            bulgu.append(f"E1 iz türü {k} etiket taşıyor — iz satır olmaz, etiket de olmaz (KARAR 115 S1)")
    for a in (DIGER, BOS, BOS_BASLIK, BOS_KAPI, AN, BASLIK, *KALEM.values()):
        for ad, t in (("EN", en), ("TR", tr), ("enYedek", yd)):
            if a not in t:
                bulgu.append(f"E1 {ad} {a} yok")
    fazla = [a for a in en if a.startswith(ONEK) and a[len(ONEK):] not in gorunur
             and a not in (DIGER, BOS, BOS_BASLIK, BOS_KAPI, AN)]
    for a in fazla:
        bulgu.append(f"E1 {a} tabloda var ama Server enum'unda görünür tür değil (yetim etiket)")

    # W1 web 362
    if len(WEB_362) < 65:   # 642364c: 64 görünür tür + other
        bulgu.append(f"V1 VAKUM web 362 tablosu {len(WEB_362)} < 65")
    for k, (w_en, w_tr) in WEB_362.items():
        if k == "other":
            a = DIGER
        elif k in gorunur:
            a = ONEK + k
        else:
            bulgu.append(f"W1 web {k} iOS'ta görünür tür değil")
            continue
        sapma_en = WEB_SAPMA_EN.get(k)
        if sapma_en:
            if sapma_en[1] != w_en:
                bulgu.append(f"W1 SAPMA BAYAT EN {k}: web EN artık «{w_en}» (istisna «{sapma_en[1]}» diyordu) — istisnayı yenile ya da sil")
            if en.get(a) != sapma_en[0]:
                bulgu.append(f"W1 EN {a} «{en.get(a, '—')}» ≠ sapma «{sapma_en[0]}» ({sapma_en[2]})")
        elif en.get(a) != w_en:
            bulgu.append(f"W1 EN {a} «{en.get(a, '—')}» ≠ web «{w_en}»")
        sapma = WEB_SAPMA.get(k)
        if sapma:
            if sapma[1] != w_tr:
                bulgu.append(f"W1 SAPMA BAYAT {k}: web TR artık «{w_tr}» (istisna «{sapma[1]}» diyordu) — istisnayı yenile ya da sil")
            if tr.get(a) != sapma[0]:
                bulgu.append(f"W1 TR {a} «{tr.get(a, '—')}» ≠ sapma «{sapma[0]}» ({sapma[2]})")
        elif tr.get(a) != w_tr:
            bulgu.append(f"W1 TR {a} «{tr.get(a, '—')}» ≠ web «{w_tr}»")
    for k, (e_en, e_tr) in IOS_EK.items():
        if k in WEB_362:
            bulgu.append(f"W1 IOS_EK {k} artık web'de — ek listesinden çıkar, web baytıyla ölç")
        a = ONEK + k
        if en.get(a) != e_en or tr.get(a) != e_tr:
            bulgu.append(f"W1 IOS_EK {a} EN «{en.get(a, '—')}» TR «{tr.get(a, '—')}» ≠ ({e_en!r}, {e_tr!r})")
    # Boş hâl dört parça (bos_durum_altin_standart): başlık + sebep = web `activity.emptyServer` cümlesi.
    for ad, t, w in (("EN", en, WEB_362_BOS[0]), ("TR", tr, WEB_362_BOS[1])):
        birlesik = f"{t.get(BOS_BASLIK, '')}. {t.get(BOS, '')}"
        if birlesik != w:
            bulgu.append(f"W1 {ad} boş hâl başlık + sebep «{birlesik[:60]}» ≠ web `activity.emptyServer` «{w[:60]}»")
    for w, a in KALEM.items():
        w_en, w_tr = WEB_362_GOLD if w == "gold" else WEB_362_KALEM[w]
        bek_en = w_en.replace("{{n}}", "%1$@").replace("{{code}}", "%2$@") if w == "other" else w_en.replace("{{n}}", "%@")
        bek_tr = w_tr.replace("{{n}}", "%1$@").replace("{{code}}", "%2$@") if w == "other" else w_tr.replace("{{n}}", "%@")
        if en.get(a) != bek_en or tr.get(a) != bek_tr:
            bulgu.append(f"W1 kalem {a} EN «{en.get(a, '—')}» TR «{tr.get(a, '—')}» ≠ web ({bek_en!r}, {bek_tr!r})")

    # L1 literal 0 + anahtarlar
    anahtarlar = set(re.findall(r'SKUyanisMetin\.t\("([^"]+)"\)', gorunum))
    for a in sorted(anahtarlar):
        for ad, t in (("EN", en), ("TR", tr), ("enYedek", yd)):
            if a not in t:
                bulgu.append(f"L1 görünümün anahtarı {a} {ad} tabloda yok")
    for satir, lit in swift_literaller(gorunum):
        if not re.search(r"[A-Za-zÇĞİÖŞÜçğıöşü]{2,}", lit):
            continue
        if lit.startswith("uyanis.") and (lit in en or any(a.startswith(lit) for a in en)):
            continue   # anahtar ya da anahtar öneki (`…hareket.` + kind)
        if lit in TEKNIK:
            continue
        bulgu.append(f"L1 {GORUNUM.name} satır {satir} literal «{lit[:60]}» — oyuncu metni tablodan okunur (KARAR 23)")
    if 'SKBilgiDugmesi(kimlik: "wallet.activity")' not in gorunum:
        bulgu.append("L1 ⓘ `SKBilgiDugmesi(kimlik: \"wallet.activity\")` görünümde yok (M0 ACTIVITY başlığı ⓘ taşır)")
    if ONEK + '" + ' not in gorunum.replace("\n", "") and f'"{ONEK}"' not in gorunum:
        bulgu.append(f"L1 görünüm etiketi `{ONEK}<kind>` anahtarıyla okumuyor")
    if f'"{DIGER}"' not in gorunum:
        bulgu.append(f"L1 bilinmeyen tür için `{DIGER}` yedeği görünümde yok")

    # S1 sheet (yorum satırları sayılmaz: kanıt kodda)
    kod = "\n".join(l for l in gorunum.splitlines() if not l.strip().startswith("//"))
    sahne_kod = "\n".join(l for l in sahne.splitlines() if not l.strip().startswith("//"))
    if "SKUyanisCuzdanHareketleri(" not in sahne_kod:
        bulgu.append("S1 cüzdan sheet'i `SKUyanisCuzdanHareketleri(` çizmiyor (M0 ACTIVITY bölümü)")
    for parca, ad in (("durum?.activity", "liste"), (f'"{BOS}"', "boş hâl"), ("private var emptyState: some View", "boş hâl sembolü (dört parça)"),
                      ("SKM3KokDurumu.offline.metin", "OFFLINE")):
        if parca not in kod:
            bulgu.append(f"S1 görünüm {ad} hâlini taşımıyor (`{parca}`)")
    # Onay 69 D-2 (orkestra KARARI): 404 hâli ürünün onaylı bayrak-kapalı sözü; bağlama kartı kendi sözünü korur.
    if not re.search(r"servis\.kapali \? SKM3KokDurumu\.kapali\.metin\b", kod):
        bulgu.append("S1 bölümün 404 hâli `servis.kapali ? SKM3KokDurumu.kapali.metin` değil "
                     "(onay 69 D-2 · KARAR 167: «ŞU AN KAPALI», aynı bayrak hareketleri de kapatır)")
    if '"uyanis.cuzdan.kapali"' in kod:
        bulgu.append("S1 bölüm `uyanis.cuzdan.kapali` («Hesap bağlama henüz açık değil.») basıyor — "
                     "o söz bağlama kartının rolü (onay 69 D-2)")
    if 'servis.kapali ? SKUyanisMetin.t("uyanis.cuzdan.kapali")' not in sahne_kod:
        bulgu.append("S1 sınır: bağlama kartı kendi `uyanis.cuzdan.kapali` sebep sözünü kaybetti (onay 69 D-2 yalnız bölümü değiştirir)")
    if not re.search(r"\.isEmpty\s*\{\s*emptyState\b", kod):
        bulgu.append("S1 `.isEmpty` dalı `emptyState` sembolüne devretmiyor (tek_bos_durum reçetesi: dalın içine çizim kaçıştır)")

    # I1 ⓘ aynası + SERVER_ONCE
    srv_bilgi, ios_bilgi = {}, {}
    for d, ios_p, srv_rel in (("en", BILGI_EN, SRV_BILGI_EN), ("tr", BILGI_TR, SRV_BILGI_TR)):
        ios_bilgi[d] = bilgi(ios_p)
        try:
            srv_bilgi[d] = json.loads((sunucu / srv_rel).read_text(encoding="utf-8"))["sayfalar"]["wallet.activity"]
        except (OSError, KeyError, ValueError):
            srv_bilgi[d] = None
        if ios_bilgi[d] is None or srv_bilgi[d] is None:
            bulgu.append(f"I1 {d} ⓘ wallet.activity okunamadı (iOS {ios_bilgi[d] is not None} · Server {srv_bilgi[d] is not None})")
    # Birleşim 1022 (iOS 1022-I): Server 361 kökte indi, ayna yazıldı → BILGI_361 istisnası kapandı.
    for d in ("en", "tr"):
        if ios_bilgi.get(d) is not None and srv_bilgi.get(d) is not None and ios_bilgi[d] != srv_bilgi[d]:
            bulgu.append(f"I1 {d} ⓘ wallet.activity iOS ≠ Server kökü ({sunucu.name}) — ayna bayat ya da elle değişmiş")

    # Y1 yedek
    for a, v in en.items():
        if a.startswith("uyanis.cuzdan.") and yd.get(a) != v:
            bulgu.append(f"Y1 enYedek {a} «{yd.get(a, '—')[:40]}» ≠ EN tablo «{v[:40]}»")

    # K1 defter
    defter = defter_oku()
    yeni_tr = [a for a in tr if a.startswith("uyanis.cuzdan.hareket") or a.startswith("uyanis.cuzdan.kalem")]
    onayli = {**{a: (63, v) for a, v in ONAY63.items()}, **{a: (64, v) for a, v in ONAY64.items()},
              **{a: (97, v) for a, v in ONAY97.items()}}
    for a in yeni_tr:
        if a in onayli:
            # Onay 63/64: onaylı satır defterde olmaz (ters kural), değeri onaylanan baytla çivili.
            n, bek = onayli[a]
            if (TR_AD, a) in defter:
                bulgu.append(f"K1 onaylı (onay {n}) {a} deftere döndü — ters kural (KARAR 81 c)")
            if tr[a] != bek:
                bulgu.append(f"K1 onaylı (onay {n}) {a} «{tr[a][:40]}» ≠ onaylanan «{bek[:40]}» — yeni söz yeni onay ister")
            continue
        v = defter.get((TR_AD, a))
        if v is None:
            bulgu.append(f"K1 DEFTER {a} onaysız defterde yok (KARAR 81: TR onay başka göz)")
        elif v != tr[a]:
            bulgu.append(f"K1 DEFTER BAYAT {a}: defter «{v[:40]}» ≠ tablo «{tr[a][:40]}»")

    for a, (n, _v) in onayli.items():
        if a not in tr:
            bulgu.append(f"K1 onaylı (onay {n}) {a} TR tablodan düştü")
    # Blok 433-I: sheet TR = onaylı (63 · 64 · 97) + onaysız defterdeki satırlar.
    defterde = sum(1 for (g, a) in defter if g == TR_AD and a in yeni_tr)
    if len(ONAY63) != 74 or len(ONAY64) != 4 or len(ONAY97) != 1 or set(ONAY63) & set(ONAY64) \
            or len(onayli) != 79 or len(yeni_tr) != 79 + defterde:
        bulgu.append(f"V1 VAKUM onaylı 63 {len(ONAY63)} ≠ 74 · 64 {len(ONAY64)} ≠ 4 · 97 {len(ONAY97)} ≠ 1 · "
                     f"toplam {len(onayli)} ≠ 79 · sheet TR {len(yeni_tr)} ≠ 79 + defter {defterde}")

    # V1
    if len(en) < 150:
        bulgu.append(f"V1 VAKUM EN SKUyanis {len(en)} < 150")
    if len(gorunur) < 60:
        bulgu.append(f"V1 VAKUM görünür tür {len(gorunur)} < 60")

    ozet = (f"kök {sunucu.name} · enum {len(kok_enum)} · iz {len(iz)} · görünür {len(gorunur)} · web {len(WEB_362)} · "
            f"sapma {len(WEB_SAPMA)}/{len(WEB_SAPMA_EN)} · iOS ek {len(IOS_EK)} · EN {len(en)} TR {len(tr)} · sheet TR {len(yeni_tr)} · "
            f"onay 63 {len(ONAY63)} · onay 64 {len(ONAY64)} · defter {sum(1 for a in yeni_tr if (TR_AD, a) in defter)}")
    if bulgu:
        print(f"🔴 cuzdan_gecmisi_363_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ cuzdan_gecmisi_363_guard: DTO activity · {len(gorunur)} tür etiketli · web 362 sözü · literal 0 · ⓘ aynası [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
