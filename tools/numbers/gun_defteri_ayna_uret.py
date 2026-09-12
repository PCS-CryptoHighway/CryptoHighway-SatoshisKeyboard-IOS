#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GÜN DEFTERİ — iOS AYNASINI ÜRETİR (yardımcı, nöbet DEĞİL).

`ContentPacks/gun-defteri/gun-defteri-icerik.json` dosyasını sunucu
bildiriminden ÜRETİR. Ayna elle yazılmaz: elle yazılan ayna, ilk yazıldığı
gün doğru, ikinci gün sessizce yalancıdır.

Kullanım:  python3 tools/numbers/gun_defteri_ayna_uret.py
Doğrulama: python3 tools/numbers/gun_defteri_icerik_guard.py   (YASA-12 AYNA)

⚠ iOS'a ÖZGÜ bölümler (uç haritası · çekirdek sözleşmesi · anahtarlar ·
komşu sınırı · kalan) BU DOSYADA yaşar; sunucuda karşılığı yoktur ve nöbet
onları ayna karşılaştırmasının DIŞINDA tutar.
"""
from __future__ import annotations

import json
import sys
from collections import OrderedDict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/numbers"))

from gun_defteri_ayna_okur import bildirimi_oku  # noqa: E402

HEDEF = KOK / "ContentPacks/gun-defteri/gun-defteri-icerik.json"

RITIM_ANAHTAR = {"GUN": "day", "HAFTA": "week", "SEZON": "season", "KALICI": "permanent"}

# ── iOS UÇ HARİTASI — her satırın sayısını BUGÜN taşıyan iOS sembolü.
#    `ios_durum` bir ÖLÇÜMDÜR, bir vaat değil:
#      CANLI          → sembol bu depoda var, sunucudan besleniyor, bayraksız
#      CANLI-BAYRAKLI → sembol var ama satır SEASON_ENABLED arkasında
#      KARANLIK       → kanalı kapalı; satır HİÇ çizilmez (kilitli/soluk değil)
UC_HARITASI = {
    "gun.zincir": (
        "DailyChallengeStatus.currentChain",
        "CryptoHighway/Service/BackendService/DailyChallengeService.swift",
        "CANLI",
        "/daily-challenge/status",
    ),
    "gun.hxp.giris": (
        "SeasonQuotaDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "CANLI-BAYRAKLI",
        "/season/home → dailyQuota",
    ),
    "gun.hxp.omegatsu": (
        "SeasonQuotaDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "CANLI-BAYRAKLI",
        "/season/home → dailyQuota",
    ),
    "gun.hxp.dusus": (
        "SeasonQuotaDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "CANLI-BAYRAKLI",
        "/season/home → dailyQuota",
    ),
    "gun.hxp.takas": (
        "SeasonQuotaDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "CANLI-BAYRAKLI",
        "/season/home → dailyQuota",
    ),
    "gun.hxp.arena": (
        "SeasonQuotaDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "KARANLIK",
        "/season/home → dailyQuota (FIGHTARENA_ENABLED kapalı)",
    ),
    # ⚠ Dosya adı bir SEMBOL DEĞİLDİR: bu dosyada `LeaderBoardFilterModel`
    #   diye bir tip YOKTUR (ilk yazımda dosya adından uydurulmuştu, nöbet
    #   yakaladı). Gerçek tip `LBPeriod`, haftalık dönem `case weekly`.
    "hafta.siralama": (
        "LBPeriod.weekly",
        "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift",
        "CANLI",
        "/leaderboards (LBPeriod.weekly → query `periodType==WEEKLY`)",
    ),
    "sezon.serit": (
        "SeasonInfoDTO",
        "CryptoHighway/Service/BackendService/SeasonService.swift",
        "CANLI-BAYRAKLI",
        "/season/home → season.endsAt",
    ),
    "kalici.enUzunSeri": (
        "SignalProgress",
        "CryptoHighway/Model/SignalProgress.swift",
        "CANLI",
        "/intel → signal progress",
    ),
    "kalici.enUzunZincir": (
        "SignalProgress",
        "CryptoHighway/Model/SignalProgress.swift",
        "CANLI",
        "/intel → signal progress",
    ),
    "kalici.enYuksekAps": (
        "SignalProgress",
        "CryptoHighway/Model/SignalProgress.swift",
        "CANLI",
        "/intel → signal progress",
    ),
    "kalici.muhurler": (
        "SealedRankEntry",
        "CryptoHighway/Service/BackendService/StatisticsService.swift",
        "CANLI",
        "/statistics → sealed",
    ),
}

METIN_ANAHTAR = {
    "baslik": "dayLedger.title",
    "mantra": "dayLedger.mantra",
    "tanim": "dayLedger.intro",
    "kalici-beyani": "dayLedger.permanent.claim",
    "kota-doldu": "dayLedger.day.capFull",
    "kota-doldu-hxp": "dayLedger.day.capFull.hxp",
    "tavan-neyi-sayar": "dayLedger.cap.counts",
    "kacirilan-gun": "dayLedger.calendar.missed",
    "gun-kapanisi": "dayLedger.day.closed",
    "bos-durum": "dayLedger.empty",
    "lore": "dayLedger.lore",
}

# ── iOS'a özgü dizeler (sunucu bildiriminde YOK; ayna karşılaştırmasının dışında)
#    ⚠ Ritim başlıkları (dayLedger.rhythm.*) BURADA YOKTUR: onlar aynadan
#      (`RITIM_TANIMLARI.enAd/trAd`) türer. İkinci bir yerde tanımlamak aynı
#      metni İKİ KAYNAĞA bölerdi — ve bu dosya ilk üretiminde tam olarak o
#      kusuru verdi: dize bloğunda `dayLedger.rhythm.day` İKİ KEZ yazıldı.
IOS_DIZELER = [
    {"anahtar": "dayLedger.calendar.written", "EN": "WRITTEN", "TR": "YAZILDI", "rol": "takvim etiketi"},
    {"anahtar": "dayLedger.calendar.today", "EN": "TODAY", "TR": "BUGÜN", "rol": "takvim etiketi"},
    {"anahtar": "dayLedger.calendar.missedTag", "EN": "MISSED", "TR": "KAÇIRILDI", "rol": "takvim etiketi"},
    {
        "anahtar": "dayLedger.a11y.quota",
        "EN": "%1$@: %2$d of %3$d used today.",
        "TR": "%1$@: bugün %3$d hakkın %2$d tanesi kullanıldı.",
        "rol": "VoiceOver okuması",
    },
    {
        "anahtar": "dayLedger.a11y.quotaFull",
        "EN": "%1$@: today's quota is full at %2$d. Your runs still count.",
        "TR": "%1$@: bugünkü kota %2$d ile doldu. Koşuların sayılmaya devam ediyor.",
        "rol": "VoiceOver okuması",
    },
    {
        "anahtar": "dayLedger.a11y.plain",
        "EN": "%1$@: %2$@. No cap on this one.",
        "TR": "%1$@: %2$@. Bunun tavanı yok.",
        "rol": "VoiceOver okuması",
    },
    {
        "anahtar": "dayLedger.a11y.none",
        "EN": "%1$@: nothing written yet today.",
        "TR": "%1$@: bugün henüz bir şey yazılmadı.",
        "rol": "VoiceOver okuması",
    },
    {
        "anahtar": "dayLedger.a11y.rowInfo",
        "EN": "Explain this row. Opens where the number comes from and which clock it answers to.",
        "TR": "Bu satırı açıkla. Sayının nereden geldiğini ve hangi saate bağlı olduğunu açar.",
        "rol": "VoiceOver düğme etiketi",
    },
    {
        "anahtar": "dayLedger.a11y.calendarDay",
        "EN": "%1$@ — %2$@.",
        "TR": "%1$@ — %2$@.",
        "rol": "VoiceOver düğme etiketi (takvim günü)",
    },
    {
        "anahtar": "dayLedger.info.source",
        "EN": "This number is read from the server, not counted on your phone.",
        "TR": "Bu sayı sunucudan okunur, telefonunda hesaplanmaz.",
        "rol": "satır açıklaması",
    },
]


def uret() -> dict:
    a = bildirimi_oku()

    satirlar = []
    for s in a["satirlar"]:
        uc = UC_HARITASI.get(s["kimlik"])
        if uc is None:
            raise SystemExit(f"🔴 uç haritasında satır yok: {s['kimlik']} — ayna eksik doğardı")
        d = dict(s)
        d["anahtar"] = "dayLedger.row." + s["kimlik"]
        d["ios_sembol"], d["ios_dosya"], d["ios_durum"], d["ios_uc"] = uc
        d["satis"] = "satilmaz"
        satirlar.append(d)

    ritimler = []
    for r in a["ritimler"]:
        d = dict(r)
        d["anahtar_saat"] = "dayLedger.clock." + RITIM_ANAHTAR[r["ritim"]]
        d["anahtar_baslik"] = "dayLedger.rhythm." + RITIM_ANAHTAR[r["ritim"]]
        d["satis"] = "satilmaz"
        ritimler.append(d)

    metinler = []
    for m in a["metinler"]:
        d = dict(m)
        d["anahtar"] = METIN_ANAHTAR[m["kimlik"]]
        d["K_BLOK"] = m["trMetin"] is None
        d["satis"] = "satilmaz"
        metinler.append(d)

    hareket = []
    for h in a["hareket"]:
        d = dict(h)
        if h["kimlik"] == "satir-varisi":
            d["ios_olcum"] = (
                "RDLMotion.reveal = .easeOut(duration: 0.22) · RDLMotion.stagger = 0.035 · "
                "RDLMotion.staggerCap = 6 ⇒ varış en geç 0.035 × 6 = 210 ms'de biter. Çekirdek bu "
                "tavanı KODLA uygular (varisGecikmesi ≤ 0.21, Reduce Motion'da 0) — prozayla değil."
            )
            d["ios_dosya"] = "CryptoHighway/Extensions&Enums/RDLMotion.swift"
        else:
            d["ios_olcum"] = None
            d["ios_dosya"] = None
        d["surekli_maliyet_ms"] = 0
        hareket.append(d)

    v: OrderedDict = OrderedDict()
    v["sistem"] = "gun-defteri"
    v["ad_EN"] = "THE DAY LEDGER"
    v["ad_TR_baslik"] = "GÜN DEFTERİ"
    v["ad_TR_govde"] = "gün defteri"
    v["tur"] = "yeni-sistem"
    v["surum"] = "1"
    v["tarih"] = "2026-09-11"
    v["hat"] = "21.6 — LFA'nın ETRAFINA kurulur, İÇİNE değil"
    v["uretici"] = "tools/numbers/gun_defteri_ayna_uret.py (elle yazılmaz)"
    v["sunucu_bildirimi"] = (
        "src/content/gun-defteri/gun-defteri.icerik.ts (commit 48b44e5) · "
        "sunucu nöbeti tests/icerik/gun-defteri-nobet.test.ts"
    )
    v["ayna_kurali"] = (
        "Bu dosya sunucu bildiriminin iOS AYNASIDIR. Ritim · satır · metin · hareket · UX · yasak "
        "sözlük · almadığımız bölümleri BİREBİR kopyadır; nöbet (gun_defteri_icerik_guard.py YASA-12) "
        "sunucu TS dosyasını ayrıştırıp karşılaştırır. Ayrışırlarsa AYNA kırmızı yanar — iki gerçek olmaz."
    )
    v["tek_kaynak"] = (
        "Sunucu bildirimi → bu JSON → dizeler (.strings.pending) + çekirdek "
        "(CryptoHighway/Components/DayLedger/DayLedgerReading.swift). Sayı hiçbir katmanda "
        "UYDURULMAZ: istemci OKUR, hesaplamaz."
    )
    v["durum"] = (
        "URETILDI-ICERIK+UX+CEKIRDEK (sunucu aynası) · PARK-OLCUM (üç efekt: sayaç tırmanışı · "
        "kota halkası nabzı · gün kapanış töreni) · PARK-YUZEY (Profile › Day Ledger ekranı bu turda "
        "ÇİZİLMEDİ; çekirdek kendi klasörü dışından çağrılmaz — ölü varış yasağı)"
    )
    v["ilke"] = (
        "Dört saat döner, biri dönmez. Oyuncu bugün hangi hakkı ne kadar kullandığını, hangi saatin "
        "ne zaman döndüğünü ve hangi katmanın HİÇ dönmediğini TEK yüzeyde okur. Defter bir ödül değil, "
        "kendi emeğinin MAKBUZUDUR."
    )
    v["niye_var"] = (
        "SESSİZ KAYIP: sunucu `tickSeasonXp` içinde `if (used >= cfg.dailyCap) return;` ile HXP'yi "
        "SÖYLEMEDEN düşürüyor. iOS yarısı 2026-09-10'da KISMEN kapandı: Highway Pass EARN HXP kartı "
        "artık sunucunun `dailyQuota` alanını okuyup used/dailyCap basıyor ve kota dolunca cümleyi "
        "yazıyor (elle yazılı tablo söküldü). KAPANMAYAN yarı üç boşluktur: (1) DÖRT RİTİM hiçbir "
        "yerde birlikte adlandırılmıyor, (2) KALICI katmanın sıfırlanmadığı hiçbir ekranda yazmıyor, "
        "(3) kaçırılan gün dürüstçe görünmüyor. Defter tam bu üç boşluğu kapatır — dördüncü bir sayaç "
        "DOĞURMAZ."
    )
    v["lfa_etkisi"] = {
        "combo": "yok",
        "drop": "yok",
        "tier": "yok",
        "siralama": "yok",
        "quantum": "yok",
        "pasif": "yok",
        "tap_zone": "sıfır temas",
        "not": (
            "Defter yalnız OKUR: hiçbir sayaca yazmaz, hiçbir eşiği değiştirmez, LFA oturumuna tek bir "
            "jest eklemez. Kota OYNAMAYI kısmaz, yalnız ÖDÜL HIZINI: enerji/can barı ya da LFA'ya giriş "
            "bileti doğmaz."
        ),
    }
    v["kanallar"] = a["kanallar"]
    v["kanal_kanitlari"] = a["kanal_kanitlari"]
    v["ritimler"] = ritimler
    v["ritim_adlari"] = a["ritim_adlari"]
    v["satirlar"] = satirlar
    v["kalici_kanitlari"] = a["kalici_kanitlari"]
    v["sessiz_kayip"] = a["sessiz_kayip"]
    v["tavan_neyi_sayar"] = a["tavan_neyi_sayar"]
    v["erteleme"] = a["erteleme"]
    v["satis"] = a["satis"]
    v["kacirilan_gun"] = a["kacirilan_gun"]
    v["hareket"] = hareket
    v["ux"] = a["ux"]
    v["metinler"] = metinler
    v["ios_dizeler"] = IOS_DIZELER
    v["yasak_sozlukler"] = a["yasak_sozlukler"]
    v["almadigimiz"] = a["almadigimiz"]
    v["kazanim_tokenlari"] = a["kazanim_tokenlari"]
    v["satin_alim_tokenlari"] = a["satin_alim_tokenlari"]

    # ── iOS'a özgü bölümler ────────────────────────────────────────────────
    v["token_aynasi"] = {
        "aciklama": (
            "Sunucu token adları → iOS Color.swift token'ları. KAZANIM tarafı iOS'ta `brandGold` "
            "(Color.swift `static let brandGold = Color(hex: \"FFD700\")`). SATIN_ALIM tarafının iOS "
            "karşılıkları nötrdür ve BU YÜZEYDE KULLANILMAZ: defterde satın alınabilir öge YOKTUR, "
            "dolayısıyla nötr rozet de yoktur."
        ),
        "brandGold": "brandGold",
        "textSecondary": "brandMuted",
        "colorTextMutedDark2": "colorTextMutedDark2",
        "surfaceNeutral": "colorTextDark",
        "kazanim_ios": ["brandGold"],
        "notr_ios": ["brandMuted", "colorTextMutedDark2", "colorTextDark"],
        "kural": (
            "KAZANILAN ve SATIN ALINAN asla aynı görsel dili paylaşmaz. Defterde brandGold yalnız "
            "KAZANILMIŞ sayının kendisini taşır; kotası dolan satır SÖNER (colorTextMutedDark2) — "
            "sönme bir ceza değil, 'bugünlük bitti' okumasıdır ve emsali canlı (HighwayPassView "
            "`source.kota.dolu` dalı)."
        ),
    }
    v["cekirdek"] = {
        "dosya": "CryptoHighway/Components/DayLedger/DayLedgerReading.swift",
        "sinav": "tools/numbers/gun_defteri_probe.swift",
        "saflik": "Foundation-only — SwiftUI · UIKit · Timer · LFAStore · DispatchQueue İTHAL EDİLMEZ",
        "sorumluluk": [
            "bayrağı kapalı satırı GİZLE (kilitli/soluk değil — hiç çizme)",
            "sunucu sayı göndermediyse satırı GİZLE (elle yazılı tavana ASLA düşme)",
            "kullanımı tavana kırp (52/50 basılamaz)",
            "Reduce Motion'da varış gecikmesini 0 yap; açıkken ≤ 0.21 sn'de bitir",
            "×2 penceresinde tavanın DEĞİŞMEDİĞİNİ döndür",
            "yasak afordansı (kota yenile / hemen bitir / streak freeze / telafi / gün atla) REDDET",
        ],
        "cagrilmaz": (
            "Yüzey (Profile › Day Ledger) bu turda çizilmedi. Çekirdek klasörü DIŞINDAN çağrılmaz — "
            "ölü varış yasağı; nöbet bunu sayıyla ölçer."
        ),
    }
    v["komsu_siniri"] = {
        "highway-pass-earn-hxp": (
            "Highway Pass EARN HXP kartı GÜN satırlarının kota sayısını ZATEN gösteriyor (2026-09-10). "
            "Defter onu kopyalamaz: kart 'bugün ne kadar kaldı' der, defter 'hangi saat ne zaman döner "
            "ve hangi katman hiç dönmez' der. Aynı sayı iki yerde OKUNUR ama tek yerde HESAPLANIR "
            "(sunucu)."
        ),
        "the-road (streak)": (
            "THE ROAD `currentStreak` · kırılma anı · basamak mühürleriyle ilgilenir; defter ona AİT "
            "sayıyı yeniden yorumlamaz, yalnız KALICI satırda `longestStreak`i OKUR."
        ),
        "sifirlanmayan-defter (WHAT REMAINS)": (
            "Komşu hat ömür sayaçlarına BASAMAK ÖDÜLÜ bağlar (Gold). Gün defteri hiçbir şey ÖDEMEZ ve "
            "hiçbir eşik tanımlamaz — çakışma yok: biri ödül merdiveni, öteki makbuz."
        ),
        "daily-challenge": (
            "Daily LFA Challenge ekranı hedefi ve ödülü yönetir; defter yalnız bugünkü zincir SAYISINI "
            "okur ve hangi saate bağlı olduğunu söyler."
        ),
    }
    v["kazanim_egrisi"] = {
        "gun_1": (
            "GÜN satırı 1. günün İLK Omegatsu zincirinde dolar: sunucu `bugunkuZincir` yeni günde 1'den "
            "başlar (`dailyChainCount` aynı gün değilse 1)."
        ),
        "gun_2": (
            "KALICI satırın en uzun SERİ hanesi 2. günden önce 2 olamaz — `newStreak` yalnız ayrı "
            "takvim gününde artar. Bu bir kilit değil, takvimin kendisi."
        ),
        "kanit_gunu": (
            "KALICI katman kendini oyuncunun İLK KAÇIRDIĞI gün ispatlar: `currentStreak` 1'e döner, "
            "`longestStreak` yerinde kalır. Bu yüzden kaçırılan gün defterde 'MISSED' yazar ve "
            "SUÇLANMAZ — o gün kalıcı katmanın kanıt günüdür."
        ),
        "hafta": "İlk kapanmış haftalık dönem en geç 7. günde iner (getUtcWeekStart penceresi 1. günden vardır).",
        "sezon": "Bayrakla açılır (SEASON_ENABLED); kapalıyken SEZON satırı HİÇ görünmez.",
        "arena": "Bugün ulaşılamaz (FIGHTARENA_ENABLED karanlık); satır doğar ama çizilmez.",
    }
    v["ad_olcumu"] = {
        "yontem": "grep · CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings (canlı dizeler, 2026-09-11)",
        "DAY LEDGER": "0 / 0 — çakışma yok",
        "dayLedger.* anahtar öneki": "0 / 0 — çakışma yok",
        "LEDGER (tek başına)": (
            "EN'de 3 başlık (`pro.closeAll.heldTitle` · `merchant.ledger.listing` · "
            "`trade.ledger.remembers`), toplam 22 satırda 'ledger' sözcüğü kervan/işlem defteri "
            "anlamında geçiyor ⇒ tek başına 'LEDGER' adı REDDEDİLDİ, iki sözcüklü 'THE DAY LEDGER' "
            "alındı."
        ),
    }
    v["kalan"] = [
        "PARK-YUZEY: Profile › Day Ledger ekranı (SwiftUI) çizilmedi — çekirdek + içerik hazır, yüzey sonraki turda.",
        "PARK-OLCUM: sayaç tırmanışı · kota halkası nabzı · gün kapanış töreni (taban FPS kırmızı: min 107 / hitch 14,5 ms/s).",
        "PARK-DIZE: .strings.pending blokları canlı Localizable.strings'e EKLENMEDİ (iki dosya da başka hatlarca değiştirilmiş).",
        "PARK-SUNUCU: takvim için 'hangi günler oynandı' ucu YOK — MISSED etiketi bugün yalnız KALICI/streak okumasından türetilebilir; gerçek gün-gün takvim ucu sunucuda doğmalı.",
    ]
    v["reddedilenler"] = [
        {
            "ne": "Kota halkasının nabız atması / geri sayım rakamının tıklaması",
            "niye": "Sahte aciliyet + ölçülmemiş sürekli çizim. İki sebeple de PARK.",
        },
        {
            "ne": "'Bugünlük bitti, yarın 08:00'da dön' türü hatırlatma bildirimi",
            "niye": "Bildirim bir geri çağırma aracına dönerdi; defter çağırmaz, YAZAR.",
        },
        {
            "ne": "Kaçırılan günü 'telafi et' satırı",
            "niye": "Erteleme kolaylığı satılamaz/verilemez; kota bittiğinde tek yol yarın gelmektir.",
        },
        {
            "ne": "İstemcide yedek kota tablosu (sunucu susarsa 50/30/25/10 bas)",
            "niye": "Düzeltmeye geldiği kusuru tekrar ederdi: yanlış sayı gösteren kart, hiç kart olmamasından kötüdür.",
        },
    ]
    return v


BASLIK_EN = """/* ═══════════════════════════════════════════════════════════════════════════
   THE DAY LEDGER (gün defteri) — bekleyen dize bloğu (EN)  ·  2026-09-11

   ⚠ NİYE .pending: `CryptoHighway/Localization/en.lproj/Localizable.strings`
   ve `tr.lproj/…` şu an BAŞKA HATLARCA değiştirilmiş durumda (git status:
   ` M` her ikisi). Çakışan dosyaya yazmak yerine blok burada bekletilir;
   dosyanın sahibi olan tur bunu OLDUĞU GİBİ append eder.

   ⚠ [K] işaretli satır DOKTRİN DAMGASIDIR — TR dosyasında da AYNEN EN kalır
   (çevrilmez). Nöbet bunu birebir denetler (YASA-14).

   ⚠ ÜRETİLMİŞTİR, elle yazılmaz: tools/numbers/gun_defteri_ayna_uret.py
   (kaynak: sunucu bildirimi → ContentPacks/gun-defteri/gun-defteri-icerik.json).

   ⚠ Ad çakışması ölçüldü (2026-09-11, canlı Localizable.strings):
     "DAY LEDGER" 0/0 · "dayLedger." öneki 0/0 ⇒ çakışma yok.
     Tek başına "LEDGER" EN'de 3 başlıkta + 22 satırda kervan/işlem defteri
     anlamında geçiyor ⇒ tek sözcüklü ad REDDEDİLDİ.

   ⚠ SAHTE ACİLİYET YOK: burada geri sayım yoktur. "00:00 UTC" bir ROTASYON
     BEYANIDIR (emsal: `quest.strip.empty.body`, `daily.ch.rule4`), baskı
     aracı değildir.
   ═══════════════════════════════════════════════════════════════════════════ */
