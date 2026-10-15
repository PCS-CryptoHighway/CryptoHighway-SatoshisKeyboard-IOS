#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE OUTBOUND (SEFER) — iOS içerik nöbeti (2026-09-10 · 21.6 yeni-sistem).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hat OYNANMAYAN VARLIĞI ekonomiye sokar ve tam da bu yüzden sömürüye
açıktır: süre satılabilir, tavan satılabilir, satın alınmış parça sessizce
gelir üretebilir, dönüş bir geri sayıma dönüşebilir. Sunucu tarafı ZATEN
çivili: `tests/sefer/sefer-hatti.test.ts` (10 yasa · 39 test · 6 mutasyon +
1 kontrol, 2026-09-10 bu makinede yeniden koşuldu: 39/39). Bu nöbet ONUN
İKİZİ DEĞİLDİR: iOS'a inen AYNAYI ve iOS'un KENDİ sözleşmelerini (hareket ·
UX · saf çekirdek · mühür) çiviler. Kural SUNUCUDA durur; ayna onun peşinden
gider — ters yönde yazım YASAK.

Denetlediği yüzey:
  ContentPacks/sefer/sefer-icerik.json                 (iOS tek kaynak: ayna + hareket + UX)
  ContentPacks/sefer/Sefer.{en,tr}.strings.pending      (bekleyen dize aynası)
  CryptoHighway/Components/LFAGame/Sefer/*.swift        (saf çekirdek — SwiftUI yok)
  tools/sefer/sefer_cekirdek_sinav.swift                (çekirdeğin ÇALIŞAN sınavı)
  CryptoHighway/**/*.swift                              (dış çağrı · kaçak anahtar)
  CryptoHighway/Localization/{en,tr}.lproj/Sefer.strings (canlı tablo)
  <sunucu>/src/features/sefer/sefer.icerik.ts           (TEK GERÇEK KAYNAK — metin + sayı)
  <sunucu>/src/features/sefer/sefer.hesap.ts · tycoon.service.ts · kazanim.ts
  <sunucu>/tests/sefer/*.test.ts · tools/sefer/sefer-mutasyon-sonuc-*.txt (iddia ≡ kanıt)

═══ ON ÜÇ YASA + VAKUM ═════════════════════════════════════════════════════
 Y1  KANALSIZ İÇERİK YOK — her kalem `_kanal_kumesi`'nden BİR kanal taşır;
     küme sunucunun `CANLI_KANALLAR` dizisiyle BİREBİR aynı; karanlık (bayrak
     arkası) sistem adı — SEASON · VIP · EVENTS · FIGHTARENA · CLASH · QUESTS —
     kanal olarak YAZILAMAZ.
 Y2  KANAL CANLI — kanal adı sunucu deposunda ROLÜYLE bulunur (çağrı · montaj ·
     tanım), varlıkla değil ([[feedback_varlik_sorgusu_kordur]]); yorumlar
     ayıklanır. Faz bayrağı tohumunda kanalı kapatan anahtar YOK. Sunucu
     deposu bulunamazsa KIRMIZI — bakılmayan yer yeşil sayılmaz.
 Y3  AYNA ≡ SUNUCU — iOS'ta görünen her ad, lore, sayı ve dize sunucu
     `sefer.icerik.ts`ten YENİDEN türetilenle birebir (yer tutucu `{saat}` →
     `%d`); aynada sahipsiz anahtar YOK; sunucuda eşlenmemiş metin YOK
     (kapsam desenden türer, elle yazılmaz). Y3b İDDİA ≡ KANIT: JSON'un
     sunucu hakkındaki sayısal iddiaları (test sayısı · yasa sayısı · mutasyon
     sayısı) sunucu dosyalarından SAYILARAK doğrulanır.
 Y4  YALNIZ KAZANILMIŞ PARÇA · KAZANILAN ≠ SATIN ALINAN — Swift kapısı
     `hasPrefix("EARNED_")`, sunucu `startsWith('EARNED_')` ile aynı harf;
     `edinim=kazanilan` ⟺ `token=brandGold`; `satin-alinan` edinimi bu
     sistemde YOK; kilitli hâl altın TAŞIMAZ; dönüş kartının aksanı MEKANİK
     (brandCyan) — kart bir kanıt rozeti değildir; `UnvanMuhruDili` altını
     tek yerde taşır.
 Y5  PARK ≡ MÜHÜR ≡ ÇAĞRI (ölü varış yok) — `durum` PARK ise `yuzey` null,
     çekirdek tipleri klasör DIŞINDAN 0 çağrı, canlı tabloda `sefer.` anahtarı
     0, Swift'te `"sefer.` literal'i klasör dışında 0, çekirdek PARK işaretini
     taşır. Canlıya dönerse dördü birden tersine döner.
 Y6  LFA DONUK — `lfa_etkisi` alanlarının hepsi "yok"; her kalem `satilmaz`;
     en uzun yol = tycoon `MAX_OFFLINE_HOURS` = hesap `SEFER_TAVAN_SAAT` (12);
     kalem alan adlarında fiyat/altın/hızlandırma YOK; Sefer klasörü tap
     zone'a, pasif hasada, SwiftUI'ya, Timer'a DOKUNMAZ; sunucu hesabı
     tycoon'u import ETMEZ.
 Y7  YASAK SÖZLÜK — oyuncuya görünen hiçbir metin sahte aciliyet ·
     sakinleştirme · süre satışı · referans IP sözlüğünden kelime taşımaz.
 Y8  SAF ÇEKİRDEK ÇALIŞIR — `SeferCekirdegi.swift` + sınav `xcrun swiftc` ile
     DERLENİR ve KOŞAR (çıkış 0). Statik regex değil davranış: "hasPrefix var
     mı" varlık sorgusudur, `return true` da onu geçer.
 Y9  DİL PARİTESİ + [K] — EN/TR anahtar kümeleri birebir; [K] damgaları iki
     dosyada da aynı ve TR'de EN kalır.
 Y10 HAREKET SÖZLEŞMESİ — her an ya `yok` ya `RDLMotion.<token>` (RDLMotion.swift'te
     `static let` olarak VAR) ya MEVCUT bir host; Reduce Motion hâli + yaşam
     döngüsü + kare bütçesi dolu; `repeatForever` YOK; ekran girişi başına
     ≤1 ceremony; ÖLÇÜLMEMİŞ geçiş URETILDI olamaz (ölçüm dosyası
     gösterilmeden PARK-OLCUM kalır); dayanak dosyası diskte VAR; host anları
     izole ses taşımaz; tap zone SIFIR TEMAS.
 Y11 UX — her dokunuş hedefi ≥44pt ve VoiceOver'a DÜĞME der; boş durum
     ilerleten aksiyon taşır; sahte aciliyet YOK; erken geri çağırma YOK.
 Y12 KOPYALANMAYANLAR — ≥6 kalem, her biri referanstaki hâl + gerekçe;
     sunucunun listesini KAPSAR.
 Y13 KAZANIM EĞRİSİ SAYILARI — getiri örnekleri sunucu formülünü YENİDEN
     ÜRETİR (taban×saat×kademe×seri×sıra / 10⁶), taban sunucu basamağından,
     tavan ≤ 15 × 12 saatlik pasif; pasif karşılaştırması tycoon sabitinden.
 VAKUM — 0 kalem / 0 dize / 0 an taranmışsa yeşil YALAN.

═══ ÖRTÜLER (yalnız mutasyon sınavı için — canlı koşumda YOK) ═════════════
  SEFER_ICERIK          JSON yolu
  SEFER_BEKLEYEN_DIZIN  iki .pending dosyasının dizini
  SEFER_SWIFT_KOK       Sefer klasörü + dış çağrı taraması için Swift kökü
                        (RDLMotion · UnvanMuhru · host tipleri DAİMA gerçek
                        ağaçtan okunur — onlar bu paketin değil kurumun dosyası)
  SEFER_SUNUCU          sunucu kökü
  SEFER_CANLI_DIZIN     Localization dizini (canlı tablolar)
Her örtü çıktıda `⚠ ÖRTÜ` satırıyla BASILIR; örtülü koşum kanonik koşum değildir.

═══ MUTASYON KANITI (tools/numbers/sefer_mutasyon.py → karne/sefer/) ═══════
  MA1  yollar[0] kanalsız kalır                          → 🔴 Y1
  MA1b yollar[0] karanlık kanala (SEASON) yaslanır       → 🔴 Y1
  MA2  sunucu kökü yok edilir                             → 🔴 Y2
  MA3  yalnız ayna: EN lore yeniden yazılır               → 🔴 Y3
  MA3b JSON iddiası "39 test" → "41 test"                 → 🔴 Y3
  MA4  KALIBRASYON_3 (kazanılan) brandCyan olur           → 🔴 Y4
  MA4b çekirdek kopyasında kart aksanı FFD700 (altın)     → 🔴 Y4
  MA5  PARK'ken `yuzey` atanır                            → 🔴 Y5
  MA5b klasör dışından çekirdeği çağıran sonda            → 🔴 Y5
  MA6  lfa_etkisi.combo = "+%5"                           → 🔴 Y6
  MA7  JSON+ayna birlikte: boş durum CTA'ya "HURRY"       → 🔴 Y7
  MA8  çekirdek kopyası: kapı her izi geçirir             → 🔴 Y8 (+Y4)
  MA9  TR'den bir anahtar silinir                         → 🔴 Y9
  MA10 hareket anı doğrudan withAnimation(.easeInOut)     → 🔴 Y10
  MA10b ölçülmemiş RDLMotion geçişi URETILDI yapılır      → 🔴 Y10
  MA11 dokunuş hedefi 32pt                                → 🔴 Y11
  MA12 bir kopyalanmayanın gerekçesi silinir              → 🔴 Y12
  MA13 tavan örneğinin toplamı 1 P1X şişirilir            → 🔴 Y13
  MA14 dize deseni körleştirilir (VAKUM)                  → 🔴 (yeşil DÖNMEMELİ)
  MK1  EN aynasına yorum + satır sırası değişir           → 🟢 KALMALI
  MK2  klasör dışı sondada YORUMDA withAnimation(          → 🟢 KALMALI
  MK3  JSON'a `_not` alanı eklenir, anahtar sırası değişir → 🟢 KALMALI
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from rdl_tokenlari import pro_hex as _pro_hex  # noqa: E402  (M1-B1 · tema-indeksli token çözücüsü)
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)
PAKET = KOK / "ContentPacks/sefer"
SINAV = KOK / "tools/sefer/sefer_cekirdek_sinav.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")

# Y1 — kalem taşıyan bölümler (hepsi `kanal` ZORUNLU).
KALEM_BOLUMLERI = ["mantralar", "yollar", "kalibrasyon", "slotlar", "yuzey_metinleri_ios"]
KARANLIK = ["SEASON", "VIP", "EVENTS", "FIGHTARENA", "CLASH", "QUESTS"]

# Y2 — kanal → [(dosya, ROL deseni)]. Varlık değil ROL aranır.
KANAL_KANITI = {
    "LFA_DROP": [
        ("src/features/lfa/lfa.socket.ts", r"resolveDrop\s*\(\s*userId"),
        ("src/features/lfa/lfa.drop.ts", r"(?:export\s+)?(?:async\s+)?function\s+resolveDrop\s*\(|export\s+const\s+resolveDrop\s*="),
        ("src/features/lfa/lfa.drop.ts", r"['\"]EARNED_DROP['\"]"),
        ("src/app.ts", r"app\.use\(\s*['\"]/lfa['\"]"),
    ],
    "EARNED_RANK": [
        ("src/workers/run-worker.ts", r"startLFALeaderboardRewardWorker\s*\(\s*\)"),
        ("src/workers/lfa-leaderboard-reward.worker.ts", r"acquisition:\s*['\"]EARNED_RANK['\"]"),
        ("src/app.ts", r"app\.use\(\s*['\"]/leaderboards['\"]"),
    ],
    "STREAK": [
        ("src/features/lfa/lfa.socket.ts", r"recordActivity\s*\("),
        ("src/features/mission/mission.progress.service.ts", r"\bcurrentStreak\b"),
    ],
    "QUANTUM_REFORGE": [
        ("src/features/refinement/refinement.service.ts", r"export\s+(?:const|async\s+function|function)\s+refineItem\b"),
        ("src/app.ts", r"app\.use\(\s*['\"]/refinement['\"]"),
    ],
    "ZINCIR": [
        ("prisma/schema.prisma", r"longestChainCount\s+Int"),
    ],
}
# Kanalı bayrak arkasına alacak anahtarlar — TAM ad (REFORGE_TRIAL_ENABLED ve
# STREAK_MILESTONES_ENABLED başka şeylerdir; alt-dize eşleşmesi yanlış alarmdır).
KANAL_BAYRAGI = re.compile(r"^(LFA|DROP|REFINEMENT|REFORGE|STREAK|LEADERBOARD|CHAIN|SEFER)_ENABLED$")

# Y3 — sunucu SEFER_METINLERI alan tabanı → Localizable anahtarı.
METIN_ESLEME = {
    "baslik": "sefer.title",
    "gonder": "sefer.send",
    "bedelBaslik": "sefer.cost.header",
    "satinAlinmisRet": "sefer.reject.bought",
    "bosDurum": "sefer.empty",
    "donusBaslik": "sefer.returned.title",
    "donusAlt": "sefer.returned.body",
    "kirilimKademe": "sefer.breakdown.tier",
    "kirilimSeri": "sefer.breakdown.streak",
    "kirilimSiralama": "sefer.breakdown.rank",
    "kirilimTaban": "sefer.breakdown.base",
    "donusSaati": "sefer.backAt",
    "kalibrasyonBaslik": "sefer.calibration.title",
    "kalibrasyonSayac": "sefer.calibration.counter",
    "kalibrasyonGoldRet": "sefer.calibration.goldReject",
}
YER_TUTUCU = {"{saat}": "%d", "{atilan}": "%d", "{hedef}": "%d"}

# Y5 — çekirdeğin dışarıdan çağrılabilir tipleri.
GATE_TIPLERI = re.compile(
    r"\b(SeferGonderimKapisi|SeferKirilimi|SeferKirilimDogrulama|SeferCarpanMetni|"
    r"SeferDonusKartiMetni|SeferDonusKarti|SeferDonusSaati)\b"
)

# Y6 — Sefer klasöründe YASAK temaslar (yorumlar ayıklanmış kodda).
KLASOR_YASAKLARI = [
    (r"\bwithAnimation\s*\(", "doğrudan withAnimation( — RDLMotion kapısını atlar"),
    (r"\brepeatForever\b", "repeatForever — sözleşme: yok"),
    (r"\bTimer\b", "Timer — geri sayım/yeniden çizim yasağı"),
    (r"\bTimelineView\b", "TimelineView — saniyede yeniden çizim yasağı"),
    (r"\basyncAfter\b", "asyncAfter — zamanlayıcıyla açılan tören yasağı"),
    (r"^\s*import\s+SwiftUI\b", "import SwiftUI — çekirdek SAF kalır"),
    (r"\.gesture\s*\(|onTapGesture|DragGesture|LFAMultiTouchSurface", "tap zone teması — iki revert emsali"),
    (r"TycoonViewModel|claimPassiveHarvest|previewPassiveHarvest|hesaplaBirikim", "pasif hasada temas — LFA pasifi DONUK"),
]
ALAN_ADI_YASAGI = re.compile(r"gold|price|fiyat|sku|speed|hizland|hızland|jeton|boost", re.I)

# Y7 — yasak sözlükler (oyuncuya görünen metin).
ACILIYET = [
    "last chance", "son şans", "son sans", "hurry", "acele",
    "expires", "süre doluyor", "sure doluyor", "geri sayım", "geri sayim",
    "only today", "sadece bugün", "sadece bugun", "time is running out",
    "kalan süre", "kalan sure", "don't miss", "kaçırma", "kacirma",
    "countdown", "time left", "remaining time", "kalan zaman", "ends in",
]
SAKINLESTIRME = [
    "don't worry", "dont worry", "no pressure", "take it easy", "no rush", "relax",
    "it's okay", "its okay", "endişelenme", "endiselenme", "merak etme",
    "acelesi yok", "sorun değil", "sorun degil", "rahat ol", "üzülme", "uzulme",
]
SURE_SATISI = [
    "speed up", "speed-up", "speedup", "skip the wait", "finish now", "instant finish",
    "hemen bitir", "hızlandır", "hizlandir", "süreyi kısalt", "sureyi kisalt",
    r"\bbuy\b", r"\bpurchase\b", r"\bsatın al\b", r"\bsatin al\b", "extra slot", "ek slot",
]
REFERANS_IP = [
    "punching bag", "rowing machine", "wine barrel", "online training", "roller training",
    "resident", "mercenary", "shadaloo", "battle acceleration", "idle gains",
    "speed-up items", "top picks", "fighting vip", "mastery",
]

# Y10 — izinli hareket token'ları.
HOST_TIPLERI = {
    "host:AchievementCelebrationHost": r"\bstruct\s+AchievementCelebrationHost\b",
    "host:BalanceDeltaWatcher→RealizePop": r"\bstruct\s+BalanceDeltaWatcher\b",
}

DIZE_DESENI = re.compile(
    r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;'
)
# ⚠ SATIR BAŞINDAKİ BLOK YORUMU BİR YORUM DEĞİL BİR MÜHÜRDÜR:
#   `/* [K] */ "sefer.mantra" = "…";` biçimi bu depoda [K] damgasının kanonik
#   yazımıdır (emsal: Kunye.strings · RecordHall.strings) ve NSBundle onu
#   CANLI okur. Desen onu atlamazsa mühürlü satır "yok" sanılır — ilk yazımda
#   tam bu oldu ve üç mantra kayıp göründü.
CANLI_DIZE = re.compile(
    r'^\s*(?:/\*[^\n]*?\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;')


# ─── yardımcılar ─────────────────────────────────────────────────────────────

def ortu(ad, varsayilan):
    v = os.environ.get(ad)
    if v:
        print(f"⚠ ÖRTÜ {ad}={v}")
        return Path(v)
    return varsayilan


def coz(s):
    return s.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")


def dizeleri_oku(yol):
    tablo = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            tablo[m.group("anahtar")] = (coz(m.group("deger")), m.group("muhur") is not None)
    return tablo


def yorumsuz_swift(kaynak):
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(s for s in kaynak.splitlines() if not s.lstrip().startswith("//"))


def yorumsuz_ts(kaynak):
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(s for s in kaynak.splitlines() if not s.lstrip().startswith("//"))


def oku(yol):
    return yol.read_text(encoding="utf-8", errors="replace")


def ts_blok(govde, ad):
    """`export const AD = …` gövdesini `as const;`ye kadar döndürür (yoksa None)."""
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\b[^=]*=\s*", govde)
    if not m:
        return None
    son = govde.find("as const;", m.end())
    if son < 0:
        return None
    return govde[m.end():son]


def ts_alanlar(metin):
    """`ad: 'değer'` · `ad: "değer"` · `ad: 250_000` çiftleri → sözlük."""
    alanlar = {}
    for m in re.finditer(r"(\w+)\s*:\s*(?:'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\"|(-?[0-9_]+)\b)", metin, re.S):
        ad = m.group(1)
        if m.group(4) is not None:
            alanlar[ad] = int(m.group(4).replace("_", ""))
        else:
            alanlar[ad] = (m.group(2) if m.group(2) is not None else m.group(3)).replace("\\'", "'")
    return alanlar


def ts_nesneler(blok):
    return [ts_alanlar(m.group(1)) for m in re.finditer(r"\{([^{}]*)\}", blok)]


def yer_tutucu(s):
    for a, b in YER_TUTUCU.items():
        s = s.replace(a, b)
    return s


def sunucu_kaynagi_oku(kok):
    """sefer.icerik.ts → yapılandırılmış sözlük. Eksik blok → hata listesi."""
    govde = yorumsuz_ts(oku(kok / "src/features/sefer/sefer.icerik.ts"))
    hatalar = []
    k = {}
    for ad, coklu in (("CANLI_KANALLAR", False), ("KARANLIK_KANALLAR", False), ("SEFER_KIMLIK", False),
                      ("SEFER_PENCERELERI", True), ("KALIBRASYON_BASAMAKLARI", True), ("SEFER_SLOTLARI", True),
                      ("SEFER_METINLERI", False), ("KOPYALANMAYANLAR", True), ("SEFER_COGUL", False)):
        blok = ts_blok(govde, ad)
        if blok is None:
            hatalar.append(f"sunucu kaynağında `{ad}` bloğu YOK")
            continue
        if ad in ("CANLI_KANALLAR", "KARANLIK_KANALLAR"):
            k[ad] = re.findall(r"'([A-Z_]+)'", blok)
        elif coklu:
            k[ad] = ts_nesneler(blok)
        else:
            k[ad] = ts_alanlar(blok)
    return k, hatalar


# Y3 · SERVER'DAN ÖNCE İNEN (iOS Blok 336, orkestra 10-16; 317/319 kalıbı): ayna
# satırı Server'ın İLERİ dalındaki metni taşır (Server 318 2bd2c66a `sefer.icerik.ts:357`
# bosDurumTr düz ' — KARAR 91; RN 334 aynı bayt), dalın Server kökü henüz kıvrık ’.
# Kök bu metni yazınca 🔴 «SERVER İNDİ — istisnayı sil»; ayna bu bayttan saparsa Y3.
SERVER_ONCE = {
    ("TR", "sefer.empty"): "Sefere yollayacak parça yok. Yol yalnız kazandığını alır: "
                           "LFA'da düşen ya da günlük tablonun ödediği bir parça.",
}


def beklenen_ayna(k, veri):
    """Sunucu + JSON iOS ekleri → anahtar → (EN, TR, [K])."""
    bek = {}
    kim = k["SEFER_KIMLIK"]
    bek["sefer.title"] = (kim.get("en"), kim.get("tr"), False)
    for alan, anahtar in (("mantra", "sefer.mantra"), ("bedelMantra", "sefer.mantra.cost"),
                          ("kalibrasyonMantra", "sefer.mantra.calibration")):
        bek[anahtar] = (kim.get(alan), kim.get(alan), True)
    for p in k["SEFER_PENCERELERI"]:
        bek[f"sefer.road.{p['kod']}.name"] = (p.get("en"), p.get("tr"), False)
        bek[f"sefer.road.{p['kod']}.lore"] = (p.get("loreEn"), p.get("loreTr"), False)
    for b in k["KALIBRASYON_BASAMAKLARI"]:
        bek[f"sefer.calibration.{b['kod']}.name"] = (b.get("en"), b.get("tr"), False)
        bek[f"sefer.calibration.{b['kod']}.lore"] = (b.get("loreEn"), b.get("loreTr"), False)
    for s in k["SEFER_SLOTLARI"]:
        bek[f"sefer.slot.{s['sira']}.name"] = (s.get("en"), s.get("tr"), False)
        bek[f"sefer.slot.{s['sira']}.opens"] = (s.get("acilisEn"), s.get("acilisTr"), False)
    eslenmemis = []
    for alan, deger in k["SEFER_METINLERI"].items():
        if not alan.endswith("En"):
            continue
        taban = alan[:-2]
        # Blok 178 · Server 166 `SEFER_COGUL`: `<alan>Bir{En,Tr}` çoğulun `one` biçimidir;
        # aynası `Sefer.stringsdict` (ayna_178_guard C3), `.strings` satırı `other` kalır.
        if taban.endswith("Bir") and taban[:-3] in k.get("SEFER_COGUL", {}) and taban[:-3] in METIN_ESLEME:
            continue
        if taban not in METIN_ESLEME:
            eslenmemis.append(alan)
            continue
        bek[METIN_ESLEME[taban]] = (yer_tutucu(deger), yer_tutucu(k["SEFER_METINLERI"].get(taban + "Tr", "")), False)
    for m in veri.get("yuzey_metinleri_ios", []):
        bek[m.get("id")] = (m.get("EN"), m.get("TR"), False)
    return bek, eslenmemis


# ─── koşu ────────────────────────────────────────────────────────────────────

def kosu():
    ihlaller = []
    sayac = {"kalem": 0, "dize": 0, "an": 0, "swift": 0, "dis_cagri": 0, "swiftc_sn": None}

    icerik = ortu("SEFER_ICERIK", PAKET / "sefer-icerik.json")
    bekleyen = ortu("SEFER_BEKLEYEN_DIZIN", PAKET)
    swift_kok = ortu("SEFER_SWIFT_KOK", KOK / "CryptoHighway")
    canli_dizin = ortu("SEFER_CANLI_DIZIN", KOK / "CryptoHighway/Localization")
    sunucu_ortu = os.environ.get("SEFER_SUNUCU")
    if sunucu_ortu:
        print(f"⚠ ÖRTÜ SEFER_SUNUCU={sunucu_ortu}")
    EN, TR = bekleyen / "Sefer.en.strings.pending", bekleyen / "Sefer.tr.strings.pending"
    sefer_dizin = swift_kok / "Components/LFAGame/Sefer"
    cekirdek = sefer_dizin / "SeferCekirdegi.swift"
    gercek_agac = KOK / "CryptoHighway"   # kurum dosyaları DAİMA buradan

    if not icerik.exists():
        return [f"Y0 · içerik dosyası YOK: {icerik}"], sayac
    try:
        veri = json.loads(oku(icerik))
    except ValueError as e:
        return [f"Y0 · içerik JSON çözümlenemedi: {e}"], sayac

    kanal_kumesi = {a for a in veri.get("_kanal_kumesi", {}) if a != "aciklama"}
    durum = str(veri.get("durum", ""))
    parkli = durum.startswith("PARK")

    def kalemler():
        for bolum in KALEM_BOLUMLERI:
            for i, kalem in enumerate(veri.get(bolum, [])):
                yield bolum, kalem.get("id") or kalem.get("kod") or f"{bolum}[{i}]", kalem

    # ── Y1 · KANALSIZ İÇERİK YOK ──────────────────────────────────────────
    for bolum, etiket, kalem in kalemler():
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")
        if kanal and any(kanal.upper().startswith(kk) for kk in KARANLIK):
            ihlaller.append(f"Y1 · {bolum}/{etiket}: KARANLIK kanala yaslanmış — '{kanal}' bayrak arkasında doğar")
    for kk in KARANLIK:
        if any(a.upper().startswith(kk) for a in kanal_kumesi):
            ihlaller.append(f"Y1 · kanal kümesinde karanlık ad: {kk}")

    # ── Y2 · KANAL CANLI (sunucu, rol sorgusu, çok-aday kök) ──────────────
    adaylar = [Path(sunucu_ortu)] if sunucu_ortu else list(SUNUCU_ADAYLARI)
    adaylar = [a for a in adaylar if (a / "src/features/sefer/sefer.icerik.ts").exists() and (a / "src/app.ts").exists()]
    kok = adaylar[0] if adaylar else None
    k = None
    if kok is None:
        ihlaller.append("Y2 · sunucu deposu (sefer.icerik.ts taşıyan) BULUNAMADI — kanal kanıtı ve ayna OKUNAMADI; bakılmayan yer yeşil sayılmaz")
    else:
        sayac["sunucu"] = kok.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        for kanal in sorted(kanal_kumesi):
            if kanal not in KANAL_KANITI:
                ihlaller.append(f"Y2 · '{kanal}' kanalının kanıt reçetesi YOK")
                continue
            for dosya, desen in KANAL_KANITI[kanal]:
                hedef = kok / dosya
                if not hedef.exists():
                    ihlaller.append(f"Y2 · '{kanal}': kanıt dosyası yok — {dosya}")
                elif not re.search(desen, yorumsuz_ts(oku(hedef)), re.M):
                    ihlaller.append(f"Y2 · '{kanal}': ROL bulunamadı — {dosya} içinde /{desen}/")
        bayrak = kok / "src/features/configuration/feature-flag.service.ts"
        if not bayrak.exists():
            ihlaller.append("Y2 · feature-flag.service.ts yok — bayraksızlık KANITLANAMADI")
        else:
            govde = oku(bayrak)
            b0, b1 = govde.find("PHASE_FLAG_SEED"), govde.find("export function rolloutBucket")
            anahtarlar = re.findall(r"key:\s*'([A-Z_0-9]+)'", govde[b0:b1] if 0 <= b0 < b1 else govde)
            if len(anahtarlar) < 5:
                ihlaller.append("Y2 · faz bayrağı tohumu okunamadı (kapsam <5) — bayraksızlık KANITLANAMADI")
            for a in anahtarlar:
                if KANAL_BAYRAGI.match(a):
                    ihlaller.append(f"Y2 · kanal bayrak arkasına girmiş: {a}")
        k, hatalar = sunucu_kaynagi_oku(kok)
        for h in hatalar:
            ihlaller.append(f"Y3 · {h}")
        if hatalar:
            k = None

    # ── disk aynası ───────────────────────────────────────────────────────
    disk = {}
    for etiket, yol in (("EN", EN), ("TR", TR)):
        if not yol.exists():
            ihlaller.append(f"Y9 · ayna dosyası YOK: {yol}")
            continue
        disk[etiket] = dizeleri_oku(yol)
        sayac["dize"] += len(disk[etiket])

    # ── Y3 · AYNA ≡ SUNUCU ────────────────────────────────────────────────
    if k is not None:
        if list(k["CANLI_KANALLAR"]) != sorted(k["CANLI_KANALLAR"]) and set(k["CANLI_KANALLAR"]) != kanal_kumesi:
            pass
        if set(k["CANLI_KANALLAR"]) != kanal_kumesi:
            ihlaller.append(f"Y3 · kanal kümesi sunucu CANLI_KANALLAR ile AYRIŞIYOR: json={sorted(kanal_kumesi)} sunucu={sorted(k['CANLI_KANALLAR'])}")
        kim = k["SEFER_KIMLIK"]
        if veri.get("ad_EN") != kim.get("en") or veri.get("ad_TR") != kim.get("tr"):
            ihlaller.append("Y3 · sistem adı (ad_EN/ad_TR) sunucu SEFER_KIMLIK ile ayrışıyor")
        for m in veri.get("mantralar", []):
            alan = str(m.get("sunucu_alani", "")).split(".")[-1]
            if kim.get(alan) != m.get("EN"):
                ihlaller.append(f"Y3 · mantra {m.get('id')}: JSON EN sunucu SEFER_KIMLIK.{alan} ile ayrışıyor")
        # yollar
        sun_yollar = {p["kod"]: p for p in k["SEFER_PENCERELERI"]}
        js_yollar = {y.get("kod"): y for y in veri.get("yollar", [])}
        if set(sun_yollar) != set(js_yollar):
            ihlaller.append(f"Y3 · yol kümesi ayrışıyor: json={sorted(js_yollar)} sunucu={sorted(sun_yollar)}")
        for kod in sorted(set(sun_yollar) & set(js_yollar)):
            s, j = sun_yollar[kod], js_yollar[kod]
            for sa, ja in (("en", "ad_EN"), ("tr", "ad_TR"), ("saat", "saat"), ("acilisSeriGunu", "acilisSeriGunu"),
                           ("loreEn", "lore_EN"), ("loreTr", "lore_TR")):
                if s.get(sa) != j.get(ja):
                    ihlaller.append(f"Y3 · yol {kod}.{ja} sunucudan SAPMIŞ ({j.get(ja)!r} ≠ {s.get(sa)!r})")
        # kalibrasyon
        sun_kal = {b["kod"]: b for b in k["KALIBRASYON_BASAMAKLARI"]}
        js_kal = {b.get("kod"): b for b in veri.get("kalibrasyon", [])}
        if set(sun_kal) != set(js_kal):
            ihlaller.append(f"Y3 · kalibrasyon kümesi ayrışıyor: json={sorted(js_kal)} sunucu={sorted(sun_kal)}")
        for kod in sorted(set(sun_kal) & set(js_kal)):
            s, j = sun_kal[kod], js_kal[kod]
            for sa, ja in (("basamak", "basamak"), ("en", "ad_EN"), ("tr", "ad_TR"), ("saatlikP1x", "saatlikP1x"),
                           ("bedelP1x", "bedelP1x"), ("zincirHedefi", "zincirHedefi"), ("loreEn", "lore_EN"), ("loreTr", "lore_TR")):
                if s.get(sa) != j.get(ja):
                    ihlaller.append(f"Y3 · kalibrasyon {kod}.{ja} sunucudan SAPMIŞ ({j.get(ja)!r} ≠ {s.get(sa)!r})")
        # slotlar
        sun_slot = {s["kod"]: s for s in k["SEFER_SLOTLARI"]}
        js_slot = {s.get("kod"): s for s in veri.get("slotlar", [])}
        if set(sun_slot) != set(js_slot):
            ihlaller.append(f"Y3 · slot kümesi ayrışıyor: json={sorted(js_slot)} sunucu={sorted(sun_slot)}")
        for kod in sorted(set(sun_slot) & set(js_slot)):
            s, j = sun_slot[kod], js_slot[kod]
            for sa, ja in (("sira", "sira"), ("en", "ad_EN"), ("tr", "ad_TR"), ("acilisEn", "acilis_EN"), ("acilisTr", "acilis_TR")):
                if s.get(sa) != j.get(ja):
                    ihlaller.append(f"Y3 · slot {kod}.{ja} sunucudan SAPMIŞ ({j.get(ja)!r} ≠ {s.get(sa)!r})")
        # dize aynası
        bek, eslenmemis = beklenen_ayna(k, veri)
        once_gorulen = set()
        for alan in eslenmemis:
            ihlaller.append(f"Y3 · sunucu metni aynada EŞLENMEMİŞ: SEFER_METINLERI.{alan} — yeni metin aynaya girmeden yaşayamaz")
        for anahtar, (en_b, tr_b, muhur_b) in sorted(bek.items()):
            if anahtar not in disk.get("EN", {}) and anahtar not in disk.get("TR", {}):
                ihlaller.append(f"Y3 · sunucuda var, aynada YOK — {anahtar}")
                continue
            for etiket, beklenen in (("EN", en_b), ("TR", tr_b)):
                if anahtar in disk.get(etiket, {}):
                    d, m = disk[etiket][anahtar]
                    once = SERVER_ONCE.get((etiket, anahtar))
                    if once is not None:
                        once_gorulen.add((etiket, anahtar))
                        if beklenen == once:
                            ihlaller.append(f"Y3 · SERVER İNDİ — {etiket} {anahtar} sunucuda da düzeldi; SERVER_ONCE istisnasını sil")
                        elif d == once:
                            continue
                        elif d == beklenen:
                            ihlaller.append(f"Y3 · SERVER_ONCE {etiket} {anahtar}: ayna hâlâ kök metninde — "
                                            f"Server'ın ileri metni yazılmalı ya da istisna silinmeli")
                    if d != beklenen:
                        ihlaller.append(f"Y3 · {etiket}: ayna sunucudan SAPMIŞ — {anahtar} ({d!r} ≠ {beklenen!r})")
                    if m != muhur_b:
                        ihlaller.append(f"Y3 · {etiket}: {anahtar} [K] işareti kaynağa göre {'eksik' if muhur_b else 'fazla'}")
        for etiket, anahtar in sorted(set(SERVER_ONCE) - once_gorulen):
            ihlaller.append(f"Y3 · SERVER_ONCE istisnası bayat: {etiket} {anahtar} aynada/sunucuda yok — sil")
        for etiket in ("EN", "TR"):
            for fazla in sorted(set(disk.get(etiket, {})) - set(bek)):
                ihlaller.append(f"Y3 · {etiket}: aynada SAHİPSİZ anahtar — {fazla} (ne sunucuda ne yuzey_metinleri_ios'ta)")
        # kopyalanmayanlar ⊇ sunucu
        sun_kop = {c.get("kod") for c in k["KOPYALANMAYANLAR"]}
        js_kop = {c.get("kod") for c in veri.get("kopyalanmayanlar", [])}
        for eksik in sorted(sun_kop - js_kop):
            ihlaller.append(f"Y3 · sunucu KOPYALANMAYANLAR kalemi JSON'da YOK: {eksik}")
        # Y3b · iddia ≡ kanıt
        tk = veri.get("tek_kaynak", {})
        for alan in ("sunucu_icerik", "sunucu_kural"):
            yol = tk.get(alan, "")
            if not yol or not (kok / yol).exists():
                ihlaller.append(f"Y3 · tek_kaynak.{alan} sunucuda YOK: {yol}")
        nobet_iddia = str(tk.get("sunucu_nobet", ""))
        m_test = re.search(r"(\d+)\s*test", nobet_iddia)
        m_yasa = re.search(r"(\d+)\s*yasa", nobet_iddia)
        m_yol = re.search(r"(tests/\S+\.test\.ts)", nobet_iddia)
        if not (m_test and m_yasa and m_yol):
            ihlaller.append("Y3 · tek_kaynak.sunucu_nobet iddiası sayılabilir değil (yol · N test · N yasa gerekir)")
        else:
            tdosya = kok / m_yol.group(1)
            if not tdosya.exists():
                ihlaller.append(f"Y3 · iddia edilen sunucu nöbeti YOK: {m_yol.group(1)}")
            else:
                tg = oku(tdosya)
                test_sayisi = len(re.findall(r"^\s*(?:it|test)\(", tg, re.M))
                yasa_sayisi = len(set(re.findall(r"^\s*\*\s+S(\d+)b?\s", tg, re.M)))
                if test_sayisi != int(m_test.group(1)):
                    ihlaller.append(f"Y3 · iddia '{m_test.group(1)} test' ≠ sayılan {test_sayisi}")
                if yasa_sayisi != int(m_yasa.group(1)):
                    ihlaller.append(f"Y3 · iddia '{m_yasa.group(1)} yasa' ≠ sayılan {yasa_sayisi}")
        mut_iddia = str(tk.get("sunucu_mutasyon", ""))
        m_mut = re.search(r"(\d+)\s*mutasyon\s*kırmızı\s*·\s*(\d+)\s*kontrol\s*yeşil", mut_iddia)
        m_sonuc = re.search(r"(sefer-mutasyon-sonuc-[\d-]+\.txt)", mut_iddia)
        if not (m_mut and m_sonuc):
            ihlaller.append("Y3 · tek_kaynak.sunucu_mutasyon iddiası sayılabilir değil")
        else:
            sdosya = kok / "tools/sefer" / m_sonuc.group(1)
            if not sdosya.exists():
                ihlaller.append(f"Y3 · iddia edilen mutasyon defteri YOK: {m_sonuc.group(1)}")
            else:
                sg = oku(sdosya)
                kirmizi = len(re.findall(r"beklenen:\s*KIRMIZI\s*·\s*✓", sg))
                yesil = len(re.findall(r"beklenen:\s*YEŞİL\s*·\s*✓", sg))
                if kirmizi != int(m_mut.group(1)) or yesil != int(m_mut.group(2)):
                    ihlaller.append(f"Y3 · mutasyon iddiası ({m_mut.group(1)} kırmızı · {m_mut.group(2)} kontrol) ≠ defter ({kirmizi} · {yesil})")
                if "TÜM MUTASYONLAR KANITLI" not in sg:
                    ihlaller.append("Y3 · sunucu mutasyon defteri 'TÜM MUTASYONLAR KANITLI' demiyor")
        kaynak_ornek = str(veri.get("kazanim_egrisi", {}).get("getiri_ornekleri_kaynak", ""))
        m_ornek = re.search(r"(tools/\S+\.ts)", kaynak_ornek)
        if not m_ornek or not (kok / m_ornek.group(1)).exists():
            ihlaller.append(f"Y3 · getiri örneklerinin kaynağı sunucuda YOK: {kaynak_ornek!r}")

    # ── Y4 · YALNIZ KAZANILMIŞ · KAZANILAN ≠ SATIN ALINAN ────────────────
    gd = veri.get("gorsel_dil", {})
    if gd.get("kazanilan_token") != "brandGold" or gd.get("notr_token") != "brandMuted":
        ihlaller.append("Y4 · gorsel_dil: kazanılan=brandGold · nötr=brandMuted sözleşmesi bozuk")
    if not gd.get("brandGold_nerede") or not gd.get("brandGold_nerede_DEGIL"):
        ihlaller.append("Y4 · gorsel_dil: brandGold'un NEREDE ve NEREDE DEĞİL listeleri boş")
    for bolum, etiket, kalem in kalemler():
        edinim, token = kalem.get("edinim"), kalem.get("token")
        if edinim is None or token is None:
            continue
        if edinim == "satin-alinan":
            ihlaller.append(f"Y4 · {bolum}/{etiket}: bu sistemde `satin-alinan` edinim YASAK")
        if edinim == "kazanilan" and token != "brandGold":
            ihlaller.append(f"Y4 · {bolum}/{etiket}: kazanılan kalem brandGold DEĞİL ('{token}')")
        if edinim != "kazanilan" and token == "brandGold":
            ihlaller.append(f"Y4 · {bolum}/{etiket}: kazanılmayan kalem brandGold TAŞIYOR")
        if kalem.get("kilitli_token") == "brandGold":
            ihlaller.append(f"Y4 · {bolum}/{etiket}: kilitli hâl altın taşıyor")
    if kok is not None:
        kz = kok / "src/features/user/item/kazanim.ts"
        if not kz.exists() or "startsWith('EARNED_')" not in yorumsuz_ts(oku(kz)):
            ihlaller.append("Y4 · sunucu kazanim.ts `startsWith('EARNED_')` kapısı okunamadı — kafes tek kaynak DEĞİL")
    if cekirdek.exists():
        ckod = yorumsuz_swift(oku(cekirdek))
        if 'hasPrefix("EARNED_")' not in ckod:
            ihlaller.append("Y4 · çekirdek kapısı `hasPrefix(\"EARNED_\")` değil — sunucu kafesinin aynası bozuk")
        # Çekirdek HEX taşımaz (kanon_hex_guard) — TOKEN taşır; token JSON ile aynı, altın DEĞİL.
        m_tok = re.search(r'mekanikAksanToken\s*=\s*"(\w+)"', ckod)
        if not m_tok:
            ihlaller.append("Y4 · çekirdekte `mekanikAksanToken` yok — kart aksanı sözleşmesiz")
        else:
            if m_tok.group(1) != str(gd.get("mekanik_token", "")):
                ihlaller.append(f"Y4 · kart aksanı token '{m_tok.group(1)}' ≠ gorsel_dil.mekanik_token '{gd.get('mekanik_token')}'")
            if m_tok.group(1) == str(gd.get("kazanilan_token", "brandGold")):
                ihlaller.append("Y4 · dönüş kartı ALTIN token taşıyor — kart bir kanıt rozeti değildir")
        if re.search(r'"[0-9A-Fa-f]{6}"', ckod):
            ihlaller.append("Y4 · çekirdekte ham hex literal'i — renk TOKEN'dan gelir, Color.swift dışında hex yaşamaz")
    # JSON'daki hex'ler Color.swift KANONUNA bağlı — iki kaynak sessizce ayrışamaz.
    renk = gercek_agac / "Extensions&Enums/Color.swift"
    if not renk.exists():
        ihlaller.append("Y4 · Color.swift YOK — kanon hex okunamadı")
    else:
        rkod = oku(renk)
        for json_alan, token_alan in (("mekanik_hex", "mekanik_token"), ("kazanilan_hex", "kazanilan_token"), ("notr_hex", "notr_token")):
            token = str(gd.get(token_alan, ""))
            # M1-B1 (2026-09-21): tema-indeksli token'ın şekli `static let`
            # değil; hex'i ortak çözücü verir (Pro = bugünkü görünüm).
            kanon = _pro_hex(token + "Hex") or _pro_hex(token)
            if not kanon:
                ihlaller.append(f"Y4 · Color.swift'te `{token}Hex` kanonu yok — gorsel_dil.{token_alan} token'ı palet dışı")
            elif kanon != str(gd.get(json_alan, "")).upper():
                ihlaller.append(f"Y4 · gorsel_dil.{json_alan}={gd.get(json_alan)} ≠ Color.swift {token}Hex={kanon} — iki kaynak ayrışıyor")
        if "isMilestone: false" not in ckod:
            ihlaller.append("Y4 · dönüş kartı isMilestone:false değil — sefer kilometre taşı değildir")
    um = gercek_agac / "Components/LeaderBoard/UnvanMuhru.swift"
    if not um.exists():
        ihlaller.append("Y4 · UnvanMuhru.swift YOK — altın sözlüğü okunamadı")
    else:
        ukod = yorumsuz_swift(oku(um))
        if not re.search(r"static\s+let\s+kazanilmisDolgu\s*=\s*Color\.brandGold", ukod):
            ihlaller.append("Y4 · UnvanMuhruDili.kazanilmisDolgu brandGold değil")
        for s in ukod.splitlines():
            if "notr" in s and "brandGold" in s:
                ihlaller.append(f"Y4 · UnvanMuhruDili nötr alanı altın taşıyor: {s.strip()[:80]}")

    # ── Y5 · PARK ≡ MÜHÜR ≡ ÇAĞRI ────────────────────────────────────────
    yuzey = veri.get("yuzey")
    if parkli and yuzey is not None:
        ihlaller.append(f"Y5 · durum {durum} ama yüzeye bağlı ('{yuzey}') — ölü varış")
    if not parkli and yuzey is None:
        ihlaller.append(f"Y5 · durum {durum} ama yüzeyi yok — sahipsiz sistem")
    if parkli and durum not in veri.get("park_gerekceleri", {}):
        ihlaller.append(f"Y5 · park_gerekceleri içinde `{durum}` gerekçesi YOK")
    disaridan, literal = [], []
    if swift_kok.exists():
        for swift in swift_kok.rglob("*.swift"):
            if sefer_dizin in swift.parents:
                continue
            kod = yorumsuz_swift(oku(swift))
            if GATE_TIPLERI.search(kod):
                disaridan.append(swift.relative_to(swift_kok).as_posix())
            if '"sefer.' in kod:
                literal.append(swift.relative_to(swift_kok).as_posix())
    else:
        ihlaller.append(f"Y5 · Swift kökü YOK: {swift_kok}")
    sayac["dis_cagri"] = len(disaridan)
    if parkli and disaridan:
        ihlaller.append(f"Y5 · {durum} ama çekirdek klasör DIŞINDAN {len(disaridan)} yerde çağrılıyor: {', '.join(disaridan[:3])}")
    if not parkli and not disaridan:
        ihlaller.append(f"Y5 · {durum} ama çekirdeği kimse çağırmıyor — ölü kapı mühürsüz")
    if parkli and literal:
        ihlaller.append(f"Y5 · {durum} ama `\"sefer.` anahtarı klasör dışında kullanılıyor: {', '.join(literal[:3])} — ham anahtar basılır")
    if not cekirdek.exists():
        ihlaller.append(f"Y5 · çekirdek YOK: {cekirdek}")
    else:
        cg = oku(cekirdek)
        if parkli and durum not in cg:
            ihlaller.append(f"Y5 · çekirdek `{durum}` işaretini taşımıyor — mühür ile JSON ayrışıyor")
        if not parkli and "🅿 PARK" in cg:
            ihlaller.append("Y5 · sistem canlı ama çekirdekte bayat PARK işareti duruyor")
    # 🔴 CANLI TABLO `Sefer.strings` (2026-09-12). `Localizable.strings` iki
    #    dilde de kardeş hatların elinde ve orada kapışan iki hattan kaybeden
    #    SESSİZ oluyor (26 anahtar iz bırakmadan kayboldu). O günden beri her
    #    yüzey KENDİ tablosunu taşıyor. Yasa gevşemedi — bakılan dosya değişti;
    #    dizelerin CANLI olması ve EN/TR birebir eşleşmesi hâlâ şart.
    for dil in ("en", "tr"):
        canli = canli_dizin / f"{dil}.lproj/Sefer.strings"
        eski_tablo = canli_dizin / f"{dil}.lproj/Localizable.strings"
        if not canli.exists():
            ihlaller.append(f"Y5 · canlı {dil.upper()} tablosu YOK: {canli}")
            continue
        # İKİ TABLO İKİ GERÇEK: `sefer.` anahtarı Localizable'da DOĞMAMALI.
        if eski_tablo.exists():
            for satir in oku(eski_tablo).splitlines():
                m = CANLI_DIZE.match(satir)
                if m and m.group("anahtar").startswith("sefer."):
                    ihlaller.append(
                        f"Y5 · `sefer.` anahtarı Localizable.strings ({dil.upper()}) içinde "
                        "de var — iki tablo iki gerçek demektir")
                    break
        canli_sefer = {}
        for satir in oku(canli).splitlines():
            m = CANLI_DIZE.match(satir)
            if m and m.group("anahtar").startswith("sefer."):
                canli_sefer[m.group("anahtar")] = coz(m.group("deger"))
        if parkli and canli_sefer:
            ihlaller.append(f"Y5 · {durum} ama canlı {dil.upper()} tablosunda {len(canli_sefer)} `sefer.` anahtarı var — bekleyen blok erken inmiş")
        if not parkli:
            bizim = disk.get(dil.upper(), {})
            for a, (d, _) in bizim.items():
                if canli_sefer.get(a) != d:
                    ihlaller.append(f"Y5 · canlı {dil.upper()} tablosunda {a} yok ya da farklı")

    # ── Y6 · LFA DONUK ────────────────────────────────────────────────────
    le = veri.get("lfa_etkisi", {})
    for alan in ("skor", "combo", "drop", "siralama", "pasif_formul", "tap_zone_gesture"):
        if le.get(alan) != "yok":
            ihlaller.append(f"Y6 · lfa_etkisi.{alan}='{le.get(alan)}' — sefer LFA'ya DOKUNAMAZ")
    if "MAX_OFFLINE_HOURS = 12" not in str(le.get("pasif_tavan", "")):
        ihlaller.append("Y6 · lfa_etkisi.pasif_tavan 'MAX_OFFLINE_HOURS = 12' demiyor")
    for bolum in ("yollar", "kalibrasyon", "slotlar"):
        for kalem in veri.get(bolum, []):
            if kalem.get("satis") != "satilmaz":
                ihlaller.append(f"Y6 · {bolum}/{kalem.get('kod')}: satis='{kalem.get('satis')}' — hiçbir kalem satılmaz")
            for alan in kalem:
                if ALAN_ADI_YASAGI.search(alan):
                    ihlaller.append(f"Y6 · {bolum}/{kalem.get('kod')}: alan adı '{alan}' — mekanikte fiyat/altın/hızlandırma alanı doğamaz")
    saatler = [y.get("saat", 0) for y in veri.get("yollar", [])]
    en_uzun = max(saatler) if saatler else 0
    if kok is not None:
        ty = kok / "src/features/v3-tycoon/tycoon.service.ts"
        he = kok / "src/features/sefer/sefer.hesap.ts"
        m_max = re.search(r"const\s+MAX_OFFLINE_HOURS\s*=\s*(\d+)", oku(ty)) if ty.exists() else None
        m_tav = re.search(r"SEFER_TAVAN_SAAT\s*=\s*(\d+)", oku(he)) if he.exists() else None
        if not m_max or not m_tav:
            ihlaller.append("Y6 · tycoon MAX_OFFLINE_HOURS / hesap SEFER_TAVAN_SAAT okunamadı")
        else:
            if not (en_uzun == int(m_max.group(1)) == int(m_tav.group(1))):
                ihlaller.append(f"Y6 · tavan ayrışıyor: en uzun yol {en_uzun}h · tycoon {m_max.group(1)} · hesap {m_tav.group(1)}")
        if he.exists() and re.search(r"^\s*import\b.*v3-tycoon", yorumsuz_ts(oku(he)), re.M):
            ihlaller.append("Y6 · sefer.hesap.ts tycoon'u import ediyor — pasif formülüne temas")
    if sefer_dizin.exists():
        for swift in sorted(sefer_dizin.glob("*.swift")):
            sayac["swift"] += 1
            kod = yorumsuz_swift(oku(swift))
            for desen, aciklama in KLASOR_YASAKLARI:
                if re.search(desen, kod, re.M):
                    ihlaller.append(f"Y6 · {swift.name}: {aciklama}")
    else:
        ihlaller.append(f"Y6 · Sefer klasörü YOK: {sefer_dizin}")
    if "SIFIR TEMAS" not in str(veri.get("hareket", {}).get("tap_zone", "")):
        ihlaller.append("Y6 · hareket.tap_zone 'SIFIR TEMAS' demiyor")

    # ── Y7 · YASAK SÖZLÜK (oyuncuya görünen metin) ────────────────────────
    gorunen = []
    for etiket in ("EN", "TR"):
        for a, (d, _) in disk.get(etiket, {}).items():
            gorunen.append((f"{etiket}/{a}", d))
    for m in veri.get("mantralar", []):
        gorunen.append((f"json/{m.get('id')}/EN", m.get("EN", "")))
    for bolum in ("yollar", "kalibrasyon", "slotlar"):
        for kalem in veri.get(bolum, []):
            for alan in ("ad_EN", "ad_TR", "lore_EN", "lore_TR", "acilis_EN", "acilis_TR"):
                if kalem.get(alan):
                    gorunen.append((f"json/{kalem.get('kod')}/{alan}", kalem[alan]))
    for m in veri.get("yuzey_metinleri_ios", []):
        for alan in ("EN", "TR"):
            if m.get(alan):
                gorunen.append((f"json/{m.get('id')}/{alan}", m[alan]))
    sayac["gorunen"] = len(gorunen)
    for yer, metin in gorunen:
        alt = metin.lower()
        for s in ACILIYET:
            if s in alt:
                ihlaller.append(f"Y7 · {yer}: sahte aciliyet — '{s}'")
        for s in SAKINLESTIRME:
            if s in alt:
                ihlaller.append(f"Y7 · {yer}: sakinleştirme dili — '{s}'")
        for s in SURE_SATISI:
            if (re.search(s, alt) if s.startswith("\\b") else s in alt):
                ihlaller.append(f"Y7 · {yer}: süre/slot satışı dili — '{s}'")
        for s in REFERANS_IP:
            if s in alt:
                ihlaller.append(f"Y7 · {yer}: referans IP adı — '{s}'")

    # ── Y8 · SAF ÇEKİRDEK ÇALIŞIR (derle + koş) ───────────────────────────
    if not cekirdek.exists() or not SINAV.exists():
        ihlaller.append(f"Y8 · çekirdek ya da sınav YOK ({cekirdek.name} · {SINAV.name}) — derlenmeyen çekirdek kanıt değildir")
    else:
        sg = oku(SINAV)
        if "── Y4" not in sg or "── Y8" not in sg:
            ihlaller.append("Y8 · sınav dosyası Y4/Y8 bölümlerini taşımıyor — yanlış sınav")
        if len(re.findall(r"\biddia\(", sg)) < 30:
            ihlaller.append("Y8 · sınav 30'dan az iddia taşıyor — sınav vakumu")
        if shutil.which("xcrun") is None:
            ihlaller.append("Y8 · xcrun YOK — çekirdek DERLENEMEDİ; derlenmeyen çekirdek kanıt değildir")
        else:
            gecici = Path(tempfile.mkdtemp(prefix="sefer-sinav-"))
            try:
                t0 = time.time()
                # K6 · I-K6-5: çarpan metni tek biçimleyiciye (`SKSayi`) devreder; o
                # ve bağımlıları kurum dosyasıdır, DAİMA gerçek ağaçtan okunur.
                sayi = [gercek_agac / y for y in ("SK/Cekirdek/SKSayi.swift", "SK/Cekirdek/SKSanalDolar.swift",
                                                  "Extensions&Enums/SymbolFormatting.swift", "Utils/BuyukHarf.swift")]
                d = subprocess.run(["xcrun", "swiftc", "-O", "-o", str(gecici / "sinav"), str(cekirdek),
                                    *map(str, sayi), str(SINAV)],
                                   capture_output=True, text=True, timeout=240)
                sayac["swiftc_sn"] = round(time.time() - t0, 1)
                if d.returncode != 0:
                    kuyruk = (d.stderr or d.stdout).strip().splitlines()[-3:]
                    ihlaller.append("Y8 · çekirdek DERLENMEDİ: " + " | ".join(s.strip() for s in kuyruk)[:300])
                else:
                    r = subprocess.run([str(gecici / "sinav")], capture_output=True, text=True, timeout=60)
                    if r.returncode != 0:
                        ihlaller.append("Y8 · çekirdek sınavı DÜŞTÜ: " + (r.stdout + r.stderr).strip()[:300])
            except (subprocess.TimeoutExpired, OSError) as e:
                ihlaller.append(f"Y8 · çekirdek sınavı koşamadı: {e}")
            finally:
                shutil.rmtree(gecici, ignore_errors=True)

    # ── Y9 · DİL PARİTESİ + [K] ───────────────────────────────────────────
    if "EN" in disk and "TR" in disk:
        en, tr = disk["EN"], disk["TR"]
        for eksik in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y9 · TR'de EKSİK anahtar: {eksik}")
        for fazla in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y9 · EN'de EKSİK anahtar: {fazla}")
        for a in sorted(set(en) & set(tr)):
            (ed, em), (td, tm) = en[a], tr[a]
            if em != tm:
                ihlaller.append(f"Y9 · {a}: [K] mührü iki dosyada AYRIŞIYOR")
            elif em and ed != td:
                ihlaller.append(f"Y9 · {a}: [K] damgası TR'de ÇEVRİLMİŞ — damga EN kalır")

    # ── Y10 · HAREKET SÖZLEŞMESİ ──────────────────────────────────────────
    hareket = veri.get("hareket", {})
    anlar = hareket.get("anlar", [])
    sayac["an"] = len(anlar)
    rdl = gercek_agac / "Extensions&Enums/RDLMotion.swift"
    rdl_kod = yorumsuz_swift(oku(rdl)) if rdl.exists() else ""
    if not rdl_kod:
        ihlaller.append("Y10 · RDLMotion.swift YOK — token sözlüğü okunamadı")
    host_kodu = ""
    for p in (gercek_agac / "Components/Animations").glob("*.swift") if (gercek_agac / "Components/Animations").exists() else []:
        host_kodu += yorumsuz_swift(oku(p))
    ceremony_toplam = 0
    for an in anlar:
        ad = an.get("an", "?")
        token = str(an.get("token", ""))
        for alan in ("reduce_motion", "yasam_dongusu", "kare_butcesi_ms"):
            if len(str(an.get(alan, "")).strip()) < 10:
                ihlaller.append(f"Y10 · an '{ad}': `{alan}` boş/kısa — sözleşmesiz hareket")
        if str(an.get("durum")) not in ("URETILDI", "PARK-OLCUM"):
            ihlaller.append(f"Y10 · an '{ad}': durum '{an.get('durum')}' — URETILDI ya da PARK-OLCUM olmalı")
        if token == "yok":
            pass
        elif token.startswith("RDLMotion."):
            ad_t = token.split(".", 1)[1]
            if not re.search(r"static\s+let\s+" + re.escape(ad_t) + r"\s*:\s*Animation\b", rdl_kod):
                ihlaller.append(f"Y10 · an '{ad}': token `{token}` RDLMotion.swift'te `static let` olarak YOK")
            if an.get("durum") == "URETILDI" and not an.get("olcum"):
                ihlaller.append(f"Y10 · an '{ad}': ölçülmemiş geçiş URETILDI — ölçüm dosyası yokken maliyet EKLENMEZ (PARK-OLCUM)")
        elif token in HOST_TIPLERI:
            if not re.search(HOST_TIPLERI[token], host_kodu):
                ihlaller.append(f"Y10 · an '{ad}': host `{token}` Components/Animations altında YOK")
            if "izole ses YOK" not in str(an.get("ses", "")):
                ihlaller.append(f"Y10 · an '{ad}': host anı 'izole ses YOK' demiyor")
        else:
            ihlaller.append(f"Y10 · an '{ad}': token `{token}` izinli değil (yok · RDLMotion.<token> · host:*) — Reduce Motion kapısını atlar")
        # "repeatForever YOK" bir İNKÂRDIR, kullanım değil — inkâr ayıklanır, kalan sayılır.
        an_metni = re.sub(r"repeatForever\s+YOK", "", json.dumps(an, ensure_ascii=False), flags=re.I)
        if "repeatForever" in an_metni and not (
            "onDisappear" in str(an.get("yasam_dongusu", "")) and "disablesAnimations" in str(an.get("yasam_dongusu", ""))
        ):
            ihlaller.append(f"Y10 · an '{ad}': repeatForever anılıyor ama onDisappear + disablesAnimations yaşam döngüsünde yok")
        try:
            ceremony_toplam += int(an.get("ekran_girisi_ceremony", 0))
        except (TypeError, ValueError):
            ihlaller.append(f"Y10 · an '{ad}': ekran_girisi_ceremony sayı değil")
    if ceremony_toplam > 1:
        ihlaller.append(f"Y10 · ekran girişi başına {ceremony_toplam} ceremony — RDLMotion yasa 2: en fazla 1")
    dayanak = str(hareket.get("kare_butcesi_dayanak", ""))
    m_dy = re.search(r"(karne/\S+\.md)", dayanak)
    if not m_dy or not (KOK / m_dy.group(1)).exists():
        ihlaller.append(f"Y10 · kare bütçesi dayanağı diskte YOK: {dayanak[:60]!r}")
    pg = veri.get("park_gerekceleri", {})
    if any(str(an.get("durum")) == "PARK-OLCUM" for an in anlar) and len(str(pg.get("PARK-OLCUM", ""))) < 40:
        ihlaller.append("Y10 · PARK-OLCUM anlar var ama park_gerekceleri.PARK-OLCUM gerekçesi yok/kısa")

    # ── Y11 · UX ──────────────────────────────────────────────────────────
    ux = veri.get("ux", {})
    hedefler = ux.get("dokunus_hedefleri", [])
    if not hedefler:
        ihlaller.append("Y11 · dokunuş hedefi listesi BOŞ")
    for h in hedefler:
        try:
            pt = float(h.get("min_pt", 0))
        except (TypeError, ValueError):
            pt = 0
        if pt < 44:
            ihlaller.append(f"Y11 · hedef '{h.get('ad')}': {h.get('min_pt')}pt < 44pt")
        if h.get("voiceover_rol") != "düğme":
            ihlaller.append(f"Y11 · hedef '{h.get('ad')}': VoiceOver rolü '{h.get('voiceover_rol')}' — DÜĞME olmalı")
    try:
        if float(gd.get("hedef_alani_pt", 0)) < 44:
            ihlaller.append("Y11 · gorsel_dil.hedef_alani_pt < 44")
    except (TypeError, ValueError):
        ihlaller.append("Y11 · gorsel_dil.hedef_alani_pt sayı değil")
    if not str(ux.get("sahte_aciliyet", "")).startswith("YOK"):
        ihlaller.append("Y11 · ux.sahte_aciliyet 'YOK' ile başlamıyor")
    if "router.push" not in str(ux.get("bos_durum", {}).get("cta", "")):
        ihlaller.append("Y11 · boş durumun ilerleten aksiyonu yok (router.push…)")
    if not any("İptal: YOK" in str(s) for s in ux.get("seferde", [])):
        ihlaller.append("Y11 · seferde 'İptal: YOK' yazmıyor — erken geri çağırma erteleme kolaylığının ikizidir")
    er = ux.get("erisilebilirlik", {})
    for alan in ("voiceover", "dinamik_tip", "renk_tek_kanal_degil", "reduce_motion"):
        if len(str(er.get(alan, ""))) < 10:
            ihlaller.append(f"Y11 · erisilebilirlik.{alan} boş/kısa")

    # ── Y12 · KOPYALANMAYANLAR ────────────────────────────────────────────
    kop = veri.get("kopyalanmayanlar", [])
    if len(kop) < 6:
        ihlaller.append(f"Y12 · kopyalanmayanlar {len(kop)} kalem — en az 6")
    for c in kop:
        if len(str(c.get("referanstaki_hal", ""))) < 20 or len(str(c.get("gerekce", ""))) < 20:
            ihlaller.append(f"Y12 · {c.get('kod')}: referanstaki hâl ya da gerekçe yok/kısa — gerekçesiz üretim yok")

    # ── Y13 · KAZANIM EĞRİSİ SAYILARI ─────────────────────────────────────
    ke = veri.get("kazanim_egrisi", {})
    ornekler = ke.get("getiri_ornekleri", [])
    if not ornekler:
        ihlaller.append("Y13 · getiri örneği YOK")
    tabanlar = {b.get("saatlikP1x") for b in veri.get("kalibrasyon", [])}
    en_buyuk = 0
    for o in ornekler:
        m_saat = re.search(r"(\d+)h\b", str(o.get("durum", "")))
        if not m_saat:
            ihlaller.append(f"Y13 · örnek '{o.get('durum')}': saat okunamadı")
            continue
        saat = int(m_saat.group(1))
        try:
            urun = o["taban"] * saat * o["kademeYuz"] * o["seriYuz"] * o["siralamaYuz"]
            beklenen = urun // 1_000_000
        except (KeyError, TypeError):
            ihlaller.append(f"Y13 · örnek '{o.get('durum')}': alan eksik")
            continue
        if beklenen != o.get("toplamP1x"):
            ihlaller.append(f"Y13 · örnek '{o.get('durum')}': toplam {o.get('toplamP1x')} ≠ formül {beklenen}")
        if o.get("taban") not in tabanlar:
            ihlaller.append(f"Y13 · örnek '{o.get('durum')}': taban {o.get('taban')} kalibrasyon basamağı değil")
        en_buyuk = max(en_buyuk, int(o.get("toplamP1x", 0)))
    if kok is not None:
        ty = kok / "src/features/v3-tycoon/tycoon.service.ts"
        m_rate = re.search(r"const\s+P1X_PER_HOUR\s*=\s*([0-9_]+)", oku(ty)) if ty.exists() else None
        m_max = re.search(r"const\s+MAX_OFFLINE_HOURS\s*=\s*(\d+)", oku(ty)) if ty.exists() else None
        if not m_rate or not m_max:
            ihlaller.append("Y13 · tycoon P1X_PER_HOUR/MAX_OFFLINE_HOURS okunamadı")
        else:
            pasif = int(m_rate.group(1).replace("_", "")) * int(m_max.group(1))
            if f"{pasif:,}".replace(",", ".") not in str(ke.get("pasif_karsilastirma", "")):
                ihlaller.append(f"Y13 · pasif karşılaştırması {pasif:,} yazmıyor — sayı tycoon sabitinden gelmeli")
            if en_buyuk > 15 * pasif:
                ihlaller.append(f"Y13 · en büyük örnek {en_buyuk:,} > 15 × pasif ({15 * pasif:,}) — sunucu S9 tavanı")
    if "25" not in str(ke.get("ray_A_siralama", "")):
        ihlaller.append("Y13 · ray_A eşiği 25 yazmıyor (26-100 yalnız tüketilen)")

    return ihlaller, sayac


def main():
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("THE OUTBOUND (SEFER) — iOS içerik nöbeti")
    print(f"  kalem: {sayac.get('kalem', 0)} · dize: {sayac.get('dize', 0)} · hareket anı: {sayac.get('an', 0)} · görünen metin: {sayac.get('gorunen', 0)}"
          f" · sefer swift: {sayac.get('swift', 0)} · dış çağrı: {sayac.get('dis_cagri', 0)} · swiftc: {sayac.get('swiftc_sn') or '—'} sn")
    print(f"  sunucu kökü: {sayac.get('sunucu', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("kalem", 0) == 0 or sayac.get("dize", 0) == 0 or sayac.get("an", 0) == 0:
        print("🔴 VAKUM — hiçbir kalem/dize/an taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — on üç yasa tutuyor · {sayac['dize']} dize · ayna ≡ sunucu · çekirdek koştu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
