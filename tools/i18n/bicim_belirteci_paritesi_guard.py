#!/usr/bin/env python3
"""BİÇİM BELİRTECİ PARİTESİ — çeviri "var" görünüp DEĞERİ bozamaz.

═══ NİYE VAR ══════════════════════════════════════════════════════════════
`String(format:)` argümanları belirteç EŞLEMESİNE göre yerleştirir. EN ve TR
aynı anahtarda farklı belirteç kullanırsa üç şey olabilir ve ÜÇÜ DE SESSİZDİR:
  · argüman YANLIŞ YERE gider  (fiyat, seviye ve eşya adı yer değiştirir)
  · argüman EKSİK kalır         (`(null)` basılır)
  · uygulama ÇÖKER              (fazla belirteç, çöp bellek okuması)

Ve bu sınıf `strings_doctor`ın hiçbir kovasında YOK: C5 anahtar VARLIĞINA,
C9 ÇEVİRİ varlığına bakar. Anahtar var, çeviri var, ama DEĞER bozuk —
[[feedback_dolu_alan_dogru_deger_degil]]'in tam tanımı. Forge maliyet
satırları ve VIP sıralaması gibi PARA/İLERLEME yüzeylerinde yaşıyor.

═══ ÖLÇÜM (2026-09-08) — VE KENDİ YANLIŞ POZİTİFİM ════════════════════════
2817 ortak anahtar tarandı: **0 ayrışma**. Ama ilk dedektörüm **4 ihlal**
saydı ve dördü de YANLIŞTI: metin SIRASINDAKİ tip dizisini karşılaştırıyordum.
`vip.court.rank` her iki dilde de POZİSYONLU (`#%1$d OF %2$@ %3$@` ↔
`%3$@ İÇİNDE #%1$d / %2$@`) — sıra farklı ama EŞLEME aynı ve DOĞRU. Türkçe
sözdizimi argümanı başka yere koyar; bunu ihlal saymak DOĞRU ÇEVİRİYİ bug
ilan etmekti ([[feedback_ham_sayi_yaniltir]]: N'i ÖNCE sınıflandır).

⇒ Doğru ölçüt: **poz → tip HARİTASI**. Pozisyonluysa açık poz, değilse metin
  sırası pozisyondur. Sıra değil EŞLEME karşılaştırılır.

TABAN 0 — ve 0'da mandallı: bugün temiz olan bir sınıfı mandallamak bedavadır
ve yarınki kırığı BUGÜNDEN yakalar.
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parent.parent.parent
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
SATIR = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')
# `%@` · `%d` · `%1$@` · `%2$d`; `%%` bir KAÇIŞTIR ve sayılmaz.
BELIRTEC = re.compile(r"%(?:(\d+)\$)?([@dfsu])")
TABAN = 0


def oku(yol: Path):
    d = {}
    if not yol.exists():
        return d
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = SATIR.match(satir)
        if m:
            d.setdefault(m.group(1), m.group(2))
    for k, v in cogul_metinleri(yol).items():
        d.setdefault(k, v)
    return d


def harita(deger: str):
    """poz → tip. Pozisyonluysa AÇIK poz, değilse metin SIRASI pozisyondur."""
    s = deger.replace("%%", "")           # kaçış ÖNCE silinir
    h = {}
    for i, m in enumerate(BELIRTEC.finditer(s), 1):
        h[int(m.group(1)) if m.group(1) else i] = m.group(2)
    return h


def ayrisanlar(en: dict, tr: dict):
    out = []
    for k in sorted(set(en) & set(tr)):
        he, ht = harita(en[k]), harita(tr[k])
        if len(he) != len(ht):
            out.append((k, "SAYI", en[k], tr[k], he, ht))
        elif he != ht:
            out.append((k, "EŞLEME", en[k], tr[k], he, ht))
    return out


def main() -> int:
    if "--kendini-sina" in sys.argv:
        hata = 0
        # Bilinen-İYİ: her iki dil de POZİSYONLU, sıra farklı → İHLAL DEĞİL.
        if ayrisanlar({"k": "#%1$d OF %2$@ %3$@"}, {"k": "%3$@ İÇİNDE #%1$d / %2$@"}):
            print("🔴 ÖZ-SINAV: pozisyonlu SIRA farkı ihlal sayıldı (yanlış pozitif)")
            hata = 1
        # Bilinen-İYİ: EN pozisyonlu, TR sıralı ama EŞLEME aynı.
        if ayrisanlar({"k": "%2$@ at %1$@"}, {"k": "%@ seviyesinde %@"}):
            print("🔴 ÖZ-SINAV: eşlemesi tutan çift ihlal sayıldı")
            hata = 1
        # Bilinen-KÖTÜ: belirteç SAYISI farklı.
        if not ayrisanlar({"k": "%@ and %@"}, {"k": "%@ ve"}):
            print("🔴 ÖZ-SINAV: eksik belirteç YAKALANMADI")
            hata = 1
        # Bilinen-KÖTÜ: aynı pozisyonda farklı TİP (@ ↔ d).
        if not ayrisanlar({"k": "%1$@ / %2$d"}, {"k": "%1$d / %2$@"}):
            print("🔴 ÖZ-SINAV: tip takası YAKALANMADI")
            hata = 1
        # Bilinen-İYİ: `%%` bir KAÇIŞTIR, belirteç DEĞİL.
        if ayrisanlar({"k": "+50%% bonus %@"}, {"k": "+%%50 bonus %@"}):
            print("🔴 ÖZ-SINAV: `%%` kaçışı belirteç sayıldı")
            hata = 1
        if not hata:
            print("✅ ÖZ-SINAV: 3 iyi + 2 kötü çift doğru sınıflandı")
        return hata

    en, tr = oku(TABLOLAR["en"]), oku(TABLOLAR["tr"])
    ortak = set(en) & set(tr)
    # VAKUM: tablo okunamazsa "0 ihlal" İYİ HABER DEĞİLDİR.
    if len(ortak) < 1000:
        print(f"🔴 VAKUM: yalnız {len(ortak)} ortak anahtar okundu — tablo okuma kırık. "
              "'Sıfır ayrışma' burada ÖLÇÜLMEMEKTİR.")
        return 1

    ay = ayrisanlar(en, tr)
    if len(ay) > TABAN:
        print(f"🔴 BİÇİM AYRIŞMASI: {len(ay)} > taban {TABAN} — "
              "argüman yanlış yere gidebilir, eksik kalabilir ya da ÇÖKEBİLİR")
        for k, tur, e, t, he, ht in ay[:10]:
            print(f"   · [{tur}] {k[:44]!r}")
            print(f"       EN {e[:72]!r} → {he}")
            print(f"       TR {t[:72]!r} → {ht}")
        return 1
    print(f"✅ BİÇİM PARİTESİ TEMİZ — {len(ortak)} ortak anahtar, ayrışma {len(ay)} (taban {TABAN})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
