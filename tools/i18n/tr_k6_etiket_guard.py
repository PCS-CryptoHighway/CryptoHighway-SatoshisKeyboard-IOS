#!/usr/bin/env python3
"""
TR K6 ETİKET NÖBETİ — TR ekranda İngilizce etiket, sonek yüzde, tek harf saat
(iOS 4. dalga · K6 sonrası TR düzeltme dilimi, 2026-10-08)

═══ NEDEN ═════════════════════════════════════════════════════════════════
SK-m1c kabul turu (59799879) ve bu dilimin "önce" kareleri TR ekranda şunları
gösterdi: STATS "CAREER · ALL-TIME · PERIOD", günlük kartın çipi EN'de "DAY"
TR'de "PERIOD" (çip, yerelleşmiş başlığın İngilizce önekine bakıyordu),
onboarding "Next", Sefer yolu "4h · 8h · 12h", yüzde "10%". Hepsi aynı
sınıftır: kod, metni tablodan geçirmeden ya da dil almadan basıyor. Plan §0.3
rol kuralı: bir örnek → aynı roldeki her yer. Bu nöbet o rolleri adıyla
yakalar; tek tek ekran değil, kalıp.

Kural kaynakları: KARAR 52 (i) yüzde TR `%10` · KARAR 57 (bir EN rol her TR
yüzeyde tek kelime; İngilizce kalan terim EN ile birebir) · KARAR 58 (d) TR
süre birimi sa · sn · dk · gün, tek harf yok; (c) TP · SL · TRAIL iki dilde
aynı · KARAR 62 (biçimleyici dil alır).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Y1 ETİKET ANAHTARI — `Text("…")`, `Text(LocalizedStringKey("…"))` ve
     `GradientButton`/`CustomButton` `title:` düz dizesi tabloda aranır;
     anahtar `tr.lproj/Localizable.strings`ta YOKSA TR ekranda İngilizce
     kalır → 🔴. İki dilde aynı kalan terim (STREAK, CLASH, FPS…) TR
     tablosuna aynı değerle yazılır: karar koda değil tabloya düşer.
  Y2 HOLO ÇİPİ — `.holoFrame(… label: "…")` düz dize → 🔴 (çip `Text(String)`
     basar, tablo görmez).
  Y3 SONEK YÜZDE — Swift'te dil almayan yüzde: `"\\(x)%"`, `"…%%"` biçimi,
     `+ "%"`, sabit `"98.9%"` → 🔴. Doğrusu `SKSayi.bps/yuzde(…, dil:)`.
     İzinli: çekirdek biçimleyiciler, EN yedek sözlükleri (`*Metin.swift`),
     aynı satırda dil dalı (`== .tr ?`).
  Y4 TEK HARF SÜRE — `"\\(n)h"`, `"\\(d)d"`, `"\\(m)m"`, `"\\(s)s"`,
     `"%dh %02dm"` → 🔴. Doğrusu `SureBirimi` ya da `SKGecenSure` (TR
     sa · gün · dk · sn). Sunum paneli KARAR 24 gereği EN (izinli).
  Y5 İNGİLİZCE BAŞLIĞA DALLANMA — yerelleşmiş metnin İngilizce sözcüğüne
     bakan dal (`title.contains("Daily")`, `prefix(6) == "DAILY "`) → 🔴:
     TR'de dal hep yanlış kola düşer.

═══ VAKUM ═════════════════════════════════════════════════════════════════
Swift dosyası < 800, Y1 adayı < 300 ya da TR tablosu < 3000 anahtar ise
"ölçülemedi" (çıkış 2, kırmızı sayılır).

Koşu: python3 tools/i18n/tr_k6_etiket_guard.py
Mutasyon: python3 tools/i18n/tr_k6_etiket_mutasyon.py
"""
import os
import re
import sys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
KAYNAK = os.environ.get("TR_K6_KAYNAK") or os.path.join(KOK, "CryptoHighway")   # mutasyon kopyası için
TR_TABLO = os.path.join(KAYNAK, "Localization", "tr.lproj", "Localizable.strings")

