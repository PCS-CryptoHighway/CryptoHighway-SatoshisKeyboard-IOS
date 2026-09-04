#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
STREAK ROZET MERDİVENİ NÖBETİ — yedi rozet, tek kaynak (2026-09-04, İÇ-A9)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Streak Hub'daki vitrin (`StreakHubView#streakFramesShowcase`) DÖRT uydurma
kart çiziyordu: yerel `StreakFrame` yapısı + Bronze/Silver/Gold/Diamond adları
+ SF Symbols ikonları. Kanonik altı eşiğin (`StreakTier.milestones`) yalnız
üçü görünüyordu; diskteki YEDİ rozet varlığı (`StreakBadgeT1…T7`) hiç
kullanılmıyordu — "1000" mirasının son kalıntısı. Şimdi vitrin
`StreakTier.allCases` üzerinden yedi gerçek rozeti çizer; eşik metni
`milestones`ten `forStreak` ile TÜRETİLİR, elle yazılmaz.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. Merdiven bölgesi (`streakFramesShowcase` + `badgeRung` + `girisGunu`)
   `StreakTier.allCases` · `.assetName` · `StreakTier.milestones` ·
   `forStreak(` · `"streak.frame.dayPlus"` taşır.
2. `allCases` DİLİMLENMEZ (`dropLast`/`prefix`/`filter`…): rozet sayısı
   enum'dan gelir, elle kısılmaz.
3. Bölgede ELLE EŞİK YOK — yasak küme `StreakTier.milestones`tan OKUNUR
   (elle liste yazılmaz; kaynak büyürse yasak da büyür).
4. Sıfırda kazanılmış-görünüm yok: kazanım/vurgu `streak > 0` kapısından
   geçer; kilitli rozet `saturation(` ile soluklaşır.
5. Kalıntı yok: `StreakFrame` · `streakFrames` · `frameCard` · "Bronze" ·
   "Silver" · "Gold" · "Diamond" dosyada geçmez.
6. Enum kademe sayısı == diskteki `StreakBadgeT*.imageset` sayısı ve
   `assetName` sözleşmesi (`StreakBadgeT\\(rawValue)`) yerinde — yoksa bir
   rozet boş kare çizer.
7. `streak.frame.dayPlus` EN ve TR'de CANLI ve `%d` taşır.

═══ VAKUM KORUMALARI ════════════════════════════════════════════════════════
· Sembol yoksa/çoksa exit 1 (KÖR). `enum StreakTier` çözülemezse exit 1.
· `milestones` dizisi ayrıştırılamazsa exit 1 — yasak küme boş kalıp
  sessiz yeşil üretemez.
· Yorumlar sökülür (`tools/ortak/kaynak.yorumsuz`): bu kalemin gerekçe
  yorumu eski adları (Bronze…) ve eşikleri anar.

⚠ İKİZ (bloklamaz, raporlanır): `StreakTutorialSheet` hâlâ
  `streak.tut.frames.bronze…diamond` ile dört eski adı öğretiyorsa nöbet
  bunu ⚠ ile basar — o dosya bu kalemin kapsamı dışıdır, borç görünür kalır.

Mutasyonla kanıtlandı (2026-09-04):
  (a) `StreakTier.allCases.reversed()` → `StreakTier.allCases.dropLast().reversed()` → KIRMIZI
  (b) `girisGunu` içine elle `30` → KIRMIZI

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = KOK / "CryptoHighway"
KATALOG = SWIFT_KOK / "Assets.xcassets"
EN = SWIFT_KOK / "Localization" / "en.lproj" / "Localizable.strings"
TR = SWIFT_KOK / "Localization" / "tr.lproj" / "Localizable.strings"

sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402

VITRIN = r"private\s+var\s+streakFramesShowcase\s*:\s*some\s+View\b"
ROZET = r"private\s+func\s+badgeRung\s*\("
GIRIS = r"private\s+static\s+func\s+girisGunu\s*\("
GUN_ANAHTARI = "streak.frame.dayPlus"
IKIZ_ANAHTARI = "streak.tut.frames.bronze"

KALINTI_SEMBOL = [r"\bStreakFrame\b", r"\bstreakFrames\b", r"\bframeCard\b"]
KALINTI_AD = ['"Bronze"', '"Silver"', '"Gold"', '"Diamond"']
DILIM = re.compile(r"allCases\s*\.\s*(dropLast|dropFirst|prefix|suffix|filter|removeLast|removeFirst)\b")


def swift_dosyalari(kok: Path):
    for r, _, fs in os.walk(kok):
        for f in sorted(fs):
            if f.endswith(".swift"):
                yield Path(r) / f