"""

BASLIK_TR = BASLIK_EN.replace("bekleyen dize bloğu (EN)", "bekleyen dize bloğu (TR)")


def _kacir(m: str) -> str:
    return m.replace("\\", "\\\\").replace('"', '\\"')


def dize_blogu(v: dict, dil: str) -> str:
    """EN/TR dize bloğunu JSON aynasından ÜRETİR — anahtar kümesi zorunlu olarak aynı."""
    satir: list[str] = [BASLIK_EN if dil == "EN" else BASLIK_TR]

    def yaz(anahtar: str, deger: str, k_blok: bool = False) -> None:
        onek = "/* [K] */ " if k_blok else ""
        satir.append(f'{onek}"{anahtar}" = "{_kacir(deger)}";')

    satir.append("\n/* ── Başlık · mantra · tanım ─────────────────────────────────────────── */")
    for m in v["metinler"]:
        if m["kimlik"] not in ("baslik", "mantra", "tanim"):
            continue
        metin = m["enMetin"] if (dil == "EN" or m["trMetin"] is None) else m["trMetin"]
        yaz(m["anahtar"], metin, k_blok=m["K_BLOK"])

    satir.append("\n/* ── Dört ritim: üçü döner, biri dönmez ──────────────────────────────── */")
    for r in v["ritimler"]:
        yaz(r["anahtar_baslik"], r["enAd"] if dil == "EN" else r["trAd"])
    for r in v["ritimler"]:
        yaz(r["anahtar_saat"], r["enSaat"] if dil == "EN" else r["trSaat"])

    satir.append("\n/* ── Defterin satırları (sayı SUNUCUDAN okunur, burada yalnız ADI var) ─ */")
    for s in v["satirlar"]:
        yaz(s["anahtar"], s["enAd"] if dil == "EN" else s["trAd"])

    satir.append("\n/* ── Kota · kalıcı katman · kaçırılan gün · gün kapanışı · boş durum ─── */")
    for m in v["metinler"]:
        if m["kimlik"] in ("baslik", "mantra", "tanim"):
            continue
        metin = m["enMetin"] if (dil == "EN" or m["trMetin"] is None) else m["trMetin"]
        yaz(m["anahtar"], metin, k_blok=m["K_BLOK"])

    satir.append("\n/* ── Takvim etiketleri · satır açıklaması · VoiceOver ────────────────── */")
    for d in v["ios_dizeler"]:
        yaz(d["anahtar"], d[dil])

    return "\n".join(satir) + "\n"


def main() -> int:
    v = uret()
    HEDEF.parent.mkdir(parents=True, exist_ok=True)
    HEDEF.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (HEDEF.parent / "DayLedger.en.strings.pending").write_text(dize_blogu(v, "EN"), encoding="utf-8")
    (HEDEF.parent / "DayLedger.tr.strings.pending").write_text(dize_blogu(v, "TR"), encoding="utf-8")
    print(
        f"✅ ayna yazıldı: {HEDEF.relative_to(KOK)} · {len(v['satirlar'])} satır · "
        f"{len(v['metinler'])} metin · {len(v['hareket'])} hareket · {len(v['ritimler'])} ritim · "
        f"dizeler EN/TR üretildi"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
