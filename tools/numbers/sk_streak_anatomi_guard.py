#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK STREAK ANATOMİSİ — M0 blok sırası, sunucusuz blok yok (sk-streak-anatomi, 2026-10-08;
2. dilim sk-streak-2: LAST 28 DAYS + THE FIRST WEEK sunucudan doğdu)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
M0 `streak` (SK › Streak) sayfası telefona dizilmiş sırayla: alev → DAILY
STREAK ⓘ → Day N → tutma cümlesi → YOUR FIRST STEPS → DAILY GOLD → MILESTONES
→ QUESTS → NOTIFICATIONS. Prototipin iki bloğu (LAST 28 DAYS · THE FIRST WEEK)
istemci türetimiydi; sunucu gün gün kayıt vermiyor (`GET /sk/streak` yalnız
`currentStreak` + `todayCounted`) ve "her şey gerçek" türetilmiş kutuyu yasaklar
→ Karar K5: sunucu verene dek ÇİZİLMEZ. Görevler yeni liste değil, Activity'nin
`QuestStripView`idir (Karar K6, Linear "aynı ad her yerde").
2. dilim (`PLAN-STREAK-2-2026-10-08.md`): Server `sk-streak-gunler` (birlesim-6
791c3827) `GET /sk/streak` `days[28]` ve `GET /sk/path` `week[4]` + `all[]`
verdi → iki blok M0 yerinde çizilir, ama YALNIZ o alanlardan (A2 tersine döndü:
istemci gün türetimi yasak). Üç hâl ve alan-yoksa-blok-yok `sk_streak_gunler_guard`.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  A1 · SIRA     — `SKStreakKoku.body` içinde bloklar M0 sırasıyla: alev ·
                  etiket · gün · cümle · ilk adımlar · günlük gold · son 28 gün ·
                  taşlar · görevler · ilk hafta · bildirim.
  A2 · TÜRETME  — 28 gün ve ilk hafta istemcide türetilmez: prototip deseni
                  (`lastKept`, `FIRST_WEEK`, `firstWeek`, `0..<28`, gün
                  aritmetiği `byAdding: .day`, `86_400`/`86400`) görünümde yok;
                  `sonYirmiSekizGun` `.days`, `ilkHafta` `.week` okur.
  A3 · GÖREVLER — `QuestStripView()` kullanılır; dosyada ikinci görev listesi
                  (`ForEach(` + `quest`) yok.
  A4 · ⓘ        — `streak.page` · `streak.gold` · `streak.milestones` ·
                  `trial.path` · `week.page` bilgi kimlikleri BEKLENEN SAYIDA bağlı
                  (`streak.page` 2: etiket + LAST 28 DAYS; içerik iOS'ta zaten var).
  A5 · SAYI     — gold kutuları `SKSeriGold.gold(gun:` okur; claim tutarı
                  sunucunun `goldToday`sudur; dosyada `10`/`2`/`60` formülü yok.
  A6 · TEK SAAT — `TimelineView(` tam bir kez ve `.countdown(` ile
                  (`surekli_kare_guard` S1 ile aynı disiplin).
  A7 · TABLO    — `SKIlerleme.strings` EN ve TR aynı anahtar kümesi; EN gövde
                  `SKIlerlemeMetin.enYedek` ile BİREBİR.
  VAKUM: görünüm ya da tablo dosyaları yoksa çıkış 2.

Kullanım:  python3 tools/numbers/sk_streak_anatomi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
Mutasyon:  python3 tools/numbers/sk_streak_anatomi_mutasyon.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
METIN = UYG / "SK/Bilesen/SKIlerlemeMetin.swift"
EN = UYG / "Localization/en.lproj/SKIlerleme.strings"
TR = UYG / "Localization/tr.lproj/SKIlerleme.strings"

SIRA = ["alevKarti", "etiketSatiri", "gunBasligi", "tutmaCumlesi", "ilkAdimlar",
        "gunlukGold", "sonYirmiSekizGun", "kilometreTaslari", "QuestStripView(",
        "ilkHafta", "bildirimSatiri"]
# ⓘ kimliği → görünümde kaç kez bağlı (streak.page: etiket satırı + LAST 28 DAYS, M0 ile aynı).
BILGI = {"streak.page": 2, "streak.gold": 1, "streak.milestones": 1, "trial.path": 1, "week.page": 1}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str, ac: str = "{", kapa: str = "}") -> str:
    """`imza`dan sonraki ilk `ac`…`kapa` bloğunun içi (dengeli)."""
    i = t.find(imza)
    if i < 0:
        return ""
    # Dizi/sözlük literali tür notundan sonra `= [` ile başlar (`: [X] = [`);
    # kıvrımlı blok ilk `{`dir.
    j = t.find("= " + ac, i) if ac == "[" else t.find(ac, i)
    if j < 0:
        return ""
    if ac == "[":
        j += 2
    d = 0
    for k in range(j, len(t)):
        d += t[k] == ac
        d -= t[k] == kapa
        if d == 0:
            return t[j + 1:k]
    return ""