ANAHTAR = re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=', re.M)
DIZE = r'"((?:[^"\\]|\\.)*)"'

# Y1 — düz etiket
Y1_TEXT = re.compile(r'\bText\(\s*(?:LocalizedStringKey\(\s*)?' + DIZE + r'\s*\)')
Y1_DUGME = re.compile(r'\b(?:GradientButton|CustomButton)\(')
Y1_TITLE = re.compile(r'\btitle:\s*(.*)$')
# Y2 — holo çipi
Y2 = re.compile(r'\.holoFrame\(.*?\blabel:\s*(?:[^"(),]*\?\s*)?"')
# Y3 — sonek yüzde
INTERP = r'\\\((?:[^()]|\([^()]*\))*\)'
Y3_KALIPLAR = [
    ("interp%", re.compile(INTERP + r'%')),
    ("bicim%%", re.compile(r'String\(format:\s*"[^"]*%%"')),
    ('+ "%"', re.compile(r'\+\s*"%"')),
    ("sabit%", re.compile(r'"[+-]?\d+(?:[.,]\d+)?%"')),
    ('"0.00%"', re.compile(r'"0\.00%"')),
]
Y3_IZINLI_DOSYA = {
    "SK/Cekirdek/SKSayi.swift",          # tek yüzde biçimleyicisi (dil alır)
    "SK/Cekirdek/SKSanalDolar.swift",    # EN dalı (dil alan sarmalayıcı)
    "Extensions&Enums/KanonikYuzde.swift",  # yalnız TR dalı (`%` önde)
}
# EN KANONİK kaynak dizeler: `drop_merdiveni_aynasi_guard` bunları sunucuyla
# hane hane karşılaştırır; gösterim `KanonikYuzde.yerel` ile dile çevrilir.
Y3_KANONIK_FONK = {
    ("View/Main/Streak/StreakHubView.swift", "formatTierRate"),
    ("View/Main/Streak/StreakHubView.swift", "tamOran"),
}
Y3_KANONIK_SATIR = re.compile(r'\bDropRateRow\(.*\bchance:\s*"')
Y3_IZINLI_SATIR = re.compile(r'==\s*\.tr\s*\?|dil\s*==\s*\.tr|\.en\s*:|//\s*EN\b')
# Y4 — tek harf süre birimi (h · d · m · s): `"\(n)h"`, `"\(d)d \(h)h"`, `"%dh %02dm"`
Y4 = re.compile(INTERP + r'[hdms](?=[ "·/)])|%\d*d[hdms](?=[ "·/)])')
Y4_IZINLI_DOSYA = {
    "SK/Cekirdek/SKGecenSure.swift",       # dil dalı (`tr ? "4 sa" : "4h"`)
    "Extensions&Enums/SureBirimi.swift",   # dil dalı
    "SK/Sunum/SKSunumDurumu.swift",        # sunum paneli bilerek EN (KARAR 24 presenter istisnası)
}
# Y5 — İngilizce başlığa dallanma
Y5 = re.compile(r'\.contains\("(?:Daily|Weekly|Monthly)"\)|prefix\(\d+\)\s*==\s*"DAILY ')


def swift_dosyalari():
    for kok, _, dosyalar in os.walk(KAYNAK):
        for d in dosyalar:
            if d.endswith(".swift"):
                yield os.path.join(kok, d)


