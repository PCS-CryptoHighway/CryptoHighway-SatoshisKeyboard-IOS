#!/usr/bin/env python3
"""GÖRSEL BELLEK KAPISI — NÖBET (2026-09-12).

🔴 NİYE VAR: resim önbelleğine BUGÜNE KADAR hiç sınır konmamıştı ve kimse
   fark etmedi, çünkü SINIRIN YOKLUĞU ile SINIRIN VARLIĞI aynı şekle sahipti —
   ikisi de sessizce çalışıyordu ([[feedback_vakum_basari]]). Fark yalnız
   prod telemetrisinde göründü: bellek 114 MB'ı geçince takılma 3,4 katına
   çıkıyor (12,0 → 50,1 ms/s · r = 0,492).

Yasalar (her biri kendi mutasyonuyla kırılır):
  Y1 KAPI VAR          `GorselBellekKapisi` dosyası ve `kur()` DURUYOR
  Y2 KAPI ÇAĞRILIYOR   `AppDelegate` onu gerçekten çağırıyor (yorumda değil)
  Y3 TAVAN GERÇEK      RAM tavanı 0 < x ≤ 96 MB — ölçülen 114 MB eşiğinin altı
  Y4 ADET TAVANI VAR   küçük görseller maliyet tavanını doldurmadan şişiremez
  Y5 DİSK SINIRI VAR   süresiz büyüyen önbellek de bir sızıntıdır
  Y6 VAKUM             dosya gerçekten DOLU; boş dosyaya bakan nöbet kördür

⚠ KAPSAM SINIRI AÇIKÇA: bu bir METİN nöbetidir. "Tavan çalışıyor mu" sorusuna
  cevap VERMEZ — ona cevap veren şey bir sonraki prod örnek partisidir
  (`scripts/perf-taban-tunel.sh`, sunucu deposu). Buranın yakaladığı tek şey,
  tavanın SESSİZCE KALDIRILMASI ya da anlamsız bir sayıya çekilmesidir — ve bu
  defterin en olası çürüme biçimi tam olarak odur.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAPI = KOK / "CryptoHighway/Components/Common/GorselBellekKapisi.swift"
DELEGE = KOK / "CryptoHighway/AppDelegate.swift"

# Ölçülen eşik: 114 MB üstünde takılma 3,4 kat. Tavan onun ALTINDA kalmalı.
OLCULEN_ESIK_MB = 114
TAVAN_UST_SINIR_MB = 96


def yorumsuz(metin: str) -> str:
    """Yorumları ayıklar — bir yorum kodu TAKLİT EDEBİLİR."""
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return re.sub(r"^\s*//.*$", "", metin, flags=re.M)


def main() -> int:
    kusur: list[str] = []

    # ── Y1 + Y6 ─────────────────────────────────────────────────────────────
    if not KAPI.exists():
        print(f"🔴 Y1 KAPI YOK: {KAPI.relative_to(KOK)}")
        return 1
    ham = KAPI.read_text(encoding="utf-8")
    if len(ham) < 500:
        kusur.append(f"Y6 VAKUM: kapı dosyası çok kısa ({len(ham)} bayt) — nöbet kör")
    kod = yorumsuz(ham)
    if "static func kur()" not in kod:
        kusur.append("Y1: `static func kur()` yok")

    # ── Y2 — çağrı GERÇEK mi (yorumda değil) ────────────────────────────────
    delege = yorumsuz(DELEGE.read_text(encoding="utf-8"))
    cagri = len(re.findall(r"GorselBellekKapisi\.kur\(\)", delege))
    if cagri != 1:
        kusur.append(f"Y2: AppDelegate'te çağrı {cagri} kez (1 olmalı, yorumlar ayıklandı)")

    # ── Y3 — tavan GERÇEK bir sayı ve ölçülen eşiğin ALTINDA ────────────────
    m = re.search(r"ramTavaniBayt:\s*Int\s*=\s*(\d+)\s*\*\s*1024\s*\*\s*1024", kod)
    if not m:
        kusur.append("Y3: RAM tavanı `<MB> * 1024 * 1024` biçiminde bulunamadı")
    else:
        mb = int(m.group(1))
        if mb <= 0:
            kusur.append(f"Y3: RAM tavanı {mb} MB — sıfır/negatif tavan tavan DEĞİLDİR")
        elif mb > TAVAN_UST_SINIR_MB:
            kusur.append(
                f"Y3: RAM tavanı {mb} MB > {TAVAN_UST_SINIR_MB} MB. Ölçülen eşik "
                f"{OLCULEN_ESIK_MB} MB'dır ve taban ≈75 MB; bu tavanla toplam eşiği aşar."
            )

    # ── Y4 · Y5 ─────────────────────────────────────────────────────────────
    if "countLimit" not in kod:
        kusur.append("Y4: adet tavanı (`countLimit`) yok")
    if "diskStorage.config.sizeLimit" not in kod:
        kusur.append("Y5: disk tavanı (`diskStorage.config.sizeLimit`) yok")
    if "totalCostLimit" not in kod:
        kusur.append("Y3: `totalCostLimit` ataması yok — tavan hiçbir yere bağlanmamış")

    if kusur:
        print("🔴 GÖRSEL BELLEK KAPISI — KUSURLU")
        for k in kusur:
            print(f"   ✕ {k}")
        return 1

    print("✅ GÖRSEL BELLEK KAPISI — TEMİZ")
    print(f"   kapı: {KAPI.relative_to(KOK)}")
    print(f"   çağrı: AppDelegate (yorumlar ayıklanmış hâlde 1 isabet)")
    print(f"   tavan: ölçülen {OLCULEN_ESIK_MB} MB eşiğinin altında")
    return 0


if __name__ == "__main__":
    sys.exit(main())
