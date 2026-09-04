#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
COMBO MERDİVENİ SİCİLİ NÖBETİ — ulaşılan basamak işaretli mi? (2026-09-04, İÇ-A8)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
El kitabındaki Combo Merdiveni (`LFATutorialView#comboLadderSection`) on
basamağı `ComboTier` enum'undan türetiyordu ama `lfaPeakCombo` okuması
SIFIRDI: merdiven herkese aynı statik tabloydu, oyuncunun ulaştığı basamak
işaretsizdi. Şimdi cihaz-yerel yüksek-su işareti OKUNUR, `ComboTier.forCombo`
ile basamağa çevrilir; ulaşılan basamak ve altı dolgu + ✓, zirve basamağı
"ZİRVEN" çipini alır. Peak 0 → `.idle` → hiçbir satır işaretli (ZeroLaw).

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. Gövde `"lfaPeakCombo"` OKUR ve `forCombo(` ile basamağa çevirir.
2. Ulaşılan basamak KENDİNİ de işaretler: `tier.rawValue <= reached.rawValue`.
   `<` olsaydı spark'a çıkan oyuncu 1/10'u BOŞ görürdü — sicil bir basamak
   geriden gelirdi.
3. Bu dosya `lfaPeakCombo`ya YAZMAZ: iki yazar var (LFAOmegatsuResultHost +
   LFAPlayView onDisappear), üçüncüsü açılmaz.
4. Gövdede EŞİK LİTERALİ YOK (10 / 100 / 1_000 …): peak→basamak eşlemesinin
   tek kaynağı `ComboTier.forCombo` (LFA DONUK). `normalize*(…)` boyut
   çağrıları ve dize gövdeleri ölçüm dışıdır.
5. `forCombo`nun ZeroLaw dalı yerinde: `..<1` → `.idle`. Bu dal kayarsa
   peak 0'da satır işaretlenir — "kazanılmamışın glifi".
6. Çip anahtarı `lfa.ladder.yourPeak` EN ve TR tablosunda CANLI. Eksikse
   oyuncu ekranda ham anahtar okur; bu nöbet o hâli yeşil saymaz.

═══ VAKUM KORUMALARI ════════════════════════════════════════════════════════
· Sembol (`private var comboLadderSection: some View`) ağaçta YOKSA ya da
  birden çok dosyadaysa exit 1 — bu "ihlal yok" DEĞİL, KÖRLÜKTÜR.
· `enum ComboTier` / `static func forCombo` çözülemezse exit 1.
· Yorumlar sökülür (`tools/ortak/kaynak.yorumsuz`) — bu kalemin kendi
  gerekçe yorumu `lfaPeakCombo` ve `forCombo` dizelerini içerir; yorumu
  okuyan bir nöbet kendi kurulumunu ölçerdi.

Mutasyonla kanıtlandı (2026-09-04):
  (a) `UserDefaults.standard.integer(forKey: "lfaPeakCombo")` → `0`  → KIRMIZI
  (b) `tier.rawValue <= reached.rawValue` → `tier.rawValue < reached.rawValue` → KIRMIZI

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = KOK / "CryptoHighway"
EN = SWIFT_KOK / "Localization" / "en.lproj" / "Localizable.strings"
TR = SWIFT_KOK / "Localization" / "tr.lproj" / "Localizable.strings"

sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402

BOLUM = r"private\s+var\s+comboLadderSection\s*:\s*some\s+View\b"
ANAHTAR = "lfaPeakCombo"
CIP_ANAHTARI = "lfa.ladder.yourPeak"

# ComboTier.forCombo'nun eşik ailesi — gövdede ÇIPLAK geçmesi yasak. Sayı bir
# karşılaştırmada da, bir aralıkta da olsa aynı şey: ikinci bir merdiven.
ESIK_LITERALI = re.compile(
    r"(?<![\w.])(?:10|100|1_?000|10_?000|100_?000|1_?000_?000|10_?000_?000|"
    r"100_?000_?000|1_?000_?000_?000)(?![\w.])"
)


def swift_dosyalari(kok: Path):
    for r, _, fs in os.walk(kok):
        for f in sorted(fs):
            if f.endswith(".swift"):
                yield Path(r) / f


