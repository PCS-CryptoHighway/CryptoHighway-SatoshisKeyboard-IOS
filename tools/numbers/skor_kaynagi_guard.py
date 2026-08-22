#!/usr/bin/env python3
"""
SKOR KAYNAĞI NÖBETİ — sayaç varsa KAYNAĞI da olacak (2026-08-23)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`LiveEventDetailView`de oyuncu etkinliğe kayıt olunca ENTER butonu kaybolur
ve yerine şu gelir:

    SIRALAMAN  Henüz        SKORUN  Henüz

Sonra HİÇBİR ŞEY. Ekran, o iki sıfırın NEDEN sıfır olduğunu ve neyin onları
kımıldatacağını söylemiyordu. Oyuncu kayıt oldu, ödül tablosunu gördü,
sıralamayı gördü — ve ne yapacağını bilmiyordu. Kayıt, bir eylem değil bir
ÇIKMAZ hâline geliyordu.

═══ KURAL ═══════════════════════════════════════════════════════════════════
Bir yüzey oyuncunun SKOR sayacını basıyorsa, o skorun NEREDEN aktığını
söyleyen satır da AYNI yüzeyde bulunmak zorundadır. Ve o satır UYDURMA SAYI
TAŞIYAMAZ: ne rakam, ne çalışma anında rakam enjekte eden bir biçim jetonu
(`%d` / `%@` / `%1$d`). Mekaniği anlatan bir cümlenin içine giren her sayı,
kaynağı olmayan bir VAATTİR.

═══ NEDEN İKİ KURAL BİR ARADA ═══════════════════════════════════════════════
Çünkü kusurun ikinci hâli birincisinden daha pahalıdır: sessizliği kapatmak
için "3 tur at, 500 puan kazan" gibi bir cümle yazmak boşluğu doldurur ve
oyuncuya YANLIŞ bir sözleşme öğretir. Susmak yalnızca bilgisizlik bırakır;
uydurmak güven yakar. Kapı ikisini birden tutar.

⚠ KAPSAM SINIRI AÇIKÇA YAZILIR: nöbet SÖZLEŞME TABLOSUNDAKİ çiftleri görür.
Tabloya yazılmamış bir skor yüzeyi bu nöbetten KAÇAR — bulunmayan her şey
temiz DEĞİLDİR. Eşleşme DOSYA düzeyindedir: iki anahtar aynı dosyada
geçiyorsa sözleşme kurulmuş sayılır; hangi dalda basıldığını bu nöbet
görmez (onu okuyan göz görür).

Çıkış kodu: sözleşme kırıksa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
TABLOLAR = {
    "en": KAYNAK / "Localization" / "en.lproj" / "Localizable.strings",
    "tr": KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings",
}

STRINGS_SATIRI = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')

# ── SÖZLEŞME TABLOSU ────────────────────────────────────────────────────────
# (skor sayacı anahtarı, o skorun kaynağını anlatan anahtar)
# Yeni bir skor yüzeyi doğduğunda buraya BİR SATIR eklenir.
SOZLESMELER = [
    ("event.detail.yourScore", "event.detail.scoreSource"),
]

RAKAM = re.compile(r"\d")
BICIM_JETONU = re.compile(r"%(?:\d+\$)?[@dfsu]|%%")


def kodu_ayikla(src: str) -> str:
    """Yorumları sil — düzeltmeyi ANLATAN yorum, kusurun kendisi gibi grep'e takılır."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def tabloyu_oku(yol: Path) -> dict[str, str]:
    out: dict[str, str] = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8", errors="replace").split("\n"):
        m = STRINGS_SATIRI.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def uydurma_sayi(metin: str) -> str | None:
    if RAKAM.search(metin):
        return "RAKAM içeriyor"
    if BICIM_JETONU.search(metin):
        return "BİÇİM JETONU içeriyor (çalışma anında sayı enjekte eder)"
    return None


def korluk_testi() -> str | None:
    """VAKUM — dedektör bilinen pozitifi yakalıyor, bilinen negatifi eliyor mu?

    Çapa SENTETİK girdidedir: bugünün metnine bakmaz, düzeltme indiğinde kırılmaz.
    """
    if kodu_ayikla('// Text("event.detail.yourScore")').strip():
        return "yorum ayıklayıcı bozuk"
    if kodu_ayikla('Text("a") // yorum').strip() != 'Text("a")':
        return "yorum ayıklayıcı kodu da siliyor"
    if not uydurma_sayi("Play 3 rounds to score."):
        return "sayı dedektörü bilinen POZİTİFİ kaçırdı (rakam)"
    if not uydurma_sayi("Score rises by %d each run."):
        return "sayı dedektörü bilinen POZİTİFİ kaçırdı (biçim jetonu)"
    if uydurma_sayi("Your score is tracked by the server as you play."):
        return "sayı dedektörü GEVŞEK: temiz cümleyi kusurlu saydı"
    return None


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — yol yanlış.")
        return 1

    kor = korluk_testi()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        return 1

    tablolar = {ad: tabloyu_oku(yol) for ad, yol in TABLOLAR.items()}
    for ad, t in tablolar.items():
        if len(t) < 1000:
            print(f"🔴 VAKUM: `{ad}` dil tablosu okunamadı ({len(t)} anahtar).")
            return 1

    kodlar = {y: kodu_ayikla(y.read_text(encoding="utf-8", errors="replace")) for y in dosyalar}

    ihlaller: list[str] = []
    kurulan: list[str] = []

    for sayac, kaynak in SOZLESMELER:
        yuzeyler = [y for y, kod in kodlar.items() if f'"{sayac}"' in kod]
        # 🔴 VAKUM: sözleşmenin SOL tarafı hiç basılmıyorsa nöbet boşa koşar.
        if not yuzeyler:
            print(f"🔴 VAKUM: `{sayac}` HİÇBİR Swift dosyasında basılmıyor — çapa çürümüş.")
            return 1

        for dil, t in tablolar.items():
            metin = t.get(kaynak, "")
            if not metin.strip():
                ihlaller.append(f"`{kaynak}` {dil} tablosunda YOK/BOŞ — kaynak cümlesi çevrilmemiş.")
                continue
            kusur = uydurma_sayi(metin)
            if kusur:
                ihlaller.append(
                    f"`{kaynak}` ({dil}) {kusur}: \"{metin[:70]}\" — mekaniği anlatan "
                    f"cümleye giren sayı, kaynağı olmayan bir VAATTİR."
                )

        for y in yuzeyler:
            if f'"{kaynak}"' in kodlar[y]:
                kurulan.append(f"{y.name}::{sayac}→{kaynak}")
            else:
                ihlaller.append(
                    f"{y.name} → `{sayac}` skor sayacını basıyor ama `{kaynak}` "
                    f"(skorun NEREDEN aktığı) aynı yüzeyde YOK. Kayıt olan oyuncu "
                    f"iki sıfıra bakıp ne yapacağını bilmiyor."
                )

    if ihlaller:
        print(f"🔴 SKOR KAYNAĞI SÖZLEŞMESİ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ SKOR KAYNAĞI TEMİZ")
    print(f"   · {len(dosyalar)} Swift dosyası · {len(SOZLESMELER)} sözleşme · kurulan {len(kurulan)}")
    for k in kurulan:
        print(f"   · {k}")
    print("   · Kaynak cümlelerinde rakam ve biçim jetonu YOK (EN+TR)")
    print("   ⚠ KAPSAM: yalnız SOZLESMELER tablosundaki çiftler görülür; tabloya")
    print("     yazılmamış bir skor yüzeyi bu nöbetten KAÇAR.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
