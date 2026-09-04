#!/usr/bin/env python3
"""
DAILY METİN DÜRÜSTLÜĞÜ NÖBETİ — İÇ-B4 (2026-09-04)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucu 2026-08-21'de yedi modifier'ın metnini gerçeğe çekti
(`daily-challenge.config.ts` başlık yorumu + `modifier-durustlugu.test.ts`):
motor modifier `id`lerini HİÇ okumuyor; servisin okuduğu iki alan var —
`targetScore` (kaç zincir) ve `bonusMultiplier` (kese = 100 P1X × çarpan).
Değişen tek şey HEDEF ve KESE. Drop havuzu değişmiyor, kural değişmiyor.

Ama iOS'un KENDİ cümleleri o gün düzeltilmedi ve bugüne kadar yalan söyledi:

    daily.ch.subtitle  "Each UTC day a different rule TRANSFORMS LFA…
                        Chase the BONUS DROP."         → kural değişmiyor, drop yok
    daily.ch.rule3     "…unlock the bonus DROP MULTIPLIER."   → drop çarpanı yok
    daily.ch.rule4     "…fresh modifier ROLLS IN."     → şans yok, `dayKey % 7`
    daily.ch.reachTarget "…to unlock the bonus drop."  → kese P1X öder, drop yok
    DailyChallengeActivityCard.swift  `?? "Today's Mission"` /
                        `?? "Hit today's chain target to unlock the bonus drop."`
                                                       → ham EN + aynı yalan

Hero (`DailyChallengeView.heroSection`) bu cümleyi her açılışta basıyordu ve
`DAILY` bayrağı prod'da AÇIK. Turnusol T4 DÜRÜST ihlali, canlı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. `daily.ch.*` ve `daily.card.*` anahtarlarının DEĞERLERİNDE (iki dilde)
   aşağıdaki yalan sözcükler geçemez: "transforms"/"dönüştür", "drop
   multiplier"/"drop çarpan", "rolls in", "bonus drop". Kütük YAŞANMIŞ
   yalanların kaydıdır; yeni bir yalan yakalandığında ölçümüyle eklenir.
2. `DailyChallengeActivityCard.swift` içinde `?? "…"` biçiminde HAM CÜMLE
   fallback'i yok; iki fallback `daily.card.title` / `daily.card.body`
   anahtarından okunur ve o iki anahtar EN+TR ikisinde de vardır
   (strings_doctor C5 bloklayıcı değildir — kilit burada).
   ⚠ SINIR (ölçüldü, ilk koşuda yanlış suçladı): `?? "SYNCING"` bir CÜMLE
   değil, mono HUD durum JETONUDUR (`"UTC"` · `"ENTER"` · `"MODIFIER"` ile
   aynı sınıf; ikizi DailyChallengeView'de). Tek büyük-harfli jeton bu
   nöbetin konusu değildir — boşluk/apostrof/küçük harf taşıyan literal
   cümledir ve yasaktır.
3. Sözleşme okunan DOSYAYA çapalıdır: `daily.ch.subtitle` hero'da,
   `daily.card.*` kartta ÇAĞRILIYOR olmalı — çağrılmayan bir anahtarı
   temizlemek hiçbir ekranı düzeltmez (VAKUM).

⚠ KAPSAM SINIRI: sunucunun `description` metinleri burada TARANMAZ — onlar
sunucu deposunun `modifier-durustlugu.test.ts` kapısında. Bu nöbet iOS'un
kendi cümlelerini ölçer. "Tutulmayan her vaadi" yakalamaz; kütükteki
sözcükleri yakalar.

Mutasyonla kanıtlandı (eski cümleyi geri koymak · fallback'i ham EN'e
döndürmek · TR rule3'ü eski hâline çevirmek → üçü de kırmızı).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402

SRC = KOK / "CryptoHighway"
TABLOLAR = {
    "en": SRC / "Localization" / "en.lproj" / "Localizable.strings",
    "tr": SRC / "Localization" / "tr.lproj" / "Localizable.strings",
}
KART = SRC / "NewComponents" / "Activity" / "DailyChallengeActivityCard.swift"
SAYFA = SRC / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"

# Oyuncuya görünen daily metinleri — anahtar ÖNEKİ ile seçilir.
ONEKLER = ("daily.ch.", "daily.card.")

# ── YALAN KÜTÜĞÜ (ölçülmüş) ────────────────────────────────────────────────
# etiket → (desen, gerçek). Sondaki `\b` bilinçle YOK: "dönüştürür" /
# "dönüştüren" / "transforms" aynı kökten; kök aranır (olmayan_mekanik dersi).
YASAK: tuple[tuple[str, re.Pattern[str], str], ...] = (
    ("transforms", re.compile(r"transform", re.I),
     "kural değişmiyor — motor modifier id'sini okumuyor; değişen hedef+kese"),
    ("dönüştürür", re.compile(r"dönüştür|donustur", re.I),
     "aynı yalan, Türkçesi"),
    ("drop multiplier", re.compile(r"drop\s+multiplier", re.I),
     "drop çarpanı yok — kese P1X öder, drop havuzu değişmiyor"),
    ("drop çarpanı", re.compile(r"drop\s+çarpan|drop\s+carpan", re.I),
     "aynı yalan, Türkçesi"),
    ("rolls in", re.compile(r"rolls?\s+in", re.I),
     "şans yok — `getModifierForDate` = `dayKey % 7`, sabit rotasyon"),
    ("bonus drop", re.compile(r"bonus\s+drop", re.I),
     "drop yok — ödül P1X kesesi (`DAILY_REWARD_BASE_P1X × bonusMultiplier`)"),
)

ZORUNLU_ANAHTARLAR = ("daily.card.title", "daily.card.body")
HAM_FALLBACK = re.compile(r'\?\?\s*"([^"\n]*)"')
# Mono HUD jetonu: yalnız büyük harf/rakam/altçizgi (`SYNCING`, `UTC`).
HUD_JETONU = re.compile(r"^[A-Z0-9_]+$")


def ham_cumle_fallbacklari(kod: str) -> list[re.Match[str]]:
    """`?? "…"` içinde CÜMLE olanlar — tek büyük-harfli HUD jetonu hariç."""
    return [m for m in HAM_FALLBACK.finditer(kod) if not HUD_JETONU.match(m.group(1))]


ANAHTAR_CAGRISI = re.compile(r'AppLocale\.t\(\s*"([^"\n]+)"')

# Vakum tabanları
TABLO_ANAHTAR_TABANI = 200
DAILY_ANAHTAR_TABANI = 10


def _dedektor_sinavi() -> str | None:
    """Kütük bilinen POZİTİFİ yakalamalı, bilinen NEGATİFİ bırakmalı."""
    eski = (
        "Each UTC day a different rule transforms LFA.\\nAdapt. Chase the bonus drop.",
        "Hit the target chain to unlock the bonus drop multiplier.",
        "Resets at UTC midnight — fresh modifier rolls in.",
        "Bonus drop çarpanını açmak için hedef zincire ulaş.",
        "Her UTC gününde farklı bir kural LFA'yı dönüştürür.",
    )
    for cumle in eski:
        if not any(d.search(cumle) for _, d, _ in YASAK):
            return f"eski yalan cümle yakalanmadı: {cumle[:48]}"
    yeni = (
        "Each UTC day sets one target and one purse. Same board for everyone.",
        "Hit the target chain — the purse pays in P1X.",
        "Resets at UTC midnight. The week runs a fixed rotation.",
        "Hedef zinciri tuttur — kese P1X öder.",
    )
    for cumle in yeni:
        for etiket, d, _ in YASAK:
            if d.search(cumle):
                return f"dürüst cümle yanlış suçlandı ({etiket}): {cumle[:48]}"
    if not ham_cumle_fallbacklari('Text(vm.x ?? "Today\'s Mission")'):
        return "ham fallback deseni kör"
    if not ham_cumle_fallbacklari('Text(vm.x ?? "Hit today\'s chain target to unlock the bonus drop.")'):
        return "ham cümle fallback'i kör"
    if ham_cumle_fallbacklari('Text(vm.x ?? AppLocale.t("daily.card.title"))'):
        return "anahtarlı fallback yanlış suçlandı"
    if ham_cumle_fallbacklari('Text(vm.resetCountdown ?? "SYNCING")'):
        return "HUD jetonu (SYNCING) cümle sanıldı"
    return None


def main() -> int:
    ihlaller: list[str] = []

    hata = _dedektor_sinavi()
    if hata:
        print(f"🔴 DEDEKTÖR KÖR: {hata}")
        return 1

    # ── VAKUM 1: iki tablo ve iki Swift dosyası gerçekten okunuyor mu
    sozluk: dict[str, dict[str, str]] = {}
    for dil, yol in TABLOLAR.items():
        if not yol.is_file():
            print(f"🔴 VAKUM: {dil} tablosu yok ({yol}) — metin dürüstlüğü ÖLÇÜLEMEDİ.")
            return 1
        sozluk[dil] = strings_kayitlari(yol.read_text(encoding="utf-8", errors="replace"))
        if len(sozluk[dil]) < TABLO_ANAHTAR_TABANI:
            print(f"🔴 VAKUM: {dil} tablosundan yalnız {len(sozluk[dil])} anahtar ayrıştırıldı (taban {TABLO_ANAHTAR_TABANI}).")
            return 1
    for yol in (KART, SAYFA):
        if not yol.is_file():
            print(f"🔴 VAKUM: {yol.relative_to(KOK)} YOK — sözleşmenin çapası kayıp, 'temiz' YALAN olurdu.")
            return 1
    kart_kod = yorumsuz(KART.read_text(encoding="utf-8", errors="replace"))
    sayfa_kod = yorumsuz(SAYFA.read_text(encoding="utf-8", errors="replace"))

    # ── VAKUM 2: sözleşme okunan ekrana ÇAPALI mı (çağrılmayan anahtar ölçüm değildir)
    sayfa_anahtarlar = set(ANAHTAR_CAGRISI.findall(sayfa_kod))
    kart_anahtarlar = set(ANAHTAR_CAGRISI.findall(kart_kod))
    for a in ("daily.ch.subtitle", "daily.ch.rule3", "daily.ch.rule4"):
        if a not in sayfa_anahtarlar:
            ihlaller.append(f"{SAYFA.name} `{a}` anahtarını ÇAĞIRMIYOR — hero/kurallar başka bir metin basıyor; nöbetin çapası kaydı.")
    for a in ZORUNLU_ANAHTARLAR:
        if a not in kart_anahtarlar:
            ihlaller.append(f"{KART.name} `AppLocale.t(\"{a}\")` çağırmıyor — fallback anahtara alınmamış.")

    # ── (1) yalan kütüğü — iki dilde, daily.ch.* + daily.card.* DEĞERLERİ
    taranan = 0
    for dil, tablo in sozluk.items():
        for anahtar, deger in sorted(tablo.items()):
            if not anahtar.startswith(ONEKLER):
                continue
            taranan += 1
            for etiket, desen, gercek in YASAK:
                if desen.search(deger):
                    ihlaller.append(
                        f"{dil} `{anahtar}` = \"{deger[:64]}\" — yasak sözcük «{etiket}»: {gercek}."
                    )
    if taranan < DAILY_ANAHTAR_TABANI * 2:
        print(f"🔴 VAKUM: yalnız {taranan} daily.ch/daily.card değeri tarandı (taban {DAILY_ANAHTAR_TABANI * 2}).")
        print("   ✕ Önek değişmiş ya da tablo boşalmış — 'yalan yok' bir ölçüm değil, körlüktür.")
        return 1

    # ── (2) kart: ham fallback yok + iki anahtar EN+TR'de var
    for m in ham_cumle_fallbacklari(kart_kod):
        satir = kart_kod.count("\n", 0, m.start()) + 1
        ihlaller.append(f"{KART.name}:{satir} — `?? \"{m.group(1)[:40]}\"` HAM cümle fallback'i; TR oyuncu İngilizce görür, anahtara al.")
    for a in ZORUNLU_ANAHTARLAR:
        for dil in ("en", "tr"):
            if a not in sozluk[dil]:
                ihlaller.append(f"`{a}` {dil} tablosunda YOK — SwiftUI hata vermez, anahtarın ADINI basar.")

    if ihlaller:
        print(f"🔴 DAILY METİN DÜRÜSTLÜĞÜ İHLALİ: {len(ihlaller)} ({taranan} değer + {KART.name} tarandı)\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ DAILY METİN DÜRÜSTLÜĞÜ TEMİZ ({taranan} daily değeri · 2 dil)")
    print("   · kural/drop/şans yalanı yok: değişen yalnız hedef + kese (sunucu ölçümü 2026-08-21)")
    print(f"   · {KART.name}: ham fallback yok, `daily.card.title/body` EN+TR'de var")
    print("   ⚠ KAPSAM: yalnız kütükteki sözcükler; sunucu `description`ları sunucu kapısında")
    return 0


if __name__ == "__main__":
    sys.exit(main())
