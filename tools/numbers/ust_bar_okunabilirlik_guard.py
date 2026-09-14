#!/usr/bin/env python3
"""ÜST BAR OKUNABİLİRLİK SÖZLEŞMESİ — yorumdan KAPIYA (indeks 26.13 · PK-teknik-14).

═══ ÖLÇÜM (2026-09-08) — KALEMİN ÖNERMESİ ÇÜRÜDÜ, SÖZLEŞME ZATEN VAR ═══════
PK-teknik-14 diyor ki: *"TopNavigatorBar'da sayı basan üç metnin HİÇBİRİNDE
`monospacedDigit()` yok — ŞERİT katmanı her sayı değişiminde genişlik
oynatıyor."* Ölçüldü: `monospacedDigit` sayısı GERÇEKTEN 0. AMA üç metnin de
FONTU `design: .monospaced` — yani TÜM glifler sabit genişlikte, ki bu
`monospacedDigit()`in ÜST KÜMESİDİR (o yalnız RAKAMLARI sabitler). Genişlik
oynamıyor; kalem daha DAR bir mekanizma arıyordu ve daha GENİŞİ zaten vardı.

═══ AMA SÖZLEŞME YALNIZ BİR YORUMDA DURUYORDU ══════════════════════════════
Kodda şu satır var: *"DALGA 3 OKUNABİLİRLİK SÖZLEŞMESİ — üst barda GENİŞLİK
değişmez: 9→10 online / 0d→DAY ONE geçişi komşuyu KAYDIRMAZ (mono + sabit
asgari genişlik; sayı yalnız .numericText ile değişir)."*
Bu, `indeks:26.13`in aradığı "okunabilirlik sözleşmesi 4 madde"nin ta kendisi:
   1. mono font          2. sabit asgari genişlik
   3. numericText geçişi 4. ZeroLaw (0 → DAY ONE, sıfır damgası YOK)
Ve DÖRDÜ DE uygulanmış — ama hiçbiri ÖLÇÜLMÜYOR. Bir kural yorumda durursa
mekanizma değildir ([[feedback_hatirlamak_mekanizma_degil]]): biri yarın
`design: .monospaced`i düşürür, hiçbir şey kırmızı yanmaz ve üst bar her
saniye titremeye başlar.

⇒ Bu nöbet sözleşmeyi YAPIDA arar. Metin araması DEĞİL: her madde için
  BİRLİKTE bulunması gereken şeyler sayılır ve yorumlar AYIKLANIR.

MUTASYON: `--kendini-sina` bilinen-iyi/kötü gövdelerle dedektörü sınar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
BAR = KOK / "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"

# Sayı basan sütunlar: `metricCol` ve `StreakMetricCol`.
SUTUN_ADLARI = ("metricCol", "StreakMetricCol")


def yorumsuz(s: str) -> str:
    """Yorum kodu TAKLİT eder — önce ayıkla."""
    s = re.sub(r"/\*[\s\S]*?\*/", "", s)
    return "\n".join(l.split("//", 1)[0] for l in s.split("\n"))


# 🔴 MUTLAK TABAN DEĞİL, MANDAL — ve bunu bir mutasyon öğretti.
#
# İlk yazımda ölçütler "en az 3 mono / en az 2 minWidth" gibi MUTLAK
# TABANLARDI. İki mutasyon (bir sütunun mono fontunu düşür · bir minWidth'i
# düşür) YEŞİL KALDI: dosyada bugün 7 mono ve 3 minWidth var, yani birini
# düşürmek tabanı hâlâ geçiyordu. Mutlak taban bir ÇÖKÜŞÜ görür, bir
# REGRESYONU görmez — oysa korunması gereken tam olarak regresyondur.
# ⇒ Deponun kendi deseni kullanılır: sayı BUGÜNKÜ değere mandallanır ve
#   DÜŞEMEZ. Yükselmek serbest; düşünce aynı commit'te gerekçesiyle
#   güncellenir (C4/C8/C20 tabanlarıyla aynı sözleşme).
TABAN = Path(__file__).resolve().parent / "ust_bar_taban.txt"
VARSAYILAN = {"mono": 7, "minWidth": 3, "numericText": 3}


def taban_oku():
    if not TABAN.exists():
        return dict(VARSAYILAN)
    d = dict(VARSAYILAN)
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        s = satir.split("#", 1)[0].strip()
        if not s or "=" not in s:
            continue
        a, _, b = s.partition("=")
        if a.strip() in d and b.strip().isdigit():
            d[a.strip()] = int(b.strip())
    return d


def denetle(govde: str, taban=None):
    kod = yorumsuz(govde)
    taban = taban if taban is not None else taban_oku()
    kusur = []
    sayim = {
        # 1 · MONO FONT — sayı basan her Text'in fontu sabit genişlikte.
        # ⚠ `.rdlYazi(...)` DE MONO'DUR (2026-09-14): RDL yazı rolü
        #   `monoOlcekli` üzerinden `design: .monospaced` uygular. Rol dili
        #   gelince bu sayım 7 → 3 düştü ve mandal kırmızı yandı — kusur
        #   üst barda değil, NÖBETİN ESKİ YAZILIŞA ÇAPALI OLMASINDAYDI.
        "mono": len(re.findall(r"design:\s*\.monospaced|\.rdlYazi\(", kod)),
        # 2 · SABİT ASGARİ GENİŞLİK — sütun kısalınca komşu SIÇRAMAZ.
        "minWidth": len(re.findall(r"\.frame\(minWidth:", kod)),
        # 3 · SAYI GEÇİŞİ — sayı ZIPLAYARAK değil AKARAK değişir.
        "numericText": len(re.findall(r"\.contentTransition\(\.numericText\(\)\)", kod)),
    }
    ETIKET = {"mono": "M1 MONO FONT", "minWidth": "M2 SABİT GENİŞLİK",
              "numericText": "M3 SAYI GEÇİŞİ"}
    for ad, n in sayim.items():
        t = taban.get(ad, VARSAYILAN[ad])
        if n < t:
            kusur.append(f"{ETIKET[ad]}: `{ad}` {n} < taban {t} — SÖZLEŞME GERİLEDİ "
                         f"(mutlak taban değil MANDAL: düşüş yasak)")

    # 4 · ZERO LAW — sıfır bir YOKLUK DAMGASI basmaz.
    if "ZeroLaw." not in kod:
        kusur.append("M4 ZERO LAW: sıfır hâli `ZeroLaw` üzerinden gelmiyor — "
                     "üst barda çıplak `0` damgası doğabilir")

    # 5 · SÜTUNLAR HÂLÂ ORADA (vakum: dosya yeniden yazılırsa sayımlar anlamsızlaşır)
    eksik = [a for a in SUTUN_ADLARI if a not in kod]
    if eksik:
        kusur.append(f"M5 VAKUM: sayı sütunları bulunamadı → {eksik}; "
                     "sayımlar BAŞKA bir dosyayı ölçüyor olabilir")
    return kusur


def main() -> int:
    if "--kendini-sina" in sys.argv:
        IYI = ("func metricCol() { struct StreakMetricCol {} \n"
               "Text(a).font(.system(design: .monospaced)).contentTransition(.numericText())\n"
               "Text(b).font(.system(design: .monospaced)).contentTransition(.numericText())\n"
               "Text(ZeroLaw.dayOne).font(.system(design: .monospaced))"
               ".contentTransition(.numericText())\n"
               ".frame(minWidth: 58)\n.frame(minWidth: 58)\n}")
        # Sentetik gövdenin sayıları küçüktür; taban ENJEKTE edilir ki
        # öz-sınav gerçek dosyanın mandalına bağlı olmasın.
        SENTETIK = {"mono": 3, "minWidth": 2, "numericText": 3}
        hata = 0
        if denetle(IYI, SENTETIK):
            print(f"🔴 ÖZ-SINAV: bilinen-İYİ kusurlu sayıldı → {denetle(IYI, SENTETIK)}")
            hata = 1
        KOTU = {
            "mono düşer": IYI.replace("design: .monospaced", "design: .default", 1),
            "minWidth düşer": IYI.replace(".frame(minWidth: 58)\n", "", 1),
            "numericText düşer": IYI.replace(".contentTransition(.numericText())", "", 1),
            "ZeroLaw düşer": IYI.replace("ZeroLaw.dayOne", '"0"'),
            "sütun kaybolur": IYI.replace("StreakMetricCol", "BaskaSey"),
            "yalnız YORUMDA": "// " + IYI.replace("\n", "\n// "),
        }
        for ad, g in KOTU.items():
            if not denetle(g, SENTETIK):
                print(f"🔴 ÖZ-SINAV: bilinen-KÖTÜ ({ad}) YAKALANMADI")
                hata = 1
        if not hata:
            print("✅ ÖZ-SINAV: 1 iyi + 6 kötü gövde doğru sınıflandı")
        return hata

    if not BAR.exists():
        print(f"🔴 VAKUM: {BAR} YOK — nöbet KOŞMADI")
        return 1
    govde = BAR.read_text(encoding="utf-8")
    if len(govde) < 3000:
        print(f"🔴 VAKUM: dosya {len(govde)} bayt — okuma kırık")
        return 1

    kusur = denetle(govde)
    if kusur:
        print(f"🔴 ÜST BAR SÖZLEŞMESİ — {len(kusur)} MADDE KIRIK")
        for k in kusur:
            print(f"   · {k}")
        return 1
    t = taban_oku()
    print("✅ ÜST BAR SÖZLEŞMESİ: 4 madde de yerinde "
          "(mono font · sabit asgari genişlik · numericText · ZeroLaw) · "
          f"mandal mono≥{t['mono']} minWidth≥{t['minWidth']} "
          f"numericText≥{t['numericText']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