def satirlar(yol):
    """#Preview'dan sonrası, yorum satırları ve `@available(*, deprecated)`
    gövdeleri ölçülmez: oyuncuya gitmezler (dilsiz geçiş sarmalayıcılarının
    çağıranı yok; çağıran doğarsa derleyici uyarır, `sk_sayi_bicim_guard`
    çağrı yerini yakalar)."""
    eskimis = False   # deprecated işaretinden sonra, gövde kapanana dek
    derinlik = 0
    acildi = False
    with open(yol, encoding="utf-8") as f:
        for no, ham in enumerate(f, 1):
            if ham.lstrip().startswith("#Preview"):
                return
            s = ham.lstrip()
            if s.startswith("//") or s.startswith("*") or s.startswith("///"):
                continue
            kod = re.split(r'(?<!:)//(?![^"]*"[^"]*$)', ham, maxsplit=1)[0]
            if "@available(*, deprecated" in kod:
                eskimis, derinlik, acildi = True, 0, False
                continue
            if eskimis:
                derinlik += kod.count("{") - kod.count("}")
                acildi = acildi or "{" in kod
                if acildi and derinlik <= 0:
                    eskimis = False
                continue
            yield no, kod


def tr_anahtarlari():
    with open(TR_TABLO, encoding="utf-8") as f:
        return set(m.group(1) for m in ANAHTAR.finditer(f.read()))


def etiket_mi(s):
    return "\\(" not in s and re.search(r"[A-Za-z]{2,}", s) is not None


def main():
    anahtarlar = tr_anahtarlari()
    ihlal = []
    dosya_say = 0
    aday = 0
    for yol in sorted(swift_dosyalari()):
        dosya_say += 1
        goreli = os.path.relpath(yol, KAYNAK)
        dugme_kalan = 0
        fonk = ""
        for no, kod in satirlar(yol):
            fm = re.search(r'\bfunc\s+(\w+)', kod)
            if fm:
                fonk = fm.group(1)
            yer = f"{goreli}:{no}"
            # Y1
            for m in Y1_TEXT.finditer(kod):
                s = m.group(1)
                if etiket_mi(s):
                    aday += 1
                    if s not in anahtarlar:
                        ihlal.append(("Y1", yer, s))
            if Y1_DUGME.search(kod):
                dugme_kalan = 4
            if dugme_kalan:
                t = Y1_TITLE.search(kod)
                if t:
                    for d in re.finditer(DIZE, t.group(1)):
                        s = d.group(1)
                        # `x == "ALL" ? … : …` karşılaştırması etiket değildir
                        if re.search(r'[=!]=\s*$', t.group(1)[:d.start()]):
                            continue
                        if etiket_mi(s):
                            aday += 1
                            if s not in anahtarlar:
                                ihlal.append(("Y1", yer, s))
                    dugme_kalan = 0
                else:
                    dugme_kalan -= 1
            # Y2
            if Y2.search(kod):
                ihlal.append(("Y2", yer, kod.strip()[:80]))
            # Y3
            if goreli not in Y3_IZINLI_DOSYA and not goreli.endswith("Metin.swift") \
                    and (goreli, fonk) not in Y3_KANONIK_FONK \
                    and not Y3_KANONIK_SATIR.search(kod) \
                    and not Y3_IZINLI_SATIR.search(kod):
                for ad, k in Y3_KALIPLAR:
                    if k.search(kod):
                        ihlal.append(("Y3", yer, f"{ad}: {kod.strip()[:80]}"))
                        break
            # Y4
            if goreli not in Y4_IZINLI_DOSYA and Y4.search(kod):
                ihlal.append(("Y4", yer, kod.strip()[:80]))
            # Y5
            if Y5.search(kod):
                ihlal.append(("Y5", yer, kod.strip()[:80]))

    if dosya_say < 800 or aday < 300 or len(anahtarlar) < 3000:
        print(f"⚪ ÖLÇÜLEMEDİ (vakum): swift={dosya_say} y1_aday={aday} tr_anahtar={len(anahtarlar)}")
        return 2
    if ihlal:
        print(f"🔴 TR K6 etiket nöbeti: {len(ihlal)} ihlal (swift={dosya_say} y1_aday={aday})")
        for yasa, yer, s in ihlal:
            print(f"  {yasa} {yer}  {s}")
        return 1
    print(f"🟢 TR K6 etiket nöbeti: 0 ihlal (swift={dosya_say} y1_aday={aday} tr_anahtar={len(anahtarlar)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