def govde_cikar(kod: str, desen: str):
    m = re.search(desen, kod)
    if not m:
        return None
    i = kod.find("{", m.end() - 1)
    if i < 0:
        return None
    derinlik = 0
    for j in range(i, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i : j + 1]
    return None


def dizeleri_sok(s: str) -> str:
    return re.sub(r'"(?:\\.|[^"\\])*"', '""', s)


def boyutlari_sok(s: str) -> str:
    return re.sub(r"\bnormalize\w*\([^()]*\)", "normalize()", s)


def sembolle_bul(desen: str):
    isabet = []
    for p in swift_dosyalari(SWIFT_KOK):
        try:
            ham = p.read_text(encoding="utf-8")
        except OSError:
            continue
        if re.search(desen, yorumsuz(ham)):
            isabet.append(p)
    return isabet


def main() -> int:
    ihlaller: list = []
    notlar: list = []

    # ── 0) SEMBOLLE dosya bul.
    tasiyicilar = sembolle_bul(VITRIN)
    if not tasiyicilar:
        print("🔴 KÖR — SEMBOL KAYBOLDU: `private var streakFramesShowcase: some View` ağaçta YOK.")
        return 1
    if len(tasiyicilar) > 1:
        print("🔴 KÖR: `streakFramesShowcase` %d dosyada — hangisi ölçülecek?" % len(tasiyicilar))
        return 1
    hedef = tasiyicilar[0]
    dosya_kod = yorumsuz(hedef.read_text(encoding="utf-8"))

    parcalar = {}
    for ad, desen in (("streakFramesShowcase", VITRIN), ("badgeRung", ROZET), ("girisGunu", GIRIS)):
        g = govde_cikar(dosya_kod, desen)
        if g is None:
            print("🔴 KÖR: `%s` gövdesi bulunamadı — yeniden adlandırma sessiz yeşil üretemez." % ad)
            return 1
        parcalar[ad] = g
    bolge = "\n".join(parcalar.values())

    # ── Kaynak enum (SALT-OKUR): kademe sayısı + milestones + assetName sözleşmesi.
    enum_dosyalari = sembolle_bul(r"enum\s+StreakTier\s*:")
    if len(enum_dosyalari) != 1:
        print("🔴 KÖR: `enum StreakTier` %d dosyada — kaynak çözülemedi." % len(enum_dosyalari))
        return 1
    enum_govde = govde_cikar(yorumsuz(enum_dosyalari[0].read_text(encoding="utf-8")), r"enum\s+StreakTier\s*:")
    if not enum_govde:
        print("🔴 KÖR: `StreakTier` gövdesi okunamadı.")
        return 1
    kademeler = re.findall(r"\bcase\s+t(\d+)\b", enum_govde)
    m_ms = re.search(r"static\s+let\s+milestones\s*:\s*\[Int\]\s*=\s*\[([^\]]*)\]", enum_govde)
    if not m_ms:
        print("🔴 KÖR: `StreakTier.milestones` ayrıştırılamadı — yasak küme boş kalamaz.")
        return 1
    milestones = [int(x) for x in re.findall(r"\d[\d_]*", m_ms.group(1).replace("_", ""))]
    if not kademeler or not milestones:
        print("🔴 KÖR: kademe (%d) ya da kilometre taşı (%d) sayısı sıfır." % (len(kademeler), len(milestones)))
        return 1
    if not re.search(r'"StreakBadgeT\\\(rawValue\)"', enum_govde):
        ihlaller.append("`StreakTier.assetName` sözleşmesi (`\"StreakBadgeT\\(rawValue)\"`) bulunamadı — rozet adı çözülemez.")

    # ── 1) Bölge kaynaktan türüyor mu.
    for gerek, mesaj in (
        ("StreakTier.allCases", "yedi rozet enum'dan gelmiyor"),
        (".assetName", "gerçek rozet varlığı (`Image(tier.assetName)`) çizilmiyor"),
        ("StreakTier.milestones", "eşik metni kanonik `milestones`tan türemiyor"),
        ("forStreak(", "mevcut kademe `StreakTier.forStreak` ile bulunmuyor"),
        ('"%s"' % GUN_ANAHTARI, "eşik metni `%s` anahtarıyla basılmıyor" % GUN_ANAHTARI),
    ):
        if gerek not in bolge:
            ihlaller.append("Merdiven bölgesinde `%s` YOK — %s." % (gerek, mesaj))

    # ── 2) allCases dilimlenmez.
    md = DILIM.search(bolge)
    if md:
        ihlaller.append(
            "`allCases.%s` — rozet sayısı elle kısılmış; merdiven enum'un tamamını "
            "çizmeli (%d kademe)." % (md.group(1), len(kademeler))
        )

    # ── 3) Elle eşik yok — yasak küme milestones'tan OKUNDU.
    olcum = boyutlari_sok(dizeleri_sok(bolge))
    yasak = re.compile(r"(?<![\w.])(?:%s)(?![\w.])" % "|".join(str(m) for m in sorted(milestones, reverse=True)))
    elle = sorted(set(yasak.findall(olcum)), key=int)
    if elle:
        ihlaller.append(
            "Merdiven bölgesinde ELLE EŞİK: %s — tek kaynak `StreakTier.milestones` %s; "
            "ikinci kopya sessizce ayrışır." % (", ".join(elle), milestones)
        )

    # ── 4) Sıfırda kazanılmış-görünüm yok.
    if not re.search(r"\bstreak\s*>\s*0\b", bolge):
        ihlaller.append(
            "Merdiven bölgesinde `streak > 0` kapısı YOK — sıfır seride giriş rozeti "
            "kazanılmış gibi durur (hero'daki 'SIFIRDA ROZET ÇİZİLMEZ' kararının ikizi)."
        )
    if "saturation(" not in bolge:
        ihlaller.append("Kilitli rozet soluklaştırılmıyor (`saturation(` yok) — kilitli ile kazanılmış aynı görünür.")

    # ── 5) Kalıntı yok.
    for desen in KALINTI_SEMBOL:
        if re.search(desen, dosya_kod):
            ihlaller.append("Kalıntı: `%s` dosyada hâlâ var — uydurma kart mirası sökülmemiş." % desen.strip("\\b"))
    for ad in KALINTI_AD:
        if ad in dosya_kod:
            ihlaller.append("Kalıntı: %s adı dosyada hâlâ var — rozet adları enum/varlıktan gelir." % ad)

    # ── 6) Enum kademe sayısı == diskteki imageset sayısı.
    if not KATALOG.is_dir():
        print("🔴 KÖR: varlık kataloğu yok: %s" % KATALOG)
        return 1
    diskteki = sorted(
        int(m.group(1))
        for d in os.listdir(KATALOG)
        for m in [re.fullmatch(r"StreakBadgeT(\d+)\.imageset", d)]
        if m
    )
    beklenen = sorted(int(k) for k in kademeler)
    if diskteki != beklenen:
        ihlaller.append(
            "Enum kademeleri %s ile diskteki rozetler %s AYRIŞIYOR — eksik olan kademe "
            "boş kare çizer." % (beklenen, diskteki)
        )
    notlar.append("kaynak: %s#StreakTier (%d kademe · milestones %s) · disk %d imageset"
                  % (enum_dosyalari[0].relative_to(KOK), len(kademeler), milestones, len(diskteki)))

    # ── 7) Gün anahtarı EN+TR canlı ve %d taşır.
    for etiket, yol in (("EN", EN), ("TR", TR)):
        if not yol.exists():
            print("🔴 KÖR: %s tablosu yok: %s" % (etiket, yol))
            return 1
        deger = strings_kayitlari(yol.read_text(encoding="utf-8")).get(GUN_ANAHTARI, "")
        if "%d" not in deger:
            ihlaller.append("`%s` %s tablosunda yok ya da `%%d` taşımıyor (değer: %r)." % (GUN_ANAHTARI, etiket, deger))

    # ── ⚠ İKİZ (bloklamaz): tutorial hâlâ dört eski adı öğretiyor mu.
    ikiz = [p for p in swift_dosyalari(SWIFT_KOK) if '"%s"' % IKIZ_ANAHTARI in yorumsuz(p.read_text(encoding="utf-8"))]

    if ihlaller:
        print("🔴 STREAK ROZET MERDİVENİ İHLALİ: %d  (%s)\n" % (len(ihlaller), hedef.relative_to(KOK)))
        for i in ihlaller:
            print("   ✕ %s" % i)
        return 1

    print("✅ STREAK ROZET MERDİVENİ TEMİZ  (%s)" % hedef.relative_to(KOK))
    print("   · allCases (dilimsiz) · assetName · milestones→forStreak · elle eşik 0 · streak>0 kapısı · kalıntı 0")
    for n in notlar:
        print("   · %s" % n)
    if ikiz:
        print("   ⚠ İKİZ AÇIK (bloklamaz): `%s` hâlâ şurada — tutorial dört eski adı (Bronze…Diamond) öğretiyor: %s"
              % (IKIZ_ANAHTARI, ", ".join(str(p.relative_to(KOK)) for p in ikiz)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