def govde_cikar(kod: str, desen: str):
    """`desen` ile başlayan yapının gövdesini SÜSLÜ PARANTEZ DENGESİYLE keser."""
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
    """`normalize(10)` / `normalizeWidth(34)` bir eşik değil bir boyuttur."""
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

    # ── 0) SEMBOLLE dosya bul — yol sabiti YOK.
    tasiyicilar = sembolle_bul(BOLUM)
    if not tasiyicilar:
        print("🔴 KÖR — SEMBOL KAYBOLDU: `private var comboLadderSection: some View` ağaçta YOK.")
        print("   Bu 'ihlal yok' DEĞİLDİR; nöbet ölçeceği şeyi bulamadı.")
        return 1
    if len(tasiyicilar) > 1:
        print("🔴 KÖR: `comboLadderSection` %d dosyada — hangisi ölçülecek?" % len(tasiyicilar))
        for p in tasiyicilar:
            print("   ✕ %s" % p.relative_to(KOK))
        return 1
    hedef = tasiyicilar[0]
    dosya_kod = yorumsuz(hedef.read_text(encoding="utf-8"))
    govde = govde_cikar(dosya_kod, BOLUM)
    if govde is None:
        print("🔴 KÖR: `comboLadderSection` gövdesi okunamadı (parantez dengesi).")
        return 1

    # ── 1) Sicil OKUNUYOR mu ve basamağa ÇEVRİLİYOR mu.
    if '"%s"' % ANAHTAR not in govde:
        ihlaller.append(
            "`comboLadderSection` `\"%s\"` OKUMUYOR — merdiven herkese aynı statik "
            "tablo, ulaşılan basamak işaretsiz (kapatılan kusurun kendisi)." % ANAHTAR
        )
    if "forCombo(" not in govde:
        ihlaller.append(
            "`comboLadderSection` `forCombo(` ÇAĞIRMIYOR — peak basamağa çevrilmiyor "
            "ya da eşleme elle yazılmış (tek kaynak ComboTier.forCombo)."
        )
    if "reached.rawValue" not in govde:
        ihlaller.append("`comboLadderSection` `reached.rawValue` kullanmıyor — işaret kararı yok.")

    # ── 2) Ulaşılan basamak KENDİNİ de işaretler.
    if not re.search(
        r"tier\.rawValue\s*<=\s*reached\.rawValue|reached\.rawValue\s*>=\s*tier\.rawValue", govde
    ):
        ihlaller.append(
            "Ulaşılan basamak KENDİNİ işaretlemiyor: `tier.rawValue <= reached.rawValue` "
            "yok. `<` ile spark'a çıkan oyuncu 1/10'u boş görür."
        )

    # ── 3) Bu dosya sicile YAZMAZ.
    if re.search(r"\.set\([^)]*forKey:\s*\"%s\"" % ANAHTAR, dosya_kod) or re.search(
        r'@AppStorage\(\s*"%s"' % ANAHTAR, dosya_kod
    ):
        ihlaller.append(
            "`%s` bu dosyada YAZILIYOR — iki yazar var (LFAOmegatsuResultHost + "
            "LFAPlayView), üçüncüsü açılmaz." % ANAHTAR
        )

    # ── 4) Gövdede eşik literali YOK.
    olcum = boyutlari_sok(dizeleri_sok(govde))
    esikler = sorted(set(ESIK_LITERALI.findall(olcum)))
    if esikler:
        ihlaller.append(
            "`comboLadderSection` gövdesinde EŞİK LİTERALİ: %s — peak→basamak "
            "eşlemesinin tek kaynağı `ComboTier.forCombo` (LFA DONUK). İkinci "
            "merdiven sessizce ayrışır." % ", ".join(esikler)
        )

    # ── 5) Kaynak enum çözülüyor mu + ZeroLaw dalı yerinde mi (SALT-OKUR).
    enum_dosyalari = sembolle_bul(r"enum\s+ComboTier\s*:")
    if len(enum_dosyalari) != 1:
        print("🔴 KÖR: `enum ComboTier` %d dosyada — kaynak çözülemedi." % len(enum_dosyalari))
        return 1
    enum_kod = yorumsuz(enum_dosyalari[0].read_text(encoding="utf-8"))
    enum_govde = govde_cikar(enum_kod, r"enum\s+ComboTier\s*:")
    fc_govde = govde_cikar(enum_govde or "", r"static\s+func\s+forCombo\s*\(") if enum_govde else None
    if not fc_govde:
        print("🔴 KÖR: `ComboTier.forCombo` gövdesi çözülemedi (%s)." % enum_dosyalari[0].relative_to(KOK))
        return 1
    if not re.search(r"case\s+\.\.<\s*1\s*:\s*return\s+\.idle", fc_govde):
        ihlaller.append(
            "`ComboTier.forCombo` ZeroLaw dalı (`..<1 → .idle`) bulunamadı — peak 0'da "
            "bir satır işaretlenebilir (kazanılmamışın glifi)."
        )
    notlar.append("kaynak: %s#ComboTier.forCombo (salt-okur)" % enum_dosyalari[0].relative_to(KOK))

    # ── 6) Çip anahtarı EN + TR'de CANLI (ham anahtar basılmaz).
    if ('"%s"' % CIP_ANAHTARI) not in govde:
        ihlaller.append("Zirve çipi `AppLocale.t(\"%s\")` gövdede yok." % CIP_ANAHTARI)
    for etiket, yol in (("EN", EN), ("TR", TR)):
        if not yol.exists():
            print("🔴 KÖR: %s tablosu yok: %s" % (etiket, yol))
            return 1
        kayit = strings_kayitlari(yol.read_text(encoding="utf-8"))
        deger = kayit.get(CIP_ANAHTARI, "")
        if not deger.strip():
            ihlaller.append(
                "`%s` %s tablosunda YOK/BOŞ — oyuncu ekranda ham anahtar okur." % (CIP_ANAHTARI, etiket)
            )

    if ihlaller:
        print("🔴 COMBO MERDİVENİ SİCİLİ İHLALİ: %d  (%s)\n" % (len(ihlaller), hedef.relative_to(KOK)))
        for i in ihlaller:
            print("   ✕ %s" % i)
        return 1

    print("✅ COMBO MERDİVENİ SİCİLİ TEMİZ  (%s)" % hedef.relative_to(KOK))
    print("   · sicil okunur (`%s`) · forCombo ile basamak · <= (kendini işaretler) · yazar değil" % ANAHTAR)
    print("   · eşik literali 0 · ZeroLaw dalı yerinde · `%s` EN+TR canlı" % CIP_ANAHTARI)
    for n in notlar:
        print("   · %s" % n)
    return 0


if __name__ == "__main__":
    sys.exit(main())
