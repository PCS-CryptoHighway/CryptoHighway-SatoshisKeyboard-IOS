#!/usr/bin/env python3
"""
RAF BAŞLIĞI NÖBETİ — İÇ-A7 Live Events rafı (2026-09-04)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`LiveEventCalendarView.section(title:accent:events:)` boş bölümü
`if !events.isEmpty { … }` ile BAŞLIĞIYLA BİRLİKTE yok ediyordu. Prod gerçeği
(2026-08-27): EVENTS_ENABLED açık, canlı etkinlik SIFIR, üçü Ağustos'ta
bitmiş ve 14 günlük `past` penceresi de geçmiş ⇒ oyuncu header + boş-durum
kaidesinden başka HİÇBİR ŞEY görmüyordu. "LIVE NOW / STARTING SOON / RECENT"
diye üç raf olduğunu bile bilmiyordu — takvim değil, boş sayfa.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
(a) RAF BAŞLIĞI DAİMA: `section(` gövdesinde `Text(title)` hiçbir `if`in
    altında değildir (gövde başından `Text(title)`e kadar `if` sözcüğü
    geçmez). Boş raf altına tek satır düşer: `rafBosSatiri(` — glif + metin,
    KAPI YOK (ilerleten kapı `noRunningEventBlock`ta; ikinci kapı gürültü).
(b) ÜÇ ANAHTAR: çağrı yerlerindeki `emptyKey:` literalleri TAM OLARAK
    {events.cal.now.empty, events.cal.soon.empty, events.cal.recent.empty}
    ve üçü EN+TR ikisinde de var (strings_doctor C5 bloklayıcı değil —
    kilit burada).
(c) KARANLIK VAAT YOK: o üç değerde (iki dilde) rakam · biçim belirteci
    (`%d`/`%@`) · ay adı · ödül sözcüğü (reward/ödül/gold/altın/prize/bonus/
    P1X) · "coming soon"/"on the way"/"yolda" geçmez. Sunucunun 14 gün
    penceresi metne KOPYALANMAZ (sayı çürür).

⚠ Sembol adı bilinçle `emptyState` DEĞİL: `bos_durum_altin_standart_guard`
dört parça (glif+2 metin+KAPI) ister; raf satırı kapı taşımaz, taşımamalı.
`noRunningEventBlock` ve `sezonCanli` dalına DOKUNULMAZ (1cedbd92 dersi).

Mutasyonla kanıtlandı (`if !events.isEmpty` sarmalını geri koymak → (a) ·
TR anahtarını silmek → (b) · boş metne "Rewards up to 500 Gold" → (c)).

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
TAKVIM = SRC / "View" / "Main" / "LiveEventCalendarView.swift"

BEKLENEN_ANAHTARLAR = {
    "events.cal.now.empty",
    "events.cal.soon.empty",
    "events.cal.recent.empty",
}
TABLO_ANAHTAR_TABANI = 200

SECTION_DECL = re.compile(r"\bfunc\s+section\s*\(")
RAF_DECL = re.compile(r"\bfunc\s+rafBosSatiri\s*\(")
TEXT_TITLE = re.compile(r"\bText\s*\(\s*title\s*\)")
IF_SOZCUGU = re.compile(r"(?<![.#\w])if\b")
ESKI_SARMAL = re.compile(r"\bif\s*!\s*events\.isEmpty\b")
BOS_DAL = re.compile(r"\bif\s+events\.isEmpty\s*\{")
RAF_CAGRI = re.compile(r"(?<!func )\brafBosSatiri\s*\(")
EMPTYKEY_LITERAL = re.compile(r'emptyKey\s*:\s*"([^"\n]+)"')
KAPI = re.compile(r"\bButton\s*[({]|\bNavigationLink\b")

# (c) karanlık vaat kütüğü — boş raf satırı için
AYLAR = (
    "jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec|"
    "ocak|şubat|subat|mart|nisan|mayıs|mayis|haziran|temmuz|ağustos|agustos|"
    "eylül|eylul|ekim|kasım|kasim|aralık|aralik"
)
YASAK_DEGER: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("rakam", re.compile(r"\d")),
    ("biçim belirteci", re.compile(r"%(?:\d+\$)?[d@]")),
    ("ay adı", re.compile(rf"\b(?:{AYLAR})\b", re.I)),
    ("ödül sözcüğü", re.compile(r"reward|ödül|odul|\bgold\b|altın|altin|prize|bonus|p1x", re.I)),
    ("vaat", re.compile(r"coming\s+soon|on\s+the\s+way|\byolda\b|çok\s+yakında", re.I)),
)


def govde(kod: str, decl: re.Match[str]) -> str | None:
    """`decl`den sonraki ilk `{`den eşleşen `}`e kadar (yorumsuz kaynak, dize farkında)."""
    i = kod.find("{", decl.end())
    if i < 0:
        return None
    acilis = i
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
                return kod[acilis: i + 1]
        i += 1
    return None


def _dedektor_sinavi() -> str | None:
    eski = "{\n if !events.isEmpty {\n VStack {\n Text(title)\n ForEach(events) { e in card(e) }\n }\n }\n}"
    g = eski
    t = TEXT_TITLE.search(g)
    if not t or not IF_SOZCUGU.search(g[: t.start()]):
        return "eski sarmal (başlık if altında) yakalanmadı"
    yeni = "{\n VStack {\n Text(title)\n ForEach(events) { e in card(e) }\n if events.isEmpty { rafBosSatiri(k, accent: a) }\n }\n}"
    t = TEXT_TITLE.search(yeni)
    if not t or IF_SOZCUGU.search(yeni[: t.start()]):
        return "dürüst gövde yanlış suçlandı"
    if IF_SOZCUGU.search("x.ifEmpty  #if DEBUG  identifier"):
        return "`if` sözcüğü üye/direktif/kimlikle karıştı"
    if not any(d.search("Rewards up to 500 Gold") for _, d in YASAK_DEGER):
        return "ödül vaadi yakalanmadı"
    for cumle in ("Nothing is live right now.", "Nothing scheduled yet.",
                  "Nothing has ended recently.", "Henüz planlanmış bir şey yok."):
        for etiket, d in YASAK_DEGER:
            if d.search(cumle):
                return f"dürüst boş metin yanlış suçlandı ({etiket}): {cumle}"
    return None


def main() -> int:
    ihlaller: list[str] = []

    hata = _dedektor_sinavi()
    if hata:
        print(f"🔴 DEDEKTÖR KÖR: {hata}")
        return 1

    # ── VAKUM
    if not TAKVIM.is_file():
        print(f"🔴 VAKUM: {TAKVIM.relative_to(KOK)} YOK — raf ÖLÇÜLEMEDİ.")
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

    kod = yorumsuz(TAKVIM.read_text(encoding="utf-8", errors="replace"))

    # ── (a) başlık daima
    decl = SECTION_DECL.search(kod)
    if not decl:
        print(f"🔴 KÖR: {TAKVIM.name} içinde `func section(` YOK — raf yeniden adlandırılmış; 'temiz' denemez.")
        return 1
    g = govde(kod, decl)
    if g is None:
        ihlaller.append(f"{TAKVIM.name} — `section` gövdesi OKUNAMADI (süslü parantez eşleşmedi); temiz SAYILMAZ.")
    else:
        t = TEXT_TITLE.search(g)
        if not t:
            ihlaller.append(f"{TAKVIM.name} — `section` gövdesinde `Text(title)` YOK: raf başlığı basılmıyor.")
        elif IF_SOZCUGU.search(g[: t.start()]):
            ihlaller.append(f"{TAKVIM.name} — `Text(title)` bir `if`in ALTINDA: boş raf başlığıyla birlikte yok oluyor (eski kusur geri geldi).")
        if ESKI_SARMAL.search(g):
            ihlaller.append(f"{TAKVIM.name} — `if !events.isEmpty` sarmalı `section` gövdesinde DURUYOR.")
        if not (BOS_DAL.search(g) and RAF_CAGRI.search(g)):
            ihlaller.append(f"{TAKVIM.name} — `if events.isEmpty {{ rafBosSatiri(…) }}` dalı YOK: boş raf sessiz kalıyor.")
        if "emptyKey" not in kod[decl.start(): decl.start() + 200]:
            ihlaller.append(f"{TAKVIM.name} — `section(` imzasında `emptyKey` parametresi YOK.")

    raf = RAF_DECL.search(kod)
    if not raf:
        ihlaller.append(f"{TAKVIM.name} — `func rafBosSatiri(` YOK.")
    else:
        rg = govde(kod, raf) or ""
        if "Image(" not in rg or "Text(" not in rg:
            ihlaller.append(f"{TAKVIM.name} — `rafBosSatiri` glif + metin taşımıyor.")
        if KAPI.search(rg):
            ihlaller.append(f"{TAKVIM.name} — `rafBosSatiri` KAPI taşıyor: ilerleten buton `noRunningEventBlock`ta, raf satırında ikinci kapı gürültüdür.")

    # ── (b) üç anahtar: çağrı yerleri + iki tablo
    bulunan = set(EMPTYKEY_LITERAL.findall(kod))
    if bulunan != BEKLENEN_ANAHTARLAR:
        ihlaller.append(
            f"{TAKVIM.name} — `emptyKey:` literalleri beklenen küme değil: "
            f"eksik {sorted(BEKLENEN_ANAHTARLAR - bulunan)} · fazla {sorted(bulunan - BEKLENEN_ANAHTARLAR)}"
        )
    for a in sorted(BEKLENEN_ANAHTARLAR):
        for dil in ("en", "tr"):
            if a not in sozluk[dil]:
                ihlaller.append(f"`{a}` {dil} tablosunda YOK — SwiftUI hata vermez, anahtarın ADINI basar.")

    # ── (c) karanlık vaat yok
    taranan = 0
    for dil in ("en", "tr"):
        for a in sorted(BEKLENEN_ANAHTARLAR):
            deger = sozluk[dil].get(a)
            if deger is None:
                continue
            taranan += 1
            for etiket, desen in YASAK_DEGER:
                m = desen.search(deger)
                if m:
                    ihlaller.append(f"{dil} `{a}` = \"{deger[:56]}\" — boş raf satırında {etiket} («{m.group(0)}»): tarih/ödül VAAT EDİLMEZ.")

    if ihlaller:
        print(f"🔴 RAF BAŞLIĞI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ RAF BAŞLIĞI TEMİZ")
    print(f"   · {TAKVIM.name}: `Text(title)` if-dışında; boş raf `rafBosSatiri` (glif+metin, kapı yok)")
    print(f"   · {len(BEKLENEN_ANAHTARLAR)} `emptyKey` anahtarı çağrılıyor, EN+TR'de var ({taranan} değer tarandı)")
    print("   · boş metinde rakam/tarih/ödül/vaat yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
