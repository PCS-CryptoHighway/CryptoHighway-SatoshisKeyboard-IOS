#!/usr/bin/env python3
"""PARA YÜZEYİ DİL BORCU — GLOBAL TABAN ONU MASKELİYORDU (PK-ekonomi-08).

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
`strings_doctor`ın C8 cırcırı (ham `Text("nesir")`) GLOBAL bir sayıdır. Yani
Purchase/ · Silkroad/ · Terminal/ · Sheets/Price* · SubscriptionStatus
yüzeylerindeki bir dil borcu, UZAKTAKİ bir ekranın temizlenmesiyle DENGELENİR
ve toplam SABİT kalır — kapı yeşil yanar, para yüzeyi iki dilli kalır.

Ve bu yüzeyler ötekiler gibi değil: oyuncu orada ÖDEME YAPIYOR. Ödeme anında
iki dil okumak, güven veren tek anın tam ortasında bir çatlaktır.

⇒ C8'in kendi `ULAŞILABİLİR` alt-cırcırı tam bu SINIF için var ("oyuncunun
  AÇTIĞI ekran"), ama PARA yüzeyi için ayrı bir alt küme YOKTU. Bu nöbet onu
  ekler ve sayıyı MANDALLAR: 32'den YUKARI çıkamaz.

⚠ SAYIM YENİDEN İCAT EDİLMEZ: bulgular `strings_doctor --tam` çıktısından
  okunur. Kendi regex'imle taramak, kuralı İKİ YERE koyardı ve biri sessizce
  ayrışırdı ([[feedback_mutasyon_yesil_kalirsa]]). Bedeli 3 sn'dir.

⚠ 32 BİR SINIFLANDIRMA DEĞİL BİR SAYIMDIR. İçinde gerçek nesir de var
  ("Loading price information…"), etiket de ("Limit Price"), doktrin sesi de
  ("DŌJŌ → TERMINAL · PRIMAL · NO RUNG ABOVE"). Hangisinin çevrileceği bir
  COPY kararıdır ve bu kapının işi DEĞİL. Bu kapının tek işi: sayı ARTMASIN
  ([[feedback_ham_sayi_yaniltir]] — "N tane" bir hüküm değil bir sayaçtır).
"""
import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
DOKTOR = KOK / "tools/i18n/strings_doctor.py"
TABAN = Path(__file__).resolve().parent / "para_yuzeyi_taban.txt"
VARSAYILAN = 19

# Kalemin kendi tarif ettiği yüzey ailesi (PK-ekonomi-08 gövdesi).
PARA = re.compile(r"(^|/)(Purchase|Silkroad|Terminal)/|/Sheets/Price|SubscriptionStatus")
BULGU = re.compile(r"^\s*(CryptoHighway/\S+\.swift):(\d+)\s")
BASLIK = re.compile(r"^[·🔴✅⚠]\s+(C\d+)\s")

# 🔴 KAPSAM AÇIKÇA İLAN EDİLİR — VE BİR KEZ YANLIŞ ÖLÇTÜM.
# İlk ölçümüm `grep -A 200 "C8 HAM Text"` idi ve 32 verdi; o pencere C9 · C10 ·
# C11 · C12 · C14 bloklarına TAŞIYORDU. Blok-sınırlı sayım bambaşka çıktı:
#     C8 113 (para 13) · C11 6 (para 1) · C12 5 (para 5) · C14 173 (para 24)
# Kalemin 32'si 2026-08-19 ölçümüdür ve BUGÜN ne 13 ne 32 — sayı hareket etti
# (C8 tek başına bugün 131→113 düştü). Kaynak TARİHTİR, hüküm BUGÜNDÜR.
#
# SEÇİLEN KAPSAM: C8 + C11 + C12 = oyuncunun okuduğu HAM LİTERAL nesir.
#   · C8  ham `Text("nesir")`
#   · C11 enterpolasyonlu ham nesir
#   · C12 `return "cümle"` (≥4 kelime)
# C14 BİLEREK DIŞARIDA: o `Text(model.uye)` — literal DEĞİL, sunucudan/modelden
#   gelen metin. Onun borcu ayrı ve daha büyük (173), kendi cırcırı var; buraya
#   katmak iki farklı kusuru tek sayıda eritirdi ([[feedback_ham_sayi_yaniltir]]).
SINIFLAR = ("C8", "C11", "C12")
# Raporun kendi başlığındaki sayı (`· C8 …: N`) — vakum bunu çıkarılan
# bulgu sayısıyla karşılaştırır.
BASLIK_SAYISI: dict = {}


def c8_bulgulari(cikti: str):
    """`--tam` raporundan SINIFLAR bloklarının dosya:satır bulgularını çıkar.

    ⚠ Blok sınırı GERÇEKTEN uygulanır: bir sonraki `Cn` başlığı bloğu KAPATIR.
    Sabit bir satır penceresi (`-A 200`) komşu bloklara taşar ve sayıyı
    sessizce şişirir — ilk ölçümümde tam bu oldu (13 yerine 32).
    """
    sinif, out = None, []
    for satir in cikti.splitlines():
        s = re.sub(r"\x1b\[[0-9;]*m", "", satir)
        m = BASLIK.match(s)
        if m:
            sinif = m.group(1)
            if sinif in SINIFLAR:
                sayi = re.search(r":\s*(\d+)", s[m.end():])
                BASLIK_SAYISI[sinif] = int(sayi.group(1)) if sayi else -1
            continue
        if sinif in SINIFLAR:
            b = BULGU.match(s)
            if b:
                out.append(b.group(1))
    return out