def strings_anahtarlari(p: Path) -> dict[str, str]:
    t = re.sub(r"/\*.*?\*/", "", p.read_text(encoding="utf-8"), flags=re.S)
    return {m.group(1): m.group(2) for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M)}


def yedek(p: Path) -> dict[str, str]:
    t = govde(yorumsuz(p.read_text(encoding="utf-8")), "static let enYedek", "[", "]")
    return {m.group(1): m.group(2) for m in re.finditer(r'"([^"]+)"\s*:\s*"((?:[^"\\]|\\.)*)"', t)}


def main() -> int:
    for p in (GORUNUM, METIN, EN, TR):
        if not p.is_file():
            print(f"⚪ VAKUM: dosya yok — {p.relative_to(KOK)}")
            return 2
    gor = yorumsuz(GORUNUM.read_text(encoding="utf-8"))
    ihlal: list[str] = []

    # A1
    body = govde(gor, "var body: some View")
    konum = []
    for ad in SIRA:
        i = body.find(ad)
        if i < 0:
            ihlal.append(f"A1 body: `{ad}` bloğu yok")
        konum.append(i)
    if all(k >= 0 for k in konum) and konum != sorted(konum):
        ihlal.append("A1 body: blok sırası M0 sırası değil — " + " → ".join(SIRA))

    # A2
    for desen in (r"0\.\.<28", r"lastKept", r"firstWeek", r"FIRST_WEEK", r"byAdding:\s*\.day", r"\b86_?400\b"):
        if re.search(desen, gor):
            ihlal.append(f"A2 `{desen}`: 28 gün / ilk hafta istemcide türetiliyor (yalnız sunucu alanı)")
    if ".days" not in govde(gor, "private var sonYirmiSekizGun"):
        ihlal.append("A2 `sonYirmiSekizGun` sunucunun `.days` alanını okumuyor")
    if ".week" not in govde(gor, "private var ilkHafta"):
        ihlal.append("A2 `ilkHafta` sunucunun `.week` alanını okumuyor")

    # A3
    if "QuestStripView()" not in gor:
        ihlal.append("A3 görevler `QuestStripView()` ile çizilmiyor")
    if re.search(r"ForEach\([^)]*quest", gor, re.I):
        ihlal.append("A3 dosyada ikinci bir görev listesi var")

    # A4
    for k, n in BILGI.items():
        bulunan = len(re.findall(r'(?:bilgi|kimlik):\s*"%s"' % re.escape(k), gor))
        if bulunan != n:
            ihlal.append(f"A4 ⓘ `{k}` {bulunan} yerde bağlı (beklenen {n})")

    # A5
    if "SKSeriGold.gold(gun:" not in gor:
        ihlal.append("A5 gold kutuları `SKSeriGold.gold(gun:` okumuyor")
    if "goldToday" not in gor:
        ihlal.append("A5 claim tutarı sunucunun `goldToday`su değil")
    if re.search(r"\b10\s*\+\s*2\s*\*", gor) or re.search(r"min\(\s*60\s*,", gor):
        ihlal.append("A5 gold formülü görünümde yazılmış (tek kaynak SKSeriGold)")

    # A6
    tl = gor.count("TimelineView(") + gor.count("SKSayacTakvimi(")   # X347b: geri sayım yaprağı çekirdeğin kapısından
    if tl != 1:
        ihlal.append(f"A6 TimelineView sayısı {tl} (tam 1 olmalı)")
    if tl and ".countdown(" not in gor:
        ihlal.append("A6 TimelineView `.countdown(` değil")

    # A7
    en, tr, yed = strings_anahtarlari(EN), strings_anahtarlari(TR), yedek(METIN)
    if set(en) != set(tr):
        ihlal.append("A7 EN/TR anahtar kümesi farklı: " + ", ".join(sorted(set(en) ^ set(tr))))
    if en != yed:
        fark = sorted(k for k in set(en) | set(yed) if en.get(k) != yed.get(k))
        ihlal.append("A7 EN tablo ≠ `SKIlerlemeMetin.enYedek`: " + ", ".join(fark))
    if len(en) < 20:
        ihlal.append(f"A7 tablo {len(en)} anahtar — vakum eşiği 20")

    if ihlal:
        print("🔴 SK STREAK ANATOMİSİ — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✗ " + s)
        return 1
    print(f"✅ SK STREAK ANATOMİSİ — M0 sırası {len(SIRA)} blok · 28 gün/ilk hafta yalnız sunucudan · QuestStrip · ⓘ {len(BILGI)} · tek saat · tablo {len(en)} anahtar (A1–A7)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
