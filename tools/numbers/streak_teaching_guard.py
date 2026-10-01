#!/usr/bin/env python3
"""
STREAK ÖĞRETİSİ NÖBETİ — tutorial, motorun yaptığını söyler (2026-08-21)

═══ KAPATILAN ÜÇ YALAN — hepsi SUNUCU KODUNA karşı ölçüldü ═══════════════
Envanter [182] "StreakTutorialSheet'in 4 yanlış iddiası" diyordu. Ölçüm
dördü de tek tek koda vuruldu ve BİRİ ÇÜRÜDÜ, üçü doğrulandı:

  ✅ ÇÜRÜDÜ · "Frames bloğu SİLİNİR / eşikler yanlış"
     `StreakHubView.streakFrames` = Bronze 1 · Silver 30 · Gold 365 ·
     Diamond 1280 — tutorial metniyle BİREBİR AYNI, ve
     `streakFramesShowcase` canlı çiziliyor. Metin doğru, özellik canlı.
     ([[feedback-ham-sayi-yaniltir]]: "4 yanlış iddia" → gerçek 3.)

  🔴 "One chain a day. Each day **stacks your drop pool**."
     Streak drop havuzunu BİRİKTİRMİYOR. `mission.progress.service.ts`in
     kendi yorumu: *"Drop rate'e DOĞRUDAN etkisi yok; combo amplification
     yoluyla dolaylı."* Her koşu combo 0'dan başlar — havuz "yığılmaz".

  🔴 "Complete 1 Chain (Omegatsu) per day → streak +1"
     Streak artışı AKTİVİTE TİPİNE BAKMIYOR. `recordActivity`nin gövdesi:
     `newStreak = progress.currentStreak + 1` dalı `type` sormuyor; `type`
     yalnız `isFirstChainOfDay`/`chainCount` için okunuyor. Ve `REACTION`
     çağrıları var: `daily-challenge.service.ts` (görev claim'i) ve
     `activeMission.service.ts` (POZİSYON KAPANIŞI). Yani Omegatsu ŞART
     DEĞİL — bir trade kapatmak da zinciri ilerletiyor.

  🔴 "Higher streak → bigger drop pool **every chain**"
     Streak çarpanı YALNIZ Omegatsu fazında geçerli:
     `lfa.redis.ts` → `comboMultiplier = phaseBaseMul × streakMul × itemMul`,
     ve kapı `isOmegatsuActive && actionType !== "Ultimate"/"Omegatsu"`.
     Faz DIŞINDA streak'in drop'a etkisi SIFIR. Zincir dolaylı:
     streak ↑ → faz içi per-tap combo ↑ → combo ↑ → drop
     (`lfa.waterfall.ts`: `base × (1 + combo × 0.0001)`).

  🔴 [183] · "APS > 35 flags account → **no streak**/leaderboard"
     MUTLAK iddia yanlıştı: flag kapısı TEK yerde (`lfa.socket.ts`
     `sIsMember('lfa:flagged_users', …)`). `activeMission` ve
     `daily-challenge` REACTION yolları flag'i HİÇ sormuyor → flagli oyuncu
     o yollardan zinciri ilerletmeye devam ediyor. Doğru ölçek KOŞUDUR.

⚠ MEKANİĞE DOKUNULMADI: LFA mekaniği DONUK. Düzelen şey metindi.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]


def dize(dosya: Path, anahtar: str) -> str | None:
    desen = re.compile(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', re.M)
    m = desen.search(dosya.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def main() -> int:
    for y in (EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src/features/lfa/lfa.redis.ts").exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — öğreti motora karşı doğrulanamaz.")
        for a in SUNUCU_ADAYLARI:
            print(f"     {a}")
        return 1

    ihlaller: list[str] = []

    # ── 🔴 VAKUM: anahtarlar gerçekten okundu mu?
    anahtarlar = ["streak.tut.sub", "streak.tut.streak.1", "streak.tut.tips.2",
                  "streak.tut.anticheat.1", "lfa.tut.mech.rank.d"]
    degerler = {k: (dize(EN, k), dize(TR, k)) for k in anahtarlar}
    for k, (e, t) in degerler.items():
        if e is None or t is None:
            print(f"🔴 VAKUM: '{k}' EN veya TR'de bulunamadı — denetim anlamsız.")
            return 1

    # ── 1. "stacks/yığar" — havuz BİRİKMİYOR
    en_sub, tr_sub = degerler["streak.tut.sub"]
    if re.search(r"\bstacks?\b", en_sub, re.I):
        ihlaller.append(
            "`streak.tut.sub` hâlâ 'stacks' diyor — streak drop havuzunu BİRİKTİRMİYOR "
            "(her koşu combo 0'dan başlar; etki faz içi combo üzerinden DOLAYLI)."
        )
    if re.search(r"yığ", tr_sub, re.I):
        ihlaller.append("`streak.tut.sub` TR hâlâ 'yığar' diyor — aynı yalanın ikizi.")

    # ── 2. Streak koşulu: Omegatsu TEK yol değil
    en_streak, tr_streak = degerler["streak.tut.streak.1"]
    if not re.search(r"position|challenge", en_streak, re.I):
        ihlaller.append(
            "`streak.tut.streak.1` yalnız Omegatsu'yu sayıyor — `recordActivity` "
            "streak artışında `type` SORMUYOR; REACTION (pozisyon kapanışı, günlük "
            "görev) da zinciri ilerletiyor."
        )
    if not re.search(r"pozisyon|görev", tr_streak, re.I):
        ihlaller.append("`streak.tut.streak.1` TR karşılığı diğer yolları saymıyor.")

    # ── 3. Drop iddiası: "every chain" DEĞİL, faz içi
    en_tips, tr_tips = degerler["streak.tut.tips.2"]
    if re.search(r"every chain", en_tips, re.I):
        ihlaller.append(
            "`streak.tut.tips.2` 'every chain' diyor — streak çarpanı YALNIZ Omegatsu "
            "fazında geçerli (`isOmegatsuActive` kapısı); faz dışında etkisi SIFIR."
        )
    if not re.search(r"Omegatsu", en_tips):
        ihlaller.append("`streak.tut.tips.2` Omegatsu fazını anmıyor — etkinin sınırı görünmüyor.")
    if re.search(r"her zincirde", tr_tips, re.I):
        ihlaller.append("`streak.tut.tips.2` TR hâlâ 'her zincirde' diyor.")

    # ── 4. Anti-cheat: MUTLAK "no streak" değil, KOŞU düzeyinde
    en_ac, tr_ac = degerler["streak.tut.anticheat.1"]
    if re.search(r"no streak", en_ac, re.I):
        ihlaller.append(
            "`streak.tut.anticheat.1` mutlak 'no streak' diyor — flag kapısı TEK yerde "
            "(`lfa.socket.ts`); `activeMission` ve `daily-challenge` REACTION yolları "
            "flag'i sormuyor ve zinciri ilerletmeye devam ediyor. Doğru ölçek KOŞUDUR."
        )
    if not re.search(r"\brun\b", en_ac, re.I):
        ihlaller.append("`streak.tut.anticheat.1` koşu (run) ölçeğini anmıyor.")
    if re.search(r"Streak/Leaderboard yok|streak yok", tr_ac, re.I):
        ihlaller.append("`streak.tut.anticheat.1` TR hâlâ mutlak — ikiz açık.")

    # ── 4b. 🔴 ÜÇÜNCÜ KOPYA: COACHMARK — tek yeri denetlemek YETMEZ.
    # Aynı iki yalan (`multiplies your item drop rates` + `one LFA chain a day`)
    # `Localizable.strings`ten BAĞIMSIZ olarak `CoachmarkEngine.swift`te de
    # yaşıyordu: EN metin INLINE, TR karşılığı `CoachmarkText.tr` sözlüğünde.
    # Nöbetin ilk hâli yalnız beş anahtara bakıyordu ve bu kopyayı görmüyordu —
    # tek yerde kapatılan kusur ikizinde yaşar.
    coach = IOS_KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
    if not coach.exists():
        ihlaller.append("ÖLÇÜLEMEDİ: CoachmarkEngine.swift yok — coachmark kopyası denetlenemedi.")
    else:
        ck = coach.read_text(encoding="utf-8")
        if "streak.drop" not in ck or "streak.hero" not in ck:
            ihlaller.append("🔴 VAKUM: CoachmarkEngine'de streak adımları bulunamadı — denetim anlamsız.")
        else:
            if re.search(r"multipl\w*\s+your\s+item\s+drop", ck, re.I):
                ihlaller.append(
                    "Coachmark `streak.drop` hâlâ 'streak drop oranlarını ÇARPAR' diyor — "
                    "streak drop'a DOĞRUDAN etki etmez, faz içi combo üzerinden dolaylıdır."
                )
            if re.search(r"drop\s+oranlarını\s+çarpar", ck, re.I):
                ihlaller.append("Coachmark `streak.drop` TR ikizi hâlâ 'çarpar' diyor.")
            if re.search(r"Complete one LFA chain a day", ck, re.I):
                ihlaller.append(
                    "Coachmark `streak.hero` zinciri yalnız LFA'ya bağlıyor — pozisyon "
                    "kapanışı ve günlük görev de `recordActivity` üzerinden ilerletiyor."
                )
            if re.search(r"günde bir LFA zinciri tamamla", ck, re.I):
                ihlaller.append("Coachmark `streak.hero` TR ikizi hâlâ yalnız LFA diyor.")

    # ── 4c. 🔴 EŞİK KOPYASI GERİ GELMEZ [196]
    # `signalLevel` eşikleri (316/640) SUNUCUDA yaşar; istemcide ikinci bir
    # kopya tutmak iki gerçeğin sessizce ayrışması demektir. Emsal repoda
    # yazılı (`SubscriptionCompareStrip`, 2026-08-11): signalLevel LFA'ya
    # hiç dokunmuyor — satılmayan bir zirveyi çıpa yapmak fiyat-uydurmadır.
    bar = IOS_KOK / "CryptoHighway" / "Components" / "Signal" / "SignalStreakBar.swift"
    if not bar.exists():
        ihlaller.append("ÖLÇÜLEMEDİ: SignalStreakBar.swift yok — eşik kopyası denetlenemedi.")
    else:
        bar_ham = bar.read_text(encoding="utf-8")
        # Yorumları sök: kuralı ANLATAN blok ihlal değildir.
        bar_kod = re.sub(r"/\*[\s\S]*?\*/", "", bar_ham)
        bar_kod = "\n".join(
            (l if l.find("//") < 0 else l[: l.find("//")]) for l in bar_kod.split("\n")
        )
        if "signalLevel" not in bar_kod:
            ihlaller.append("🔴 VAKUM: SignalStreakBar okunamadı ya da ayrıştırılamadı.")
        else:
            for esik in ("316", "640"):
                if esik in bar_kod:
                    ihlaller.append(
                        f"`SignalStreakBar` istemcide `{esik}` eşiğini yeniden tutuyor — "
                        "sunucudaki `STREAK_LEVEL_*` ile sessizce ayrışabilir."
                    )

    # ── 5. İKİZ TUTARLILIĞI [132]: iki anahtar aynı gerçeği söylemeli
    en_rank, _ = degerler["lfa.tut.mech.rank.d"]
    for ad, metin in (("streak.tut.anticheat.1", en_ac), ("lfa.tut.mech.rank.d", en_rank)):
        if "35" not in metin:
            ihlaller.append(f"`{ad}` APS eşiğini (35) taşımıyor — iki anlatım ayrışır.")

    # ── 6. MOTOR HÂLÂ AYNI MI? Öğreti doğruysa motor da doğrulanmalı.
    redis = (sunucu / "src/features/lfa/lfa.redis.ts").read_text(encoding="utf-8")
    if "omegatsu_streak_mul" not in redis:
        ihlaller.append(
            "MOTOR DEĞİŞMİŞ: `omegatsu_streak_mul` yok — streak çarpanı artık faz "
            "içinde uygulanmıyor olabilir; öğreti yeniden ölçülmeli."
        )
    if not re.search(r"isOmegatsuActive\s*&&", redis):
        ihlaller.append(
            "MOTOR DEĞİŞMİŞ: faz kapısı (`isOmegatsuActive &&`) yok — 'yalnız Omegatsu "
            "içinde' iddiası artık doğrulanamaz."
        )
    ilerleme = (sunucu / "src/features/mission/mission.progress.service.ts").read_text(encoding="utf-8")
    if "currentStreak + 1" not in ilerleme:
        ihlaller.append("MOTOR DEĞİŞMİŞ: streak artış dalı bulunamadı — koşul yeniden ölçülmeli.")

    if ihlaller:
        print(f"🔴 STREAK ÖĞRETİSİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ STREAK ÖĞRETİSİ TEMİZ")
    print("   · havuz 'yığılmıyor' — etki faz içi combo üzerinden dolaylı")
    print("   · zinciri ilerleten üç yol da yazılı (chain · pozisyon · günlük görev)")
    print("   · drop iddiası Omegatsu fazıyla sınırlı")
    print("   · anti-cheat KOŞU ölçeğinde, mutlak değil · iki anlatım eşik taşıyor")
    print("   · motorun ilgili kapıları hâlâ yerinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