def taban_oku() -> int:
    if not TABAN.exists():
        return VARSAYILAN
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        s = satir.split("#", 1)[0].strip()
        if s.isdigit():
            return int(s)
    return VARSAYILAN


def main() -> int:
    if "--kendini-sina" in sys.argv:
        ORNEK = (
            "· C8 HAM Text(\"nesir\") — CIRCIR: 3\n"
            "      CryptoHighway/NewComponents/Terminal/X.swift:10 \"Limit Price\"\n"
            "      CryptoHighway/Components/Silkroad/Y.swift:20 \"List for Sale\"\n"
            "      CryptoHighway/View/Main/Settings/Z.swift:30 \"Uzak ekran\"\n"
            "· C14 Text(<MODEL>) — CIRCIR: 1\n"
            "      CryptoHighway/NewComponents/Terminal/W.swift:40 Text(x.name)\n")
        b = c8_bulgulari(ORNEK)
        p = [x for x in b if PARA.search(x)]
        hata = 0
        # 🔴 ASIL SINAV: C14 bloğundaki para-yüzeyi satırı SAYILMAMALI.
        # Blok sınırı çalışmıyorsa 4 çıkar ve kapsam sessizce şişer.
        if len(b) != 3:
            print(f"🔴 ÖZ-SINAV: 3 bulgu bekleniyordu, {len(b)} çıkarıldı "
                  "(C14 bloğu SIZDI mı?)")
            hata = 1
        if len(p) != 2:
            print(f"🔴 ÖZ-SINAV: 2 para yüzeyi bekleniyordu, {len(p)} → {p}")
            hata = 1
        # Bilinen-KÖTÜ: blok hiç yoksa çıkarım BOŞ dönmeli (vakum aşağıda yakalar).
        if c8_bulgulari("hiç C8 bloğu yok\n"):
            print("🔴 ÖZ-SINAV: blok yokken bulgu uydurdu")
            hata = 1
        if not hata:
            print("✅ ÖZ-SINAV: çıkarım 3/3 · para süzgeci 2/2 · bloksuz girdide BOŞ")
        return hata

    if not DOKTOR.exists():
        print(f"🔴 VAKUM: {DOKTOR} YOK — sayım KOŞMADI")
        return 1
    r = subprocess.run([sys.executable, str(DOKTOR), "--tam"],
                       capture_output=True, text=True, cwd=str(KOK), timeout=900)
    cikti = (r.stdout or "") + (r.stderr or "")

    BASLIK_SAYISI.clear()
    hepsi = c8_bulgulari(cikti)
    # VAKUM: C8 bloğu hiç görünmediyse "0 para borcu" İYİ HABER DEĞİLDİR.
    # 🔴 ESKİ ÖLÇÜT "≥ 20 bulgu" İDİ (sk-dil-2, 2026-09-30): borç ERİDİKÇE
    #   (C8 90 → 0) kapı kendi başarısını vakum sanıp kırmızı yandı. Ölçüt
    #   artık SAYI değil BÜTÜNLÜK: üç blok başlığı da raporda VAR ve her
    #   bloktan çıkarılan bulgu sayısı başlığın kendi söylediği sayıya EŞİT.
    #   Rapor biçimi değişirse ya da `--tam` keserse eşitlik bozulur.
    eksik = [s for s in SINIFLAR if s not in BASLIK_SAYISI]
    sayim = {s: 0 for s in SINIFLAR}
    sinif = None
    for satir in cikti.splitlines():
        s = re.sub(r"\x1b\[[0-9;]*m", "", satir)
        m = BASLIK.match(s)
        if m:
            sinif = m.group(1)
            continue
        if sinif in SINIFLAR and BULGU.match(s):
            sayim[sinif] += 1
    uyusmaz = [f"{s} başlık {BASLIK_SAYISI[s]} ≠ okunan {sayim[s]}"
               for s in SINIFLAR if s in BASLIK_SAYISI and BASLIK_SAYISI[s] != sayim[s]]
    if eksik or uyusmaz:
        print(f"🔴 VAKUM: blok başlığı yok {eksik} · {' · '.join(uyusmaz)} — "
              "rapor biçimi değişmiş ya da `--tam` kesiliyor. "
              "'Sıfır para borcu' burada ÖLÇÜLMEMEKTİR.")
        return 1

    para = [x for x in hepsi if PARA.search(x)]
    taban = taban_oku()
    print(f"═══ PARA YÜZEYİ DİL BORCU — {len(para)} / {'+'.join(SINIFLAR)} toplam "
          f"{len(hepsi)} (taban {taban}) ═══")
    if len(para) > taban:
        print(f"🔴 ARTTI: {len(para)} > {taban} — para yüzeyinde YENİ ham nesir doğdu.")
        for p in sorted(set(para))[:12]:
            print(f"   · {p}")
        print("   Global C8 tabanı bunu MASKELER: uzaktaki bir temizlik toplamı sabit tutar.")
        return 1
    if len(para) < taban:
        print(f"🔴 TABAN GEVŞEDİ: {len(para)} < {taban} — kazanç KİLİTLENMEDİ. "
              f"`{TABAN.name}` AYNI COMMIT'te {len(para)} yapılmalı.")
        return 1
    print("✅ PARA YÜZEYİ SABİT — ödeme anında dil borcu BÜYÜMEDİ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
