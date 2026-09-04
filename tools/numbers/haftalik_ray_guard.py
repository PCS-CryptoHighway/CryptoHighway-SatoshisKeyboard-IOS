#!/usr/bin/env python3
"""
HAFTALIK RAY NÖBETİ — İÇ-A6 iOS yarısı (2026-09-04)

═══ NE İNDİ ══════════════════════════════════════════════════════════════════
Sunucu `getModifierForDate` = `dayKey % 7` ⇒ hafta SABİT bir rotasyondur ve
herkese aynıdır (Pzt→"Deep Water", ... — node ile ölçüldü). `GET
/daily-challenge/today` artık bugünden sonraki 6 günü `upcoming` ile verir.
iOS `DailyChallengeView` o veriyi `weekRailCard` ile çizer: bugün + 6 hücre,
ikon + modifier adı + gün adı. Bir TAKVİM — bir vaat değil.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
(a) DTO ADDITIVE ve DAYANIKLI: `DailyChallengeData.upcoming` opsiyoneldir
    (`[UpcomingDayDTO]?`) ve `try? decodeIfPresent` ile okunur — eski sunucu
    göndermez, bozuk gelirse yalnız ray düşer, bugünün görevi ekranda kalır
    (`marketOffer` deseni; katı decode TÜM yanıtı çöpe atardı).
(b) RAY YALNIZ VERİ VARKEN: `weekRailCard(` çağrısı bir `if let … =
    ….upcoming` dalının altındadır. `nil` → kart hiç doğmaz; `?? []` ile
    uydurma boş hafta ÇİZİLMEZ.
(c) RAY SALT GÖSTERİM: `weekRailCard`/`weekRailCell` gövdesinde
    `targetScore` · `bonusMultiplier` · `carpanMetni` · `rewardScale` YOK
    (hedef ve kese tek yerde, bugünün kartında — "yarın daha çok öder"
    cazibesi kurulmaz, karanlık vaat yasağı) ve modifier `id` LİTERALİ YOK
    (`"FIRE_ONLY"` gibi) — ikon eşlemesi `iconForModifier` tek kaynak;
    gövde `upcoming`i ve `iconForModifier(`i OKUR.
(d) Başlık anahtarı `daily.ch.weekRail` EN+TR ikisinde de var (C5 kilidi).

⚠ LFA MEKANİĞİ DONUK: ray hiçbir mekaniğe dokunmaz; nöbet de dokunmaz.
⚠ KAPSAM SINIRI: sunucunun 6 gün ürettiği ve `% 7` sabitliği SUNUCU kapısında
(`tests/daily-challenge/haftalik-ray.test.ts`); burada yalnız iOS'un o veriyi
nasıl OKUDUĞU ve nasıl ÇİZDİĞİ ölçülür.

Mutasyonla kanıtlandı (katı decode → (a) · `?? []` ile koşulsuz çizim → (b)
· gövdeye `targetScore` basmak → (c)).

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
SERVIS = SRC / "Service" / "BackendService" / "DailyChallengeService.swift"
SAYFA = SRC / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"

BASLIK_ANAHTARI = "daily.ch.weekRail"
TABLO_ANAHTAR_TABANI = 200

# (a) DTO
DTO_STRUCT = re.compile(r"\bstruct\s+UpcomingDayDTO\b")
DTO_ALAN = re.compile(r"\blet\s+upcoming\s*:\s*\[UpcomingDayDTO\]\?")
DTO_DECODE = re.compile(r"\bupcoming\s*=\s*try\?\s*\w+\.decodeIfPresent\(\s*\[UpcomingDayDTO\]\.self")

# (b)/(c) View
KART_DECL = re.compile(r"\bfunc\s+weekRailCard\s*\(")
HUCRE_DECL = re.compile(r"\bfunc\s+weekRailCell\s*\(")
KART_CAGRI = re.compile(r"(?<!func )\bweekRailCard\s*\(")
IF_LET_UPCOMING = re.compile(r"\bif\s+let\s+\w+\s*=\s*\w+\.upcoming\b")
UPCOMING_OKUMA = re.compile(r"\bupcoming\b")
IKON_KAYNAGI = re.compile(r"\biconForModifier\s*\(")
YASAK_ALANLAR = re.compile(r"\b(targetScore|bonusMultiplier|carpanMetni|rewardScale)\b")
# Modifier id literali: en az 4 büyük harf/altçizgi, tırnak içinde.
ID_LITERALI = re.compile(r'"[A-Z][A-Z_]{3,}"')
ANAHTAR_CAGRISI = re.compile(r'AppLocale\.t\(\s*"([^"\n]+)"')


def govde(kod: str, decl: re.Match[str]) -> str | None:
    """`decl` eşleşmesinden sonra gelen ilk `{`den eşleşen `}`e kadar (yorumsuz kaynak)."""
    i = kod.find("{", decl.end())
    if i < 0:
        return None
    derinlik = 0
    n = len(kod)
    dize = False
    while i < n:
        c = kod[i]
        if dize:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                dize = False
            i += 1
            continue
        if c == '"':
            dize = True
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[decl.start(): i + 1]
        i += 1
    return None


def _dedektor_sinavi() -> str | None:
    if not DTO_DECODE.search("upcoming = try? c.decodeIfPresent([UpcomingDayDTO].self, forKey: .upcoming)"):
        return "dayanıklı decode deseni kör"
    if DTO_DECODE.search("upcoming = try c.decode([UpcomingDayDTO].self, forKey: .upcoming)"):
        return "katı decode yanlışlıkla kabul edildi"
    if not YASAK_ALANLAR.search('Text("\\(day.modifier.targetScore)")'):
        return "targetScore basımı yakalanmadı"
    if not ID_LITERALI.search('case "FIRE_ONLY":'):
        return "id literali yakalanmadı"
    if ID_LITERALI.search('label: AppLocale.t("daily.ch.weekRail")'):
        return "anahtar adı id literali sanıldı"
    if not IF_LET_UPCOMING.search("if let upcoming = challenge.upcoming, !upcoming.isEmpty {"):
        return "if-let deseni kör"
    if KART_CAGRI.search("private func weekRailCard(today:"):
        return "bildirim çağrı sanıldı"
    return None


def main() -> int:
    ihlaller: list[str] = []

    hata = _dedektor_sinavi()
    if hata:
        print(f"🔴 DEDEKTÖR KÖR: {hata}")
        return 1

    # ── VAKUM: dosyalar ve tablolar
    for yol in (SERVIS, SAYFA):
        if not yol.is_file():
            print(f"🔴 VAKUM: {yol.relative_to(KOK)} YOK — ray ÖLÇÜLEMEDİ.")
            return 1
    sozluk: dict[str, dict[str, str]] = {}
    for dil, yol in TABLOLAR.items():
        if not yol.is_file():
            print(f"🔴 VAKUM: {dil} tablosu yok ({yol}).")
            return 1
        sozluk[dil] = strings_kayitlari(yol.read_text(encoding="utf-8", errors="replace"))
        if len(sozluk[dil]) < TABLO_ANAHTAR_TABANI:
            print(f"🔴 VAKUM: {dil} tablosundan yalnız {len(sozluk[dil])} anahtar ayrıştırıldı.")
            return 1

    servis = yorumsuz(SERVIS.read_text(encoding="utf-8", errors="replace"))
    sayfa = yorumsuz(SAYFA.read_text(encoding="utf-8", errors="replace"))

    # ── (a) DTO additive + dayanıklı
    if not DTO_STRUCT.search(servis):
        print(f"🔴 KÖR: {SERVIS.name} içinde `struct UpcomingDayDTO` YOK — ray DTO'su inmemiş; 'temiz' denemez.")
        return 1
    if not DTO_ALAN.search(servis):
        ihlaller.append(f"{SERVIS.name} — `let upcoming: [UpcomingDayDTO]?` YOK: alan opsiyonel değil ya da adı değişti (eski sunucu tüm yanıtı düşürür).")
    if not DTO_DECODE.search(servis):
        ihlaller.append(f"{SERVIS.name} — `upcoming = try? c.decodeIfPresent([UpcomingDayDTO].self…)` YOK: katı decode bozuk rayda BUGÜNÜN GÖREVİNİ de siler.")

    # ── (b)/(c) View
    kart = KART_DECL.search(sayfa)
    if not kart:
        print(f"🔴 KÖR: {SAYFA.name} içinde `func weekRailCard(` YOK — ray inmemiş ya da yeniden adlandırıldı; 'temiz' denemez.")
        return 1
    kart_govde = govde(sayfa, kart)
    hucre = HUCRE_DECL.search(sayfa)
    hucre_govde = govde(sayfa, hucre) if hucre else None
    if kart_govde is None:
        ihlaller.append(f"{SAYFA.name} — `weekRailCard` gövdesi OKUNAMADI (süslü parantez eşleşmedi); temiz SAYILMAZ.")
    else:
        if not UPCOMING_OKUMA.search(kart_govde):
            ihlaller.append(f"{SAYFA.name} — `weekRailCard` gövdesi `upcoming` OKUMUYOR: ray sunucu verisinden değil, başka bir kaynaktan çiziliyor.")
        birlesik = kart_govde + "\n" + (hucre_govde or "")
        if not IKON_KAYNAGI.search(birlesik):
            ihlaller.append(f"{SAYFA.name} — ray `iconForModifier(` kullanmıyor: ikon eşlemesi ikinci bir kaynağa kopyalanmış olabilir.")
        for m in YASAK_ALANLAR.finditer(birlesik):
            ihlaller.append(f"{SAYFA.name} — ray gövdesinde `{m.group(1)}`: hedef/kese RAYDA BASILMAZ (tek yer bugünün kartı; 'yarın daha çok öder' cazibesi karanlık vaattir).")
        for m in ID_LITERALI.finditer(birlesik):
            ihlaller.append(f"{SAYFA.name} — ray gövdesinde modifier id literali {m.group(0)}: tek kaynak sunucu enum + `iconForModifier`.")

    # Çağrı yeri: bildirim dışındaki her `weekRailCard(` bir `if let … .upcoming` altında.
    cagrilar = [m for m in KART_CAGRI.finditer(sayfa)]
    if not cagrilar:
        ihlaller.append(f"{SAYFA.name} — `weekRailCard(` hiç ÇAĞRILMIYOR: kart bildirilmiş ama ekranda doğmuyor (ölü kod).")
    satirlar = sayfa.split("\n")
    for m in cagrilar:
        satir_no = sayfa.count("\n", 0, m.start())  # 0-index
        pencere = "\n".join(satirlar[max(0, satir_no - 3): satir_no + 1])
        if not IF_LET_UPCOMING.search(pencere):
            ihlaller.append(
                f"{SAYFA.name}:{satir_no + 1} — `weekRailCard(` çağrısı `if let … = ….upcoming` altında DEĞİL: "
                "upcoming nil iken kart yine doğar (uydurma/boş hafta çizilir)."
            )

    # ── (d) başlık anahtarı çağrılıyor ve iki dilde var
    if BASLIK_ANAHTARI not in set(ANAHTAR_CAGRISI.findall(kart_govde or "")):
        ihlaller.append(f"{SAYFA.name} — `weekRailCard` `AppLocale.t(\"{BASLIK_ANAHTARI}\")` çağırmıyor (başlık ham dize mi?).")
    for dil in ("en", "tr"):
        if BASLIK_ANAHTARI not in sozluk[dil]:
            ihlaller.append(f"`{BASLIK_ANAHTARI}` {dil} tablosunda YOK — SwiftUI anahtarın ADINI basar.")

    if ihlaller:
        print(f"🔴 HAFTALIK RAY İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ HAFTALIK RAY TEMİZ")
    print(f"   · {SERVIS.name}: `upcoming` opsiyonel + `try? decodeIfPresent` (eski sunucu → nil)")
    print(f"   · {SAYFA.name}: {len(cagrilar)} çağrı, hepsi `if let … .upcoming` altında; gövde `upcoming` + `iconForModifier` okur")
    print("   · rayda hedef/kese/çarpan/id literali YOK — salt takvim, vaat değil")
    print(f"   · `{BASLIK_ANAHTARI}` EN+TR'de var")
    print("   ⚠ KAPSAM: 6 gün + `% 7` sabitliği sunucu kapısında (haftalik-ray.test.ts)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
