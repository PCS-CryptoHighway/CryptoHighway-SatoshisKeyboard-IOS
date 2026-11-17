#!/usr/bin/env python3
"""
TR GÖRÜLEN ÜÇ — birlesim-6 kare turunun üç görüleni (sk-k6-birlesim-6, 2026-10-08)

═══ BULGU ════════════════════════════════════════════════════════════════
sk-tr-terim-buyuk kare turu (orkestra 65c93b6f iletti) üç yeri gördü, dilimi
değildi: (1) StreakHub kahraman sayının altı TR'de "GÜNLÜK STREAK" (Purchase
yol defteri de aynı rol: "GÜNLÜK STREAK · +%@") · (2) Leaderboard sütun
başlıkları TR'de "RANK · USERNAME · SCORE" (verbatim EN; eski yorum "SIRA ·
USERNAME · PUAN" karışımından kaçmak için kilitlemişti) · (3) SK ajan çip
satırı 393 pt'de sığmayınca yatay kaydırmaya düşüyor, HELP kenarda kesik.

═══ YASA ═════════════════════════════════════════════════════════════════
  · DERSLER KARAR 60 (a)(b): rolün adı her yüzeyde **Daily Streak** (kısa
    STREAK), EN = TR; "günlük Streak" karması → Daily Streak. KARAR 64 (a)
    sayılı biçimi ayrıca yazar: "%d günlük Streak'te açılır" — sayı +
    "günlük Streak" Türkçe sayı ölçüsüdür, ad değildir; KALIR.
  · DERSLER KARAR 59 (m)(n): "sıralama" yalnız rank/ladder → RANK =
    SIRALAMA; "puan" yalnız points → leaderboard skoru (PnL · LFA · Streak
    günü) SKOR (59 n "skor tablosu" kalıbı; RecordHall emsali SKOR).
    USERNAME = KULLANICI ADI (`identity.claim.field.username` emsali).
  · M0 `sk.js` ajan çipleri `flex flex-wrap gap-1`: sığmayan alt satıra
    iner, kesilmez.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  S1 STREAK ADI — TR `.strings` değerinde önünde sayı (`%d`, `%@`, rakam)
     olmayan "günlük Streak / GÜNLÜK STREAK" yok (tek başına etiket = ad).
  S3 İSTİSNA CANLI — `ISTISNA` satırı hâlâ var, değeri hâlâ "günlük Streak"
     ve sayılı kalıp (`a11y.days.has` "%1$d %2$@") hâlâ onu okuyor.
  S4 VOICEOVER SIFIR (tur 9, 2026-10-08) — TR `a11y.noun.dayStreak` adın
     kendisidir ("Daily Streak"; sıfır cümlesi "Henüz Daily Streak yok, ilk
     gün"); `ZeroLaw.daysVoice` sayılı dalda ölçü anahtarını
     (`a11y.noun.dayStreak.count`), sıfır dalında adı okur.
  S5 SWIFT — TR Swift literalinde (yorum dışı) sayısız "günlük Streak" yok.
  S6 EN AD (Onay 293 kalem 1, 2026-11-17) — EN tablo da adı söyler (KARAR 60 a
     «her yüzeyde Daily Streak … EN = TR»): beş anahtarın EN değeri okur
     dosyasının kesin baytı (`DENETIM-TR-ONAY-293.md` › Kesin baytlar ›
     Kalem 1). `streak.hero.sub.days` BÜYÜK saklanır (`.buyukHarf(.dil)`
     bağlamı; «Daily Streak» `tr_buyuk_ad_guard` K1'i kırar). Ölçüler
     (`a11y.noun.dayStreak.count` «day streak») değişmez.
  S2 SAYI ÖLÇÜSÜ GÖRÜLÜYOR — sayılı "N günlük Streak" ≥ 5 (dedektör kör değil).
  L1 SÜTUN — `LeaderBoardListView` başlığında verbatim RANK/USERNAME/SCORE
     yok; üç `leaderboard.col.*` anahtarı `AppLocale.t` ile okunur.
  L2 SÜTUN SÖZÜ — EN RANK · USERNAME · SCORE; TR SIRALAMA · KULLANICI ADI · SKOR.
  A1 AKIŞ — `SKAkisSatiri` sığmayanı alt satıra indiren `Layout` kullanır;
     gövdesinde `ScrollView(.horizontal` (kesik uç) yok.

MUTASYON: `tr_gorulen_uc_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
LB = KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"
AJAN = KOK / "CryptoHighway/SK/Terminal/SKAjanPaneli.swift"
ZEROLAW = KOK / "CryptoHighway/Extensions&Enums/ZeroLaw.swift"
YORUM = re.compile(r"//.*$", re.M)
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)

STREAK = re.compile(r"(günlük|Günlük|GÜNLÜK)\s+(Streak|STREAK)")
SAYILI = re.compile(r"(%(?:\d+\$)?(?:l{0,2}d|@)|\d+)\s+$")
# (tablo, anahtar) → gerekçe. Eklemek karardır.
ISTISNA = {
    ("Localizable", "a11y.noun.dayStreak.count"):
        "64 a — VoiceOver sayı ölçüsü: `a11y.days.has` \"%1$d %2$@\" → \"5 günlük Streak\"",
}
# Onay 293 kalem 1 — EN kesin baytlar (sha256[:12] okur dosyasında).
EN_AD = {"purchase.path.dayStreak": "DAILY STREAK",
         "purchase.path.dayStreakGain": "DAILY STREAK · +%@",
         "a11y.noun.dayStreak": "Daily Streak",
         "omegatsu.result.dailyStreakBonus": "Daily Streak bonus",
         "streak.hero.sub.days": "DAILY STREAK",
         "a11y.noun.dayStreak.count": "day streak"}
SUTUN = {"leaderboard.col.rank": ("RANK", "SIRALAMA"),
         "leaderboard.col.username": ("USERNAME", "KULLANICI ADI"),
         "leaderboard.col.score": ("SCORE", "SKOR")}


def tablo(dil, ad):
    p = LOC / f"{dil}.lproj" / f"{ad}.strings"
    return dict(SATIR.findall(p.read_text(encoding="utf-8"))) if p.is_file() else {}


def main() -> int:
    kirmizi, sayili = [], 0
    for p in sorted((LOC / "tr.lproj").glob("*.strings")):
        for k, v in SATIR.findall(p.read_text(encoding="utf-8")):
            for m in STREAK.finditer(v):
                if SAYILI.search(v[:m.start()]) or (p.stem, k) in ISTISNA:
                    sayili += 1
                else:
                    kirmizi.append(f"S1 · {p.stem}:{k} = \"{v[:60]}\"  ← ad Daily Streak (KARAR 60)")

    loc = tablo("tr", "Localizable")
    for (ad, k), neden in ISTISNA.items():
        if not STREAK.search(tablo("tr", ad).get(k, "")) or loc.get("a11y.days.has") != "%1$d %2$@":
            kirmizi.append(f"S3 · ölü istisna {ad}:{k} ({neden})")

    lb = LB.read_text(encoding="utf-8") if LB.is_file() else ""
    for k, (en_d, tr_d) in SUTUN.items():
        if f'Text(verbatim: "{en_d}")' in lb:
            kirmizi.append(f"L1 · LeaderBoardListView: verbatim \"{en_d}\" (TR'de İngilizce kalır)")
        if f'AppLocale.t("{k}")' not in lb:
            kirmizi.append(f"L1 · LeaderBoardListView: `AppLocale.t(\"{k}\")` yok")
        en, tr = tablo("en", "Localizable").get(k), tablo("tr", "Localizable").get(k)
        if en != en_d or tr != tr_d:
            kirmizi.append(f"L2 · {k}: EN \"{en}\" / TR \"{tr}\" ≠ \"{en_d}\" / \"{tr_d}\" (KARAR 59 m n)")

    if loc.get("a11y.noun.dayStreak") != "Daily Streak":
        kirmizi.append(f"S4 · TR a11y.noun.dayStreak = \"{loc.get('a11y.noun.dayStreak')}\" ≠ \"Daily Streak\" "
                       "(sıfır cümlesi adı söyler, KARAR 60)")
    en_loc = tablo("en", "Localizable")
    for k, beklenen in EN_AD.items():
        if en_loc.get(k) != beklenen:
            kirmizi.append(f"S6 · EN {k} = \"{en_loc.get(k)}\" ≠ \"{beklenen}\" (Onay 293 kalem 1, KARAR 60 a)")
    zl = ZEROLAW.read_text(encoding="utf-8") if ZEROLAW.is_file() else ""
    m = re.search(r"static func daysVoice\b.*?\n    }\n", zl, re.S)
    dv = YORUM.sub("", m.group(0)) if m else ""
    sifir = re.search(r'AppLocale\.t\("a11y\.days\.zero",\s*(\w+)\)', dv)
    sayida = re.search(r'AppLocale\.t\("a11y\.days\.has"\),\s*value,\s*(\w+)\)', dv)
    def kaynak(ad):
        k = re.search(rf"let {ad} = noun \?\? AppLocale\.t\(\"([^\"]+)\"\)", dv)
        return k.group(1) if k else None
    if not (sifir and sayida):
        kirmizi.append("S4 · ZeroLaw.daysVoice kalıbı okunamadı")
    else:
        if kaynak(sifir.group(1)) != "a11y.noun.dayStreak":
            kirmizi.append("S4 · daysVoice sıfır dalı adı (`a11y.noun.dayStreak`) okumuyor")
        if kaynak(sayida.group(1)) != "a11y.noun.dayStreak.count":
            kirmizi.append("S4 · daysVoice sayılı dalı ölçüyü (`a11y.noun.dayStreak.count`) okumuyor")
    for f in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        for i, satir in enumerate(YORUM.sub("", f.read_text(encoding="utf-8")).splitlines(), 1):
            for m in STREAK.finditer(satir):
                if not SAYILI.search(satir[:m.start()]):
                    kirmizi.append(f"S5 · {f.relative_to(KOK)}:{i} sayısız \"{m.group(0)}\" (ad Daily Streak)")

    ajan = AJAN.read_text(encoding="utf-8") if AJAN.is_file() else ""
    m = re.search(r"struct SKAkisSatiri\b.*?\n}\n", ajan, re.S)
    govde = m.group(0) if m else ""
    if not govde:
        kirmizi.append("A1 · `SKAkisSatiri` bulunamadı")
    else:
        if "ScrollView(.horizontal" in govde:
            kirmizi.append("A1 · SKAkisSatiri sığmayınca yatay kaydırıyor — uç çip kesik (M0 flex-wrap)")
        if "AkisDuzeni(" not in govde:
            kirmizi.append("A1 · SKAkisSatiri alt satıra indiren akış düzenini kullanmıyor")

    if sayili < 5:
        print(f"🔴 VAKUM: sayılı \"N günlük Streak\" {sayili} (≥ 5) — dedektör kör")
        return 1
    if kirmizi:
        for s in kirmizi:
            print(f"  · {s}")
        print(f"🔴 TR GÖRÜLEN ÜÇ — {len(kirmizi)} ihlal (Daily Streak · sütun başlığı · çip akışı).")
        return 1
    print(f"✅ TR GÖRÜLEN ÜÇ KAPALI — Daily Streak adı tek · {sayili} sayılı ölçü · "
          f"sütun SIRALAMA/KULLANICI ADI/SKOR · ajan çipleri alt satıra iner")
    return 0


sys.exit(main())
